"""Turn a Gemini icon sheet into one pixel-art icon per object (Resurrect 64).

Same pipeline as ref_to_sprite.py (mask against the plain grey background, Lanczos downscale
premultiplied by the mask, CIELAB snap to the palette), but for icons: the sheet is cut into
objects by proximity (a sword and its motion trail are one icon), objects are read in rows,
and each one is fitted and centred in a square canvas. Enclosed background stays transparent
(the empty centre of a node frame).

Usage:
    uv run --with pillow --with numpy python tools/art/icons_to_sprite.py SHEET OUT_DIR

SHEET is a key of SHEETS below, "ranuras" (empty equipment slots from the tier-1 icons) or
"tooltip" (item tooltip frames and separator, docs/art/referencias/ui/ui_m4.md).
OUT_DIR gets <icon>.png (1x) and sheet.png (4x preview).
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
IRON = ["#2e222f", "#3e3546", "#625565", "#7f708a", "#9babb2", "#c7dcd0"]
LOOT = [c for c in ICONS if c != "#4c3e24"] + ["#e6904e"]
# Equipment bases in sheet order (docs/art/referencias/icons/iconos_m4.md).
EQUIPMENT = ["espada", "escudo", "yelmo", "coraza", "guanteletes", "grebas", "amuleto",
             "anillo"]
BLOOD = ["#2e222f", "#6e2727", "#ae2334", "#e83b3b", "#f68181"]
LEATHER = ["#45293f", "#694f62"]
# Rarity edge and tinted background (docs/art/referencias/ui/ui_m4.md).
RARITY = {"comun": ("#c7dcd0", "#3e3546"), "magica": ("#4d9be6", "#323353"),
          "rara": ("#f9c22b", "#4c3e24"), "unica": ("#fb6b1d", "#6e2727")}

def _pattern(x0, y0, rows, colours=None):
    """Paint entries from rows of keys: L/B/D are light, mid and dark blue, W/S/M/K the steel
    ramp, h the outline and o the background; '.' leaves the pixel as it is."""
    colours = colours or {"L": "#8fd3ff", "B": "#4d9be6", "D": "#4d65b4", "h": "#2e222f",
                          "W": "#c7dcd0", "S": "#9babb2", "M": "#7f708a", "K": "#625565",
                          "o": "."}
    return [(x0 + x, y0 + y, colours[k]) for y, row in enumerate(rows)
            for x, k in enumerate(row) if k != "."]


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
    # M3 status effects, read on health bars: the stars count as part of the spiral.
    "estados": {
        "file": "iconos_m3/iconos_m3_estados.jpeg",
        "names": ["estado_sangrado", "estado_frenesi", "estado_exposicion", "estado_aturdido"],
        "size": 16, "fit": 16, "colors": ICONS + ["#f68181", "#fbff86"], "reach": 9,
        "brightness": 1.1,
        # Two or three ramps per icon, so the outline stays dark instead of olive or brown.
        "only": {"estado_sangrado": BLOOD, "estado_frenesi": BLOOD,
                 "estado_exposicion": ["#2e222f", "#3e3546", "#966c6c", "#c7dcd0", "#f79617",
                                       "#f9c22b", "#fbb954"],
                 "estado_aturdido": ["#2e222f", "#f79617", "#f9c22b", "#fbb954", "#fbff86"]},
    },
    # M3 Notables and Keystone of the Warrior tree (they sit inside the M2 frames).
    "nodos_m3": {
        "file": "iconos_m3/iconos_m3_nodos.jpeg",
        "names": ["nodo_impacto_sismico", "nodo_piel_de_hierro", "nodo_tecnica_resuelta"],
        "size": 32, "fit": 30, "colors": ICONS + EMBERS, "reach": 14, "brightness": 1.3,
    },
    # M4 equipment bases, one sheet per iLvl tier (different shapes, rarity left to the frame).
    # The painted iron is dark and grainy: a median filter calms the texture, a strong
    # brightness lift keeps the icons off the dark cell, and without the olive the shadows
    # of iron and leather fall on mauve and rust instead of mud.
    "equipo_t1": {
        "file": "iconos_m4/iconos_m4_equipo_t1.jpeg",
        "names": [f"{n}_t1" for n in EQUIPMENT],
        "size": 32, "fit": 30, "colors": LOOT, "reach": 8, "brightness": 1.7, "median": 5,
        "despeckle": 2, "rotate": {"espada_t1": -45},
        # Plain iron pieces: one cool iron ramp (plus leather), so warm greys do not speckle.
        "only": {n: IRON + ["#694f62", "#6e2727"] for n in ("yelmo_t1", "coraza_t1")},
    },
    "equipo_t2": {
        "file": "iconos_m4/iconos_m4_equipo_t2.jpeg",
        "names": [f"{n}_t2" for n in EQUIPMENT],
        "size": 32, "fit": 30, "colors": LOOT + ["#0eaf9b", "#30e1b9"], "reach": 3,
        "brightness": 1.7, "median": 5, "despeckle": 2, "rotate": {"espada_t2": -45},
        # Steel field and bronze cross only, so the cross reads against the plate.
        "only": {"escudo_t2": IRON + ["#9e4539", "#cd683d", "#e6904e", "#f79617"]},
    },
    # M4 slice Uniques (docs/art/referencias/icons/iconos_m4_unicos.md): own shapes, one
    # thematic accent each, so the accents join the loot materials.
    "unicos": {
        "file": "iconos_m4/iconos_m4_unicos.jpeg",
        "names": ["filo_martillo_compulsivo", "quebrantacraneos_titan", "egida_espinas_negras",
                  "yelmo_furia_ciega", "manto_asceta", "garras_sangre_seca",
                  "guanteletes_clic_frenetico", "grebas_carga_implacable", "talisman_verdugo",
                  "sello_bucle_eterno"],
        "size": 32, "fit": 30, "colors": LOOT + ["#fb6b1d", "#6b3e75", "#905ea9", "#30e1b9",
                                                 "#8ff8e2", "#4d9be6", "#8fd3ff", "#239063",
                                                 "#1ebc73", "#4c3e24"],
        # Redrawn from later sheets: shield and claws (unicos_2), helm (unicos_3), boots
        # (unicos_4).
        "skip": ("egida_espinas_negras", "yelmo_furia_ciega", "garras_sangre_seca",
                 "grebas_carga_implacable"),
        # The mace head nearly touches the shield's spikes: a short reach keeps them apart.
        "reach": 3, "brightness": 1.5, "median": 5, "despeckle": 2,
        # Accents shrink to a few pixels at 32 px: each one grows by a pixel inside the shape.
        "grow": {"filo_martillo_compulsivo": ["#fb6b1d", "#f79617"],
                 "guanteletes_clic_frenetico": ["#30e1b9", "#8ff8e2"]},
        # Cool iron plus each Unique's own accent, so the steel does not drift to brown.
        "only": {
            "filo_martillo_compulsivo": IRON + LEATHER + ["#6e2727", "#fb6b1d", "#f79617"],
            # Grey stone head, so the skulls are the only bone-white.
            "quebrantacraneos_titan": ["#2e222f", "#3e3546", "#625565", "#7f708a", "#c7dcd0"]
            + LEATHER + ["#4c3e24", "#9e4539"],
            "manto_asceta": IRON + ["#694f62", "#9e4539", "#cd683d", "#e6904e"],
            "guanteletes_clic_frenetico": IRON + LEATHER + ["#30e1b9", "#8ff8e2"],
            "talisman_verdugo": ["#2e222f", "#4c3e24", "#9e4539", "#f79617", "#f9c22b",
                                 "#fbb954"],
            "sello_bucle_eterno": ["#2e222f", "#165a4c", "#239063", "#1ebc73", "#91db69",
                                   "#92a984", "#b2ba90"],
        },
        # The pendant's cord is one dark pixel on the dark cell: light leather, 2 px thick.
        "cord": {"talisman_verdugo": (14, "#4c3e24", "#ab947a", "#694f62")},
    },
    # Shield, claws and boots redrawn front-on with big accents (the first sheet lost them).
    "unicos_2": {
        "file": "iconos_m4/iconos_m4_unicos_2.jpeg",
        "names": ["egida_espinas_negras", "garras_sangre_seca", "grebas_carga_implacable"],
        "size": 32, "fit": 30, "colors": LOOT, "reach": 8, "brightness": 1.4, "median": 5,
        # The muted blue, violet and blood would snap to grey: push their saturation first.
        "despeckle": 2, "saturation": 1.8,
        # The painted shield shades like a sphere at 32 px: its face is redrawn flat, with a
        # lit rim and a boss, inside the downscaled thorns.
        "disc": {"egida_espinas_negras": 11},
        # The claws' blood darkens to near black: lift it one step below the knuckles.
        "recolor_below": {"garras_sangre_seca": (16, {"#6e2727": "#ae2334",
                                                      "#45293f": "#6e2727"})},
        "only": {"egida_espinas_negras": IRON + ["#45293f", "#6b3e75", "#905ea9"],
                 "garras_sangre_seca": IRON + LEATHER + ["#6e2727", "#ae2334"]},
        # Redrawn from unicos_4.
        "skip": ("grebas_carga_implacable",),
    },
    # Helm and boot redrawn wide and in light steel: the dark, narrow ones sank into the cell.
    "unicos_3": {
        "file": "iconos_m4/iconos_m4_unicos_3.jpeg",
        "names": ["yelmo_furia_ciega", "grebas_carga_implacable"],
        "size": 32, "fit": 30, "colors": LOOT, "reach": 8, "median": 5, "despeckle": 2,
        "saturation": 1.5,
        # Redrawn from unicos_4.
        "skip": ("grebas_carga_implacable",),
        "only": {"yelmo_furia_ciega": IRON + ["#966c6c", "#ab947a", "#ae2334", "#e83b3b"]},
    },
    # The boot redesigned for 32 px: a wide side view and one thick blue horn, no ram face.
    "unicos_4": {
        "file": "iconos_m4/iconos_m4_unicos_4.jpeg",
        "names": ["grebas_carga_implacable"],
        "size": 32, "fit": 30, "colors": LOOT, "reach": 8, "median": 5, "despeckle": 2,
        "saturation": 1.5,
        "only": {"grebas_carga_implacable": IRON + LEATHER + ["#4d65b4", "#4d9be6",
                                                              "#8fd3ff"]},
        # Downscaled, the horn is a blue cap on the shaft. Redrawn as a curl standing out past
        # the knee's outline, with its eye open to the background, in front of a steel shaft.
        "paint": {"grebas_carga_implacable": _pattern(3, 2, ["..hhhh..WWSSMK..",
                                                              ".hLLLBh.WSSSMK..",
                                                              "hLBBhBDhWSSSMK..",
                                                              "hBhohDDhWSSMMK..",
                                                              "hBhohhhhWSSMMK..",
                                                              "hDBhLho.WSSMMK..",
                                                              ".hDDhoo.WSMMKK..",
                                                              "..hh...WSSMMKK..",
                                                              "...hWSSSMMMKK..."])},
    },
    # M4 Area Chest, closed and open (gold light spilling out). Its wood needs the olive, and
    # a milder lift keeps the skull lock readable against the planks.
    "cofre": {
        "file": "iconos_m4/iconos_m4_cofre.jpeg",
        "names": ["cofre_cerrado", "cofre_abierto"],
        "size": 32, "fit": 31, "colors": ICONS + EMBERS + ["#e6904e", "#fbff86"], "reach": 8,
        "brightness": 1.2, "median": 5, "despeckle": 2,
    },
    # Interface pieces: each one resized to an exact sprite size (h None keeps the aspect),
    # on a tight canvas, so the 9-slice margins are the drawn border.
    "ui_paneles": {
        "file": "ui_m2/ui_m2_paneles.jpeg",
        "names": ["panel", "tooltip"],
        "sizes": [(48, 48), (36, 24)], "colors": ICONS + EMBERS, "reach": 2,
        "brightness": 1.4, "flat": {"panel": ("box", 8), "tooltip": ("box", 4)},
    },
    "ui_botones": {
        "file": "ui_m2/ui_m2_botones.jpeg",
        "names": ["boton_normal", "boton_hover", "boton_pulsado", "boton_deshabilitado",
                  "interruptor_off", "interruptor_on"],
        "sizes": [(48, 22)] * 4 + [(48, None)] * 2, "colors": ICONS + EMBERS, "reach": 2,
        "brightness": 1.35,
        # Dark iron faces so light text reads on them; disabled is the darkest, dull plate.
        "flat": {"boton_normal": ("box", 5, "#3e3546"), "boton_hover": ("box", 6, "#3e3546"),
                 "boton_pulsado": ("box", 6, "#2e222f"),
                 "boton_deshabilitado": ("box", 5, "#2e222f")},
        # The hover glow over the grey background must stay ember, not beige.
        "only": {"boton_hover": ["#2e222f", "#3e3546", "#45293f", "#625565", "#9e4539",
                                 "#cd683d", "#fb6b1d", "#f79617", "#f9c22b"]},
    },
    # M3 boss button: the crowned skull stays in the left cap, the plain plate stretches.
    "ui_boton_jefe": {
        "file": "ui_m3/ui_m3_boton_jefe.jpeg",
        "names": ["boton_jefe_normal", "boton_jefe_hover", "boton_jefe_pulsado",
                  "boton_jefe_deshabilitado"],
        "sizes": [(64, 22)] * 4, "colors": ICONS + EMBERS, "reach": 2, "brightness": 1.3,
        "flat": {"boton_jefe_normal": ("box", 5, "#3e3546", 22),
                 "boton_jefe_hover": ("box", 5, "#3e3546", 22),
                 "boton_jefe_pulsado": ("box", 5, "#2e222f", 22),
                 "boton_jefe_deshabilitado": ("box", 5, "#2e222f", 22)},
        # Iron, crimson and bone only, so the border stays crimson and the skull bone.
        "only": {**{n: ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2",
                        "#6e2727", "#ae2334", "#e83b3b", "#4c3e24", "#ab947a", "#c7dcd0"]
                    for n in ("boton_jefe_normal", "boton_jefe_pulsado")},
                 "boton_jefe_deshabilitado": ["#2e222f", "#3e3546", "#625565", "#7f708a",
                                              "#9babb2", "#694f62", "#966c6c"]},
        # The reference hover glow bleeds into the grey background: hover is the normal
        # button with its crimson border turned to embers instead.
        "derive": {"boton_jefe_hover": ("boton_jefe_normal", {
            "#6e2727": "#9e4539", "#ae2334": "#fb6b1d", "#e83b3b": "#f9c22b"})},
    },
    # M3 boss bars on the M2 frame: rage (and its full Frenzy variant), the boss timer with
    # its hourglass, and the 20-click barrier in three colours (one shared frame).
    "ui_barras_m3": {
        "file": "ui_m3/ui_m3_barras.jpeg",
        "names": ["barra_ira", "barra_ira_llena", "barra_tiempo", "barra_barrera",
                  "barra_barrera_runica", "barra_barrera_cristales"],
        "sizes": [(96, 11)] * 3 + [(106, 11)] * 3,
        "colors": ICONS + EMBERS + ["#8fd3ff", "#4d9be6", "#4d65b4", "#a884f3", "#905ea9",
                                    "#6b3e75", "#30e1b9", "#0eaf9b", "#0b8a8f"],
        "reach": 2, "brightness": 1.25,
        # The Frenzy frame glows ember over the grey background: keep it iron and ember.
        "only": {"barra_ira_llena": ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a",
                                     "#6e2727", "#9e4539", "#cd683d", "#fb6b1d", "#f79617",
                                     "#f9c22b"]},
        "flat": {"barra_ira": ("rows_lit", 4), "barra_ira_llena": ("rows", 4),
                 "barra_tiempo": ("rows_lit", 4, None, 9)},
        "also": {"barra_tiempo": {"barra_tiempo_vacia": ("rows_dark", 4, None, 9)}},
        "segments": {"barra_barrera": (20, 3, 5, ("#8fd3ff", "#4d9be6", "#4d65b4"))},
        "strip_only": {"barra_barrera_runica": (20, 3, 5, ("#a884f3", "#905ea9", "#6b3e75")),
                       "barra_barrera_cristales": (20, 3, 5,
                                                   ("#30e1b9", "#0eaf9b", "#0b8a8f"))},
    },
    # M4 inventory: the rarity cell (one frame, recoloured per rarity) and the item tooltip.
    "ui_inventario": {
        "file": "ui_m4/ui_m4_inventario.jpeg",
        "names": ["celda_comun", "celda_magica", "celda_rara", "celda_unica", "tooltip_objeto"],
        "sizes": [(36, 36)] * 4 + [(128, None)],
        "colors": ICONS + EMBERS + ["#4d9be6", "#323353"],
        "reach": 2, "brightness": 1.25,
        # Only the common cell and the tooltip are read; every rarity is the same piece recoloured.
        "rarity": {"celda": "celda_comun", "tooltip_objeto": "tooltip_objeto"},
    },
    "ui_barras": {
        "file": "ui_m2/ui_m2_barras.jpeg",
        "names": ["barra_vacia", "barra_vida_heroe", "barra_vida_enemigo", "barra_xp",
                  "barra_zona"],
        "sizes": [(96, None)] * 5, "colors": ICONS + EMBERS + SOUL, "reach": 2,
        "brightness": 1.25,
        "flat": {n: ("rows", 4) for n in ("barra_vacia", "barra_vida_heroe",
                                          "barra_vida_enemigo", "barra_xp")},
        "segments": {"barra_zona": ()},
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


def _despeckle(grid, passes=1):
    """Merge lone pixels into their surroundings, so shading reads as clusters, not speckle.

    An opaque pixel that shares its colour with none of its 4 neighbours takes the colour most
    of its 8 neighbours have, when at least 5 of them agree. Silhouette edges stay as drawn.
    """
    h, w = len(grid), len(grid[0])
    for _ in range(passes):
        out = [row[:] for row in grid]
        for y in range(h):
            for x in range(w):
                c = grid[y][x]
                if c == ".":
                    continue
                near4 = [grid[j][i] for j, i in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1))
                         if 0 <= j < h and 0 <= i < w]
                if c in near4:
                    continue
                near8 = [grid[j][i] for j in range(y - 1, y + 2) for i in range(x - 1, x + 2)
                         if (j, i) != (y, x) and 0 <= j < h and 0 <= i < w]
                if "." in near8:
                    continue
                best = max(set(near8), key=near8.count)
                if near8.count(best) >= 5:
                    out[y][x] = best
        grid = out
    return grid


def _grow(grid, accents, outline="#2e222f"):
    """Spread each accent pixel to its 4 neighbours inside the shape (not onto the outline),
    each taking the colour of the accent it grew from."""
    h, w = len(grid), len(grid[0])
    out = [row[:] for row in grid]
    for y in range(h):
        for x in range(w):
            if grid[y][x] not in accents:
                continue
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and grid[ny][nx] not in (".", outline) \
                        and grid[ny][nx] not in accents:
                    out[ny][nx] = grid[y][x]
    return out


def _cord(grid, y_end, old, light, shade):
    """Above row y_end, recolour a thin cord to light and back it with a shade pixel to its
    right, so it reads 2 px thick."""
    out = [row[:] for row in grid]
    for y in range(y_end):
        for x, c in enumerate(grid[y]):
            if c != old:
                continue
            out[y][x] = light
            if x + 1 < len(grid[y]) and grid[y][x + 1] == ".":
                out[y][x + 1] = shade
    return out


def _disc(grid, radius):
    """A flat round shield face, centred on the icon: dark outline, a rim lit from the upper
    left, a black-iron face and a domed boss. Pixels beyond radius (thorns) are kept."""
    h, w = len(grid), len(grid[0])
    pts = [(y, x) for y in range(h) for x in range(w) if grid[y][x] != "."]
    cy = sum(p[0] for p in pts) / len(pts)
    cx = sum(p[1] for p in pts) / len(pts)
    out = [row[:] for row in grid]
    for y in range(h):
        for x in range(w):
            dy, dx = y + 0.5 - cy - 0.5, x + 0.5 - cx - 0.5
            d = (dy * dy + dx * dx) ** 0.5
            lit = dx + dy < 0
            if d > radius:
                continue
            if d > radius - 1:
                c = "#2e222f"
            elif d > radius - 3:
                c = "#9babb2" if lit else "#625565"
            elif d > radius - 4:
                c = "#2e222f"
            elif d > 3.5:
                c = "#45293f" if not lit else "#3e3546"
            elif d > 2.5:
                c = "#2e222f"
            else:
                c = "#c7dcd0" if dx + dy < -1.5 else "#7f708a" if lit else "#625565"
            out[y][x] = c
    return out


def _rotated(img, m, degrees):
    """The sheet and one object's mask rotated about the object's centre (counter-clockwise)."""
    ys, xs = np.nonzero(m)
    centre = (float(xs.mean()), float(ys.mean()))
    grey = tuple(int(v) for v in np.asarray(img)[0, 0])
    rot = img.rotate(degrees, resample=Image.BICUBIC, center=centre, fillcolor=grey)
    mk = Image.fromarray(np.uint8(m * 255)).rotate(degrees, resample=Image.BILINEAR,
                                                   center=centre)
    return rot, np.asarray(mk) > 127


def _centre(grid, size):
    """Put a grid in the middle of an empty size x size canvas."""
    out = [["."] * size for _ in range(size)]
    top, left = (size - len(grid)) // 2, (size - len(grid[0])) // 2
    for j, row in enumerate(grid):
        for i, c in enumerate(row):
            if c != ".":
                out[top + j][left + i] = c
    return out


def _flatten(grid, mode, margin, fill=None, left=None):
    """Make a 9-slice piece stretch cleanly.

    "box": the inner rectangle (margin px in from every side, left px from the left edge
    when given) becomes fill, or its most common colour when fill is None.
    "rows": between the end caps (margin px from the right, left or margin px from the
    left), each row becomes its most common colour, keeping the vertical shading of a bar.
    "rows_lit" / "rows_dark": the same, with each row's colour taken from the first 55% or
    the last 20% of the inside, for a reference bar drawn partly full.
    """
    h, w = len(grid), len(grid[0])
    left = margin if left is None else left
    out = [row[:] for row in grid]

    def common(cells):
        cells = [c for c in cells if c != "."]
        return max(set(cells), key=cells.count) if cells else "."

    if mode == "box":
        c = fill or common([grid[y][x] for y in range(margin, h - margin)
                            for x in range(left, w - margin)])
        for y in range(margin, h - margin):
            for x in range(left, w - margin):
                out[y][x] = c
        return out
    inner = w - margin - left
    lo, hi = {"rows": (0, inner), "rows_lit": (0, int(inner * 0.55)),
              "rows_dark": (int(inner * 0.8), inner)}[mode]
    for y in range(h):
        c = common(grid[y][left + lo:left + hi])
        for x in range(left, w - margin):
            out[y][x] = c
    return out


def _segments(grid, count=10, inset=3, rows=5, lit=("#fbb954", "#f9c22b", "#f79617")):
    """Segmented-bar textures: (frame with empty segments, lit strip).

    The inside (inset px from the edges, rows tall) is redrawn as count equal segments
    split by 1 px dividers, so the strip fills exactly one segment per step (an enemy of the
    zone, a click on a barrier). lit is the (top, middle, bottom) colour of a lit segment.
    """
    w = len(grid[0])
    inner = w - 2 * inset
    step = inner // count
    empty = ["#45293f"] + ["#2e222f"] * (rows - 1)
    lit = [lit[0]] + [lit[1]] * (rows - 2) + [lit[2]]
    frame = [row[:] for row in grid]
    strip = [["."] * inner for _ in range(rows)]
    for x in range(inner):
        divider = x % step == step - 1 and x < inner - 1
        for y in range(rows):
            frame[inset + y][inset + x] = "#3e3546" if divider else empty[y]
            strip[y][x] = "#3e3546" if divider else lit[y]
    return frame, strip


def _majority(cells):
    cells = [c for c in cells if c != "."]
    return max(set(cells), key=cells.count) if cells else "."


def _bands(grid, depth):
    """Each of the outer depth rings, per side, becomes its most common colour. Corners are
    redrawn from those sides (the outermost pixel cut away), so they hold no stray pixels."""
    h, w = len(grid), len(grid[0])
    out = [row[:] for row in grid]
    for d in range(depth):
        for y in (d, h - 1 - d):
            c = _majority(grid[y][depth:w - depth])
            for x in range(depth, w - depth):
                out[y][x] = c
        for x in (d, w - 1 - d):
            c = _majority([grid[y][x] for y in range(depth, h - depth)])
            for y in range(depth, h - depth):
                out[y][x] = c
    for dy in range(depth):
        for dx in range(depth):
            for y, x in ((dy, dx), (dy, w - 1 - dx), (h - 1 - dy, dx), (h - 1 - dy, w - 1 - dx)):
                if dx == dy == 0:
                    out[y][x] = "."
                elif dy <= dx:
                    out[y][x] = out[y][depth]
                else:
                    out[y][x] = out[depth][x]
    return out


def _bevel(out, d=1, light="#7f708a", dark="#3e3546"):
    """Light the ring at depth d from the upper left: top and left light, bottom and right dark."""
    h, w = len(out), len(out[0])
    for x in range(d, w - d):
        out[d][x], out[h - 1 - d][x] = light, dark
    for y in range(d + 1, h - 1 - d):
        out[y][d], out[y][w - 1 - d] = light, dark
    out[h - 1 - d][d], out[d][w - 1 - d] = dark, dark
    return out


def _cell(grid, edge, fill, frame=2):
    """Inventory cell: the reference's outer iron rings, a 1 px rarity edge, a tinted centre."""
    h, w = len(grid), len(grid[0])
    out = _bevel(_bands(grid, frame))
    for y in range(frame, h - frame):
        for x in range(frame, w - frame):
            ring = y in (frame, h - 1 - frame) or x in (frame, w - 1 - frame)
            out[y][x] = edge if ring else fill
    return out


