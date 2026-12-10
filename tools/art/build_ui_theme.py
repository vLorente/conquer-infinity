"""Write the Godot Theme of the base interface (src/ui/theme/main_theme.tres).

The art lives in assets/ui/*.aseprite, imported by Aseprite Wizard as static textures at 3x
(see their .import files); the 9-slice margins below are the drawn borders times 3. Fonts are
pixel fonts at whole multiples of their native size (monogram 16 px, m6x11plus 18 px).

Usage:
    uv run python tools/art/build_ui_theme.py
"""

import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
OUT = REPO / "src" / "ui" / "theme" / "main_theme.tres"
SCALE = 3

# Texture: (9-slice margin in sprite px, content margin in sprite px[, left margin in sprite
# px when the left cap is wider: the boss timer's hourglass, the boss button's skull[, top
# margin when the top is taller: the item tooltip's rarity header]])
TEXTURES = {
    "panel": (8, 8), "tooltip": (4, 4),
    "boton_normal": (5, 4), "boton_hover": (6, 4), "boton_pulsado": (6, 4),
    "boton_deshabilitado": (5, 4),
    "boton_jefe_normal": (5, 4, 22), "boton_jefe_hover": (5, 4, 22),
    "boton_jefe_pulsado": (5, 4, 22), "boton_jefe_deshabilitado": (5, 4, 22),
    "barra_vacia": (4, 0), "barra_vida_heroe": (4, 0), "barra_vida_enemigo": (4, 0),
    "barra_xp": (4, 0), "barra_ira": (4, 0), "barra_ira_llena": (4, 0),
    "barra_tiempo": (4, 0, 9), "barra_tiempo_vacia": (4, 0, 9),
}
# M4 inventory: one cell and one item tooltip per rarity (Theme variation suffix).
RARITIES = {"comun": "Common", "magica": "Magic", "rara": "Rare", "unica": "Unique"}
for _r in RARITIES:
    TEXTURES[f"celda_{_r}"] = (3, 2)
    TEXTURES[f"tooltip_objeto_{_r}"] = (12, 11)
# Item tooltip text: the name in its rarity colour, then the colour of each kind of line.
RARITY_COLOURS = {"comun": "#c7dcd0", "magica": "#4d9be6", "rara": "#f9c22b",
                  "unica": "#fb6b1d"}
TOOLTIP_LINES = {"ItemSubtitle": "#9babb2", "ItemEffect": "#f79617", "ItemAffix": "#8fd3ff"}
ICONS = ["interruptor_on", "interruptor_off"]
FONTS = {"text": "monogram-extended.ttf", "numbers": "m6x11plus.ttf"}


def _uid(path):
    text = (REPO / (str(path) + ".import")).read_text(encoding="utf-8")
    return re.search(r'uid="([^"]+)"', text).group(1)


def _color(hex_):
    r, g, b = (int(hex_[i:i + 2], 16) / 255 for i in (1, 3, 5))
    return f"Color({r:.4g}, {g:.4g}, {b:.4g}, 1)"


