"""Turn a refined Gemini reference into the base pixels of a sprite (Resurrect 64).

Pipeline (docs/art/referencias/): mask the figure against the plain grey background, split a
pose sheet into one connected figure per pose, crop, downscale with Lanczos (premultiplied by
the mask so the background does not bleed in), then snap every pixel to the nearest palette
colour in CIELAB. Ember accents the snap loses are restored from the reference's warm pixels.
The result is a base to touch up by hand, not finished art.

Usage:
    uv run --with pillow --with numpy python tools/art/ref_to_sprite.py ASSET OUT_DIR

ASSET is a key of ASSETS below. OUT_DIR gets f01.png... (one 1x PNG per frame, in tag order)
plus strip.png, and the tag ranges and durations are printed for Aseprite.
"""

import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

REPO = Path(__file__).resolve().parents[2]
REF_ROOT = REPO / "docs" / "art" / "referencias"


class _References:
    """References live in one folder per asset, next to its document and grouped like
    assets/: docs/art/referencias/<category>/img/<asset>/. REF / "<asset>" (or
    REF / "<asset>/<file>") finds that folder without knowing the category.
    """

    def __truediv__(self, rel):
        asset, *rest = Path(rel).parts
        found = sorted(REF_ROOT.glob(f"**/img/{asset}"))
        if len(found) != 1:
            raise SystemExit(f"reference folder img/{asset}: found {len(found)}, expected 1")
        return found[0].joinpath(*rest)


REF = _References()
PALETTE = REPO / "assets" / "palettes" / "resurrect-64.hex"

# Palette subsets a figure may snap to ("all" means the whole Resurrect 64 palette).
FUR = ["#2e222f", "#3e3546", "#45293f", "#694f62", "#625565", "#7f708a", "#966c6c", "#ab947a",
       "#6e2727", "#9e4539", "#fb6b1d", "#f9c22b"]
EMBER, EMBER_HOT, EMBER_DIM = "#fb6b1d", "#f9c22b", "#9e4539"
# Biome II accent: bioluminescent turquoise (eyes, gills, fungi).
GLOW, GLOW_HOT, GLOW_DIM = "#30e1b9", "#8ff8e2", "#0eaf9b"
# The Warrior: neutral and violet steel greys, crimson, leather and wood browns, skin.
STEEL_CRIMSON = ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2", "#c7dcd0",
                 "#6e2727", "#7a3045", "#ae2334", "#b33831", "#694f62", "#966c6c", "#ab947a",
                 "#9e4539", "#cd683d", "#e6904e"]

# Per asset: canvas, scale (sprite px per reference px), the base pose, the pose sheet poses
# sheets (poses picked left to right, named sheet key + index, e.g. "b2") and the frames. A
# pose is (canvas x of its left edge, reference y of the ground line, extra px down). A frame
# is (pose, dx, dy, breathe, embers), where breathe lifts the rows above that canvas row by dy
# only, and embers is "", "flicker" or "dim".
BONE_STEEL = ["#2e222f", "#3e3546", "#45293f", "#4c3e24", "#694f62", "#625565", "#ab947a",
              "#b2ba90", "#7f708a", "#9babb2", "#c7dcd0", "#484a77", "#9e4539", "#6e2727",
              "#313638"]
GHOUL = ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2", "#c7dcd0",
         "#694f62", "#966c6c", "#4c3e24", "#313638", "#fb6b1d", "#f9c22b"]
# Blue-black plumage: the two dark blues pull the purple-black reference towards blue.
CROW = ["#2e222f", "#323353", "#3e3546", "#484a77", "#625565", "#7f708a", "#694f62",
        "#966c6c", "#313638", "#9babb2", "#fb6b1d", "#f9c22b"]
# The Hollow Centurion: steel, crimson shield paint and crest, leather, ember glow.
CENTURION = ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2", "#c7dcd0",
             "#694f62", "#966c6c", "#6e2727", "#7a3045", "#ae2334", "#9e4539",
             "#fb6b1d", "#f9c22b"]
# The Pack Matriarch: charred black-brown fur, cracks of live ember, ivory fangs.
MATRIARCH = ["#2e222f", "#3e3546", "#45293f", "#625565", "#694f62", "#966c6c", "#7f708a",
             "#6e2727", "#9e4539", "#cd683d", "#fb6b1d", "#f9c22b", "#c7dcd0"]
# The Carrion Abomination: pale dead flesh, dark wounds, rope and staples, bile green.
CARRION = ["#2e222f", "#3e3546", "#45293f", "#625565", "#694f62", "#7f708a", "#966c6c",
           "#ab947a", "#9babb2", "#c7dcd0", "#6e2727", "#4c3e24", "#676633", "#a2a947",
           "#d5e04b"]
# The Cursed Standard-Bearer: dark robe, bone, iron chains, crimson banner, violet fire.
BEARER = ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2", "#c7dcd0",
          "#ab947a", "#966c6c", "#694f62", "#4c3e24", "#6e2727", "#7a3045", "#6b3e75",
          "#905ea9", "#a884f3", "#eaaded"]
# Biome II. The Drowned: grey-blue swollen skin, rotten clothes, waterweed, black water.
DROWNED = ["#2e222f", "#313638", "#3e3546", "#374e4a", "#547e64", "#92a984", "#b2ba90",
           "#625565", "#7f708a", "#9babb2", "#c7dcd0", "#4c3e24", "#676633", "#694f62",
           "#323353"]
# The Mire Lurker: wet dark green skin, pale belly, ivory teeth, red-brown mouth.
LURKER = ["#2e222f", "#313638", "#374e4a", "#547e64", "#92a984", "#b2ba90", "#676633",
          "#a2a947", "#4c3e24", "#3e3546", "#7a3045", "#966c6c", "#c7dcd0"]
# The Swamp Horsefly: dark hairy thorax, glowing abdomen, bronze eyes, grey wings.
HORSEFLY = ["#2e222f", "#313638", "#3e3546", "#374e4a", "#0b5e65", "#547e64", "#676633",
            "#a2a947", "#45293f", "#625565", "#7f708a", "#9babb2", "#c7dcd0", "#4c3e24"]
# The Drowned Ferryman: soaked green cloak, old bone, wooden pole, rusty lantern, cold
# pale-blue flame (kept off the turquoise of the spores).
FERRYMAN = ["#2e222f", "#313638", "#374e4a", "#547e64", "#3e3546", "#625565", "#694f62",
            "#966c6c", "#ab947a", "#c7dcd0", "#4c3e24", "#9e4539", "#484a77", "#4d9be6",
            "#8fd3ff"]
# The Mire Colossus: dark wet mud, pale roots, moss, embedded stones, glowing fungi.
COLOSSUS = ["#2e222f", "#3e3546", "#45293f", "#4c3e24", "#694f62", "#966c6c", "#ab947a",
            "#374e4a", "#547e64", "#676633", "#625565", "#7f708a", "#9babb2"]
# The Rotten Druid: moss mantle, furs and leaves, grey bark, stag skull, glowing fungi.
DRUID = ["#2e222f", "#313638", "#374e4a", "#547e64", "#4c3e24", "#676633", "#45293f",
         "#694f62", "#966c6c", "#ab947a", "#c7dcd0"]
# The Spore Bearer: rotten pilgrim's robe, grey skin and mycelium, violet-brown cap, shelf
# fungi on the back; the glowing gills come from the glow snap.
SPORE = ["#2e222f", "#313638", "#4c3e24", "#694f62", "#966c6c", "#ab947a", "#7f708a",
         "#c7dcd0", "#45293f", "#6b3e75", "#905ea9"]
# The Hive Queen: dark green chitin, pale egg-laden abdomen, bronze eyes, grey stinger.
QUEEN = ["#2e222f", "#313638", "#374e4a", "#547e64", "#92a984", "#b2ba90", "#676633",
         "#a2a947", "#45293f", "#7f708a", "#9babb2", "#c7dcd0"]
# The Carrion Lord: ash-grey skin, bone crown and femur club, rags, dried blood, ember eyes.
CARRION_LORD = ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2", "#966c6c",
                "#ab947a", "#c7dcd0", "#4c3e24", "#694f62", "#6e2727", "#ae2334"]
# The Mire Mother: dark wet green skin, pale belly, mud and weed, pink-violet mouth; the glowing
# eggs and eyes come from the glow snap.
MIRE_MOTHER = ["#2e222f", "#313638", "#374e4a", "#547e64", "#92a984", "#b2ba90", "#4c3e24",
               "#676633", "#45293f", "#753c54", "#a24b6f"]
# The Hollow Marshal: bone rider and horse, dark steel, crimson cloak and caparison, leather,
# ember eyes and ribs.
MARSHAL = ["#2e222f", "#3e3546", "#45293f", "#625565", "#7f708a", "#9babb2", "#c7dcd0",
           "#484a77", "#966c6c", "#ab947a", "#6e2727", "#ae2334", "#e83b3b", "#4c3e24",
           "#694f62"]
# The Drowned King: green-grey skin, weed mantle, blackened bronze armour, coral crown, roots,
# rusty trident; the glowing eyes come from the glow snap.
KING = ["#2e222f", "#313638", "#374e4a", "#547e64", "#92a984", "#676633", "#4c3e24",
        "#a2a947", "#753c54", "#cf657f", "#ed8099", "#45293f", "#694f62", "#9e4539",
        "#cd683d", "#7f708a"]