def _tooltip(grid, edge, fill, border=2, header=10, line=2, body=4, width=24):
    """Item tooltip (9-slice): iron border, a rarity header with a bright top row, an iron
    divider and a plain leather body, cut down from the reference to a compact piece."""
    h, w = len(grid), len(grid[0])
    out = _bevel(_bands(grid, border))
    top = border + header
    for y in range(border, h - border):
        for x in range(border, w - border):
            if y == border:
                out[y][x] = edge
            elif y < top:
                out[y][x] = fill
            elif y < top + line:
                out[y][x] = _majority(grid[y][border:w - border])
            else:
                out[y][x] = "#2e222f"
    rows = out[:top + line + body] + out[h - border:]
    half = width // 2
    return [row[:half] + row[w - (width - half):] for row in rows]


def _fit_exact(img, m, w, h):
    """Crop to the mask and resize to w x h (h None keeps the aspect); returns (rgb, alpha)."""
    ys, xs = np.nonzero(m)
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    h = h or max(1, round((y1 - y0) * w / (x1 - x0)))
    rgb = np.asarray(img.crop((x0, y0, x1, y1))).astype(float)
    mk = m[y0:y1, x0:x1].astype(float)
    pre = Image.fromarray(np.uint8(np.clip(rgb * mk[..., None], 0, 255)))
    small = np.asarray(pre.resize((w, h), Image.LANCZOS)).astype(float)
    mk_img = Image.fromarray(np.uint8(mk * 255))
    cov = np.asarray(mk_img.resize((w, h), Image.BOX)).astype(float) / 255
    cov_l = np.asarray(mk_img.resize((w, h), Image.LANCZOS)).astype(float) / 255
    col = np.floor(np.clip(small / np.maximum(cov_l, 0.2)[..., None], 0, 255))
    return col, cov > 0.5


