"""Fallen Legionary (Biome I basic enemy): 48x48, faces left, Resurrect 64.

A skeleton in the remains of the Warrior's legion gear: steel helmet, one
steel pauldron, a broken round wood shield on the near arm and a spear carried over it.
Warm bone ramp (#ab947a / #966c6c / #694f62), light from the top-left, selective outline
(dark on the bottom-right contour, material shadow on the top-left one), feet on row 44
like the Warrior so both share the same anchor.

Animations follow docs/art/README.md section 2 for a basic enemy: idle 4, attack 5 (spear
thrust), hit 2, death 5 (collapses into a pile; the dissolve is a shared shader).

Usage: python legionary_skeleton.py OUT_DIR [--preview SCALE]
Writes one 1x PNG per frame (f01.png...) in tag order and prints the tag ranges and
durations; --preview also writes a scaled filmstrip.
"""

import math
import struct
import sys
import zlib
from pathlib import Path

W = H = 48
OUT = "#2e222f"
RAMPS = {
    "bone": ["#694f62", "#966c6c", "#ab947a"],
    "steel": ["#484a77", "#7f708a", "#9babb2", "#c7dcd0"],
    "wood": ["#4c3e24", "#9e4539", "#cd683d"],
    "shaft": ["#9e4539", "#9e4539", "#9e4539"],
}
MAT = {
    "skull": "bone", "jaw": "bone", "spine": "bone", "rib": "bone", "pelvis": "bone",
    "leg": "bone", "leg_far": "bone", "arm": "bone", "arm_far": "bone", "foot": "bone",
    "foot_far": "bone", "helmet": "steel", "pauldron": "steel", "head": "steel",
    "shield": "wood", "shaft": "shaft", "blade_lo": "steel", "fist": "bone",
}
NO_OUTLINE = {"shaft", "head", "blade_lo", "fist"}
# thin bones: no dark line, only the bone shadow on their bottom-right edge
THIN = {"spine", "rib", "leg", "leg_far", "arm", "arm_far"}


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

    def line(name, a, b):
        (ax, ay), (bx, by) = a, b
        n = int(max(abs(bx - ax), abs(by - ay))) + 1
        for i in range(n + 1):
            t = i / n
            put(name, int(round(ax + (bx - ax) * t)), int(round(ay + (by - ay) * t)))

    def rows(name, x0, y0, art):
        for j, row in enumerate(art):
            for i, ch in enumerate(row):
                if ch != ".":
                    put(name, x0 + i, y0 + j)

    b = p.get("bob", 0)
    lx = p.get("lean", 0)
    if p.get("pile"):
        return pile(p, put, ell, line, rows, part, normal)
    # the upper body follows lean and bob; the spear also slides by `spear`
    spx, spy = p.get("spear", (0, 0))
    p = dict(p)
    for k in ("grip", "shield"):
        p[k] = (p[k][0] + lx, p[k][1] + b)
    for k in ("grip_far", "tip", "butt"):
        p[k] = (p[k][0] + lx + spx, p[k][1] + b + spy)
    tdx, tdy = p.get("tip_d", (0, 0))  # the point alone drops (a falling spear)
    p["tip"] = (p["tip"][0] + tdx, p["tip"][1] + tdy)
    kb = (b + 1) // 2  # knees bend forward as the hips drop
    for k in ("knee", "knee_far"):
        p[k] = (p[k][0] - kb + lx // 2, p[k][1] + kb)
    hx, hy = 24 + lx + p.get("head_x", 0), 12 + b + p.get("head", 0)

    # --- far arm (behind everything): shoulder to the spear grip ---
    sh_far = (29 + lx, 18 + b)
    grip_far = p["grip_far"]
    elbow_far = (sh_far[0] + 1, sh_far[1] + 5)
    capsule("arm_far", sh_far, elbow_far, 1.0)
    capsule("arm_far", elbow_far, grip_far, 1.0)
    fist_far = grip_far
    # spear shaft passes behind the pelvis and legs; only the fist sits over it
    line("shaft", p["butt"], p["tip"])

    # --- legs (far, then near): two bones, knobbly knee, flat foot pointing left ---
    for suffix, hip, knee, ankle in (
            ("_far", (29 + lx, 30 + b), p["knee_far"], p["ankle_far"]),
            ("", (25 + lx, 30 + b), p["knee"], p["ankle"])):
        capsule("leg" + suffix, hip, knee, 1.0)
        capsule("leg" + suffix, knee, ankle, 1.0)
        ell("leg" + suffix, knee[0], knee[1], 1.5, 1.5)
        ax, ay = int(ankle[0]), int(ankle[1])
        rows("foot" + suffix, ax - 3, 42, [
            "..##",
            "####",
            "####" + ("" if suffix else ""),
        ])

    # --- pelvis ---
    rows("pelvis", 23 + lx, 28 + b, [
        ".#######",
        "#########",
        ".##...##",
    ])

    # --- spine (vertebrae) and rib cage with gaps between the ribs ---
    for y in range(16, 29):
        put("spine", 28 + lx, y + b)
    rib_rows = [(18, 21, 28), (20, 21, 28), (22, 22, 28), (24, 23, 28), (26, 24, 28)]
    for (ry, x0, x1) in rib_rows:
        for x in range(x0, x1):
            put("rib", x + lx, ry + b)
        put("rib", x0 + lx, ry + 1 + b)  # rib tips curl down at the sternum

    # --- head: hand-drawn helmeted skull in profile (codes resolved in shade) ---
    for j, row in enumerate(HEAD):
        for i, ch in enumerate(row):
            if ch != ".":
                put("head_px:" + ch, int(hx) - 4 + i, int(hy) - 4 + j)

    # --- near arm: shoulder down to the shield grip ---
    sh = (26 + lx, 18 + b)
    elbow = (sh[0] - 1, sh[1] + 6)
    capsule("arm", sh, elbow, 1.0)
    capsule("arm", elbow, p["grip"], 1.0)

    # --- pauldron (one steel plate on the near shoulder) ---
    ell("pauldron", 27.5 + lx, 18.0 + b, 2.6, 1.8)

    # --- spear: shaft from butt to tip, leaf head, carried over the shield ---
    tip, butt = p["tip"], p["butt"]
    tx, ty = tip
    dx, dy = butt[0] - tx, butt[1] - ty
    d = math.hypot(dx, dy)
    ux, uy = dx / d, dy / d
    for i in range(7):
        cx, cy = tx + ux * i, ty + uy * i
        put("head", int(round(cx)), int(round(cy)))
        if 1 <= i <= 4:  # second row under the shaft line: the blade's shadow side
            put("blade_lo", int(round(cx)), int(round(cy)) + 1)
    # fist on the shaft, in front of the body
    gx, gy = int(round(fist_far[0])), int(round(fist_far[1]))
    rows("fist", gx - 1, gy - 1, ["##", "###", "##"])

    # --- broken round shield on the near arm (top-right chunk torn away) ---
    sx, sy = p["shield"]
    r = 6.2
    for y in range(H):
        for x in range(W):
            ex, ey = x + 0.5 - sx, y + 0.5 - sy
            if ex * ex + ey * ey > r * r:
                continue
            # jagged break: a wedge from the top-right missing
            if ex > -1 and ey < 0 and (ex - ey) > 3 + ((x * 7 + y * 3) % 3) - 1:
                continue
            put("shield", x, y, (ex / r, ey / r))

    info = {"normal": normal, "shield": (sx, sy), "hx": hx, "hy": hy, "b": b, "lx": lx,
            "tip": tip}
    return part, info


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
            if n.startswith("head_px:"):
                col[y][x] = HEAD_COL[n[-1]]
                continue
            r = RAMPS[MAT[n]]
            s = 1
            nrm = info["normal"].get((x, y))
            if MAT[n] == "bone" and nrm is None:
                s = 0 if not same(n, x + 1, y) and not same(n, x, y + 1) else 2
            elif nrm is not None:
                lit = -0.7 * nrm[0] - 0.7 * nrm[1]
                s = 2 if lit > 0.45 else (0 if lit < -0.3 else 1)
            elif not same(n, x + 1, y) or not same(n, x, y + 1):
                s = 0
            elif not same(n, x - 1, y) or not same(n, x, y - 1):
                s = 2
            col[y][x] = r[min(s, len(r) - 1)]

    # shield: rim steel, planks, iron boss
    sx, sy = info["shield"]
    for y in range(H):
        for x in range(W):
            if part[y][x] != "shield":
                continue
            ex, ey = x + 0.5 - sx, y + 0.5 - sy
            dd = math.hypot(ex, ey) / 6.2
            if dd > 0.8:
                col[y][x] = RAMPS["steel"][2] if ex + ey < -3 else RAMPS["steel"][0]
            elif ex + ey > 3.5:
                col[y][x] = RAMPS["wood"][0]
            elif ex + ey < -3.5:
                col[y][x] = RAMPS["wood"][2]
            else:
                col[y][x] = RAMPS["wood"][1]
            if abs(ex + 0.5) < 0.6 and dd <= 0.8:
                col[y][x] = RAMPS["wood"][0]  # plank seam
    bx, by = int(sx), int(sy)
    for (x, y, h) in [(bx - 1, by - 1, "#9babb2"), (bx, by - 1, "#7f708a"),
                      (bx - 1, by, "#7f708a"), (bx, by, "#484a77")]:
        if part[y][x] == "shield":
            col[y][x] = h
    # spear head highlight
    for y in range(H):
        for x in range(W):
            if part[y][x] == "head":
                col[y][x] = "#9babb2"
            elif part[y][x] == "blade_lo":
                col[y][x] = "#7f708a"
            elif part[y][x] == "fist":
                below = part[y + 1][x] if y + 1 < H else None
                right = part[y][x + 1] if x + 1 < W else None
                col[y][x] = OUT if below != "fist" and right != "fist" else RAMPS["bone"][2]
    if info.get("tip"):
        tx, ty = info["tip"]
        if 0 <= int(tx) + 2 < W:
            col[int(ty)][int(tx) + 2] = "#c7dcd0"

    # selective outline on the contour
    for y in range(H):
        for x in range(W):
            n = part[y][x]
            if n is None or n in NO_OUTLINE:
                continue
            if n.startswith("head_px:"):
                continue
            if n in THIN:
                ul = empty(x - 1, y) or empty(x, y - 1)
                dr = empty(x + 1, y) or empty(x, y + 1)
                if n == "rib":
                    col[y][x] = RAMPS["bone"][2] if x < 27 + info["lx"] else RAMPS["bone"][1]
                elif n == "spine":
                    col[y][x] = RAMPS["bone"][1] if y % 2 else RAMPS["bone"][0]
                elif n in ("arm_far", "leg_far"):
                    col[y][x] = RAMPS["bone"][0] if dr and not ul else RAMPS["bone"][2]
                elif dr and not ul:
                    col[y][x] = RAMPS["bone"][1]
                else:
                    col[y][x] = RAMPS["bone"][2]
                continue
            if empty(x + 1, y) or empty(x, y + 1):
                col[y][x] = OUT
            elif empty(x - 1, y) or empty(x, y - 1):
                col[y][x] = RAMPS[MAT[n]][0]
    for (x, y, h) in p.get("fx", []):
        if 0 <= x < W and 0 <= y < H:
            col[y][x] = h
    return col


# Helmeted skull, turned three-quarters to the left so both sockets, the nose and the teeth
# read at 1x. O outline, S/s/L/H steel dark..light, B/b/d bone light..dark, k socket.
# Rows start at hy - 4, columns at hx - 4.
HEAD = [
    "...SSSSO..",
    "..SsLLssO.",
    ".SsLHLsssO",
    "SSSSSSSSSO",
    ".BBBBBBbdO",
    ".BkBBkbbdO",
    ".BkBBkbbdO",
    ".BBBdBbbdO",
    "..BdBdbdO.",
    "...OOOO...",
]
HEAD_COL = {"O": OUT, "S": "#484a77", "s": "#7f708a", "L": "#9babb2", "H": "#c7dcd0",
            "B": "#ab947a", "b": "#966c6c", "d": "#694f62", "k": OUT}

BASE = {
    "knee": (22, 36), "ankle": (22, 42), "knee_far": (30, 36), "ankle_far": (31, 42),
    "grip": (21, 28), "grip_far": (30, 28), "shield": (20.5, 31.5),
    "tip": (5, 22), "butt": (37, 29),
}


def pose(**kw):
    """BASE (the guard every animation starts from) with some keys overridden."""
    p = dict(BASE)
    p.update(kw)
    return p


def pile(p, put, ell, line, rows, part, normal):
    """Death frames 4-5: the bones heaped on the ground, spear and shield dropped."""
    stage = p["pile"]
    line("shaft", (37, 43), (6, 42))
    for i in range(6):  # spear head lying flat, point to the left
        put("head", 6 - i, 42)
        if 1 <= i <= 4:
            put("blade_lo", 6 - i, 43)
    ell("shield", 14.5, 41.0, 6.5, 2.6)
    for x0, y, x1 in ((21, 40, 30), (22, 42, 31), (24, 38, 29)):  # ribs in a heap
        for x in range(x0, x1):
            put("rib", x, y)
    rows("pelvis", 26, 39, [".#####", "#######", ".##.##"])
    line("leg", (19, 43), (27, 41))
    line("leg", (20, 43), (28, 41))
    line("leg_far", (29, 43), (36, 40))
    line("leg_far", (30, 43), (37, 40))
    rows("foot", 36, 42, ["####", "####"])
    line("arm", (23, 37), (30, 36))
    hx, hy = (34, 38) if stage == 1 else (37, 38)  # skull hits the ground, then rolls on
    for j, row in enumerate(HEAD):
        for i, ch in enumerate(row):
            if ch != ".":
                put("head_px:" + ch, hx - 4 + i, hy - 4 + j)
    return part, {"normal": normal, "shield": (14.5, 41.0), "hx": hx, "hy": hy, "b": 0,
                  "lx": 0, "tip": None}


def speed_lines(x0, ys, n):
    """Short horizontal streaks trailing behind a thrust (to the right of x0)."""
    return [(x0 + i, y, "#c7dcd0" if i == 0 else "#9babb2") for y in ys for i in range(n)]


IDLE = [pose(), pose(bob=1), pose(bob=1, spear=(0, 1)), pose(spear=(0, 1))]

ATTACK = [
    # anticipation: torso and skull rock back over the rear leg, spear drawn back
    pose(lean=3, spear=(3, 0)),
    # thrust: body lunges, near foot steps toward the hero, streaks trail the point
    pose(lean=-3, spear=(-5, 0), ankle=(19, 42),
         fx=speed_lines(5, (20,), 4) + speed_lines(8, (25,), 3)),
    # extension held: full reach
    pose(lean=-3, bob=1, spear=(-5, 1), ankle=(19, 42)),
    # pull back
    pose(lean=-1, bob=1, spear=(-2, 1), ankle=(20, 42)),
    # recover to the guard
    pose(lean=0, spear=(0, 0)),
]

HIT = [
    # recoil: struck from the front, skull snaps back, spear knocked up
    pose(lean=3, bob=1, head_x=1, head=-1, spear=(2, -2)),
    # recover
    pose(lean=1, bob=1, spear=(1, 0)),
]

DEATH = [
    # stagger: skull thrown back, body sags, spear point dropping
    pose(lean=2, bob=1, head_x=1, spear=(2, 1), tip_d=(0, 2)),
    # legs give way, spear point droops further
    pose(lean=2, bob=4, head_x=1, spear=(1, 3), tip_d=(0, 6)),
    # collapse: sitting, torso tipping back, spear falling, point on the ground
    pose(lean=4, bob=8, head_x=2, knee=(18, 37), knee_far=(26, 38),
         spear=(1, 6), tip_d=(2, 10)),
    # the frame breaks apart: bones heap, skull hits the ground
    pose(pile=1, drop=1),
    # final heap, skull rolled on
    pose(pile=2, drop=1),
]

# (tag, poses, frame durations in ms); Aseprite frames follow this order.
ANIMATIONS = [
    ("idle", IDLE, [220, 220, 220, 220]),
    ("attack", ATTACK, [160, 60, 180, 110, 120]),
    ("hit", HIT, [130, 170]),
    ("death", DEATH, [120, 140, 140, 160, 700]),
]


# Every frame is drawn 4 px right of the rig so a full thrust keeps its point on the canvas.
X_SHIFT = 4


def render(p):
    """Pose -> 48x48 grid of hex colours (None = transparent)."""
    part, info = frame(p)
    col = shade(part, info, p)
    dx, dy = X_SHIFT, p.get("drop", 0)
    out = [[None] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            if col[y][x] and 0 <= x + dx < W and 0 <= y + dy < H:
                out[y + dy][x + dx] = col[y][x]
    return out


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
        bg = [62, 53, 70, 255]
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
