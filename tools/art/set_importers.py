"""Switch Aseprite sources from the no-op importer to the one their scene needs.

Art is imported with the no-op importer until it is wired into a scene. Wiring then needs a
SpriteFrames (animated sprites, VFX) or a texture (backgrounds, noise). This rewrites the
.import file and keeps its uid, so references stay valid; Godot fills in the rest on the next
import.
That import (with Aseprite available) also writes the asset's Aseprite Wizard bake file,
.<name>.aseprite.ase_bake.res: commit it with the .import, or CI cannot import the art.

    uv run python tools/art/set_importers.py spriteframes assets/vfx/impacto.aseprite ...
    uv run python tools/art/set_importers.py static-texture assets/backgrounds/bioma_2/*.aseprite
"""

import re
import sys
from pathlib import Path

PARAMS = {
    "spriteframes": ("SpriteFrames", [
        'layer/exclude_layers_pattern=""', "layer/only_visible_layers=false",
        'sheet/sheet_type="packed"', "sheet/sheet_columns=12", "sheet/frame_padding=0",
        "sheet/scale=1", "animation/round_fps=true"]),
    "static-texture": ("PortableCompressedTexture2D", [
        'layer/exclude_layers_pattern=""', "layer/only_visible_layers=false",
        "layer/split_layers=false", "first_frame_only=true", 'sheet/sheet_type="packed"',
        "sheet/sheet_columns=12", "sheet/scale=1"]),
}


def rewrite(kind, source):
    imp = Path(str(source) + ".import")
    text = imp.read_text(encoding="utf-8")
    uid = re.search(r'^uid="([^"]+)"', text, re.M).group(1)
    res_type, params = PARAMS[kind]
    res = "res://" + source.as_posix()
    imp.write_text("\n".join([
        "[remap]", "", f'importer="aseprite_wizard.plugin.{kind}"', f'type="{res_type}"',
        f'uid="{uid}"', "", "[deps]", "", f'source_file="{res}"', "", "[params]", "",
        *params, ""]), encoding="utf-8")


def main():
    kind, sources = sys.argv[1], [Path(p) for p in sys.argv[2:]]
    if kind not in PARAMS:
        sys.exit(f"unknown importer {kind}: use {', '.join(PARAMS)}")
    for source in sources:
        rewrite(kind, source)
        print(kind, source.as_posix())


if __name__ == "__main__":
    main()