def build(name):
    """Every icon of a sheet as (name, grid)."""
    cfg = SHEETS[name]
    img = Image.open(REF / cfg["file"]).convert("RGB")
    if cfg.get("median"):
        img = img.filter(ImageFilter.MedianFilter(cfg["median"]))
    img = ImageEnhance.Contrast(img).enhance(cfg.get("contrast", 1.15))
    mask_src = np.asarray(img).astype(float)
    img = ImageEnhance.Brightness(img).enhance(cfg.get("brightness", 1.0))
    if cfg.get("saturation"):
        img = ImageEnhance.Color(img).enhance(cfg["saturation"])
    objects = _groups(_mask(mask_src), reach=cfg.get("reach", 6))
    if len(objects) != len(cfg["names"]):
        raise SystemExit(f"{name}: found {len(objects)} objects, expected {len(cfg['names'])}")
    icons = []
    for i, (label, m) in enumerate(zip(cfg["names"], objects)):
        colors = cfg.get("only", {}).get(label, cfg["colors"])
        if "sizes" in cfg:
            col, alpha = _fit_exact(img, m, *cfg["sizes"][i])
            grid = _snap_open(col, alpha, colors)
            for extra, flat in cfg.get("also", {}).get(label, {}).items():
                icons.append((extra, _flatten(grid, *flat)))
            if label in cfg.get("flat", {}):
                grid = _flatten(grid, *cfg["flat"][label])
            if label in cfg.get("segments", ()):
                frame, strip = _segments(grid, *cfg["segments"][label])
                icons += [(label + "_marco", frame), (label + "_relleno", strip)]
                continue
            if label in cfg.get("strip_only", {}):
                _, strip = _segments(grid, *cfg["strip_only"][label])
                icons.append((label + "_relleno", strip))
                continue
            icons.append((label, grid))
            continue
        src = img
        if label in cfg.get("rotate", {}):
            src, m = _rotated(img, m, cfg["rotate"][label])
        ys, xs = np.nonzero(m)
        scale = cfg["fit"] / max(xs.max() + 1 - xs.min(), ys.max() + 1 - ys.min())
        col, alpha, _, _ = _downscale(src, m, scale=scale)
        grid = _despeckle(_snap_open(col, alpha, colors), cfg.get("despeckle", 0))
        grid = _centre(grid, cfg["size"])
        if label in cfg.get("grow", {}):
            grid = _grow(grid, cfg["grow"][label])
        if label in cfg.get("disc", {}):
            grid = _disc(grid, cfg["disc"][label])
        if label in cfg.get("cord", {}):
            grid = _cord(grid, *cfg["cord"][label])
        if label in cfg.get("recolor_below", {}):
            y0, recolor = cfg["recolor_below"][label]
            grid = [[recolor.get(c, c) if y >= y0 else c for c in row]
                    for y, row in enumerate(grid)]
        for x, y, colour in cfg.get("paint", {}).get(label, ()):
            grid[y][x] = colour
        icons.append((label, grid))
    grids = dict(icons)
    for label, (source, recolor) in cfg.get("derive", {}).items():
        grids[label] = [[recolor.get(c, c) for c in row] for row in grids[source]]
    if "rarity" in cfg:
        build_piece = {"celda": _cell, "tooltip_objeto": _tooltip}
        out = []
        for prefix, source in cfg["rarity"].items():
            for rarity, (edge, fill) in RARITY.items():
                out.append((f"{prefix}_{rarity}", build_piece[prefix](grids[source], edge, fill)))
        return out
    skip = cfg.get("skip", ())
    return [(label, grids[label]) for label, _ in icons if label not in skip]


