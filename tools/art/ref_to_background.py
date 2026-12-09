"""Turn the Gemini background references of a biome into base pixels of its layers.

Pipeline (docs/art/referencias/backgrounds/bioma_1/bioma_1_fondos.md): cut the flat green chroma-key background
out (layers in front of the sky), downscale the whole reference with Lanczos (premultiplied by
the cut-out so the green does not bleed in), make tiling layers seamless by cross-fading their
overlapping ends, then snap every pixel to a curated Resurrect 64 subset in CIELAB. The sky
uses ordered (Bayer) dithering so its gradient turns into clean bands with a dithered seam;
the other layers snap flat. Ember accents are restored from the reference's warm pixels.
The result is a base to touch up by hand, not finished art.

Usage:
    uv run --with pillow --with numpy python tools/art/ref_to_background.py BIOME OUT_DIR

Writes one 1x PNG per layer (far.png, mid.png, ground.png) and preview.png, the layers
stacked on the combat stage.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ref_to_sprite import EMBER, EMBER_HOT, REF, _lab, _rgb  # noqa: E402

SKY = ["#2e222f", "#3e3546", "#45293f", "#694f62", "#6e2727", "#7a3045", "#9e4539",
       "#cd683d", "#e6904e"]
# Middle and ground layers stay dark violet greys (no olive browns) so the figures stand out.
HILLS = ["#2e222f", "#3e3546", "#45293f", "#625565", "#694f62", "#6e2727", "#7a3045",
         "#966c6c", "#7f708a"]
EARTH = ["#2e222f", "#3e3546", "#45293f", "#694f62", "#625565", "#7f708a", "#9babb2",
         "#ab947a", "#966c6c", "#9e4539", "#fb6b1d", "#f9c22b"]

# Per layer: reference file(s), output size, colours and tone. A layer with "halves" joins
# two references side by side; "tile" makes the left and right edges meet without a seam;
# "band" crops the reference rows (y0, y1) that become the layer, after the width is scaled
# to the layer's width; "dither" turns on ordered dithering.
BIOMES = {
    "bioma_1_fondos": {
        "stage": (480, 270),
        "layers": {
            "far": {"files": ["bioma_1_fondos_far.jpeg"], "size": (480, 270), "colors": SKY,
                    "dither": 0.3, "y": 0},
            "mid": {"files": ["bioma_1_fondos_mid_a.jpeg", "bioma_1_fondos_mid_b.jpeg"],
                    "size": (960, 270), "colors": HILLS, "key": True, "tile": True,
                    "brightness": 0.8, "y": 0},
            "ground": {"files": ["bioma_1_fondos_ground.jpeg"], "size": (480, 60),
                       "colors": EARTH, "key": True, "tile": True, "embers": True,
                       # reference rows 798-1188 hold the props and the top of the earth
                       "band": (798, 1171), "brightness": 0.85, "y": 210},
        },
    },
}
OVERLAP = 8  # columns cross-faded where tiles meet


def _key(a):
    """Cut-out of a flat green chroma-key background, with green spill removed."""
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    green = (g > 120) & (g - np.maximum(r, b) > 60)
    m = ~green
    img = Image.fromarray(np.uint8(m * 255)).filter(ImageFilter.MinFilter(3))
    m = np.asarray(img) > 0
    spill = np.minimum(g, np.maximum(r, b) + 8)
    out = a.copy()
    out[..., 1] = spill
    return out, m


def _load(path, cfg, width):
    """A reference scaled to `width` columns: (rgb premultiplied float, coverage float)."""
    img = Image.open(path).convert("RGB")
    img = ImageEnhance.Brightness(img).enhance(cfg.get("brightness", 1.0))
    a = np.asarray(img).astype(float)
    if cfg.get("key"):
        a, m = _key(a)
    else:
        m = np.ones(a.shape[:2], bool)
    if "band" in cfg:
        y0, y1 = cfg["band"]
        a, m = a[y0:y1], m[y0:y1]
    h = round(a.shape[0] * width / a.shape[1])
    if not cfg.get("band"):
        h = cfg["size"][1]
    pre = Image.fromarray(np.uint8(np.clip(a * m[..., None], 0, 255)))
    rgb = np.asarray(pre.resize((width, h), Image.LANCZOS)).astype(float)
    cov = np.asarray(Image.fromarray(np.uint8(m * 255)).resize((width, h), Image.LANCZOS))
    return rgb, np.clip(cov.astype(float) / 255, 0, 1)


def _fade(left, right, k):
    """Join two (rgb, cov) strips, cross-fading the last k columns of left into right's first."""
    t = ((np.arange(k) + 0.5) / k)[None, :, None]
    rgb = np.concatenate([left[0][:, :-k], left[0][:, -k:] * (1 - t) + right[0][:, :k] * t,
                          right[0][:, k:]], 1)
    t2 = t[..., 0]
    cov = np.concatenate([left[1][:, :-k], left[1][:, -k:] * (1 - t2) + right[1][:, :k] * t2,
                          right[1][:, k:]], 1)
    return rgb, cov


