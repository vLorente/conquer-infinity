"""Turn a Gemini VFX sheet into the frames of a pixel-art effect animation (Resurrect 64).

Same pipeline as ref_to_sprite.py (mask against the plain grey background, Lanczos downscale
premultiplied by the mask, CIELAB snap to the palette), but for effects made of scattered
pieces (sparks): the sheet is cut into frames by fixed cells (evenly spaced columns, and rows
for a sheet with several animations), every frame of an animation shares one scale and one
anchor (the cell's centre, or its ground line), and small pieces survive the downscale with a
lower coverage threshold.

Usage:
    uv run --with pillow --with numpy python tools/art/vfx_to_sprite.py SHEET OUT_DIR

SHEET is a key of SHEETS below. OUT_DIR gets <anim>_fNN.png (1x) and sheet.png (4x preview).
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageEnhance

sys.path.insert(0, str(Path(__file__).resolve().parent))
from icons_to_sprite import _snap_open  # noqa: E402
from ref_to_sprite import REF, _mask, _to_image  # noqa: E402

DARKS = ["#2e222f", "#3e3546", "#625565"]
STEEL = ["#7f708a", "#9babb2", "#c7dcd0"]
FIRE = ["#6e2727", "#9e4539", "#ae2334", "#e83b3b", "#cd683d", "#e6904e", "#fb6b1d",
        "#f79617", "#f9c22b", "#fbb954", "#fbff86"]
SOUL = ["#0b5e65", "#0b8a8f", "#0eaf9b", "#30e1b9", "#8ff8e2"]

# M3 barriers: spectral blue (channelling), violet (runic), turquoise (healing crystals).
CHANNEL = ["#323353", "#484a77", "#4d65b4", "#4d9be6", "#8fd3ff", "#c7dcd0"]
RUNIC = ["#45293f", "#6b3e75", "#905ea9", "#a884f3", "#eaaded"]
CRYSTAL = ["#0b5e65", "#0b8a8f", "#0eaf9b", "#30e1b9", "#8ff8e2"]
BLOOD = ["#2e222f", "#6e2727", "#ae2334", "#e83b3b", "#f68181"]

# M4 loot beam: drawn once from the Common row, recoloured per rarity (core, body, edge).
BEAM = {"comun": ("#ffffff", "#c7dcd0", "#9babb2"), "magico": ("#8fd3ff", "#4d9be6", "#4d65b4"),
        "raro": ("#fbff86", "#f9c22b", "#f79617"), "unico": ("#f9c22b", "#fb6b1d", "#9e4539")}
CHEST = DARKS + ["#45293f", "#694f62", "#7f708a", "#9babb2", "#4c3e24", "#966c6c", "#ab947a",
                 "#9e4539", "#cd683d", "#e6904e", "#f79617", "#f9c22b", "#fbb954", "#fbff86",
                 "#ffffff"]

SHEETS = {
    # A thin 16x64 column on the ground: the painted beam is squeezed sideways to fit.
    "haz": {
        "file": "vfx_m4/vfx_m4_haz.jpeg",
        "anims": [("haz_comun", 0, 4, "ground")],
        "cols": 4, "rows": 4, "size": 64, "fit": 63, "width": 16, "squash_x": 0.32,
        "cover": 0.3, "colors": list(BEAM["comun"]), "taper_top": 12,
        "sparks": (BEAM["comun"][0], [(1, 54), (14, 46), (13, 60), (2, 36), (14, 26)]),
        "recolor": {f"haz_{r}": ("haz_comun", dict(zip(BEAM["comun"], ramp)))
                    for r, ramp in BEAM.items() if r != "comun"},
    },
    # The chest stays put and the scale keeps it as big as its icon; the ray burst and the
    # highest coins are cut by the canvas.
    "cofre": {
        "file": "vfx_m4/vfx_m4_cofre.jpeg",
        "anims": [("cofre_apertura", 0, 6, "ground")],
        "cols": 6, "rows": 1, "size": 64, "scale": 0.112, "colors": CHEST,
        # Drop the soft glow around the burst (it snaps to a beige haze) and lift the dark wood.
        "min_diff": 95, "brightness": 1.3,
    },
    "golpe_aplastante": {
        "file": "vfx_m3/vfx_m3_golpe_aplastante.jpeg",
        "anims": [("golpe_aplastante", 0, 5, "centre")],
        "cols": 5, "rows": 1, "size": 64, "fit": 63, "colors": DARKS + STEEL + FIRE,
    },
    # A dome on the ground line, as wide as a boss: one row per barrier.
    "barreras": {
        "file": "vfx_m3/vfx_m3_barreras.jpeg",
        "anims": [("barrera_canalizacion", 0, 4, "ground", {"colors": CHANNEL}),
                  ("barrera_runica", 1, 4, "ground", {"colors": RUNIC}),
                  ("barrera_cristales", 2, 4, "ground", {"colors": CRYSTAL})],
        "cols": 4, "rows": 3, "size": 128, "fit": 124, "min_diff": 60,
    },
    "rotura": {
        "file": "vfx_m3/vfx_m3_rotura.jpeg",
        "anims": [("rotura_canalizacion", 0, 6, "ground", {"colors": CHANNEL}),
                  ("rotura_runica", 1, 6, "ground", {"colors": RUNIC}),
                  ("rotura_cristales", 2, 6, "ground", {"colors": CRYSTAL})],
        "cols": 6, "rows": 3, "size": 128, "fit": 127, "min_diff": 60,
    },
    # Frenzy aura, bleed drip, the three rage levels (one image each) and the block spark.
    "estados": {
        "file": "vfx_m3/vfx_m3_estados.jpeg",
        "anims": [("frenesi", 0, 4, "ground", {"size": 80, "fit": 78, "colors": BLOOD}),
                  ("sangrado", 1, 4, "ground", {"size": 16, "fit": 15, "cover": 0.25,
                                                "colors": BLOOD[:4]}),
                  ("ira", 2, 3, "ground", {"cols": 3, "size": 80, "fit": 78, "cover": 0.2,
                                           "colors": FIRE}),
                  ("bloqueo", 3, 4, "centre", {"size": 24, "fit": 23, "cover": 0.25,
                                               "colors": FIRE})],
        "cols": 4, "rows": 4,
    },
    "impacto": {
        "file": "vfx_m2/vfx_m2_impacto.jpeg",
        "anims": [("impacto", 0, 4, "centre")],
        "cols": 4, "rows": 1, "size": 32, "fit": 31, "colors": DARKS + STEEL + FIRE,
    },
    "critico": {
        "file": "vfx_m2/vfx_m2_critico.jpeg",
        "anims": [("critico", 0, 5, "centre")],
        "cols": 5, "rows": 1, "size": 48, "fit": 47, "colors": DARKS + STEEL + FIRE,
    },
    "muerte": {
        "file": "vfx_m2/vfx_m2_muerte.jpeg",
        "anims": [("muerte", 0, 6, "ground")],
        "cols": 6, "rows": 1, "size": 64, "fit": 63, "colors": ["#2e222f", "#45293f"] + FIRE,
    },
    "recompensas": {
        "file": "vfx_m2/vfx_m2_recompensas.jpeg",
        "anims": [("moneda", 0, 4, "centre"), ("orbe", 1, 4, "centre")],
        "cols": 4, "rows": 2, "size": 12, "fit": 11, "cover": 0.42,
        "colors": DARKS + ["#4c3e24", "#9e4539", "#cd683d", "#f79617", "#f9c22b", "#fbb954",
                           "#fbff86"] + SOUL,
    },
}


def _frame(img, m, box, anchor, scale, size, bottom, cover):
    """One frame: the mask inside box, scaled about anchor onto a size x size canvas.

    The anchor lands on the canvas centre (or, with bottom, on the centre of the last row).
    Returns (rgb, alpha) arrays of the canvas.
    """
    x0, y0, x1, y1 = box
    sub = m[y0:y1, x0:x1]
    rgb = np.asarray(img.crop(box)).astype(float) * sub[..., None]
    w, h = x1 - x0, y1 - y0
    # Source rectangle that maps onto the canvas, in cell coordinates.
    ax, ay = anchor[0] - x0, anchor[1] - y0
    span = size / scale
    left = ax - span / 2
    top = ay - span if bottom else ay - span / 2
    canvas_box = (left, top, left + span, top + span)
    pad = int(span) + 2
    big = np.zeros((h + 2 * pad, w + 2 * pad, 3))
    big[pad:pad + h, pad:pad + w] = rgb
    bm = np.zeros((h + 2 * pad, w + 2 * pad))
    bm[pad:pad + h, pad:pad + w] = sub
    crop = tuple(round(v + pad) for v in canvas_box)
    pre = Image.fromarray(np.uint8(np.clip(big, 0, 255))).crop(crop)
    mk = Image.fromarray(np.uint8(bm * 255)).crop(crop)
    small = np.asarray(pre.resize((size, size), Image.LANCZOS)).astype(float)
    cov = np.asarray(mk.resize((size, size), Image.BOX)).astype(float) / 255
    cov_l = np.asarray(mk.resize((size, size), Image.LANCZOS)).astype(float) / 255
    col = np.floor(np.clip(small / np.maximum(cov_l, 0.2)[..., None], 0, 255))
    return col, cov > cover


def _rising_sparks(grid, frame, colour, sparks, step=5):
    """Add 1x2 sparks in colour that rise step px a frame, each starting at (x, y) in the first
    frame; a spark that would touch the effect is left out of that frame."""
    h, w = len(grid), len(grid[0])
    out = [row[:] for row in grid]
    for x, y0 in sparks:
        y = y0 - step * (frame - 1)
        cells = [(y - 1, x), (y, x)]
        if y < 1 or y >= h:
            continue
        if any(0 <= cy + dy < h and 0 <= cx + dx < w and grid[cy + dy][cx + dx] != "."
               for cy, cx in cells for dy in (-1, 0, 1) for dx in (-1, 0, 1)):
            continue
        for cy, cx in cells:
            out[cy][cx] = colour
    return out


def _taper_top(grid, rows):
    """End a column cut by the canvas in a hard stepped point: over the top rows, each row
    keeps only the middle of its width, growing from nothing at the top edge."""
    out = [row[:] for row in grid]
    w = len(out[0])
    for y in range(rows):
        half = w / 2 * y / rows
        for x in range(w):
            if abs(x + 0.5 - w / 2) > half:
                out[y][x] = "."
    return out


def build(name):
    """Every frame of a sheet as (animation, index, grid)."""
    cfg = SHEETS[name]
    img = Image.open(REF / cfg["file"]).convert("RGB")
    img = ImageEnhance.Contrast(img).enhance(cfg.get("contrast", 1.15))
    a = np.asarray(img).astype(float)
    m = _mask(a)
    if cfg.get("brightness"):
        img = ImageEnhance.Brightness(img).enhance(cfg["brightness"])
    if cfg.get("min_diff"):
        # Drop the faint tinted fill of a translucent shape: keep rim, pattern and highlights.
        bg = np.median(np.concatenate([a[:20].reshape(-1, 3), a[:, :20].reshape(-1, 3)]), 0)
        m &= np.abs(a - bg).sum(2) > cfg["min_diff"]
    if cfg.get("squash_x"):
        # A shape drawn too wide for its canvas (the loot beam): squeeze it sideways.
        size = (round(img.width * cfg["squash_x"]), img.height)
        img = img.resize(size, Image.LANCZOS)
        m = np.asarray(Image.fromarray(np.uint8(m * 255)).resize(size, Image.LANCZOS)) > 127
    if cfg.get("stretch_y"):
        # A shape drawn too flat (a dome lower than the boss it covers): stretch it upwards.
        size = (img.width, round(img.height * cfg["stretch_y"]))
        img = img.resize(size, Image.LANCZOS)
        m = np.asarray(Image.fromarray(np.uint8(m * 255)).resize(size, Image.LANCZOS)) > 127
    H, W = m.shape
    rh = H / cfg["rows"]
    out = []
    for anim, row, count, mode, *extra in cfg["anims"]:
        # Optional per-animation overrides: cols, fit, size, colors.
        opt = {**cfg, **(extra[0] if extra else {})}
        cw = W / opt["cols"]
        boxes = [(round(c * cw), round(row * rh), round((c + 1) * cw), round((row + 1) * rh))
                 for c in range(count)]
        ys = [np.nonzero(m[b[1]:b[3], b[0]:b[2]])[0] + b[1] for b in boxes]
        allys = np.concatenate(ys)
        ground = allys.max()
        cy = (allys.min() + allys.max()) / 2
        anchors, reach_x, reach_y = [], 0.0, 0.0
        for b in boxes:
            yy, xx = np.nonzero(m[b[1]:b[3], b[0]:b[2]])
            xx = xx + b[0]
            yy = yy + b[1]
            if mode == "centre" and cfg["rows"] > 1:
                ax = (xx.min() + xx.max()) / 2
            else:
                ax = (b[0] + b[2]) / 2
            ay = ground if mode == "ground" else cy
            anchors.append((ax, ay))
            reach_x = max(reach_x, np.abs(xx - ax).max() * 2)
            reach_y = max(reach_y, (ay - yy.min()) if mode == "ground"
                          else np.abs(yy - ay).max() * 2)
        scale = opt.get("scale") or opt["fit"] / max(reach_x, reach_y)
        for i, (b, a) in enumerate(zip(boxes, anchors), 1):
            col, alpha = _frame(img, m, b, a, scale, opt["size"], mode == "ground",
                                opt.get("cover", 0.3))
            grid = _snap_open(col, alpha, opt["colors"])
            if opt.get("width"):
                # A tall, narrow effect: keep the centre columns of the square canvas.
                left = (opt["size"] - opt["width"]) // 2
                grid = [row[left:left + opt["width"]] for row in grid]
            if opt.get("taper_top"):
                grid = _taper_top(grid, opt["taper_top"])
            if opt.get("sparks"):
                grid = _rising_sparks(grid, i, *opt["sparks"])
            out.append((anim, i, grid))
    for anim, (source, recolor) in cfg.get("recolor", {}).items():
        out += [(anim, i, [[recolor.get(c, c) for c in row] for row in grid])
                for name_, i, grid in list(out) if name_ == source]
    return out


NOISE_RAMP = ["#2e222f", "#3e3546", "#625565", "#7f708a", "#9babb2", "#c7dcd0", "#ffffff"]


def noise(size=64, cells=(4, 8, 16), seed=11):
    """Tileable value noise for the dissolve shader, quantized to a dark-to-light palette ramp.

    Several octaves of smoothly interpolated random lattices (wrapping, so the texture tiles),
    equalized so every ramp step covers the same area: the dissolve then advances evenly.
    """
    rng = np.random.default_rng(seed)
    total = np.zeros((size, size))
    for k, n in enumerate(cells):
        lattice = rng.random((n, n))
        t = np.arange(size) * n / size
        i0 = np.floor(t).astype(int)
        f = t - i0
        f = f * f * (3 - 2 * f)
        i1 = (i0 + 1) % n
        rows = lattice[i0][:, i0] * (1 - f)[None, :] + lattice[i0][:, i1] * f[None, :]
        rows1 = lattice[i1][:, i0] * (1 - f)[None, :] + lattice[i1][:, i1] * f[None, :]
        total += (rows * (1 - f)[:, None] + rows1 * f[:, None]) / 2 ** k
    rank = total.ravel().argsort().argsort().reshape(total.shape) / total.size
    steps = np.minimum((rank * len(NOISE_RAMP)).astype(int), len(NOISE_RAMP) - 1)
    return [[NOISE_RAMP[v] for v in row] for row in steps]


def main(argv):
    """Write every frame as a 1x PNG and a 4x preview sheet on the game's dark background.

    SHEET "ruido" writes the dissolve noise texture (ruido.png) instead.
    """
    out = Path(argv[2])
    out.mkdir(parents=True, exist_ok=True)
    if argv[1] == "ruido":
        _to_image(noise()).save(out / "ruido.png")
        return
    frames = build(argv[1])
    biggest = max(len(grid) for _, _, grid in frames)
    k = 8 if biggest <= 16 else 4 if biggest <= 64 else 2
    cell = max(len(grid[0]) for _, _, grid in frames) * k + 8
    sheet = Image.new("RGBA", (cell * len(frames), biggest * k + 8), (255, 255, 255, 255))
    for i, (anim, n, grid) in enumerate(frames):
        im = _to_image(grid)
        im.save(out / f"{anim}_f{n:02d}.png")
        tile = Image.new("RGBA", im.size, (46, 34, 47, 255))
        tile.alpha_composite(im)
        sheet.paste(tile.resize((im.width * k, im.height * k), Image.NEAREST), (i * cell, 4))
    sheet.save(out / "sheet.png")
    print(argv[1], len(frames), "frames")


if __name__ == "__main__":
    main(sys.argv)