TOOLTIP = {
    "file": "ui_m4/ui_m4_tooltip.jpeg",
    # Four frames (common, magic, rare, unique) and one separator, read at a common size.
    "frame": (100, 82), "separator": (200, None), "brightness": 1.25,
    "iron": ["#2e222f", "#3e3546", "#45293f", "#625565", "#694f62", "#7f708a", "#9babb2"],
    # Riveted corner cap and separator end cap (px, outline included).
    "cap": 12, "separator_cap": 8,
}


def _mode(cells):
    """Most common value, transparent pixels included."""
    return max(set(cells), key=cells.count)


def _frame_majority(grids):
    """Per-pixel majority of the same frame read several times: denoises the downscale
    without redrawing it."""
    h, w = len(grids[0]), len(grids[0][0])
    return [[_mode([g[y][x] for g in grids]) for x in range(w)] for y in range(h)]


# One bar construction for every side of the tooltip frame and the separator, outside in:
# outline, rim, lit ridge, rim, shade (the reference's top bar, read as ring majorities).
BAR = ["#2e222f", "#625565", "#7f708a", "#625565", "#3e3546"]


def _square_cap(grid, size, outline="#2e222f", tame=("#9babb2", "#7f708a")):
    """The read top-left corner cap as a clean square: outline ring, holes filled from their
    neighbours, the brightest highlight toned down so the rarity line stays the lightest
    value of the frame."""
    cap = [[tame[1] if c == tame[0] else c for c in row[:size]] for row in grid[:size]]
    for y in range(size):
        for x in range(size):
            if y in (0, size - 1) or x in (0, size - 1):
                cap[y][x] = outline
            elif cap[y][x] in (".", "E"):
                near = [cap[j][i] for j, i in ((y - 1, x), (y, x - 1), (y + 1, x), (y, x + 1))]
                cap[y][x] = _mode([c for c in near if c not in (".", "E")] or [outline])
    return cap


