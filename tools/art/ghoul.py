"""Ghoul / Necrofago (Biome I basic enemy): 48x48, faces left, Resurrect 64.

A hunched humanoid scavenger on all fours: gaunt grey-violet corpse skin
(#3e3546 / #625565 / #7f708a), ridged spine and ribs, thin dark hair, long claws and two
ember eyes. Light from the top-left, selective outline (dark on the bottom-right contour,
skin shadow on the top-left one), feet and hands on row 44 like the other creatures.

Usage: python ghoul.py OUT_DIR [--preview SCALE]
Writes one 1x PNG per frame (f01.png...) in tag order and prints the tag ranges and
durations; --preview also writes a scaled filmstrip.
"""

import struct
import sys
import zlib
from pathlib import Path

W = H = 48
OUT = "#2e222f"
RAMPS = {
    "skin": ["#625565", "#7f708a", "#9babb2"],
    "skin_far": ["#3e3546", "#625565", "#7f708a"],
}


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

    lx, b = p.get("lean", 0), p.get("bob", 0)
    up = p.get("jump", 0)  # whole body off the ground

    def body(pt):
        return (pt[0] + lx, pt[1] + b - up)

    def limb(name, root, joint, end, r0, r1, r2):
        j = body(joint) if name.startswith(("arm", "leg")) else joint
        capsule(name, root, j, r0, r1)
        capsule(name, j, end, r1, r2)

    sh, hip = body(p["shoulder"]), body(p["hip"])
    sh_far, hip_far = (sh[0] + 3, sh[1]), (hip[0] + 2, hip[1] - 1)

    def ground(pt):
        return (pt[0], pt[1] - up)

    # --- far limbs (behind the body) ---
    hf = ground(p["hand_far"])
    limb("arm_far", sh_far, p["elbow_far"], hf, 1.4, 1.1, 1.0)
    ell("hand_far", hf[0] - 1, hf[1] + 0.5, 2.0, 1.2)
    af = ground(p["ankle_far"])
    limb("leg_far", hip_far, p["knee_far"], af, 2.3, 1.5, 1.1)
    capsule("leg_far", af, (af[0] - 5, af[1] + 0.8), 1.2)

    # --- torso: shoulder blades are the high point, the back sags to a low pelvis ---
    ell("torso", sh[0] + 2, sh[1] - 0.5, 4.4, 3.8)
    capsule("torso", (sh[0] + 3, sh[1]), hip, 3.0, 2.6)
    ell("torso", hip[0] + 1, hip[1] + 0.5, 3.0, 3.0)  # haunch
    # spine ridge: knuckles of vertebrae breaking the top contour
    tops = {}
    for x in range(W):
        for y in range(H):
            if part[y][x] == "torso":
                tops[x] = y
                break
    for x in range(int(sh[0]) - 1, int(hip[0]) + 2, 3):
        if x in tops:
            put("ridge", x, tops[x] - 1)

    # --- near hind leg: thigh down and forward to a knee near the ground, shin folds back ---
    an = ground(p["ankle"])
    limb("leg", hip, p["knee"], an, 2.5, 1.6, 1.2)
    capsule("leg", an, (an[0] - 6, an[1] + 0.8), 1.3)

    # --- head: big skull hanging below the shoulders, jaw dropped open ---
    hx, hy = body(p["head"])
    capsule("neck", (sh[0], sh[1] + 1), (hx + 2, hy - 1), 1.8, 1.5)
    ell("head", hx, hy, 4.8, 4.4)
    jaw = p.get("jaw", 0)
    capsule("jaw", (hx + 1, hy + 3), (hx - 3, hy + 5 + jaw), 1.6, 1.2)
    # stringy hair breaking the top of the skull and hanging behind it
    for (dx, dy, n) in ((-1, -5, 1), (1, -5, 3), (3, -4, 5), (4, -2, 4), (0, -5, 2)):
        for i in range(n):
            put("hair", int(hx + dx + (i // 2)), int(hy + dy + i))

    # --- near arm: shoulder, elbow bent back, long forearm, spread hand ---
    hn = ground(p["hand"])
    limb("arm", (sh[0] - 1, sh[1] + 1), p["elbow"], hn, 1.7, 1.3, 1.1)
    ell("hand", hn[0] - 1.5, hn[1] + 0.5, 2.4, 1.3)
    for (dx, dy) in ((-4, 1), (-3, 1)):  # claw tips reach forward off the fingers
        put("claw", int(hn[0]) + dx, int(hn[1]) + dy)
    for (dx, dy) in ((-3, 1),):
        put("claw", int(hf[0]) + dx, int(hf[1]) + dy)

    info = {"normal": normal, "head": (hx, hy), "sh": sh, "hip": hip, "jaw": jaw}
    return part, info


MAT = {"torso": "skin", "head": "skin", "jaw": "skin", "neck": "skin", "arm": "skin",
       "leg": "skin", "hand": "skin", "arm_far": "skin_far", "leg_far": "skin_far",
       "hand_far": "skin_far", "ridge": "skin"}
FAR = {"arm_far", "leg_far", "hand_far"}


def shade(part, info, p):
    """Colour the part grid: volume shading, ribs, spine, hair, face, selective outline."""
    col = [[None] * W for _ in range(H)]

    def empty(x, y):
        return not (0 <= x < W and 0 <= y < H) or part[y][x] is None

    for y in range(H):
        for x in range(W):
            n = part[y][x]
            if n is None:
                continue
            if n in ("claw", "hair"):
                col[y][x] = "#c7dcd0" if n == "claw" else "#45293f"
                continue
            r = RAMPS[MAT[n]]
            nrm = info["normal"].get((x, y))
            s = 1
            if nrm is not None:
                lit = -0.6 * nrm[0] - 0.8 * nrm[1]
                s = 2 if lit > 0.35 else (0 if lit < -0.35 else 1)
            col[y][x] = r[s]

    # ribs: four curved dark strokes on the flank behind the shoulder
    (sx, sy) = info["sh"]
    for i in range(4):
        x0 = int(sx + 5 + i * 2)
        for j, dy in enumerate((1, 2, 3)):
            x, y = x0 + (j == 2), int(sy + dy)
            if part[y][x] == "torso":
                col[y][x] = RAMPS["skin"][0]
    for y in range(H):
        for x in range(W):
            if part[y][x] == "ridge":
                col[y][x] = "#c7dcd0"
            elif part[y][x] == "hair":
                col[y][x] = "#45293f"
    # face: dark brow socket with two ember eyes, open mouth with a few teeth
    hx, hy = info["head"]
    ex, ey = int(hx - 2), int(hy - 1)
    for (x, y) in ((ex - 1, ey), (ex, ey), (ex + 1, ey), (ex + 2, ey), (ex - 1, ey - 1),
                   (ex, ey - 1), (ex + 1, ey - 1)):
        col[y][x] = OUT
    col[ey][ex - 1] = "#fb6b1d"
    col[ey][ex + 1] = "#fb6b1d"
    my = int(hy + 3)
    for x in range(int(hx) - 4, int(hx) + 1):
        for y in range(my, my + 1 + info["jaw"]):
            if part[y][x] in ("head", "jaw"):
                col[y][x] = OUT
    for x in (int(hx) - 3, int(hx) - 1):
        col[my][x] = "#c7dcd0"

    # selective outline on the contour
    for y in range(H):
        for x in range(W):
            n = part[y][x]
            if n is None or n in ("claw", "ridge", "hair"):
                continue
            if empty(x + 1, y) or empty(x, y + 1):
                col[y][x] = OUT
            elif empty(x - 1, y) or empty(x, y - 1):
                if col[y][x] not in ("#fb6b1d", "#f9c22b", "#c7dcd0"):
                    col[y][x] = RAMPS[MAT[n]][0] if n in FAR else RAMPS[MAT[n]][1]
    for (x, y, h) in p.get("fx", []):
        if 0 <= x < W and 0 <= y < H:
            col[y][x] = h
    return col


BASE = {
    "shoulder": (18, 26), "hip": (34, 31), "head": (11, 35),
    "elbow": (20, 35), "hand": (15, 42), "elbow_far": (24, 35), "hand_far": (21, 42),
    "knee": (27, 39), "ankle": (36, 42), "knee_far": (31, 38), "ankle_far": (40, 42),
}


def pose(**kw):
    """BASE (the crouch every animation starts from) with some keys overridden."""
    q = dict(BASE)
    q.update(kw)
    return q


def speed_lines(x0, ys, n):
    """Short horizontal streaks trailing behind a leap (to the right of x0)."""
    return [(x0 + i, y, "#9babb2") for y in ys for i in range(n)]


def swipe(cx, cy):
    """A claw-rake smear: two parallel arcs sweeping down and forward into the claw tip."""
    arc = [(3, -5), (2, -4), (1, -3), (0, -2), (0, -1)]
    pts = [(cx + dx, cy + dy, "#c7dcd0") for dx, dy in arc]
    pts += [(cx + dx + 2, cy + dy, "#9babb2") for dx, dy in arc[:4]]
    return pts


IDLE = [pose(), pose(bob=1), pose(bob=1, jaw=1), pose(jaw=1)]

ATTACK = [
    # anticipation: sinks onto the haunches, weight back, jaw shut
    pose(lean=2, bob=2),
    # leap: off the ground, arms thrown forward, legs trailing, streaks behind
    pose(lean=-5, jump=5, jaw=2, hand=(4, 34), hand_far=(7, 35), knee=(38, 31),
         knee_far=(40, 30), ankle=(42, 37), ankle_far=(43, 36),
         fx=speed_lines(40, (24,), 3) + speed_lines(41, (28,), 2)),
    # swipe (held): near arm rakes forward and down, smear in front of the claws
    pose(lean=-6, jump=2, jaw=2, hand=(6, 38), hand_far=(11, 41), ankle=(34, 42),
         ankle_far=(38, 41), fx=swipe(2, 36)),
    # landing: crouched low, forward of the start
    pose(lean=-6, bob=2, jaw=1, hand=(8, 42), hand_far=(14, 42), ankle=(32, 42),
         ankle_far=(36, 42)),
    # recover toward the idle crouch
    pose(lean=-2, bob=1, hand=(13, 42), hand_far=(19, 42), ankle=(35, 42), ankle_far=(39, 42)),
]

HIT = [
    # recoil: struck from the front, head snaps up and back, jaw open
    pose(lean=3, head=(13, 32), jaw=2),
    # recover
    pose(lean=1, bob=1, jaw=1),
]

DEATH = [
    # recoil: rears back harder than a hit, head thrown up, rump sinking
    pose(lean=4, bob=1, head=(14, 29), jaw=2),
    # legs give: hips sink, head drops
    pose(lean=2, bob=3, head=(12, 34), jaw=2, knee=(26, 37), knee_far=(30, 36)),
    # collapse: chest hits the ground, arms buckle, hind legs start to slide back
    pose(lean=1, bob=6, head=(11, 31), jaw=1, knee=(32, 34), knee_far=(35, 33),
         ankle=(39, 43), ankle_far=(41, 42),
         elbow=(18, 32), elbow_far=(22, 32), hand=(12, 43), hand_far=(18, 43)),
    # down: chest and head on the ground, one hind leg folded, the other stretched out
    pose(lean=0, bob=7, shoulder=(18, 30), head=(9, 31), jaw=0, knee=(30, 35),
         knee_far=(40, 34), elbow=(16, 32), elbow_far=(21, 32), hand=(8, 43),
         hand_far=(15, 43), ankle=(37, 43), ankle_far=(43, 42)),
    # final hold, jaw slack on the ground
    pose(lean=0, bob=7, shoulder=(18, 30), head=(9, 30), jaw=1, knee=(30, 35),
         knee_far=(40, 34), elbow=(16, 32), elbow_far=(21, 32), hand=(8, 43),
         hand_far=(15, 43), ankle=(37, 43), ankle_far=(43, 42)),
]

# (tag, poses, frame durations in ms); Aseprite frames follow this order.
ANIMATIONS = [
    ("idle", IDLE, [200, 180, 220, 180]),
    ("attack", ATTACK, [180, 70, 160, 110, 130]),
    ("hit", HIT, [130, 170]),
    ("death", DEATH, [120, 130, 130, 180, 700]),
]

# Every frame is drawn 5 px right of the rig so the leap keeps the head on the canvas.
X_SHIFT = 5


def render(p):
    """Pose -> 48x48 grid of hex colours (None = transparent)."""
    part, info = frame(p)
    col = shade(part, info, p)
    out = [[None] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            if col[y][x] and 0 <= x + X_SHIFT < W:
                out[y][x + X_SHIFT] = col[y][x]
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
