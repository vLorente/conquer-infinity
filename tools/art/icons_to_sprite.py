"""Turn a Gemini icon sheet into one pixel-art icon per object (Resurrect 64).

Same pipeline as ref_to_sprite.py (mask against the plain grey background, Lanczos downscale
premultiplied by the mask, CIELAB snap to the palette), but for icons: the sheet is cut into
objects by proximity (a sword and its motion trail are one icon), objects are read in rows,
and each one is fitted and centred in a square canvas. Enclosed background stays transparent
(the empty centre of a node frame).

Usage:
    uv run --with pillow --with numpy python tools/art/icons_to_sprite.py SHEET OUT_DIR

SHEET is a key of SHEETS below. OUT_DIR gets <icon>.png (1x) and sheet.png (4x preview).
"""

import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ref_to_sprite import REF, _downscale, _lab, _mask, _rgb, _to_image  # noqa: E402

ICONS = ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2", "#c7dcd0",
         "#694f62", "#966c6c", "#ab947a", "#4c3e24", "#9e4539", "#cd683d", "#6e2727",
         "#ae2334", "#e83b3b", "#f79617", "#f9c22b", "#fbb954", "#239063", "#1ebc73",
         "#91db69"]
SOUL = ["#0b5e65", "#0b8a8f", "#0eaf9b", "#30e1b9", "#8ff8e2"]
EMBERS = ["#fb6b1d", "#f9c22b"]

SHEETS = {
    "recursos": {
        "file": "iconos_m2/iconos_m2_recursos.jpeg",
        "names": ["oro", "xp"],
        "size": 32, "fit": 30, "colors": ICONS + SOUL, "brightness": 1.2,
        # The orb's glow over the grey background must stay turquoise, not grey.
        "only": {"oro": ["#2e222f", "#3e3546", "#45293f", "#4c3e24", "#9e4539", "#cd683d",
                         "#e6904e", "#f79617", "#f9c22b", "#fbb954", "#fbff86"],
                 "xp": ["#2e222f", "#3e3546"] + SOUL},
    },
    "nodos": {
        "file": "iconos_m2/iconos_m2_nodos.jpeg",
        "names": ["nodo_fuerza", "nodo_dano_fisico", "nodo_velocidad_ataque", "nodo_dps_clic",
                  "nodo_precision", "nodo_armadura", "nodo_bloqueo", "nodo_vida_maxima",
                  "nodo_regeneracion", "nodo_robo_de_vida", "nodo_embestida"],
        "size": 32, "fit": 30, "colors": ICONS, "brightness": 1.45,
    },
    "marcos": {
        "file": "iconos_m2/iconos_m2_marcos.jpeg",
        "names": ["marco_menor", "marco_notable", "marco_keystone", "marco_maestria"],
        "size": 40, "fit": 40, "colors": ICONS + EMBERS, "reach": 2,
        "brightness": 1.45,
    },
}


def _groups(m, q=8, reach=6):
    """Objects of a mask: parts closer than reach cells (of q px) are one object.

    Returned in reading order (rows top to bottom, left to right) as full-size masks.
    """
    sm = m[::q, ::q]
    near = np.asarray(Image.fromarray(np.uint8(sm * 255))
                      .filter(ImageFilter.MaxFilter(2 * reach + 1))) > 0
    h, w = sm.shape
    lab = np.zeros(sm.shape, int)
    n = 0
    for y, x in zip(*np.nonzero(near)):
        if lab[y, x]:
            continue
        n += 1
        lab[y, x] = n
        todo = deque([(y, x)])
        while todo:
            cy, cx = todo.popleft()
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < h and 0 <= nx < w and near[ny, nx] and not lab[ny, nx]:
                    lab[ny, nx] = n
                    todo.append((ny, nx))
    found = []
    for k in range(1, n + 1):
        full = np.kron(lab == k, np.ones((q, q), bool))[:m.shape[0], :m.shape[1]] & m
        if full.sum() < 2000:
            continue
        ys, xs = np.nonzero(full)
        found.append((ys.mean(), xs.mean(), full))
    rows = []
    for item in sorted(found, key=lambda f: f[0]):
        if rows and item[0] - rows[-1][-1][0] < m.shape[0] / 8:
            rows[-1].append(item)
        else:
            rows.append([item])
    return [f for row in rows for _, _, f in sorted(row, key=lambda f: f[1])]


def _snap_open(col, alpha, colors):
    """Nearest palette colour per opaque pixel (CIELAB), without filling enclosed holes."""
    pal = _lab(np.array([_rgb(h) for h in colors]))
    lab = _lab(col)
    h, w = alpha.shape
    grid = [["."] * w for _ in range(h)]
    for y, x in zip(*np.nonzero(alpha)):
        grid[y][x] = colors[int(((pal - lab[y, x]) ** 2).sum(1).argmin())]
    return grid


def _centre(grid, size):
    """Put a grid in the middle of an empty size x size canvas."""
    out = [["."] * size for _ in range(size)]
    top, left = (size - len(grid)) // 2, (size - len(grid[0])) // 2
    for j, row in enumerate(grid):
        for i, c in enumerate(row):
            if c != ".":
                out[top + j][left + i] = c
    return out


def build(name):
    """Every icon of a sheet as (name, grid)."""
    cfg = SHEETS[name]
    img = Image.open(REF / cfg["file"]).convert("RGB")
    img = ImageEnhance.Contrast(img).enhance(cfg.get("contrast", 1.15))
    mask_src = np.asarray(img).astype(float)
    img = ImageEnhance.Brightness(img).enhance(cfg.get("brightness", 1.0))
    objects = _groups(_mask(mask_src), reach=cfg.get("reach", 6))
    if len(objects) != len(cfg["names"]):
        raise SystemExit(f"{name}: found {len(objects)} objects, expected {len(cfg['names'])}")
    icons = []
    for label, m in zip(cfg["names"], objects):
        ys, xs = np.nonzero(m)
        scale = cfg["fit"] / max(xs.max() + 1 - xs.min(), ys.max() + 1 - ys.min())
        col, alpha, _, _ = _downscale(img, m, scale=scale)
        icons.append((label, _centre(_snap_open(col, alpha, cfg.get("only", {}).get(label, cfg["colors"])), cfg["size"])))
    return icons


def main(argv):
    """Write every icon as a 1x PNG and a 4x preview sheet on the game's dark background."""
    out = Path(argv[2])
    out.mkdir(parents=True, exist_ok=True)
    icons = build(argv[1])
    size = SHEETS[argv[1]]["size"]
    cell = size * 4 + 8
    sheet = Image.new("RGBA", (cell * len(icons), cell), (255, 255, 255, 255))
    for i, (label, grid) in enumerate(icons):
        im = _to_image(grid)
        im.save(out / f"{label}.png")
        tile = Image.new("RGBA", (size, size), (46, 34, 47, 255))
        tile.alpha_composite(im)
        sheet.paste(tile.resize((size * 4, size * 4), Image.NEAREST), (i * cell, 4))
        print(label)
    sheet.save(out / "sheet.png")


if __name__ == "__main__":
    main(sys.argv)