def main():
    ext, sub, props = [], [], []
    for key, name in FONTS.items():
        path = Path("assets/fonts") / name
        ext.append(f'[ext_resource type="FontFile" uid="{_uid(path)}" '
                   f'path="res://{path.as_posix()}" id="font_{key}"]')
    for name in list(TEXTURES) + ICONS:
        path = Path("assets/ui") / f"{name}.aseprite"
        ext.append(f'[ext_resource type="Texture2D" uid="{_uid(path)}" '
                   f'path="res://{path.as_posix()}" id="tex_{name}"]')
    for name, (margin, content, *wide) in TEXTURES.items():
        left = wide[0] if wide else margin
        top = wide[1] if len(wide) > 1 else margin
        lines = [f'[sub_resource type="StyleBoxTexture" id="sb_{name}"]',
                 f'texture = ExtResource("tex_{name}")']
        if name.startswith("barra"):
            # Bars stretch sideways only: the end caps are the margin.
            sides = {"left": left, "right": margin}
        else:
            sides = {"left": left, "top": top, "right": margin, "bottom": margin}
        for side, m in sides.items():
            lines.append(f"texture_margin_{side} = {float(m * SCALE)}")
        for side in ("left", "top", "right", "bottom"):
            pad = content * SCALE
            if name.startswith("boton") and side in ("left", "right"):
                pad += 12
            if wide[:1] and name.startswith("boton") and side == "left":
                # Text starts after the emblem in the left cap.
                pad = left * SCALE + 6
            lines.append(f"content_margin_{side} = {float(pad)}")
        sub.append("\n".join(lines))
    sub.append('[sub_resource type="StyleBoxEmpty" id="sb_empty"]')
    # Scroll bars: flat iron, one sprite pixel (3 px) per step so they sit on the pixel grid.
    for name, hex_, pad in (("scroll", "#2e222f", 6), ("grabber", "#625565", 0),
                            ("grabber_hl", "#7f708a", 0), ("grabber_pr", "#9babb2", 0)):
        lines = [f'[sub_resource type="StyleBoxFlat" id="sb_{name}"]',
                 f"bg_color = {_color(hex_)}"]
        lines += [f"content_margin_{side} = {float(pad)}"
                  for side in ("left", "top", "right", "bottom")]
        sub.append("\n".join(lines))

    def style(owner, slot, name):
        props.append(f'{owner}/styles/{slot} = SubResource("sb_{name}")')

    props += ['default_font = ExtResource("font_text")', "default_font_size = 32"]
    # Panels and tooltips.
    for owner in ("Panel", "PanelContainer"):
        style(owner, "panel", "panel")
    style("TooltipPanel", "panel", "tooltip")
    for owner in ("VScrollBar", "HScrollBar"):
        for slot, name in (("scroll", "scroll"), ("scroll_focus", "scroll"),
                           ("grabber", "grabber"), ("grabber_highlight", "grabber_hl"),
                           ("grabber_pressed", "grabber_pr")):
            style(owner, slot, name)
    props.append(f'TooltipLabel/colors/font_color = {_color("#c7dcd0")}')
    props.append(f'Label/colors/font_color = {_color("#c7dcd0")}')
    # Buttons: iron plate, ember border on hover.
    for slot, name in (("normal", "boton_normal"), ("hover", "boton_hover"),
                       ("pressed", "boton_pulsado"), ("disabled", "boton_deshabilitado"),
                       ("hover_pressed", "boton_pulsado")):
        style("Button", slot, name)
    style("Button", "focus", "empty")
    for slot, hex_ in (("font_color", "#c7dcd0"), ("font_hover_color", "#f9c22b"),
                       ("font_pressed_color", "#9babb2"), ("font_hover_pressed_color", "#f9c22b"),
                       ("font_focus_color", "#c7dcd0"), ("font_disabled_color", "#7f708a")):
        props.append(f"Button/colors/{slot} = {_color(hex_)}")
    # Auto-advance switch: an iron lever, no plate behind it.
    for slot in ("normal", "hover", "pressed", "disabled", "hover_pressed", "focus"):
        style("CheckButton", slot, "empty")
    for slot, name in (("checked", "interruptor_on"), ("unchecked", "interruptor_off"),
                       ("checked_disabled", "interruptor_on"),
                       ("unchecked_disabled", "interruptor_off")):
        props.append(f'CheckButton/icons/{slot} = ExtResource("tex_{name}")')
    # Bars: enemy life is the default ProgressBar; hero life and XP are variations.
    style("ProgressBar", "background", "barra_vacia")
    style("ProgressBar", "fill", "barra_vida_enemigo")
    for variation, fill in (("BarHeroLife", "barra_vida_heroe"), ("BarXP", "barra_xp")):
        props.append(f'{variation}/base_type = &"ProgressBar"')
        style(variation, "background", "barra_vacia")
        style(variation, "fill", fill)
    # Boss button: crimson-bordered plate with the crowned skull, ember border on hover.
    props.append('BossButton/base_type = &"Button"')
    for slot, name in (("normal", "boton_jefe_normal"), ("hover", "boton_jefe_hover"),
                       ("pressed", "boton_jefe_pulsado"),
                       ("disabled", "boton_jefe_deshabilitado"),
                       ("hover_pressed", "boton_jefe_pulsado")):
        style("BossButton", slot, name)
    # Boss bars: rage (and full Frenzy), boss timer with its hourglass.
    for variation, bg, fill in (("BarRage", "barra_vacia", "barra_ira"),
                                ("BarRageFull", "barra_vacia", "barra_ira_llena"),
                                ("BarBossTimer", "barra_tiempo_vacia", "barra_tiempo")):
        props.append(f'{variation}/base_type = &"ProgressBar"')
        style(variation, "background", bg)
        style(variation, "fill", fill)
    # Inventory cells (the icon sits on the tinted centre), item tooltips (a riveted frame
    # edged in the rarity colour) and the item name in its rarity colour.
    for rarity, suffix in RARITIES.items():
        props.append(f'ItemCell{suffix}/base_type = &"PanelContainer"')
        style(f"ItemCell{suffix}", "panel", f"celda_{rarity}")
        props.append(f'ItemTooltip{suffix}/base_type = &"PanelContainer"')
        style(f"ItemTooltip{suffix}", "panel", f"tooltip_objeto_{rarity}")
        props += [f'ItemName{suffix}/base_type = &"Label"',
                  f"ItemName{suffix}/colors/font_color = {_color(RARITY_COLOURS[rarity])}"]
    for variation, hex_ in TOOLTIP_LINES.items():
        props += [f'{variation}/base_type = &"Label"',
                  f"{variation}/colors/font_color = {_color(hex_)}"]
    # Damage numbers: the numbers font, outlined.
    for variation, size, hex_ in (("DamageNormal", 36, "#c7dcd0"),
                                  ("DamageCritical", 54, "#f9c22b"),
                                  ("DamageClick", 36, "#30e1b9"),
                                  ("DamageBleed", 36, "#ae2334")):
        props += [f'{variation}/base_type = &"Label"',
                  f'{variation}/fonts/font = ExtResource("font_numbers")',
                  f"{variation}/font_sizes/font_size = {size}",
                  f"{variation}/colors/font_color = {_color(hex_)}",
                  f'{variation}/colors/font_outline_color = {_color("#2e222f")}',
                  f"{variation}/constants/outline_size = 6"]
    text = ('[gd_resource type="Theme" format=3]\n\n' + "\n".join(ext) + "\n\n"
            + "\n\n".join(sub) + "\n\n[resource]\n" + "\n".join(props) + "\n")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text, encoding="utf-8", newline="\n")
    print(OUT.relative_to(REPO))


if __name__ == "__main__":
    main()