def _corners(out, cap):
    """Stamp cap in the top-left corner and its mirrors in the other three."""
    h, w, n = len(out), len(out[0]), len(cap)
    for y in range(n):
        for x in range(n):
            c = cap[y][x]
            out[y][x] = out[y][w - 1 - x] = out[h - 1 - y][x] = out[h - 1 - y][w - 1 - x] = c
    return out


def _riveted(grid, edge, cap, inset=1, body="#2e222f"):
    """Tooltip frame (9-slice), cut to the caps plus a 2 px stretch: every side the same
    iron bar (BAR, inset px in from the canvas edge, under the caps' outer edge), the 1 px
    rarity line flush inside it, a flat body, and the read corner cap squared and mirrored
    to the four corners."""
    n = 2 * cap + 2
    out = [["." for _ in range(n)] for _ in range(n)]
    rings = BAR + [edge]
    for y in range(n):
        for x in range(n):
            d = min(x, y, n - 1 - x, n - 1 - y) - inset
            out[y][x] = "." if d < 0 else rings[d] if d < len(rings) else body
    return _corners(out, _square_cap(grid, cap))


def _separator(grid, cap, inset=2):
    """Section separator (3-slice), cut to its end caps plus a 2 px stretch: the frame's bar
    (outline, rim, ridge, rim, outline) between the read left cap, squared and mirrored."""
    rows = [row for row in grid if any(c != "." for c in row)]
    end = _square_cap(rows, cap)
    w = 2 * cap + 2
    bar = [BAR[0], BAR[1], BAR[2], BAR[3], BAR[0]]
    out = [["." for _ in range(w)] for _ in range(cap)]
    for d, c in enumerate(bar):
        out[inset + d] = [c] * w
    for y in range(cap):
        out[y][:cap] = end[y]
        out[y][w - cap:] = end[y][::-1]
    return out


