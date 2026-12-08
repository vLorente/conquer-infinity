"""Warrior sprite generator: skeleton-driven frames at ~6 heads (art GDD §7.2).

A pose is a dict of a few control points (hips, ankles, shoulders, hand,
shield grip). Limbs are solved with two-bone IK, so the upper arm, forearm,
thigh and shin keep the same length in every frame; knees bend forward and
elbows down/back. Colours come only from the Resurrect 64 palette.

Usage:
    python tools/art/warrior_skeleton.py OUT_DIR
        Writes one 48x48 RGBA PNG per frame (f01.png ...) in the order of
        ANIMATIONS, ready for Aseprite (one layer `body`, tags by range).
    python tools/art/warrior_skeleton.py OUT_DIR --preview SCALE
        Also writes preview.png: every frame side by side, scaled.
"""

import math
import struct
import sys
import zlib
from pathlib import Path

W = H = 48
OUT = "#2e222f"

RAMPS = {  # shadow, base, light, highlight
    "steel": ["#484a77", "#7f708a", "#9babb2", "#c7dcd0"],
    "mail": ["#3e3546", "#625565", "#7f708a", "#7f708a"],
    "chausses": ["#323353", "#484a77", "#625565", "#625565"],
    "chausses_far": ["#2e222f", "#323353", "#484a77", "#484a77"],
    "crimson": ["#7a3045", "#ae2334", "#e83b3b", "#f57d4a"],
    "crimson_far": ["#45293f", "#6e2727", "#7a3045", "#7a3045"],
    "leather": ["#45293f", "#694f62", "#966c6c", "#ab947a"],
    "leather_far": ["#2e222f", "#45293f", "#694f62", "#694f62"],
    "wood": ["#4c3e24", "#9e4539", "#cd683d", "#e6904e"],
    "skin": ["#9e4539", "#cd683d", "#e6904e", "#e6904e"],
    "beard": ["#4c3e24", "#694f62", "#694f62", "#694f62"],
}

# bone lengths in px (fixed in every pose)
THIGH, SHIN = 8.0, 7.5
UPPER_ARM, FOREARM = 6.5, 6.0
BLADE, GRIP = 19, 3


def ik(root, target, l1, l2, bend):
    """2-bone IK. bend=+1 puts the joint on the right of root->target, -1 on the left."""
    rx, ry = root
    tx, ty = target
    dx, dy = tx - rx, ty - ry
    d = math.hypot(dx, dy)
    d = min(d, l1 + l2 - 1e-3)
    a = (l1 * l1 + d * d - l2 * l2) / (2 * d)
    h = math.sqrt(max(l1 * l1 - a * a, 0.0))
    ux, uy = dx / math.hypot(dx, dy), dy / math.hypot(dx, dy)
    mx, my = rx + ux * a, ry + uy * a
    # perpendicular (rotate u by +90 deg in screen space = to the right when walking along u)
    px, py = -uy, ux
    return (mx + px * h * bend, my + py * h * bend)


