"""Walkable polygons traced from a painted zone master (free, local, 11-28).

The master follows its layout plan (tools/draw_painted_plan.py) closely but not exactly, so the plan's walk_seed.json
is only a prior. This learns which colours are road/clearing in *this* painting and traces them:
  1. k-means the master (Lab colour + local texture) into clusters;
  2. a cluster is "ground" when most of its pixels fall inside the plan's (eroded) walkable area;
  3. ground pixels within reach of the plan's walkable area (dilated) form the walk mask; it is smoothed, small
     specks dropped, and only the parts connected to the hub, exits, POIs and boss are kept (isolated clearings
     with no road to them would be unreachable);
  4. exits: the plan's edge exit moves along its edge to where this painting's road actually leaves the map;
     hub/POIs/boss/arrivals snap to the nearest walk pixel;
  5. rings (a road looping round a block of buildings) are cut open so no polygon has a hole, then each piece is
     grown a few pixels so neighbours overlap (the nav links overlapping polygons) and simplified.
writes <dir>/walk.json (+ <dir>/walk_check.jpg overlay to eyeball).
usage: python tools/auto_walk.py <dir> <master.png> [--k 14] [--reach 70] [--min_ground 0.55]"""
import json, sys, math
import numpy as np, cv2
from scipy.cluster.vq import kmeans2

d, master = sys.argv[1], sys.argv[2]
arg = lambda n, v: type(v)(sys.argv[sys.argv.index(n) + 1]) if n in sys.argv else v
K, REACH, MING = arg("--k", 16), arg("--reach", 2000), arg("--min_ground", 0.5)
CW, CH = 13533, 5808
seed = json.load(open(f"{d}/walk_seed.json"))
img = cv2.imread(master); WW = 1280; s = WW / img.shape[1]
im = cv2.resize(img, (WW, int(img.shape[0] * s)), interpolation=cv2.INTER_AREA); h, w = im.shape[:2]
f = w / CW                                   # canvas px -> work px
lab = cv2.cvtColor(cv2.GaussianBlur(im, (5, 5), 0), cv2.COLOR_BGR2LAB).astype(np.float32)
g = cv2.cvtColor(im, cv2.COLOR_BGR2GRAY).astype(np.float32)
tex = np.sqrt(np.maximum(cv2.blur(g * g, (9, 9)) - cv2.blur(g, (9, 9)) ** 2, 0))
feat = np.dstack([lab[..., 0] * 0.6, lab[..., 1], lab[..., 2], tex * 1.2]).reshape(-1, 4)

prior = np.zeros((h, w), np.uint8)
for p in seed["walkable"]: cv2.fillPoly(prior, [(np.array(p) * f).round().astype(np.int32)], 1)
core = cv2.erode(prior, np.ones((7, 7), np.uint8))
away = cv2.dilate(prior, np.ones((41, 41), np.uint8)) == 0
np.random.seed(3)
cent, lbl = kmeans2(feat[::7], K, minit="++", seed=3)
lbl = np.argmin(((feat[:, None, :] - cent[None]) ** 2).sum(-1), 1).reshape(h, w)
ground = np.zeros((h, w), bool)
for c in range(K):
    a = (lbl == c); n_in = (a & (core > 0)).sum(); n_out = (a & away).sum()
    if n_in > 0.002 * a.size and n_in / max(1, n_in + n_out) > MING: ground |= a
near = (cv2.dilate(prior, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * REACH + 1, 2 * REACH + 1))) > 0) if REACH < 300 else np.ones_like(prior, bool)
m = (ground & near).astype(np.uint8)
m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9)))
m = cv2.morphologyEx(m, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (11, 11)))