def build_tooltip():
    """The item tooltip frame per rarity and the section separator, as (name, grid)."""
    cfg = TOOLTIP
    img = Image.open(REF / cfg["file"]).convert("RGB")
    img = ImageEnhance.Contrast(img).enhance(1.15)
    mask_src = np.asarray(img).astype(float)
    img = ImageEnhance.Brightness(img).enhance(cfg["brightness"])
    objects = _groups(_mask(mask_src), reach=2)
    if len(objects) != 5:
        raise SystemExit(f"tooltip: found {len(objects)} objects, expected 5")
    frames = []
    for m, (edge, _) in zip(objects[:4], RARITY.values()):
        col, alpha = _fit_exact(img, m, *cfg["frame"])
        grid = _snap_open(col, alpha, cfg["iron"] + [edge])
        frames.append([["E" if c == edge else c for c in row] for row in grid])
    frame = _frame_majority(frames)
    out = [(f"tooltip_objeto_{rarity}", _riveted(frame, edge, cfg["cap"]))
           for rarity, (edge, _) in RARITY.items()]
    col, alpha = _fit_exact(img, objects[4], *cfg["separator"])
    out.append(("separador_objeto",
                _separator(_snap_open(col, alpha, cfg["iron"]), cfg["separator_cap"])))
    return out