ASSETS = {
    "rey_ahogado": {
        "size": 128,
        "ground_row": 122,
        "colors": KING,
        "glow": True,
        "despeckle": True,
        "brightness": 1.2,
        # The eyes' cold glow spills around the face: not part of the figure.
        "cut_halo": True,
        "base": {"file": "rey_ahogado_base.jpeg", "scale": 0.055, "x": 24,
                 "shadow_band": (1900, 2000), "shadow_diff": 320},
        "sheets": {
            # Lift, wind-up, hold, thrust, impact, recovery, back to base, then the hit
            # flinch. The thrust's trident lies across the hold pose's legs: its warm pixels
            # go to the thrust, and the hold pose is not used.
            "a": {"file": "rey_ahogado_poses_attack.jpeg", "scale": 0.16, "neutral": False,
                  "cut_halo": 120, "shadow_band": (1040, 1090), "shadow_diff": 320,
                  "split_warm": [(1150, (925, 830, 1160, 1040))],
                  "count": 8, "anchor": "mid"},
            # Trident raised, swept back, held high, lowered: a loop.
            "c": {"file": "rey_ahogado_poses_channel.jpeg", "scale": 0.11, "neutral": False,
                  "cut_halo": 120, "shadow_band": (1180, 1230), "shadow_diff": 320,
                  "count": 4, "anchor": "mid"},
            # Struck, staggering, kneeling, crown slipping, slumped, collapsed, the heap with
            # the trident planted.
            "d": {"file": "rey_ahogado_poses_death.jpeg", "scale": 0.155, "neutral": False,
                  "cut_halo": 120, "shadow_band": (960, 1010), "shadow_diff": 320,
                  "count": 7, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 70, ""), ("base", 0, 1, 70, ""),
                      ("base", 0, 1, 70, ""), ("base", 0, 0, 0, ""), ("base", 0, 0, 0, "")],
             [260, 200, 200, 240, 200, 220]),
            ("attack", [("a0", 0, 0, 0, ""), ("a1", 0, 0, 0, ""), ("a1", 0, -1, 0, "")]
             + [(f"a{i}", 0, 0, 0, "") for i in range(3, 7)] + [("base", 0, 0, 0, "")],
             [220, 200, 300, 90, 200, 180, 160, 160]),
            ("hit", [("a7", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [150, 190]),
            ("channel", [(f"c{i}", 0, 0, 0, "") for i in range(4)], [220, 200, 260, 200]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(7)] + [("d6", 0, 0, 0, "")],
             [140, 180, 180, 200, 220, 260, 300, 900]),
        ],
    },
    "mariscal_hueco": {
        "size": 128,
        "ground_row": 122,
        "colors": MARSHAL,
        "embers": True,
        # The crimson cloak must not snap to ember.
        "strict_embers": True,
        "eye": True,
        "eye_base": True,
        "despeckle": True,
        "brightness": 1.2,
        "base": {"file": "mariscal_hueco_base.jpeg", "scale": 0.06, "x": 15,
                 "shadow_band": (1820, 1960), "shadow_diff": 320},
        "sheets": {
            # Sword raised, rearing, hold, charge and cut, follow-through, landing, back to
            # base, then the hit flinch.
            "a": {"file": "mariscal_hueco_poses_attack.jpeg", "scale": 0.26,
                  "neutral": False, "shadow_band": (880, 935), "shadow_diff": 320,
                  "count": 8, "anchor": "mid"},
            # Sword held up, the horse stamping, the sword and eyes blazing, back: a loop.
            # The raised sword may touch the top edge.
            "c": {"file": "mariscal_hueco_poses_channel.jpeg", "scale": 0.135,
                  "neutral": False, "shadow_band": (1215, 1270), "shadow_diff": 320,
                  "count": 4, "anchor": "mid"},
            # Struck, the horse buckling, falling, rider thrown, collapsing, bones, the heap.
            "d": {"file": "mariscal_hueco_poses_death.jpeg", "scale": 0.22,
                  "neutral": False, "shadow_band": (870, 960), "shadow_diff": 320,
                  "count": 7, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 80, ""), ("base", 0, 1, 80, ""),
                      ("base", 0, 1, 80, "flicker"), ("base", 0, 0, 0, ""),
                      ("base", 0, 0, 0, "")],
             [260, 200, 200, 240, 200, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(7)] + [("base", 0, 0, 0, "")],
             [200, 220, 300, 90, 200, 180, 160, 160]),
            ("hit", [("a7", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [150, 190]),
            ("channel", [(f"c{i}", 0, 0, 0, "") for i in range(4)], [220, 200, 260, 200]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(7)] + [("d6", 0, 0, 0, "dim")],
             [140, 180, 180, 200, 220, 260, 300, 900]),
        ],
    },
    "madre_del_cieno": {
        "size": 128,
        "ground_row": 122,
        "colors": MIRE_MOTHER,
        "glow": True,
        "despeckle": True,
        "brightness": 1.2,
        "cut_halo": True,
        "base": {"file": "madre_del_cieno_base.jpeg", "scale": 0.0627, "x": 6,
                 "shadow_band": (1380, 1520), "shadow_diff": 320},
        "sheets": {
            # Crouch, rear up, hold, slam (tail flung up), flattened, push up, back to base,
            # then the hit flinch (drawn facing right). The slam's tail reaches over the next
            # pose's head.
            "a": {"file": "madre_del_cieno_poses_attack.jpeg", "scale": 0.31,
                  "neutral": False, "cut_halo": 120, "shadow_band": (800, 870),
                  "shadow_diff": 320, "split": [([(0, 1560), (680, 1430)],)], "flip": (7,),
                  "count": 8, "anchor": "mid"},
            # Pressed flat, throat swelling, throat at its widest, sinking back: a loop.
            "c": {"file": "madre_del_cieno_poses_channel.jpeg", "scale": 0.168,
                  "neutral": False, "cut_halo": 120, "shadow_band": (830, 890),
                  "shadow_diff": 320, "count": 4, "anchor": "mid"},
            # Struck, deflating, slumping, sinking, mud rising, a mound, the last mound.
            "d": {"file": "madre_del_cieno_poses_death.jpeg", "scale": 0.3,
                  "neutral": False, "cut_halo": 120, "shadow_band": (810, 870),
                  "shadow_diff": 320, "count": 7, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 90, ""), ("base", 0, 1, 90, ""),
                      ("base", 0, 1, 90, ""), ("base", 0, 0, 0, ""), ("base", 0, 0, 0, "")],
             [280, 220, 220, 260, 200, 240]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(7)] + [("base", 0, 0, 0, "")],
             [220, 220, 320, 90, 220, 180, 160, 160]),
            ("hit", [("a7", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [150, 190]),
            ("channel", [(f"c{i}", 0, 0, 0, "") for i in range(4)], [240, 220, 280, 220]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(7)] + [("d6", 0, 0, 0, "")],
             [140, 180, 180, 200, 220, 260, 300, 900]),
        ],
    },
    "senor_de_la_carrona": {
        "size": 128,
        "ground_row": 122,
        "colors": CARRION_LORD,
        "embers": True,
        "eye": True,
        "eye_base": True,
        "eye_core": 0.35,
        "despeckle": True,
        "brightness": 1.1,
        "base": {"file": "senor_de_la_carrona_base.jpeg", "scale": 0.057, "x": 20,
                 "shadow_band": (1830, 1925), "shadow_diff": 320, "fill": True,
                 "fill_max": 60},
        "sheets": {
            # Lift, wind-up, hold, slam, impact, recovery, back to base, then the hit flinch.
            # The femur of poses 4, 5 and 7 lies over the back foot of the pose before.
            "a": {"file": "senor_de_la_carrona_poses_attack.jpeg", "scale": 0.177,
                  "neutral": False, "shadow_band": (1000, 1060), "shadow_diff": 200,
                  "fill": True, "fill_max": 60,
                  "split_warm": [([(0, 1200), (500, 1122)], (990, 930, 1150, 1075)),
                                 (1475, (1390, 920, 1550, 1075)),
                                 (2190, (2080, 860, 2240, 1040))],
                  "count": 8, "anchor": "mid"},
            # Arms spread, inhale, peak, exhale: a loop.
            "c": {"file": "senor_de_la_carrona_poses_channel.jpeg", "scale": 0.107,
                  "neutral": False, "shadow_band": (1160, 1215), "shadow_diff": 200,
                  "fill": True, "fill_max": 60, "count": 4, "anchor": "mid"},
            # Struck, leaning on the club, kneeling, falling, face down, sagging, the heap.
            "d": {"file": "senor_de_la_carrona_poses_death.jpeg", "scale": 0.19,
                  "neutral": False, "shadow_band": (880, 1010), "shadow_diff": 200,
                  "fill": True, "fill_max": 60, "count": 7, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 70, ""), ("base", 0, 1, 70, ""),
                      ("base", 0, 1, 70, "flicker"), ("base", 0, 0, 0, ""),
                      ("base", 0, 0, 0, "")],
             [260, 200, 200, 240, 200, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(7)] + [("base", 0, 0, 0, "")],
             [220, 220, 320, 90, 200, 180, 160, 160]),
            ("hit", [("a7", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [150, 190]),
            ("channel", [(f"c{i}", 0, 0, 0, "") for i in range(4)], [220, 200, 260, 200]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(7)] + [("d6", 0, 0, 0, "dim")],
             [140, 180, 180, 180, 200, 240, 300, 900]),
        ],
    },
    "reina_de_la_colmena": {
        "size": 96,
        "ground_row": 90,
        "colors": QUEEN,
        "glow": True,
        "despeckle": True,
        "brightness": 1.2,
        # Long: the base sits to the right so the forward stab keeps inside the canvas.
        "base": {"file": "reina_de_la_colmena_base.jpeg", "scale": 0.032, "x": 28,
                 "shadow_band": (1830, 1900), "shadow_diff": 320},
        "sheets": {
            # Rear up, stinger cocked, strike, hold, recovery, upright, then the hit flinch.
            # The abdomen tip stays put: anchor on the rightmost column.
            "a": {"file": "reina_de_la_colmena_poses_attack.jpeg", "scale": 0.14,
                  "neutral": False, "shadow_band": (860, 905), "shadow_diff": 320,
                  "count": 7, "anchor": "right"},
            # Struck, legs buckling, tipping over, deflating, curled, still.
            "d": {"file": "reina_de_la_colmena_poses_death.jpeg", "scale": 0.14,
                  "neutral": False, "shadow_band": (860, 940), "shadow_diff": 400,
                  "count": 6, "anchor": "mid"},
        },
        # Second appearance (zone 180): violet eggs, purple chitin, pink abdomen.
        "variant": {"#0eaf9b": "#6b3e75", "#30e1b9": "#905ea9", "#8ff8e2": "#a884f3",
                    "#374e4a": "#45293f", "#547e64": "#6b3e75", "#92a984": "#a24b6f",
                    "#b2ba90": "#cf657f"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 60, ""), ("base", 0, 1, 60, ""),
                      ("base", 0, 0, 0, "")],
             [240, 200, 240, 200]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [220, 200, 90, 180, 140, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(6)],
             [140, 160, 160, 180, 220, 800]),
        ],
    },
    "portador_de_esporas": {
        "size": 64,
        "ground_row": 59,
        "colors": SPORE,
        "glow": True,
        "despeckle": True,
        "brightness": 1.2,
        # The gills' glow and the drifting spores are not part of the figure.
        "cut_halo": True,
        "base": {"file": "portador_de_esporas_base.jpeg", "scale": 0.029, "x": 16,
                 "shadow_band": (1900, 1975), "shadow_diff": 320},
        "sheets": {
            # Cap thrown back, lurch, spore burst, follow-through, upright, hit flinch.
            "a": {"file": "portador_de_esporas_poses_attack.jpeg", "scale": 0.066,
                  "neutral": False, "cut_halo": 120, "shadow_band": (1030, 1080),
                  "shadow_diff": 320, "anchor": "mid"},
            # Struck, sagging, kneeling, slumping, the wilted heap.
            "d": {"file": "portador_de_esporas_poses_death.jpeg", "scale": 0.052,
                  "neutral": False, "cut_halo": 120, "shadow_band": (1150, 1205),
                  "shadow_diff": 320, "count": 5, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 36, ""), ("base", 0, 1, 36, ""),
                      ("base", 0, 0, 0, "")],
             [260, 220, 260, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(5)], [220, 120, 200, 140, 140]),
            ("hit", [("a5", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [130, 170]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(5)], [130, 150, 160, 200, 700]),
        ],
    },
    "druida_podrido": {
        "size": 96,
        "ground_row": 90,
        "colors": DRUID,
        "glow": True,
        # The staff mushrooms' soft glow is not part of the figure. The pose sheets draw the
        # mushrooms smaller and fainter: a tighter cut keeps them.
        "cut_halo": True,
        "despeckle": True,
        "brightness": 1.3,
        "base": {"file": "druida_podrido_base.jpeg", "scale": 0.035, "x": 14,
                 "shadow_band": (1820, 1960), "shadow_diff": 320},
        "sheets": {
            # Staff raised, plunged, roots bursting, roots at their peak, pulling it out,
            # upright, then the hit flinch.
            "a": {"file": "druida_podrido_poses_attack.jpeg", "scale": 0.11,
                  "neutral": False, "cut_halo": 120, "shadow_band": (960, 1015),
                  "shadow_diff": 320,
                  "count": 7, "anchor": "mid"},
            # Struck, kneeling, slumping, fallen, two heaps with the staff still standing.
            "d": {"file": "druida_podrido_poses_death.jpeg", "scale": 0.081,
                  "neutral": False, "cut_halo": 120, "shadow_band": (1070, 1135),
                  "shadow_diff": 320,
                  "count": 6, "anchor": "mid"},
        },
        # Second appearance (zone 190): violet fungi, grey-violet mantle, darker skull.
        "variant": {"#0eaf9b": "#6b3e75", "#30e1b9": "#905ea9", "#8ff8e2": "#a884f3",
                    "#374e4a": "#3e3546", "#547e64": "#625565", "#c7dcd0": "#9babb2",
                    "#ab947a": "#7f708a"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 50, ""), ("base", 0, 1, 50, ""),
                      ("base", 0, 0, 0, "")],
             [260, 220, 260, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [220, 120, 140, 220, 160, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(6)],
             [140, 160, 160, 180, 220, 800]),
        ],
    },
    "coloso_del_cieno": {
        "size": 96,
        "ground_row": 90,
        "colors": COLOSSUS,
        "glow": True,
        "despeckle": True,
        "brightness": 1.35,
        "base": {"file": "coloso_del_cieno_base.jpeg", "scale": 0.045, "x": 8, "y_cut": 1505,
                 "shadow_band": (1420, 1505), "shadow_diff": 320},
        "sheets": {
            # Rear up, fists high, slam (the mud splash touches the pose before), follow-
            # through, push up, hunched, then the hit flinch.
            "a": {"file": "coloso_del_cieno_poses_attack.jpeg", "scale": 0.136,
                  "neutral": False, "shadow_band": (930, 1000), "shadow_diff": 320,
                  "split": [([(0, 835), (900, 775)],)], "count": 7, "anchor": "mid"},
            # Struck, slumping, on its knees, melting, two heaps with the stump.
            "d": {"file": "coloso_del_cieno_poses_death.jpeg", "scale": 0.125,
                  "neutral": False, "shadow_band": (950, 1010), "shadow_diff": 320,
                  "count": 6, "anchor": "mid"},
        },
        # Second appearance (zone 170): violet fungi, colder mud, near-black moss.
        "variant": {"#0eaf9b": "#6b3e75", "#30e1b9": "#905ea9", "#8ff8e2": "#a884f3",
                    "#4c3e24": "#313638", "#694f62": "#374e4a", "#547e64": "#374e4a"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 56, ""), ("base", 0, 1, 56, ""),
                      ("base", 0, 0, 0, "")],
             [280, 240, 280, 240]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [220, 260, 90, 200, 140, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(6)],
             [140, 160, 160, 180, 220, 800]),
        ],
    },
    "barquero_ahogado": {
        "size": 96,
        "ground_row": 90,
        "colors": FERRYMAN,
        "despeckle": True,
        "brightness": 1.25,
        # The lantern's soft halo is not part of the figure.
        "cut_halo": True,
        "base": {"file": "barquero_ahogado_base.jpeg", "scale": 0.058, "x": 6, "y_cut": 1400,
                 "shadow_band": (1330, 1400), "shadow_diff": 320},
        "sheets": {
            # Lantern to the chest, raised, flame burst, peak, lowered, upright, hit flinch.
            # Every lantern hangs close to the previous pose's pole: cut between them.
            "a": {"file": "barquero_ahogado_poses_attack.jpeg", "scale": 0.11,
                  "neutral": False, "shadow_band": (1000, 1070), "shadow_diff": 320,
                  "split": [(377,), (766,), (1262,), (1717,), (2090,), (2482,)],
                  "count": 7, "anchor": "mid"},
            # Struck, sagging, kneeling, the cloak sinking, two empty heaps with the pole.
            "d": {"file": "barquero_ahogado_poses_death.jpeg", "scale": 0.1,
                  "neutral": False, "shadow_band": (1000, 1110), "shadow_diff": 320,
                  "count": 6, "anchor": "mid"},
        },
        # Second appearance (zone 160): spectral violet flame, darker cloak, greyer bone.
        "variant": {"#4d9be6": "#905ea9", "#8fd3ff": "#a884f3", "#c7dcd0": "#eaaded",
                    "#374e4a": "#3e3546", "#547e64": "#625565", "#ab947a": "#7f708a"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 60, ""), ("base", 0, 1, 60, ""),
                      ("base", 0, 0, 0, "")],
             [260, 220, 260, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [220, 200, 120, 200, 140, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(6)],
             [140, 160, 160, 180, 220, 800]),
        ],
    },
    "moscardon_del_pantano": {
        "size": 64,
        "ground_row": 59,
        "colors": HORSEFLY,
        "glow": True,
        "despeckle": True,
        "brightness": 1.3,
        # A flier: its legs hang about 8 px above the ground row; no shadow is drawn.
        "base": {"file": "moscardon_del_pantano_base.jpeg", "width": 44, "x": 10,
                 "bottom": 51},
        "sheets": {
            # Wing-beat cycle; every pose has its legs on the same reference row.
            "i": {"file": "moscardon_del_pantano_poses_idle.jpeg", "scale": 0.06,
                  "neutral": False, "shadow_band": None, "anchor": "mid",
                  "poses": [(None, 984, -8)] * 4},
            # Pull back, charge, stab, pull back, hover, then the hit flinch.
            "a": {"file": "moscardon_del_pantano_poses_attack.jpeg", "scale": 0.085,
                  "neutral": False, "shadow_band": None, "anchor": "mid",
                  "poses": [(None, 870, -8)] * 6},
            # Struck and spiralling in the air, then three poses on the ground.
            "d": {"file": "moscardon_del_pantano_poses_death.jpeg", "scale": 0.075,
                  "neutral": False, "shadow_band": (1000, 1090), "shadow_diff": 320,
                  "count": 5, "anchor": "mid",
                  "poses": [(None, None, -18), (None, None, -8), (None, None, 0),
                            (None, None, 0), (None, None, 0)]},
        },
        "frames": [
            ("idle", [(f"i{i}", 0, 0, 0, "") for i in range(4)], [90, 70, 90, 70]),
            # The charge and the stab dart forward and down.
            ("attack", [("a0", 2, -2, 0, ""), ("a1", -4, 2, 0, ""), ("a2", -8, 5, 0, ""),
                        ("a3", -3, 2, 0, ""), ("a4", 0, 0, 0, "")], [180, 90, 140, 110, 130]),
            ("hit", [("a5", 0, 0, 0, ""), ("i1", 0, 0, 0, "")], [130, 170]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(5)], [120, 130, 130, 180, 700]),
        ],
    },
    "acechador_del_cieno": {
        "size": 64,
        "ground_row": 59,
        "colors": LURKER,
        "glow": True,
        "despeckle": True,
        "brightness": 1.2,
        "base": {"file": "acechador_del_cieno_base.jpeg", "scale": 0.031, "x": 3,
                 "shadow_band": (1250, 1420), "shadow_diff": 320},
        "sheets": {
            # Coil, lunge (jaws wide), bite shut, recover, stalk, then the hit flinch.
            "a": {"file": "acechador_del_cieno_poses_attack.jpeg", "scale": 0.1,
                  "neutral": False, "shadow_band": (740, 840), "shadow_diff": 320,
                  "anchor": "mid"},
            # Arched, rolling, belly up, slack, still.
            "d": {"file": "acechador_del_cieno_poses_death.jpeg", "scale": 0.075,
                  "neutral": False, "shadow_band": (780, 900), "shadow_diff": 320,
                  "count": 5, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 50, ""), ("base", 0, 1, 50, ""),
                      ("base", 0, 0, 0, "")],
             [240, 200, 240, 200]),
            # The lunge and the bite reach forward (left).
            ("attack", [("a0", 2, 0, 0, ""), ("a1", -6, 0, 0, ""), ("a2", -8, 0, 0, ""),
                        ("a3", -3, 0, 0, ""), ("a4", 0, 0, 0, "")], [200, 90, 140, 130, 140]),
            ("hit", [("a5", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [130, 170]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(5)], [120, 140, 150, 180, 700]),
        ],
    },
    "ahogado": {
        "size": 64,
        "ground_row": 59,
        "colors": DROWNED,
        "glow": True,
        "despeckle": True,
        "brightness": 1.3,
        # The reference's vignette reaches the mask below the feet: cut it at the soles.
        "base": {"file": "ahogado_base.jpeg", "scale": 0.0315, "x": 16, "y_cut": 1505,
                 "shadow_band": (1440, 1505), "shadow_diff": 200},
        "sheets": {
            # Arm back, lunge swipe, spit, follow-through, recovery, then the hit flinch.
            "a": {"file": "ahogado_poses_attack.jpeg", "scale": 0.061, "neutral": False,
                  "shadow_band": (1040, 1100), "shadow_diff": 200, "anchor": "mid"},
            # Spit, sagging, on hands and knees, slumped in a puddle, the empty puddle.
            "d": {"file": "ahogado_poses_death.jpeg", "scale": 0.061, "neutral": False,
                  "shadow_band": (1000, 1060), "shadow_diff": 200, "count": 5, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 40, ""), ("base", 0, 1, 40, ""),
                      ("base", 0, 0, 0, "")],
             [260, 220, 260, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(5)], [220, 100, 200, 140, 140]),
            ("hit", [("a5", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [130, 170]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(5)], [130, 150, 160, 200, 700]),
        ],
    },
    "lobo_ceniciento": {
        "size": 64,
        "ground_row": 59,
        "colors": FUR,
        "embers": True,
        "base": {"file": "lobo_ceniciento_base.jpeg", "width": 56, "x": 4, "y_cut": 1560},
        "sheets": {
            # first sheet: anticipation, lunge, snarl, rear-up, stagger, dead
            "a": {"file": "lobo_ceniciento_poses.jpeg", "scale": 0.11,
                  "shadow_band": (860, 945),
                  "poses": [(9, 905, 0), (1, 905, 0), (3, 905, 0), (14, 905, 1), (8, 905, 1),
                            (5, 934, 0)]},
            # second sheet (in-betweens): mid-leap, bite open, bite shut, flinch, buckling,
            # falling; its wolf is greyer, so its colours are matched to the base pose
            "b": {"file": "lobo_ceniciento_poses_b.jpeg", "scale": 0.115,
                  "shadow_band": (820, 900), "match_base": True,
                  "poses": [(1, 862, 0), (1, 862, 0), (2, 862, 0), (10, 862, 0), (8, 862, 0),
                            (4, 895, 0)]},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 46, ""),
                      ("base", 0, 1, 46, "flicker"), ("base", 0, 0, 0, "")],
             [220, 180, 220, 180]),
            ("attack", [("a0", 0, 0, 0, ""), ("b0", 0, 0, 0, ""), ("b1", 0, 0, 0, ""),
                        ("b2", 0, 0, 0, ""), ("base", 0, 0, 0, "")],
             [180, 110, 150, 130, 130]),
            ("hit", [("b3", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [130, 170]),
            ("death", [("a3", 0, 0, 0, ""), ("b4", 0, 0, 0, ""), ("b5", 0, 0, 0, ""),
                       ("a5", 0, 0, 0, ""), ("a5", 0, 0, 0, "dim")],
             [120, 140, 130, 160, 700]),
        ],
    },
    "legionario_caido": {
        "size": 64,
        "ground_row": 59,
        "colors": BONE_STEEL,
        "brightness": 1.45,
        "contrast": 1.25,
        "despeckle": True,
        "base": {"file": "legionario_caido_base.jpeg", "scale": 0.0258, "x": 10,
                 "shadow_band": (1790, 1960), "shadow_diff": 220,
                 # The warm light turns the helmet bone-coloured: repaint dome, brow band and
                 # nasal guard in steel so the head does not read as a bald skull.
                 "patch": [(33, 13, "#625565"), (34, 13, "#625565"), (35, 13, "#313638"),
                           (32, 14, "#625565"), (33, 14, "#7f708a"), (34, 14, "#625565"),
                           (35, 14, "#313638"), (36, 14, "#313638"),
                           (31, 15, "#625565"), (32, 15, "#7f708a"), (33, 15, "#625565"),
                           (34, 15, "#625565"), (35, 15, "#313638"), (36, 15, "#313638"),
                           (31, 16, "#7f708a"), (32, 16, "#625565"), (33, 16, "#3e3546"),
                           (34, 16, "#625565"), (35, 16, "#3e3546"), (36, 16, "#313638"),
                           (37, 16, "#313638"), (32, 17, "#3e3546")]},
        "sheets": {
            "a": {"file": "legionario_caido_poses_attack.jpeg", "scale": 0.072, "neutral": False,
                  "shadow_band": (1010, 1080), "anchor": "foot_right"},
            # Loose spears and skulls join their pose; the spears lie a little below the feet.
            "d": {"file": "legionario_caido_poses_death.jpeg", "scale": 0.072, "neutral": False,
                  "shadow_band": (1015, 1080), "count": 5, "anchor": "mid",
                  "poses": [(None, 1052, 0)] * 5},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 40, ""), ("base", 0, 1, 40, ""),
                      ("base", 0, 0, 0, "")],
             [240, 200, 240, 200]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(5)], [200, 80, 160, 110, 120]),
            ("hit", [("a5", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [130, 170]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(5)], [120, 140, 130, 160, 700]),
        ],
    },
    "necrofago": {
        "size": 64,
        "ground_row": 59,
        "colors": GHOUL,
        "embers": True,
        "eye": True,
        "despeckle": True,
        "base": {"file": "necrofago_base.jpeg", "width": 42, "x": 16,
                 "shadow_band": (1700, 1880), "shadow_diff": 220,
                 # The ember eye is too small to survive the downscale: repaint it.
                 "patch": [(18, 32, "#f9c22b"), (18, 33, "#fb6b1d")]},
        "sheets": {
            "a": {"file": "necrofago_poses_attack.jpeg", "scale": 0.084, "neutral": False,
                  "shadow_band": (960, 1030), "anchor": "foot_right",
                  "poses": [(None, 997, 0)] * 6},
            "d": {"file": "necrofago_poses_death.jpeg", "scale": 0.084, "neutral": False,
                  # Lying poses are wider than the canvas allows when anchored by the feet:
                  # place them by hand so the body falls forward (left) and stays inside.
                  "shadow_band": (950, 1040),
                  "poses": [(16, None, 0), (13, None, 0), (10, None, 0), (8, None, 0),
                            (10, None, 0)]},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 34, ""), ("base", 0, 1, 34, ""),
                      ("base", 0, 0, 0, "")],
             [240, 200, 240, 200]),
            # The two airborne poses have no feet to anchor: nudge them forward (left).
            ("attack", [("a0", 0, 0, 0, ""), ("a1", -3, 0, 0, ""), ("a2", -4, 0, 0, ""),
                        ("a3", 0, 0, 0, ""), ("a4", 0, 0, 0, "")], [200, 90, 110, 150, 140]),
            ("hit", [("a5", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [130, 170]),
            ("death", [("d0", 0, 0, 0, ""), ("d1", 0, 0, 0, ""), ("d2", 0, 0, 0, ""),
                       ("d3", 0, 0, 0, ""), ("d4", 0, 0, 0, "dim")], [120, 130, 130, 180, 700]),
        ],
    },
    "cuervo_de_batalla": {
        "size": 64,
        "ground_row": 59,
        "colors": CROW,
        "embers": True,
        "eye": True,
        "despeckle": True,
        "brightness": 1.8,
        # A flier: the base hovers with its eye on row 26 (bottom = lowest wing tip), and the
        # sheet poses line up on the eye column ("eye" anchor) and a reference eye line.
        "base": {"file": "cuervo_de_batalla_base.jpeg", "scale": 0.0219, "x": 10,
                 "bottom": 52},
        "sheets": {
            "i": {"file": "cuervo_de_batalla_poses_idle.jpeg", "scale": 0.055, "neutral": False,
                  "shadow_band": None, "anchor": "eye", "poses": [(None, 628, -33)] * 4},
            "a": {"file": "cuervo_de_batalla_poses_attack.jpeg", "scale": 0.077,
                  "neutral": False, "shadow_band": None, "anchor": "eye",
                  "poses": [(None, 632, -33)] * 6},
            # Struck and falling in the air, then three poses on the ground.
            "d": {"file": "cuervo_de_batalla_poses_death.jpeg", "scale": 0.065, "neutral": False,
                  "shadow_band": (1030, 1130), "anchor": "eye", "count": 5,
                  "poses": [(None, 425, -33), (None, 851, -19), (None, 1045, 0), (None, 1085, 0),
                            (None, 1050, 0)]},
        },
        "frames": [
            ("idle", [(f"i{i}", 0, 0, 0, "") for i in range(4)], [110, 90, 110, 90]),
            # Dive and strike drop towards the ground, the pull-up climbs back.
            ("attack", [("a0", 0, -2, 0, ""), ("a1", -2, 6, 0, ""), ("a2", -4, 12, 0, ""),
                        ("a3", -2, 5, 0, ""), ("a4", 0, 0, 0, "")], [180, 90, 140, 110, 130]),
            ("hit", [("a5", 0, 0, 0, ""), ("i1", 0, 0, 0, "")], [130, 170]),
            ("death", [("d0", 0, 0, 0, ""), ("d1", 0, 0, 0, ""), ("d2", 0, 0, 0, ""),
                       ("d3", 0, 0, 0, ""), ("d4", 0, 0, 0, "dim")], [120, 130, 130, 180, 700]),
        ],
    },
    "centurion_hueco": {
        "size": 96,
        "ground_row": 90,
        "colors": CENTURION,
        "embers": True,
        # Crimson crest and shield paint must not turn into ember orange.
        "strict_embers": True,
        # The joint glow is dim and small: catch it from a lower red and grow it on every
        # pose, the base included, so the hollow armour reads.
        "eye_base": True,
        "eye_size": 1.1,
        "eye_low": 140,
        "eye_core": 0.5,
        "glow_halo": True,
        "brightness": 1.6,
        "eye": True,
        "despeckle": True,
        "base": {"file": "centurion_hueco_base.jpeg", "scale": 0.039, "x": 30,
                 "shadow_band": (1880, 1960), "shadow_diff": 220,
                 # Flanges on the mace head so it does not read as a spear tip.
                 "patch": [(75, 22, "#7f708a"), (76, 26, "#625565"), (75, 26, "#625565"),
                           (69, 25, "#7f708a"), (68, 26, "#625565")]},
        "sheets": {
            "a": {"file": "centurion_hueco_poses_attack.jpeg", "scale": 0.117,
                  "neutral": False, "shadow_band": (960, 1010), "anchor": "foot_right"},
            # Loose pieces (crest, mace) join their pose; the heaps are placed by their middle.
            # Only the brightest sparks of the death sheet glow, so the flare does not turn
            # into a scatter of orange blocks.
            "d": {"file": "centurion_hueco_poses_death.jpeg", "scale": 0.095, "neutral": False,
                  "shadow_band": (1010, 1060), "count": 6, "anchor": "mid",
                  "eye_size": 0.8, "eye_low": 190},
        },
        # Second appearance (zone 60): live fire, almost white; the steel one step darker;
        # the crimson crest and shield paint turn dark purple.
        "variant": {"#fb6b1d": "#f9c22b", "#f9c22b": "#fbff86", "#9e4539": "#fb6b1d",
                    "#9babb2": "#7f708a", "#7f708a": "#625565", "#ae2334": "#6b3e75",
                    "#7a3045": "#45293f", "#6e2727": "#45293f"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 52, ""), ("base", 0, 1, 52, ""),
                      ("base", 0, 0, 0, "")],
             [260, 220, 260, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [220, 120, 160, 90, 140, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [("d0", 0, 0, 0, ""), ("d1", 0, 0, 0, ""), ("d2", 0, 0, 0, ""),
                       ("d3", 0, 0, 0, ""), ("d4", 0, 0, 0, "dim"), ("d5", 0, 0, 0, "dim")],
             [140, 160, 150, 150, 220, 800]),
        ],
    },
    "matriarca_de_la_manada": {
        "size": 96,
        "ground_row": 90,
        "colors": MATRIARCH,
        "embers": True,
        # Brown rim light on the fur must not turn into ember orange.
        "strict_embers": True,
        # The ember cracks are thin: grow them on every pose, the base included.
        "eye_base": True,
        "eye_size": 0.8,
        "eye_low": 200,
        "eye_core": 0.5,
        "glow_halo": True,
        "brightness": 1.5,
        "eye": True,
        "despeckle": True,
        "base": {"file": "matriarca_de_la_manada_base.jpeg", "scale": 0.047, "x": 6,
                 "shadow_band": (450, 1720), "shadow_diff": 120,
                 # Fewer cracks on the face so the head reads; the eye keeps its glow.
                 "calm": ((6, 34, 27, 62), [(16, 44), (17, 44), (18, 44), (16, 45), (17, 45),
                                            (18, 45)]),
                 # A 2x2 eye with a hot core on a dark socket, and ivory fangs in the open
                 # jaw, so the face reads at native scale.
                 "patch": [(16, 43, "#2e222f"), (17, 43, "#2e222f"), (15, 44, "#2e222f"),
                           (15, 45, "#2e222f"), (16, 46, "#2e222f"), (17, 46, "#2e222f"),
                           (16, 44, "#f9c22b"), (17, 44, "#f9c22b"), (16, 45, "#f9c22b"),
                           (17, 45, "#f9c22b"), (18, 44, "#fb6b1d"), (18, 45, "#fb6b1d"),
                           (8, 54, "#c7dcd0"), (8, 55, "#c7dcd0"), (12, 54, "#c7dcd0"),
                           (12, 55, "#c7dcd0"), (10, 56, "#c7dcd0")]},
        "sheets": {
            # Howl, howl peak, crouch, leap, bite, recover, then a rear-up flinch (hit).
            "a": {"file": "matriarca_de_la_manada_poses_attack.jpeg", "scale": 0.2,
                  "shadow_band": (300, 900),
                  "anchor": "foot_right",
                  # Leap, bite and recover reach past the canvas when anchored by the hind
                  # foot: place them by hand.
                  "poses": [(None, None, 0)] * 3 + [(3, 855, 0), (4, None, 0), (8, None, 0),
                                                    (None, None, 0)]},
            # Rearing in pain, stagger, collapse, crumbling, two ash heaps.
            "d": {"file": "matriarca_de_la_manada_poses_death.jpeg", "scale": 0.155,
                  "shadow_band": (300, 960),
                  "count": 6, "anchor": "mid"},
        },
        # Second appearance (zone 70): every ember step one brighter, almost white at the
        # core and yellow at the crack edges; the fur one step darker.
        "variant": {"#6e2727": "#9e4539", "#9e4539": "#cd683d", "#cd683d": "#fb6b1d",
                    "#fb6b1d": "#f9c22b", "#f9c22b": "#fbff86", "#625565": "#3e3546"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 50, ""), ("base", 0, 1, 50, "flicker"),
                      ("base", 0, 0, 0, "")],
             [240, 200, 240, 200]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [200, 260, 140, 90, 130, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [("d0", 0, 0, 0, ""), ("d1", 0, 0, 0, ""), ("d2", 0, 0, 0, ""),
                       ("d3", 0, 0, 0, "dim"), ("d4", 0, 0, 0, "dim"), ("d5", 0, 0, 0, "dim")],
             [140, 150, 160, 180, 220, 800]),
        ],
    },
    "abominacion_de_carrona": {
        "size": 96,
        "ground_row": 90,
        "colors": CARRION,
        "despeckle": True,
        "brightness": 1.3,
        # Pale flesh is close to the background grey: close the small holes it leaves in the
        # mask, but keep the gaps between the legs open.
        "base": {"file": "abominacion_de_carrona_base.jpeg", "scale": 0.042, "x": 12,
                 "shadow_band": (1690, 1900), "shadow_diff": 200, "fill": True,
                 "fill_max": 150},
        "sheets": {
            # Wind-up, fists high, slam, impact, recover x2, then the hit flinch.
            "a": {"file": "abominacion_de_carrona_poses_attack.jpeg", "scale": 0.165,
                  "neutral": False, "shadow_band": (860, 960), "shadow_diff": 200,
                  "fill": True, "fill_max": 60, "anchor": "foot_right",
                  # The slam and the impact lunge forward: place them by hand so the fists
                  # land in front of the base pose and stay inside the canvas.
                  "poses": [(None, None, 0)] * 2 + [(1, None, 0), (7, None, 0)]
                           + [(None, None, 0)] * 3},
            # Struck, collapsing, splitting at the seams, three heaps of bodies.
            "d": {"file": "abominacion_de_carrona_poses_death.jpeg", "scale": 0.165,
                  "neutral": False, "shadow_band": (860, 960), "shadow_diff": 200,
                  "fill": True, "fill_max": 60, "count": 6, "anchor": "mid"},
        },
        # Second appearance (zone 80): brighter bile, and the flesh turns a sickly green.
        "variant": {"#676633": "#a2a947", "#a2a947": "#d5e04b", "#d5e04b": "#fbff86",
                    "#ab947a": "#b2ba90", "#966c6c": "#92a984"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 50, ""), ("base", 0, 1, 50, ""),
                      ("base", 0, 0, 0, "")],
             [280, 240, 280, 240]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [220, 260, 90, 200, 140, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(6)],
             [140, 160, 160, 180, 220, 800]),
        ],
    },
    "portaestandarte_maldito": {
        "size": 96,
        "ground_row": 90,
        "colors": BEARER,
        "despeckle": True,
        # The robe is near-black in the reference: lift it so its folds and chains read.
        "brightness": 1.4,
        "base": {"file": "portaestandarte_maldito_base.jpeg", "scale": 0.044, "x": 30,
                 "shadow_band": (1880, 2000), "shadow_diff": 200},
        "sheets": {
            # Lift, banner high, swing, slam, pull back, upright, then the hit flinch. The
            # swing's banner flies over the slam's fallen banner: cut between them in steps.
            "a": {"file": "portaestandarte_maldito_poses_attack.jpeg", "scale": 0.098,
                  "shadow_band": (1080, 1180), "split": [([(0, 1300), (700, 1222)],)],
                  "count": 7, "anchor": "foot_right"},
            # Struck, buckling, kneeling, three heaps with the fallen banner.
            "d": {"file": "portaestandarte_maldito_poses_death.jpeg", "scale": 0.088,
                  "shadow_band": (1080, 1260), "count": 6, "anchor": "mid"},
        },
        # Second appearance (zone 90): the fire almost white; the robe one step darker;
        # the crimson banner turns violet-black.
        "variant": {"#6b3e75": "#905ea9", "#905ea9": "#a884f3", "#a884f3": "#eaaded",
                    "#625565": "#3e3546", "#45293f": "#2e222f", "#6e2727": "#45293f",
                    "#7a3045": "#6b3e75"},
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 50, ""), ("base", 0, 1, 50, ""),
                      ("base", 0, 0, 0, "")],
             [260, 220, 260, 220]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)],
             [200, 260, 90, 200, 140, 160]),
            ("hit", [("a6", 0, 0, 0, ""), ("base", 0, 0, 0, "")], [140, 180]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(6)],
             [140, 160, 180, 200, 240, 800]),
        ],
    },
    "guerrero": {
        "size": 80,
        "height": 80,
        "ground_row": 75,
        "colors": STEEL_CRIMSON,
        "despeckle": True,
        "brightness": 1.6,
        "contrast": 1.15,
        "base": {"file": "guerrero_base.jpeg", "scale": 0.027, "x": 14},
        "sheets": {
            "a": {"file": "guerrero_poses_attack.jpeg", "scale": 0.071, "neutral": False,
                  "shadow_band": (1010, 1080), "split": [(1990, (1990, 700, 2320, 890, 13))]},
            "c": {"file": "guerrero_poses_click.jpeg", "scale": 0.071, "neutral": False,
                  "shadow_band": (1000, 1070)},
            "h": {"file": "guerrero_poses_hit_block.jpeg", "scale": 0.104, "neutral": False,
                  "shadow_band": (1265, 1330)},
            "d": {"file": "guerrero_poses_death.jpeg", "scale": 0.06, "neutral": False,
                  "shadow_band": (1035, 1100), "count": 6,
                  # The last pose's shield lies on the ground in front of the feet line.
                  "poses": [(None, None, 0)] * 5 + [(None, 1062, 0)]},
            "w": {"file": "guerrero_poses_walk.jpeg", "scale": 0.06, "neutral": False,
                  "shadow_band": (1085, 1150), "anchor": "mid"},
            "v": {"file": "guerrero_poses_victory.jpeg", "scale": 0.068, "neutral": False,
                  "shadow_band": (1460, 1530), "count": 4, "anchor": "mid"},
        },
        "frames": [
            ("idle", [("base", 0, 0, 0, ""), ("base", 0, 1, 56, ""), ("base", 0, 1, 56, ""),
                      ("base", 0, 0, 0, "")],
             [220, 180, 220, 180]),
            ("attack", [(f"a{i}", 0, 0, 0, "") for i in range(6)], [100, 180, 60, 100, 110, 120]),
            ("click", [(f"c{i}", 0, 0, 0, "") for i in range(6)], [120, 150, 60, 220, 100, 120]),
            ("hit", [("h0", 0, 0, 0, ""), ("h1", 0, 0, 0, "")], [130, 170]),
            ("death", [(f"d{i}", 0, 0, 0, "") for i in range(6)], [120, 140, 120, 160, 220, 700]),
            ("walk", [(f"w{i}", 0, 0, 0, "") for i in range(8)], [110] * 8),
            ("block", [("h2", 0, 0, 0, ""), ("h3", 0, 0, 0, ""), ("h4", 0, 0, 0, "")],
             [120, 220, 140]),
            ("victory", [(f"v{i}", 0, 0, 0, "") for i in range(4)], [140, 160, 260, 400]),
        ],
    },
}