def frame(p):
    """Rasterise pose `p` into a grid of part names plus per-pixel normals."""
    part = [[None] * W for _ in range(H)]
    normal = {}

    def put(name, x, y, nrm=None):
        if 0 <= x < W and 0 <= y < H:
            part[y][x] = name
            if nrm is None:
                normal.pop((x, y), None)
            else:
                normal[(x, y)] = nrm

    def capsule(name, a, b, r0, r1=None):
        r1 = r0 if r1 is None else r1
        ax, ay = a
        bx, by = b
        vx, vy = bx - ax, by - ay
        ll = vx * vx + vy * vy or 1e-6
        for y in range(H):
            for x in range(W):
                cx, cy = x + 0.5, y + 0.5
                t = max(0.0, min(1.0, ((cx - ax) * vx + (cy - ay) * vy) / ll))
                qx, qy = ax + vx * t, ay + vy * t
                r = r0 + (r1 - r0) * t
                if (cx - qx) ** 2 + (cy - qy) ** 2 <= r * r:
                    put(name, x, y, ((cx - qx) / r, (cy - qy) / r))

    def ell(name, cx, cy, rx, ry):
        for y in range(H):
            for x in range(W):
                if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1.0:
                    put(name, x, y, ((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry))

    def rows(name, x0, y0, art):
        for j, row in enumerate(art):
            for i, ch in enumerate(row):
                if ch != ".":
                    put(name, x0 + i, y0 + j)

    b = p.get("bob", 0)
    lx = p.get("lean", 0)

    def boot(suffix, ankle):
        ax = int(round(ankle[0]))
        if p.get("kneel") and suffix == "_far":
            # kneeling: the shin lies on the ground, toes curled under behind the ankle
            rows("boot" + suffix, ax - 4, 41, [
                "..####.",
                ".######",
                "#######",
                "###....",
            ])
            return
        lift = min(0, int(math.floor(ankle[1] - 42 + 0.5)))  # raised foot (walk)
        rows("boot" + suffix, ax - 2, 38 + lift, [
            ".####..",
            "#####..",
            "#####..",
            "#####..",
            "######.",
            "#######",
            "#######",
        ])

    # --- legs (far, then near), IK with knees bending forward (to the right) ---
    legs = {}
    for suffix, hip, ankle in (("_far", p["hip_far"], p["ankle_far"]),
                               ("", p["hip_near"], p["ankle_near"])):
        hip = (hip[0] + lx, hip[1] + b)
        knee = ik(hip, ankle, THIGH, SHIN, -1)
        legs[suffix] = (hip, knee, ankle)
        capsule("leg" + suffix, hip, knee, 2.7, 2.2)
        capsule("leg" + suffix, knee, (ankle[0], ankle[1] - 1), 2.2, 1.8)
        boot(suffix, ankle)

    # --- far arm to the shield grip (behind the torso) ---
    sh_far = (p["shoulder_far"][0] + lx, p["shoulder_far"][1] + b)
    grip = (p["shield"][0] + lx, p["shield"][1] + b)
    el_far = ik(sh_far, grip, UPPER_ARM, FOREARM, -1)
    capsule("arm_far", sh_far, el_far, 1.6)
    capsule("arm_far", el_far, grip, 1.5)

    sx, sy = p["shield"][0] + lx + 2.5, p["shield"][1] + b
    if p.get("shield_behind"):
        ell("shield", sx, sy, 6.4, 6.4)

    # --- torso: mail body, tabard over it, belt ---
    cx = 23 + lx
    rows("tabard", cx - 6, 16 + b, [
        "..##########..",
        ".############.",
        "##############",
        "##############",
        "##############",
        "##############",
        "##############",
        ".#############",
        ".############.",
        ".############.",
        ".############.",
    ])
    # skirt hangs from the belt (lags the body by `cloth`)
    c = p.get("cloth", 0)
    rows("skirt", cx - 6, 27 + b, [
        "##############",
        "##############",
        "##############",
        "###############",
        "###############",
    ] + ["###############"] * c)
    rows("skirt", cx - 6, 32 + b + c, ["##.###.####.##."])
    rows("belt", cx - 5, 26 + b, ["############"])
    if p.get("kneel"):
        # kneeling: the raised near thigh comes forward out of the skirt
        hip, knee, ankle = legs[""]
        capsule("leg", hip, knee, 2.7, 2.2)
        capsule("leg", knee, (ankle[0], ankle[1] - 1), 2.2, 1.8)
        boot("", ankle)

    # --- head: helmet with nasal, face opening, beard ---
    hx, hy = 23.5 + lx + p.get("head", 0), 11.0 + b + p.get("head_dy", 0)
    ell("helmet", hx, hy, 4.0, 3.9)
    rows("beard", int(hx) - 1, int(hy) + 3, ["..#####", ".######", "..####."])
    rows("face", int(hx) + 1, int(hy), ["###", "###", "##."])
    rows("helmet", int(hx) + 4, int(hy) - 1, ["#", "#", "#"])  # nasal

    # --- shield (round, held forward by the far arm) ---
    if not p.get("shield_behind"):
        ell("shield", sx, sy, 6.4, 6.4)

    if p.get("smear"):
        _m = math
        cx_, cy_, rx_, ry_, th_, a0_, a1_ = p["smear"]
        for y in range(H):
            for x in range(W):
                ex, ey = x + 0.5 - cx_, y + 0.5 - cy_
                o = (ex / rx_) ** 2 + (ey / ry_) ** 2
                i_ = (ex / (rx_ - th_)) ** 2 + (ey / (ry_ - th_)) ** 2
                ang = _m.degrees(_m.atan2(ey, ex))
                if o <= 1.0 and i_ > 1.0 and a0_ <= ang <= a1_:
                    put("smear", x, y, (o, 0.0))

    # --- near arm: shoulder -> elbow -> wrist (IK, elbow bends down/back) ---
    sh = (p["shoulder"][0] + lx, p["shoulder"][1] + b)
    wrist = (p["hand"][0] + lx, p["hand"][1] + b)
    el = ik(sh, wrist, UPPER_ARM, FOREARM, p.get("elbow", 1))
    capsule("arm", sh, el, 2.1, 1.9)
    capsule("forearm", el, wrist, 1.9, 1.6)
    ell("pauldron", sh[0] - 0.5, sh[1] - 0.3, 5.0, 3.0)

    # --- sword: grip in the fist, guard, blade along p["dir"] ---
    dx, dy = p["dir"]
    n = math.hypot(dx, dy)
    ux, uy = dx / n, dy / n
    gx, gy = wrist
    blade = []
    for i in range(2, p.get("blade", BLADE) + 2):
        x = int(math.floor(gx + ux * i + 0.5))
        y = int(math.floor(gy + uy * i + 0.5))
        blade.append((x, y))
    for (x, y) in blade:
        put("blade", x, y)
        steep = abs(uy) > abs(ux)
        put("blade_edge", x + (1 if steep else 0), y + (0 if steep else 1))
    bx, by = gx + ux * 1.5, gy + uy * 1.5
    for k in (-2, -1, 1, 2):
        put("guard", int(math.floor(bx - uy * k + 0.5)), int(math.floor(by + ux * k + 0.5)))
    put("guard", int(math.floor(gx - ux * 2 + 0.5)), int(math.floor(gy - uy * 2 + 0.5)))  # pommel
    rows("hand", int(wrist[0]) - 1, int(wrist[1]) - 1, ["##", "##"])

    info = {"normal": normal, "legs": legs, "head": (hx, hy), "shield": (sx, sy), "b": b,
            "lx": lx, "cloth": c}
    return part, info


MAT = {
    "leg_far": "chausses_far", "leg": "chausses", "boot_far": "leather_far", "boot": "leather",
    "arm_far": "mail", "tabard": "crimson", "skirt": "crimson", "belt": "leather",
    "helmet": "steel", "beard": "beard", "face": "skin", "shield": "wood", "arm": "mail",
    "forearm": "leather", "pauldron": "steel", "blade": "steel", "blade_edge": "steel",
    "guard": "steel", "hand": "skin", "smear": "steel",
}
NO_OUTLINE = {"blade", "blade_edge", "guard", "smear"}


def shade(part, info, p):
    """Colour the part grid: volume shading, hand-placed details, selective outline."""
    col = [[None] * W for _ in range(H)]

    def same(n, x, y):
        return 0 <= x < W and 0 <= y < H and part[y][x] == n

    def empty(x, y):
        return not (0 <= x < W and 0 <= y < H) or part[y][x] is None

    for y in range(H):
        for x in range(W):
            n = part[y][x]
            if n is None:
                continue
            r = RAMPS[MAT[n]]
            s = 1
            nrm = info["normal"].get((x, y))
            if nrm is not None:
                # volume shading: light comes from the top-left
                lit = -0.7 * nrm[0] - 0.7 * nrm[1]
                s = 2 if lit > 0.45 else (0 if lit < -0.3 else 1)
            elif not same(n, x + 1, y) or not same(n, x, y + 1):
                s = 0
            elif not same(n, x - 1, y) or not same(n, x, y - 1):
                s = 2
            # cast shadow: directly under a different part drawn in front (chin, pauldron, belt)
            if y > 0 and part[y - 1][x] not in (None, n) and n in (
                    "tabard", "skirt", "arm", "leg", "leg_far", "beard", "forearm"):
                s = 0
            col[y][x] = r[s]

    b, lx = info["b"], info["lx"]
    # shield: steel rim, planks, boss, light top-left
    sx, sy = info["shield"]
    for y in range(H):
        for x in range(W):
            if part[y][x] != "shield":
                continue
            ex, ey = x + 0.5 - sx, y + 0.5 - sy
            d = math.hypot(ex, ey) / 6.4
            if d > 0.83:
                col[y][x] = RAMPS["steel"][2] if ex + ey < -2 else RAMPS["steel"][0]
            elif ex + ey > 3.5:
                col[y][x] = RAMPS["wood"][0]
            elif ex + ey < -3.5:
                col[y][x] = RAMPS["wood"][2]
            else:
                col[y][x] = RAMPS["wood"][1]
            if int(ex) in (-2, 2) and d <= 0.83 and abs(ex) >= 1.5 and abs(ex) < 2.5:
                col[y][x] = RAMPS["wood"][0]
    bx, by = int(sx), int(sy)
    for (x, y, h) in [(bx - 1, by - 1, "#c7dcd0"), (bx, by - 1, "#9babb2"),
                      (bx - 1, by, "#9babb2"), (bx, by, "#7f708a"), (bx + 1, by, "#484a77"),
                      (bx, by + 1, "#484a77"), (bx - 1, by + 1, "#7f708a"),
                      (bx + 1, by - 1, "#7f708a")]:
        if part[y][x] == "shield":
            col[y][x] = h
    # helmet: dome highlight, brim, eye slit, nasal, cheek scar
    hx, hy = info["head"]
    ix, iy = int(hx), int(hy)
    for (x, y) in [(ix - 2, iy - 3), (ix - 1, iy - 3), (ix - 3, iy - 2), (ix - 2, iy - 2)]:
        if part[y][x] == "helmet":
            col[y][x] = RAMPS["steel"][3]
    for x in range(ix - 4, ix + 5):
        if part[iy - 1][x] == "helmet":
            col[iy - 1][x] = RAMPS["steel"][0]  # brim band
    for (x, y, h) in [(ix + 2, iy, "#2e222f"), (ix + 1, iy, "#9e4539"), (ix + 3, iy, "#cd683d"),
                      (ix + 1, iy + 1, "#cd683d"), (ix + 2, iy + 1, "#e6904e"),
                      (ix + 3, iy + 1, "#cd683d"), (ix + 1, iy + 2, "#9e4539"),
                      (ix + 2, iy + 2, "#cf657f"),
                      (ix + 4, iy - 1, "#9babb2"), (ix + 4, iy, "#7f708a"),
                      (ix + 4, iy + 1, "#484a77")]:
        if part[y][x] is not None:
            col[y][x] = h
    # pauldron rivets and lit edge
    # blade: lit edge / dark edge, fuller glint
    for y in range(H):
        for x in range(W):
            if part[y][x] == "blade":
                col[y][x] = RAMPS["steel"][3]
            elif part[y][x] == "blade_edge":
                col[y][x] = RAMPS["steel"][0]
            elif part[y][x] == "guard":
                col[y][x] = RAMPS["steel"][0]
            elif part[y][x] == "smear":
                o = info["normal"][(x, y)][0]
                col[y][x] = "#ffffff" if o > 0.86 else ("#c7dcd0" if o > 0.7 else "#9babb2")
    # belt buckle, tabard fold
    by_ = 26 + b
    if part[by_][24 + lx] == "belt":
        col[by_][24 + lx] = "#9babb2"
    for y in range(19 + b, 26 + b):
        if part[y][20 + lx] == "tabard":
            col[y][20 + lx] = RAMPS["crimson"][0]
    # skirt: lit left, shadow right, dark split between the legs
    for y in range(27 + b, 34 + b + info["cloth"]):
        for x in range(W):
            if part[y][x] == "skirt":
                if x >= 27 + lx:
                    col[y][x] = RAMPS["crimson"][0]
                if x == 23 + lx and y >= 29 + b:
                    col[y][x] = RAMPS["crimson"][0]

    # selective outline on the figure's contour: dark on shadow side, material shadow on lit side
    for y in range(H):
        for x in range(W):
            n = part[y][x]
            if n is None or n in NO_OUTLINE:
                continue
            down_right = empty(x + 1, y) or empty(x, y + 1)
            up_left = empty(x - 1, y) or empty(x, y - 1)
            if down_right:
                col[y][x] = OUT
            elif up_left:
                col[y][x] = RAMPS[MAT[n]][0]
    for (x, y, h) in p.get("fx", []):
        if 0 <= x < W and 0 <= y < H:
            col[y][x] = h
    return col


# High guard: the rest pose every animation starts from and returns to.
BASE = {
    "hip_far": (21, 27), "hip_near": (24, 27), "ankle_far": (19, 42), "ankle_near": (28, 42),
    "shoulder_far": (26, 18), "shoulder": (21, 18), "shield": (30, 24), "hand": (27, 25),
    "dir": (1, -2), "bob": 0, "cloth": 0, "lean": 0, "elbow": 1,
}


def pose(**kw):
    """BASE with some control points overridden."""
    d = dict(BASE)
    d.update(kw)
    return d


W_, Y_, O_, G_ = "#ffffff", "#f9c22b", "#fb6b1d", "#c7dcd0"


def spark(cx, cy):
    """Impact burst: white core, yellow and orange rays (combat VFX colours)."""
    pts = [(0, 0, W_), (0, -1, W_), (0, 1, W_), (1, 0, W_), (1, -1, Y_), (1, 1, Y_),
           (0, -3, Y_), (0, -4, O_), (0, 3, Y_), (0, 4, O_), (1, -3, O_), (1, 3, O_),
           (-1, -5, O_), (-1, 5, O_)]
    return [(cx + x, cy + y, h) for x, y, h in pts]


def glint(cx, cy):
    """Four-point star flash (blade shine)."""
    pts = [(0, 0, W_), (-1, 0, G_), (1, 0, G_), (0, -1, G_), (0, 1, G_),
           (-2, 0, G_), (2, 0, G_), (0, -2, G_), (0, 2, G_)]
    return [(cx + x, cy + y, h) for x, y, h in pts]


def speed_lines(x0, ys, n):
    """Horizontal motion lines of length n ending at x0."""
    return [(x0 - i, y, G_) for y in ys for i in range(n)]


IDLE = [pose(), pose(bob=1), pose(bob=1, cloth=1), pose(cloth=1)]

ATTACK = [
    # anticipation: weight back, sword lifts up and back
    pose(lean=-1, hand=(22, 17), dir=(-1, -1), shield=(30, 24)),
    # windup: sword cocked behind the head (blade foreshortened, pointing away)
    pose(lean=-2, bob=1, hand=(18, 13), dir=(-2, -1), shield=(30, 23), blade=13),
    # strike: one smear frame, arm sweeping forward at shoulder height; shield tucked back
    pose(lean=0, hand=(28, 17), dir=(2, -1), shield=(20, 25), shield_behind=True, blade=17,
         smear=(25, 22, 20, 15, 5, -100, 65)),
    # extension: arm almost straight, blade level (foreshortened as it crosses the body)
    pose(lean=2, hand=(29, 20), dir=(1, 0), shield=(18, 25), shield_behind=True, blade=15,
         cloth=1),
    # follow-through: blade carries on down and forward
    pose(lean=2, bob=1, hand=(27, 25), dir=(2, 1), shield=(19, 25), shield_behind=True,
         blade=16, cloth=1),
    # recovery toward the high guard
    pose(lean=0, bob=1, hand=(26, 24), dir=(1, -2), shield=(27, 25)),
]

CLICK = [
    # anticipation: crouch, shield drawn in to the body
    pose(lean=-1, bob=1, shield=(26, 24), hand=(26, 25)),
    # coil: weight back, shield cocked
    pose(lean=-2, bob=1, cloth=1, shield=(25, 23), hand=(26, 25)),
    # lunge: body and shield drive forward
    pose(lean=2, cloth=1, shield=(32, 24), hand=(27, 25), fx=speed_lines(35, (16, 32), 5)),
    # impact (held): far arm extended, spark on the shield rim
    pose(lean=3, shield=(34, 24), hand=(27, 25), fx=spark(46, 24)),
    # rebound
    pose(lean=2, bob=1, shield=(31, 24), hand=(27, 25)),
    # recovery to the high guard
    pose(lean=0, bob=1, cloth=1, shield=(30, 24), hand=(27, 25)),
]


HIT = [
    # recoil: struck from the front, torso and head snap back, guard knocked open
    pose(lean=-2, head=-1, hand=(24, 23), dir=(1, -3), shield=(27, 23), cloth=1),
    # recover: weight settles, guard coming back
    pose(lean=-1, bob=1, hand=(26, 24), dir=(1, -2), shield=(29, 24), cloth=1),
]

BLOCK = [
    # brace: crouch behind the shield raised to face height, sword drawn back
    pose(lean=0, bob=1, shield=(31, 20), hand=(25, 24), dir=(1, -3), cloth=1),
    # impact: the blow lands on the shield, body pushed back, spark on the face
    pose(lean=-1, bob=1, shield=(30, 20), hand=(24, 24), dir=(1, -3),
         fx=spark(39, 20)),
    # settle back towards the high guard
    pose(lean=0, bob=1, cloth=1, shield=(30, 22), hand=(26, 25)),
]

VICTORY = [
    # gather: dip, sword lowered, shield swung back to the side
    pose(lean=0, bob=1, hand=(26, 24), dir=(1, -1), shield=(17, 27), shield_behind=True,
         cloth=1),
    # raise: chest out, sword thrust high overhead
    pose(lean=-1, bob=-1, hand=(27, 9), dir=(2, -1), blade=14, shield=(16, 27),
         shield_behind=True, head=-1),
    # hold with a glint at the point
    pose(lean=-1, bob=-1, hand=(27, 9), dir=(2, -1), blade=14, shield=(16, 27),
         shield_behind=True, head=-1, cloth=1, fx=glint(40, 2)),
    # hold, breathing
    pose(lean=-1, bob=0, hand=(27, 10), dir=(2, -1), blade=14, shield=(16, 28),
         shield_behind=True, head=-1),
]

DEATH = [
    # stagger: struck hard, torso and head thrown back, guard broken
    pose(lean=-2, head=-1, hand=(24, 22), dir=(1, -3), shield=(27, 23), cloth=1),
    # legs give way: hips drop, knees buckle forward, sword tip falls
    pose(lean=-1, bob=3, hand=(27, 21), dir=(1, 1), blade=17, shield=(26, 24)),
    # down onto the back knee; sword swung point-down in front, shield slipping
    pose(lean=0, bob=6, kneel=True, ankle_far=(15, 43), ankle_near=(31, 42),
         hand=(31, 18), dir=(0, 1), blade=17, shield=(13, 30), shield_behind=True, cloth=1),
    # sword planted, weight on it, back bent forward
    pose(lean=1, bob=7, kneel=True, ankle_far=(15, 43), ankle_near=(33, 43),
         hand=(32, 17), dir=(0, 1), blade=19, shield=(12, 30), shield_behind=True,
         head_dy=1),
    # head drops
    pose(lean=1, bob=7, kneel=True, ankle_far=(15, 43), ankle_near=(33, 43),
         hand=(32, 17), dir=(0, 1), blade=19, shield=(12, 30), shield_behind=True,
         head_dy=2, cloth=1),
    # final hold: kneeling, leaning on the sword, head bowed
    pose(lean=1, bob=7, kneel=True, ankle_far=(15, 43), ankle_near=(33, 43),
         hand=(32, 17), dir=(0, 1), blade=19, shield=(12, 30), shield_behind=True,
         head_dy=2),
]


def _step(front, back, bob, cloth, near_front):
    """One walk frame: `front`/`back` ankles, assigned to the near or far leg."""
    near, far = (front, back) if near_front else (back, front)
    return pose(ankle_near=near, ankle_far=far, bob=bob, cloth=cloth, lean=1)


# Walk cycle in place: contact, down, passing (raised foot), up; then the other leg.
WALK = [
    _step((29, 42), (16, 42), 1, 0, True),
    _step((27, 42), (18, 41), 2, 1, True),
    _step((24, 42), (22, 39), 0, 1, True),
    _step((21, 42), (26, 40), -1, 0, True),
    _step((29, 42), (16, 42), 1, 0, False),
    _step((27, 42), (18, 41), 2, 1, False),
    _step((24, 42), (22, 39), 0, 1, False),
    _step((21, 42), (26, 40), -1, 0, False),
]

# (tag, poses, frame durations in ms); Aseprite frames follow this order.
ANIMATIONS = [
    ("idle", IDLE, [200, 200, 200, 200]),
    ("attack", ATTACK, [100, 180, 60, 100, 110, 120]),
    ("click", CLICK, [120, 150, 60, 220, 100, 120]),
    ("hit", HIT, [130, 170]),
    ("death", DEATH, [120, 140, 120, 160, 220, 700]),
    ("walk", WALK, [110] * 8),
    ("block", BLOCK, [120, 220, 140]),
    ("victory", VICTORY, [140, 160, 260, 400]),
]


def render(p):
    """Pose -> 48x48 grid of hex colours (None = transparent)."""
    part, info = frame(p)
    return shade(part, info, p)


def _png(path, rows_rgba, w, h):
    raw = b"".join(b"\x00" + bytes(r) for r in rows_rgba)

    def chunk(tag, data):
        crc = struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        return struct.pack(">I", len(data)) + tag + data + crc

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    Path(path).write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
                           + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))


def _rgba(h):
    return [int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16), 255] if h else [0, 0, 0, 0]


def main(argv):
    """Write every frame as a PNG; optionally a scaled side-by-side preview."""
    out = Path(argv[1])
    out.mkdir(parents=True, exist_ok=True)
    frames, n = [], 1
    for tag, poses, durations in ANIMATIONS:
        first = n
        for p in poses:
            col = render(p)
            frames.append(col)
            _png(out / f"f{n:02d}.png", [sum((_rgba(c) for c in row), []) for row in col], W, H)
            n += 1
        print(f"{tag}: frames {first}-{n - 1}, durations {durations}")
    if "--preview" in argv:
        sc = int(argv[argv.index("--preview") + 1])
        bg = [84, 126, 100, 255]
        rows = []
        for y in range(H * sc):
            row = []
            for f in frames:
                for x in range(W * sc):
                    c = f[y // sc][x // sc]
                    row += _rgba(c) if c else bg
                row += [255, 255, 255, 255] * sc
            rows.append(row)
        _png(out / "preview.png", rows, (W * sc + sc) * len(frames), H * sc)


if __name__ == "__main__":
    main(sys.argv)
