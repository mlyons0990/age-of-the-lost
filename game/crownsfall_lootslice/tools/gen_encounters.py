#!/usr/bin/env python3
"""Scatter monster packs over a built kit zone and write them to data/encounters.json.

    python3 tools/gen_encounters.py <encounter spec .json>

Spec: {"zone": id, "levels": [lo, hi], "packs": n, "seed": s,
       "groups": [[weight, [types...], elite?], ...],   # a pack is one group picked by weight
       "fixed": [ ...pack dicts written as they are (guardians, bosses, set encounters)... ],
       "keep_clear": [[x, y, r], ...]}                     # spawn, waypoints, exits are added automatically
Packs land on walkable ground: off water (splat blue), clear of trunks/rocks (solids) and of each other.
"""
import json, math, os, random, sys
from PIL import Image
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
spec = json.load(open(sys.argv[1]))
zid = spec["zone"]
z = json.load(open(os.path.join(root, "assets/zones", zid + ".json")))
W, H = z["size"]
# kit zones: the splat's blue channel is water. Painted zones (no splat): their walkable polygons are the ground.
splat = Image.open(os.path.join(root, "assets/zones", z["splat"])).convert("RGB") if z.get("splat") else None
sw, sh = splat.size if splat else (1, 1)
def in_poly(x, y, poly):
    inside = False; j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]; xj, yj = poly[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / ((yj - yi) or 1e-9) + xi: inside = not inside
        j = i
    return inside
def on_walk(x, y): return any(in_poly(x, y, p) for p in z.get("walkable", []))
# painted zones: only ground the hero can actually reach from the zone spawn (hero radius eroded), so no pack sits on an
# island the traced walk left unconnected (11-29 reachability audit)
REACH = None
if not splat and z.get("walkable"):
    import numpy as _np, cv2 as _cv2
    _K = 8; _m = _np.zeros((H // _K + 2, W // _K + 2), _np.uint8)
    for _p in z["walkable"]: _cv2.fillPoly(_m, [(_np.array(_p) / _K).round().astype(_np.int32)], 1)
    _r = max(1, int(round(0.36 * float(z.get("ppm", 120)) / _K)))
    _er = _cv2.erode(_m, _cv2.getStructuringElement(_cv2.MORPH_ELLIPSE, (2 * _r + 1, 2 * _r + 1)))
    _n, _cc = _cv2.connectedComponents(_er)
    _sx, _sy = int(z["spawn"][0] / _K), int(z["spawn"][1] / _K)
    _ids = set(_np.unique(_cc[max(0, _sy - 15):_sy + 16, max(0, _sx - 15):_sx + 16])) - {0}
    REACH = _np.isin(_cc, list(_ids))
    _ow = on_walk
    def on_walk(x, y): return _ow(x, y) and bool(REACH[min(REACH.shape[0] - 1, int(y / _K)), min(REACH.shape[1] - 1, int(x / _K))])
rng = random.Random(spec.get("seed", 7))
clear = [list(c) for c in spec.get("keep_clear", [])]
clear.append([z["spawn"][0], z["spawn"][1], 700])
for w in z.get("waypoints", []): clear.append([w["at"][0], w["at"][1], 450])
for e in z.get("exits", []):
    pts = e["poly"]; clear.append([sum(q[0] for q in pts) / len(pts), sum(q[1] for q in pts) / len(pts), 600])
fixed = spec.get("fixed", [])
for f in fixed: clear.append([f["at"][0], f["at"][1], 650])

def ok(x, y):
    if not (300 < x < W - 300 and 350 < y < H - 300): return False
    for dx in (-140, 0, 140):
        for dy in (-80, 0, 80):
            if splat is None:
                if not on_walk(x + dx, y + dy): return False
                continue
            r, g, b = splat.getpixel((min(sw - 1, int((x + dx) / W * sw)), min(sh - 1, int((y + dy) / H * sh))))
            if b > 60: return False
    for s in z.get("solids", []):
        if math.hypot((x - s[0]), (y - s[1]) / 0.52) < s[2] + 160: return False
    for c in clear:
        if math.hypot(x - c[0], (y - c[1]) / 0.52) < c[2]: return False
    return True

groups = spec["groups"]; tot = sum(g[0] for g in groups)
packs = []
tries = 0
while len(packs) < spec["packs"] and tries < 40000:
    tries += 1
    x, y = rng.uniform(0, W), rng.uniform(0, H)
    if not ok(x, y): continue
    if any(math.hypot(x - p["at"][0], (y - p["at"][1]) / 0.52) < spec.get("spacing", 1100) for p in packs): continue
    k = rng.uniform(0, tot)
    for g in groups:
        k -= g[0]
        if k <= 0: break
    packs.append({"at": [int(x), int(y)], "types": list(g[1]), "elite": bool(g[2]) if len(g) > 2 else False})
enc_p = os.path.join(root, "data/encounters.json")
enc = json.load(open(enc_p))
enc[zid] = {"levels": spec["levels"], "packs": packs + fixed}
json.dump(enc, open(enc_p, "w"), indent=1)
print(zid, len(packs), "packs,", sum(len(p["types"]) for p in packs), "monsters, +", len(fixed), "fixed (", tries, "tries)")