def _rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)


def _lab(c):
    c = c / 255
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722],
                  [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.9505, 1, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]),
                     200 * (f[..., 1] - f[..., 2])], -1)


def _mask(a, shadow_band=None, neutral=True, shadow_diff=90):
    """Figure mask: far from the background grey; on a pose sheet, minus grey cast shadows.

    neutral=False keeps grey pixels (steel armour) and only drops shadows inside the band.
    """
    bg = np.median(np.concatenate([a[:20].reshape(-1, 3), a[:, :20].reshape(-1, 3)]), 0)
    diff = np.abs(a - bg).sum(2)
    warm = a[..., 0] - a[..., 2]
    if not shadow_band:
        m = diff > 22
        img = Image.fromarray((m * 255).astype("uint8"))
        img = img.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))
        return np.asarray(img) > 0
    if neutral:
        m = (diff > 24) & ~((np.abs(warm) < 8) & (diff < 60))
    else:
        m = diff > 22
    band = np.zeros(m.shape, bool)
    band[shadow_band[0]:shadow_band[1]] = True
    if neutral:
        m &= ~(band & (warm < 6) & (a.mean(2) > 72))
    else:
        m &= ~(band & (np.abs(warm) < 10) & (a.mean(2) < bg.mean()) & (diff < shadow_diff))
    img = Image.fromarray((m * 255).astype("uint8"))
    img = img.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(7 if neutral else 5))
    return np.asarray(img) > 0