def _layer(name, cfg):
    """One layer as an RGBA uint8 array."""
    w, h = cfg["size"]
    tile = cfg.get("tile")
    parts = len(cfg["files"])
    # Each part is scaled a little wider so the overlaps can be cross-faded away.
    pw = w // parts + (OVERLAP if tile else 0)
    strips = [_load(REF / name / f, cfg, pw) for f in cfg["files"]]
    rgb, cov = strips[0]
    for s in strips[1:]:
        rgb, cov = _fade((rgb, cov), s, OVERLAP)
    if tile:
        # Wrap: the end fades into the start, so the last column continues into the first.
        k = rgb.shape[1] - w
        head = (rgb[:, :k], cov[:, :k])
        body = (rgb[:, k:], cov[:, k:])
        rgb, cov = _fade(body, head, k)
        rgb, cov = rgb[:, :w], cov[:, :w]
    col = rgb / np.maximum(cov, 0.05)[..., None]
    alpha = cov > 0.5
    rows = col.shape[0]
    out = np.zeros((h, w, 4), np.uint8)
    snapped = _snap(col, alpha, cfg)
    top = h - rows
    out[max(top, 0):, :] = snapped[max(-top, 0):]
    return out


def _snap(col, alpha, cfg):
    hexes = cfg["colors"]
    pal_rgb = np.array([_rgb(c) for c in hexes])
    pal = _lab(pal_rgb)
    src = col.copy()
    if cfg.get("dither"):
        bayer = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16
        hh, ww = src.shape[:2]
        thr = np.tile(bayer, (hh // 4 + 1, ww // 4 + 1))[:hh, :ww] - 0.5
        src = src + thr[..., None] * cfg["dither"] * 48
    lab = _lab(np.clip(src, 0, 255))
    idx = ((lab[..., None, :] - pal[None, None]) ** 2).sum(-1).argmin(-1)
    rgb = pal_rgb[idx]
    if cfg.get("embers"):
        r, g, b = col[..., 0], col[..., 1], col[..., 2]
        rgb[(r > g + 60) & (r > 170)] = _rgb(EMBER)
        rgb[(r > 150) & (g > 120) & (b < 70)] = _rgb(EMBER_HOT)
    out = np.zeros(col.shape[:2] + (4,), np.uint8)
    out[..., :3] = rgb
    out[..., 3] = np.where(alpha, 255, 0)
    return out


def main(argv):
    """Write every layer as a 1x PNG plus a stacked preview of the stage."""
    biome = BIOMES[argv[1]]
    out = Path(argv[2])
    out.mkdir(parents=True, exist_ok=True)
    stage = Image.new("RGBA", biome["stage"], (0, 0, 0, 255))
    for name, cfg in biome["layers"].items():
        im = Image.fromarray(_layer(argv[1], cfg))
        im.save(out / f"{name}.png")
        stage.alpha_composite(im.crop((0, 0, biome["stage"][0], im.height)), (0, cfg["y"]))
    stage.save(out / "preview.png")


if __name__ == "__main__":
    main(sys.argv)