def _slot(grid, shape="#2e222f", lip="#45293f", inset=1):
    """Empty equipment slot: the icon's silhouette sunk into the cell, lit on its lower right.
    Kept inset px off the canvas edge, which lies on the cell's rarity edge."""
    h, w = len(grid), len(grid[0])
    out = [["." for _ in range(w)] for _ in range(h)]
    for y in range(inset, h - inset):
        for x in range(inset, w - inset):
            if grid[y][x] != ".":
                out[y][x] = shape
            elif (x and grid[y][x - 1] != ".") or (y and grid[y - 1][x] != "."):
                out[y][x] = lip
    return out


def main(argv):
    """Write every icon as a 1x PNG and a 4x preview sheet on the game's dark background.

    The pseudo-sheet "ranuras" writes the empty-slot silhouettes of the tier-1 equipment;
    "tooltip" writes the item tooltip frames and the section separator.
    """
    out = Path(argv[2])
    out.mkdir(parents=True, exist_ok=True)
    if argv[1] == "ranuras":
        icons = [("ranura_" + label.removesuffix("_t1"), _slot(grid))
                 for label, grid in build("equipo_t1")]
    elif argv[1] == "tooltip":
        icons = build_tooltip()
    else:
        icons = build(argv[1])
    ims = [_to_image(grid) for _, grid in icons]
    cw = max(im.width for im in ims) * 4 + 8
    ch = max(im.height for im in ims) * 4 + 8
    sheet = Image.new("RGBA", (cw * len(ims), ch), (255, 255, 255, 255))
    for i, ((label, _), im) in enumerate(zip(icons, ims)):
        im.save(out / f"{label}.png")
        tile = Image.new("RGBA", im.size, (46, 34, 47, 255))
        tile.alpha_composite(im)
        sheet.paste(tile.resize((im.width * 4, im.height * 4), Image.NEAREST), (i * cw, 4))
        print(label, im.size)
    sheet.save(out / "sheet.png")


if __name__ == "__main__":
    main(sys.argv)