def _cut_halo(a, m, limit=170):
    """Drop a light's soft halo from a mask: cool pixels a little brighter than the background.

    Bone and wood are warm and the lamp itself is far brighter, so both stay. limit is how far
    from the background grey a pixel may be and still count as halo.
    """
    bg = np.median(np.concatenate([a[:20].reshape(-1, 3), a[:, :20].reshape(-1, 3)]), 0)
    diff = np.abs(a - bg).sum(2)
    halo = (a[..., 2] > a[..., 0] + 4) & (a.mean(2) > bg.mean() - 4) & (diff < limit)
    img = Image.fromarray(np.uint8((m & ~halo) * 255))
    return np.asarray(img.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))) > 0


def _fill_mask_holes(m, q=4, max_cells=None):
    """Close background-grey holes enclosed by the figure (grey steel), on a 1/q grid.

    With max_cells, only holes up to that many grid cells close: specks in pale flesh fill,
    the gaps between legs stay open.
    """
    small = m[::q, ::q]
    filled = _fill_holes(small) & ~small
    if max_cells:
        filled &= ~_large_parts(filled, max_cells)
    return m | np.kron(filled, np.ones((q, q), bool))[:m.shape[0], :m.shape[1]]


def _large_parts(m, max_cells):
    """Cells of m that belong to 4-connected parts bigger than max_cells."""
    h, w = m.shape
    seen = np.zeros(m.shape, bool)
    out = np.zeros(m.shape, bool)
    for y, x in zip(*np.nonzero(m)):
        if seen[y, x]:
            continue
        seen[y, x] = True
        todo, cells = deque([(y, x)]), []
        while todo:
            cy, cx = todo.popleft()
            cells.append((cy, cx))
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < h and 0 <= nx < w and m[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    todo.append((ny, nx))
        if len(cells) > max_cells:
            for cy, cx in cells:
                out[cy, cx] = True
    return out


def _components(m, q=4, min_cells=400):
    """Connected figures of a mask (on a 1/q grid), left to right, as full-size masks."""
    sm = m[::q, ::q]
    h, w = sm.shape
    lab = np.zeros(sm.shape, int)
    found = []
    for y in range(h):
        for x in range(w):
            if not sm[y, x] or lab[y, x]:
                continue
            n = len(found) + 1
            lab[y, x] = n
            todo, cells = deque([(y, x)]), []
            while todo:
                cy, cx = todo.popleft()
                cells.append((cy, cx))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and sm[ny, nx] and not lab[ny, nx]:
                            lab[ny, nx] = n
                            todo.append((ny, nx))
            found.append((min(c[1] for c in cells), n, len(cells)))
    out, small = [], []
    for _, n, cells in sorted(found):
        full = np.kron(lab == n, np.ones((q, q), bool))[:m.shape[0], :m.shape[1]] & m
        if cells >= min_cells:
            out.append(full)
        elif cells >= min_cells // 8:
            small.append(full)
    # Loose pieces (a raised blade cut off by the mask) join the figure they overlap most.
    for piece in small:
        px = piece.any(0)
        overlap = [(px & f.any(0)).sum() for f in out]
        if out and max(overlap) > 0:
            out[int(np.argmax(overlap))] |= piece
    return out


def _merge_smallest(figures):
    """Join the smallest figure to the one whose columns it overlaps most (or the nearest)."""
    i = int(np.argmin([f.sum() for f in figures]))
    piece = figures.pop(i)
    cols = np.where(piece.any(0))[0]
    centre = cols.mean()

    def score(f):
        fc = np.where(f.any(0))[0]
        return (np.isin(cols, fc).sum(), -abs(fc.mean() - centre))

    j = max(range(len(figures)), key=lambda k: score(figures[k]))
    figures[j] = figures[j] | piece
    return figures


def _split(figures, x, thin=None):
    """Split the figure spanning source column x into a left and a right figure.

    x may also be a list of (first row, column) steps, top to bottom, for a stepped cut (a
    banner flying over the next pose). thin=(x0, y0, x1, y1, k): pixels of the right part
    inside that box that vanish under a k-pixel opening (a thin blade reaching across) go to
    the left figure.
    """
    steps = x if isinstance(x, list) else [(0, x)]
    out = []
    for f in figures:
        xs = np.where(f.any(0))[0]
        if not any(xs.min() < c < xs.max() for _, c in steps):
            out.append(f)
            continue
        left, right = f.copy(), f.copy()
        for k, (y0, c) in enumerate(steps):
            y1 = steps[k + 1][0] if k + 1 < len(steps) else f.shape[0]
            left[y0:y1, c:] = False
            right[y0:y1, :c] = False
        if thin:
            x0, y0, x1, y1, k = thin
            box = np.zeros(f.shape, bool)
            box[y0:y1, x0:x1] = True
            img = Image.fromarray(np.uint8(right * 255))
            opened = np.asarray(img.filter(ImageFilter.MinFilter(k))
                                .filter(ImageFilter.MaxFilter(k))) > 0
            blade = right & ~opened & box
            left |= blade
            right &= ~blade
        out += [left, right]
    return out


def _split_warm(figures, a, col, box, warm=22):
    """Split the figure spanning column col where a warm prop (a bone club) lies over the next
    figure's foot: above the box the cut is at col (or a list of (first row, column) steps);
    inside box (x0, y0, x1, y1) warm pixels go to the right figure and the rest to the left.
    """
    x0, y0, x1, y1 = box
    hot = (a[..., 0] - a[..., 2]) > warm
    steps = col if isinstance(col, list) else [(0, col)]
    out = []
    for f in figures:
        xs = np.where(f.any(0))[0]
        if not xs.min() < steps[-1][1] < xs.max():
            out.append(f)
            continue
        left, right = f.copy(), f.copy()
        for k, (r0, c) in enumerate(steps):
            r1 = steps[k + 1][0] if k + 1 < len(steps) else y0
            left[r0:r1, c:] = False
            right[r0:r1, :c] = False
        left[y0:, x0:] = False
        right[y0:, :x0] = False
        inbox = np.zeros(f.shape, bool)
        inbox[y0:y1, x0:x1] = True
        move = right & inbox & ~hot
        left |= move
        right &= ~move
        out += [left, right]
    return out


def _boost_eye(img, raw, scale, strict=False, size=0.7, low=180, core=0.0):
    """Grow glowing orange eye pixels to about one sprite pixel so they survive the downscale.

    raw is the untoned source as an int array; the glow is painted in the ember colour, which
    the ember snap then keeps.
    """
    eye = (raw[..., 0] > low) & (raw[..., 0] - raw[..., 2] > 100) & (raw[..., 1] < 170)
    if strict:
        # Only fiery orange: crimson paint and horsehair have far more blue for their green.
        eye &= raw[..., 2] < 0.6 * raw[..., 1]
    k = max(3, round(size / scale)) | 1
    grown = np.asarray(Image.fromarray(np.uint8(eye * 255)).filter(ImageFilter.MaxFilter(k))) > 0
    out = np.asarray(img).copy()
    out[grown] = _rgb(EMBER).astype("uint8")
    if core:
        # A hot yellow centre inside the orange, so the glow has a falloff.
        kc = max(3, round(core / scale)) | 1
        hot = np.asarray(Image.fromarray(np.uint8(eye * 255)).filter(ImageFilter.MaxFilter(kc)))
        out[hot > 0] = _rgb(EMBER_HOT).astype("uint8")
    return Image.fromarray(out)


def _eye_col(raw, mask, x, scale):
    """Canvas column of a figure's glowing eye when its crop is placed at x (None if unlit)."""
    eye = (raw[..., 0] > 180) & (raw[..., 0] - raw[..., 2] > 100) & (raw[..., 1] < 170) & mask
    cols = np.where(eye.any(0))[0]
    if not len(cols):
        return None
    return x + (np.where(eye)[1].mean() - np.where(mask.any(0))[0].min()) * scale


def _stats(img, mask):
    """Per-channel mean and standard deviation of the figure's pixels."""
    px = np.asarray(img).astype(float)[mask]
    return px.mean(0), px.std(0)


def _downscale(img, mask, scale=None, width=None, match=None):
    """Crop to the mask, downscale; returns (rgb, alpha, top y of the crop, scale).

    With match=(mean, std), the figure's colours are first shifted to those statistics.
    """
    ys, xs = np.where(mask)
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    s = scale if scale else width / (x1 - x0)
    w, h = round((x1 - x0) * s), round((y1 - y0) * s)
    rgb = np.asarray(img.crop((x0, y0, x1, y1))).astype(float)
    mk = mask[y0:y1, x0:x1].astype(float)
    if match is not None:
        mean, std = _stats(img, mask)
        rgb = np.clip((rgb - mean) / np.maximum(std, 1) * match[1] + match[0], 0, 255)
    pre = Image.fromarray(np.uint8(np.clip(rgb * mk[..., None], 0, 255)))
    small = np.asarray(pre.resize((w, h), Image.LANCZOS)).astype(float)
    mk_img = Image.fromarray(np.uint8(mk * 255))
    cov = np.asarray(mk_img.resize((w, h), Image.BOX)).astype(float) / 255
    cov_l = np.asarray(mk_img.resize((w, h), Image.LANCZOS)).astype(float) / 255
    col = np.floor(np.clip(small / np.maximum(cov_l, 0.2)[..., None], 0, 255))
    return col, cov > 0.42, y0, s


def _fill_holes(alpha):
    """Close transparent pixels enclosed by the figure (not reachable from the border)."""
    h, w = alpha.shape
    seen = np.zeros(alpha.shape, bool)
    todo = deque((y, x) for y in range(h) for x in range(w)
                 if (y in (0, h - 1) or x in (0, w - 1)) and not alpha[y, x])
    for y, x in todo:
        seen[y, x] = True
    while todo:
        y, x = todo.popleft()
        for ny, nx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
            if 0 <= ny < h and 0 <= nx < w and not alpha[ny, nx] and not seen[ny, nx]:
                seen[ny, nx] = True
                todo.append((ny, nx))
    return alpha | ~seen


def _palette(colors):
    if colors == "all":
        return ["#" + ln.strip().lower() for ln in PALETTE.read_text().split() if ln.strip()]
    return colors


def _snap(col, alpha, colors, embers, strict=False, glow=False):
    """Nearest palette colour per pixel (CIELAB); embers restored from warm pixels if asked,
    and with glow, the turquoise glow from cyan pixels."""
    alpha = _fill_holes(alpha)
    hexes = _palette(colors)
    pal = _lab(np.array([_rgb(h) for h in hexes]))
    lab = _lab(col)
    h, w = alpha.shape
    grid = [["."] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            if not alpha[y, x]:
                continue
            r, g, b = col[y, x]
            if embers and strict and b >= 0.6 * g:
                grid[y][x] = hexes[int(((pal - lab[y, x]) ** 2).sum(1).argmin())]
            elif embers and r > g + 60 and r > 170:
                grid[y][x] = EMBER
            elif embers and r > 150 and g > 120 and b < 70:
                grid[y][x] = EMBER_HOT
            elif glow and g > 200 and b > 190 and min(g, b) > r + 45:
                grid[y][x] = GLOW_HOT
            elif glow and g > 140 and b > 110 and min(g, b) > r + 55:
                grid[y][x] = GLOW
            else:
                grid[y][x] = hexes[int(((pal - lab[y, x]) ** 2).sum(1).argmin())]
    return grid


def _place(grid, size, x, bottom):
    """Put a figure grid on an empty canvas with its left edge at x and last row at bottom.

    size is the canvas (width, height).
    """
    width, height = size
    out = [["."] * width for _ in range(height)]
    top = bottom + 1 - len(grid)
    for j, row in enumerate(grid):
        for i, c in enumerate(row):
            if c != "." and 0 <= top + j < height and 0 <= x + i < width:
                out[top + j][x + i] = c
    return out


def _foot(grid, ground, right=False):
    """Back foot column in the three rows above the ground: leftmost pixel for a figure facing
    right, rightmost (right=True) for one facing left."""
    cols = [x for y in range(ground - 2, ground + 1) for x, c in enumerate(grid[y]) if c != "."]
    if not cols:
        return None
    return max(cols) if right else min(cols)


def _mid(grid):
    """Mean opaque column of a placed figure."""
    cols = [x for row in grid for x, c in enumerate(row) if c != "."]
    return sum(cols) / len(cols)


def _right(grid):
    """Rightmost opaque column of a placed figure."""
    return max(x for row in grid for x, c in enumerate(row) if c != ".")


def _calm(grid, box, keep=()):
    """Dim the embers inside box (x0, y0, x1, y1, inclusive) one step, except the keep pixels.

    Hot cracks turn dim ember, ember turns dried blood, dim ember turns fur: the area keeps a
    few warm cracks without reading as fire.
    """
    step = {EMBER_HOT: EMBER_DIM, EMBER: "#6e2727", "#cd683d": "#694f62", EMBER_DIM: "#45293f"}
    x0, y0, x1, y1 = box
    out = [row[:] for row in grid]
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x, y) not in keep and out[y][x] in step:
                out[y][x] = step[out[y][x]]
    return out


def _halo(grid, colour=EMBER_DIM):
    """Ring every ember pixel with a dim ember on its dark 4-neighbours: light spilling out."""
    dark = {"#2e222f", "#3e3546", "#45293f"}
    h, w = len(grid), len(grid[0])
    out = [row[:] for row in grid]
    for y in range(h):
        for x in range(w):
            if grid[y][x] not in (EMBER, EMBER_HOT):
                continue
            for ny, nx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= ny < h and 0 <= nx < w and grid[ny][nx] in dark:
                    out[ny][nx] = colour
    return out


def _despeckle(grid):
    """Drop opaque pixels with no opaque neighbour (8-way): noise at 1x."""
    h, w = len(grid), len(grid[0])

    def alone(y, x):
        return all(grid[ny][nx] == "." for ny in range(max(0, y - 1), min(h, y + 2))
                   for nx in range(max(0, x - 1), min(w, x + 2)) if (ny, nx) != (y, x))

    return [["." if c != "." and alone(y, x) else c for x, c in enumerate(row)]
            for y, row in enumerate(grid)]


def _frame(g, dx, dy, breathe, embers):
    height, width = len(g), len(g[0])
    out = [["."] * width for _ in range(height)]
    for y in range(height):
        for x in range(width):
            c = g[y][x]
            if c == ".":
                continue
            ny = y + dy if (not breathe or y < breathe) else y
            if 0 <= ny < height and 0 <= x + dx < width:
                out[ny][x + dx] = c
    if breathe and dy > 0:
        for x in range(width):
            if g[breathe - 1][x] != "." and out[breathe][x] == ".":
                out[breathe][x] = g[breathe - 1][x]
    swap = {"flicker": {EMBER: EMBER_HOT, EMBER_DIM: EMBER},
            "dim": {EMBER: EMBER_DIM, EMBER_HOT: EMBER}}.get(embers, {})
    return [[swap.get(c, c) for c in row] for row in out]


def build(name):
    """All frames of an asset as colour grids, plus the tag table."""
    cfg = ASSETS[name]
    size, ground = (cfg["size"], cfg.get("height", cfg["size"])), cfg["ground_row"]

    def snap(col, alpha):
        return _snap(col, alpha, cfg["colors"], cfg.get("embers", False),
                     cfg.get("strict_embers", False), cfg.get("glow", False))

    def tone(img):
        img = ImageEnhance.Brightness(img).enhance(cfg.get("brightness", 1.0))
        return ImageEnhance.Contrast(img).enhance(cfg.get("contrast", 1.25))

    base_cfg = cfg["base"]
    img = Image.open(REF / name / base_cfg["file"]).convert("RGB")
    a = np.asarray(img).astype(int)
    band = base_cfg.get("shadow_band")
    m = _mask(a, band, False, base_cfg.get("shadow_diff", 90)) if band else _mask(a)
    if base_cfg.get("fill"):
        m = _fill_mask_holes(m, max_cells=base_cfg.get("fill_max"))
    if cfg.get("cut_halo"):
        m = _cut_halo(a, m)
    m[base_cfg.get("y_cut", len(m)):] = False
    base_img = tone(img)
    if cfg.get("eye_base"):
        # Small glows on the base pose too, grown so they survive the downscale.
        base_img = _boost_eye(base_img, a, base_cfg["scale"], cfg.get("strict_embers", False),
                              cfg.get("eye_size", 0.7), cfg.get("eye_low", 180),
                              cfg.get("eye_core", 0.0))
    base_stats = _stats(base_img, m)
    col, alpha, _, _ = _downscale(base_img, m, width=base_cfg.get("width"),
                                  scale=base_cfg.get("scale"))
    poses = {"base": _place(snap(col, alpha), size, base_cfg["x"],
                            base_cfg.get("bottom", ground))}
    base_eye = _eye_col(a, m, base_cfg["x"], col.shape[1] / np.ptp(np.where(m.any(0))[0]))
    # Hand touch-ups on the base pose: rows of (x, y, colour) painted over the quantization.
    for x, y, c in base_cfg.get("patch", []):
        poses["base"][y][x] = c
    base_mid = _mid(poses["base"])
    for key, sheet in cfg.get("sheets", {}).items():
        img = Image.open(REF / name / sheet["file"]).convert("RGB")
        a = np.asarray(img).astype(int)
        sm = _mask(a, sheet.get("shadow_band"), sheet.get("neutral", True),
                   sheet.get("shadow_diff", 90))
        if sheet.get("fill"):
            sm = _fill_mask_holes(sm, max_cells=sheet.get("fill_max"))
        halo = sheet.get("cut_halo", cfg.get("cut_halo"))
        if halo:
            sm = _cut_halo(a, sm, 170 if halo is True else halo)
        figures = _components(sm)
        for cut in sheet.get("split", []):
            figures = _split(figures, *cut)
        for col, box in sheet.get("split_warm", []):
            figures = _split_warm(figures, a, col, box)
        for (px, py), (tx, ty) in sheet.get("join", []):
            # A loose piece (a raised banner cut off from its bearer) joins a named figure.
            i = next(k for k, f in enumerate(figures) if f[py, px])
            piece = figures.pop(i)
            j = next(k for k, f in enumerate(figures) if f[ty, tx])
            figures[j] = figures[j] | piece
        while len(figures) > sheet.get("count", len(figures)):
            figures = _merge_smallest(figures)
        contrast = tone(img)
        if cfg.get("eye"):
            contrast = _boost_eye(contrast, a, sheet["scale"], cfg.get("strict_embers", False),
                                  sheet.get("eye_size", cfg.get("eye_size", 0.7)),
                                  sheet.get("eye_low", cfg.get("eye_low", 180)),
                                  cfg.get("eye_core", 0.0))
        match = base_stats if sheet.get("match_base") else None
        specs = sheet.get("poses") or [(None, None, 0)] * len(figures)
        for i, (x, ground_y, down) in enumerate(specs):
            col, alpha, y0, s = _downscale(contrast, figures[i], scale=sheet["scale"],
                                           match=match)
            if ground_y is None:
                ground_y = np.where(figures[i])[0].max() + 1
            top = ground + 1 - round((ground_y - y0) * s) + down
            grid = snap(col, alpha)
            if i in sheet.get("flip", ()):
                # A pose the reference drew facing the wrong way.
                grid = [row[::-1] for row in grid]
            if x is None:
                placed = _place(grid, size, 0, top + len(alpha) - 1)
                anchor = sheet.get("anchor", "foot")
                right = anchor == "foot_right"
                foot = _foot(placed, ground, right)
                eye = _eye_col(a, figures[i], 0, s) if anchor == "eye" else None
                if anchor in ("foot", "foot_right") and foot is not None:
                    x = _foot(poses["base"], ground, right) - foot
                elif eye is not None and base_eye is not None:
                    x = round(base_eye - eye)
                elif anchor == "right":
                    x = _right(poses["base"]) - _right(placed)
                else:
                    x = round(base_mid - _mid(placed))
            poses[f"{key}{i}"] = _place(grid, size, x, top + len(alpha) - 1)
    if cfg.get("glow_halo"):
        poses = {k: _halo(v) for k, v in poses.items()}
    if base_cfg.get("calm"):
        box, keep = base_cfg["calm"]
        poses["base"] = _calm(poses["base"], box, set(keep))
    frames, tags, n = [], [], 1
    for tag, specs, durations in cfg["frames"]:
        tags.append((tag, n, n + len(specs) - 1, durations))
        for pose, dx, dy, breathe, embers in specs:
            g = _frame(poses[pose], dx, dy, breathe, embers)
            frames.append(_despeckle(g) if cfg.get("despeckle") else g)
            n += 1
    return frames, tags


def _to_image(grid):
    im = Image.new("RGBA", (len(grid[0]), len(grid)))
    for y, row in enumerate(grid):
        for x, c in enumerate(row):
            if c != ".":
                im.putpixel((x, y), tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (255,))
    return im


def _recolour(grid, mapping):
    """Swap colours all at once (a palette swap): a swapped colour is never swapped again."""
    return [[mapping.get(c, c) for c in row] for row in grid]


def main(argv):
    """Write every frame as a 1x PNG and a filmstrip; print the tags.

    With --variant, write the asset's palette-swap variant (second appearance) instead.
    """
    out = Path(argv[2])
    out.mkdir(parents=True, exist_ok=True)
    frames, tags = build(argv[1])
    if "--variant" in argv[3:]:
        frames = [_recolour(g, ASSETS[argv[1]]["variant"]) for g in frames]
    ims = [_to_image(g) for g in frames]
    for i, im in enumerate(ims, 1):
        im.save(out / f"f{i:02d}.png")
    size, height = ims[0].size
    strip = Image.new("RGBA", ((size + 4) * len(ims), height), (255, 255, 255, 255))
    for i, im in enumerate(ims):
        tile = Image.new("RGBA", (size, height), (46, 34, 47, 255))
        tile.alpha_composite(im)
        strip.paste(tile, (i * (size + 4), 0))
    strip.save(out / "strip.png")
    for tag, first, last, durations in tags:
        print(f"{tag}: frames {first}-{last}, durations {durations}")


if __name__ == "__main__":
    main(sys.argv)