# clearings the plan asked for but whose paint the clusters missed: grow them from their centre by colour
blur = cv2.GaussianBlur(im, (7, 7), 0)
for poly in seed["walkable"]:
    if len(poly) < 16: continue                 # only the plan's round clearings, never its corridor strips
    P = (np.array(poly) * f).astype(np.int32); cx, cy = P.mean(0).astype(int)
    if not (0 <= cx < w and 0 <= cy < h) or m[cy, cx]: continue
    area = cv2.contourArea(P)
    if area < 1500: continue
    lim = np.zeros((h, w), np.uint8); cv2.fillPoly(lim, [P], 1); lim = cv2.dilate(lim, np.ones((15, 15), np.uint8))
    ff = np.ones((h + 2, w + 2), np.uint8); ff[1:-1, 1:-1] = 1 - lim
    cv2.floodFill(blur.copy(), ff, (int(cx), int(cy)), 0, (16, 16, 16), (16, 16, 16), 4 | cv2.FLOODFILL_FIXED_RANGE | cv2.FLOODFILL_MASK_ONLY | (255 << 8))
    grown = (ff[1:-1, 1:-1] == 255)
    if 0.3 * area < grown.sum() < 1.4 * area and not grown[0].any() and not grown[-1].any(): m |= cv2.morphologyEx(grown.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
CLIP = arg("--clip_bottom", 1.0)          # coast zones: the sea strip along the bottom is never ground
if CLIP < 1.0: m[int(CLIP * h):, :] = 0
def snap(p):
    x, y = int(p[0] * f), int(p[1] * f)
    ys, xs = np.nonzero(m)
    if len(xs) == 0: return [x, y]
    i = np.argmin((xs - x) ** 2 + (ys - y) ** 2); return [int(xs[i]), int(ys[i])]
# exits: slide along the edge to where the painting's road meets it (nearest walk run on that edge)
exits, arrive = {}, {}
for to, poly in seed["exits"].items():
    xs = [q[0] for q in poly]; ys = [q[1] for q in poly]; cx, cy = (min(xs) + max(xs)) / 2 * f, (min(ys) + max(ys)) / 2 * f
    side = "L" if min(xs) <= 1 else "R" if max(xs) >= CW - 1 else "T" if min(ys) <= 1 else "B"
    band = {"L": m[:, :18].any(1), "R": m[:, -18:].any(1), "T": m[:18, :].any(0), "B": m[-18:, :].any(0)}[side]
    idx = np.nonzero(band)[0]; ref = cy if side in "LR" else cx
    if len(idx) and abs(idx[np.argmin(abs(idx - ref))] - ref) < 0.18 * len(band):
        # the centre of the run containing the nearest edge pixel
        j = idx[np.argmin(abs(idx - ref))]; a = b = j
        while a - 1 in idx: a -= 1
        while b + 1 in idx: b += 1
        c = (a + b) / 2
    else:
        c = ref                        # no road at that edge: keep the plan's spot and carve a lane in (below)
    C = c / f
    if side == "L": P = [[0, C - 380], [260, C - 380], [260, C + 380], [0, C + 380]]; A = [760, C]
    elif side == "R": P = [[CW - 260, C - 380], [CW, C - 380], [CW, C + 380], [CW - 260, C + 380]]; A = [CW - 760, C]
    elif side == "T": P = [[C - 420, 0], [C + 420, 0], [C + 420, 240], [C - 420, 240]]; A = [C, 700]
    else: P = [[C - 420, CH - 240], [C + 420, CH - 240], [C + 420, CH], [C - 420, CH]]; A = [C, CH - 700]
    exits[to] = [[int(min(max(v[0], 0), CW)), int(min(max(v[1], 0), CH))] for v in P]
    # make sure the exit mouth and arrival are walk (a short lane from the edge to the nearest walk)
    E = [int((P[0][0] + P[2][0]) / 2 * f), int((P[0][1] + P[2][1]) / 2 * f)]
    cv2.circle(m, (int(A[0] * f), int(A[1] * f)), 30, 1, -1)
    cv2.line(m, tuple(E), (int(A[0] * f), int(A[1] * f)), 1, 44)
    tgt = snap([A[0], A[1]]) if False else None
    arrive[to] = [int(A[0]), int(A[1])]
# keep every sizeable open area (owner 11-28: anything that looks walkable is walkable) plus whatever holds a key point
keys = [seed["hub"]] + seed["pois"] + ([seed["boss"]] if seed.get("boss") else []) + list(arrive.values())
n, cc, st, _ = cv2.connectedComponentsWithStats(m)
keep = {c for c in range(1, n) if st[c, cv2.CC_STAT_AREA] > 0.0035 * h * w}
for p in keys:
    q = snap(p); keep.add(cc[q[1], q[0]])
m = np.isin(cc, list(keep - {0})).astype(np.uint8)
# joins: link separate kept parts by the shortest lane between any two of them (nearest-first, like a spanning tree)
def link_parts(max_gap=14):
    """Owner 11-28: no invented routes across the painting. Separate parts are joined only across small gaps (a stair
    lip, a doorway, a kerb: <= max_gap work px, ~150 canvas px); a part with no painted way to it is left out."""
    global m
    while True:
        n, cc = cv2.connectedComponents(m)
        q = snap(seed["hub"]); hc = cc[q[1], q[0]]; main = (cc == hc)
        dt, lab = cv2.distanceTransformWithLabels((~main).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
        zy, zx = np.nonzero(main)
        best = None
        for c in range(1, n):
            if c == hc: continue
            ys, xs = np.nonzero(cc == c); i = np.argmin(dt[ys, xs])
            if dt[ys[i], xs[i]] <= max_gap and (best is None or dt[ys[i], xs[i]] < best[0]): best = (dt[ys[i], xs[i]], (int(xs[i]), int(ys[i])))
        if best is None: break
        p0 = best[1]; L = lab[p0[1], p0[0]] - 1
        cv2.line(m, p0, (int(zx[L]), int(zy[L])), 1, 18)
    n, cc = cv2.connectedComponents(m)
    q = snap(seed["hub"]); m = (cc == cc[q[1], q[0]]).astype(np.uint8)
link_parts()
hub = snap(seed["hub"]); pois = [snap(p) for p in seed["pois"]]; boss = snap(seed["boss"]) if seed.get("boss") else None
# fill small holes (pillars, props): only real rings round blocks need cutting
cs, hi = cv2.findContours(m, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
if hi is not None:
    for i, hh in enumerate(hi[0]):
        if hh[3] >= 0 and cv2.contourArea(cs[i]) < 2500: cv2.drawContours(m, cs, i, 1, -1)
# cut rings open: for every hole, a vertical cut from the hole up through the mask
cont, hier = cv2.findContours(m, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
cut = m.copy()
if hier is not None:
    for i, hh in enumerate(hier[0]):
        if hh[3] >= 0:                                   # a hole: cut the whole column through its middle;
            x, y, ww, hh2 = cv2.boundingRect(cont[i]); cx = x + ww // 2      # pieces re-overlap when grown below
            cut[:, cx - 1:cx + 2] = 0
n, cc = cv2.connectedComponents(cut)
polys = []
for c in range(1, n):
    piece = cv2.dilate((cc == c).astype(np.uint8), np.ones((9, 9), np.uint8)) & m
    cs, _ = cv2.findContours(piece, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    for c2 in cs:
        if cv2.contourArea(c2) < 60: continue
        ap = cv2.approxPolyDP(c2, 2.6, True).reshape(-1, 2)
        if len(ap) >= 3: polys.append([[int(round(x / f)), int(round(y / f))] for x, y in ap])
out = {"walkable": polys, "exits": exits, "arrive": arrive, "hub": [int(hub[0] / f), int(hub[1] / f)],
       "pois": [[int(p[0] / f), int(p[1] / f)] for p in pois]}
if boss: out["boss"] = [int(boss[0] / f), int(boss[1] / f)]
json.dump(out, open(f"{d}/walk.json", "w"))
vis = im.copy(); ov = vis.copy()
for p in polys: cv2.fillPoly(ov, [(np.array(p) * f).astype(np.int32)], (60, 220, 60))
vis = cv2.addWeighted(ov, 0.35, vis, 0.65, 0)
for p in polys: cv2.polylines(vis, [(np.array(p) * f).astype(np.int32)], True, (0, 255, 0), 1)
for to, P in exits.items(): cv2.polylines(vis, [(np.array(P) * f).astype(np.int32)], True, (0, 0, 255), 3)
for p in [out["hub"]] + out["pois"] + ([out["boss"]] if boss else []): cv2.circle(vis, (int(p[0] * f), int(p[1] * f)), 8, (255, 0, 255), -1)
for p in arrive.values(): cv2.circle(vis, (int(p[0] * f), int(p[1] * f)), 8, (0, 255, 255), -1)
cv2.imwrite(f"{d}/walk_check.jpg", vis, [cv2.IMWRITE_JPEG_QUALITY, 80])
lost = [to for to, A in arrive.items() if not m[min(h - 1, int(A[1] * f)), min(w - 1, int(A[0] * f))]]
if lost: print("WARNING exits with no painted route to the hub:", lost)
print(d, "polys", len(polys), "verts", sum(len(p) for p in polys), "exits", list(exits))
