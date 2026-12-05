"""Layout plan + seed walk.json for a painted zone, from its existing kit layout (free, local, 11-28).

The kit zone (assets/zones/src/<key>.kitzone.json + data/campaign_built.json) already fixes where the roads, clearings,
rooms, landmarks and exits are, and the neighbouring zones arrive at those exits. This scales that layout onto the
painted canvas (13,533 x 5,808, the Grand City scale) and writes:
  plan_<key>.png   2400 x 1030 colour-coded plan, the composition reference for the Higgsfield master painting
  walk_seed.json   walkable polygons (roads buffered to painted width, clearings/rooms as ellipses), exit polygons,
                   arrival points, hub, POIs and boss spot, in canvas pixels. It is checked against the finished
                   painting and hand-corrected into walk.json (tools/campaign_build.py PAINTED reads walk.json).
usage: python tools/draw_painted_plan.py <key> <out_dir> [--palette wild|dungeon|coast|marsh|ruin]"""
import json, math, sys, os
from PIL import Image, ImageDraw, ImageFont
import random

CW, CH = 13533, 5808
PW, PH = 2400, 1030
ROAD_W = 470            # painted road width (px): ~3.9 m at 120 px/m, roomy for fights
key, out = sys.argv[1], sys.argv[2]
pal = sys.argv[sys.argv.index("--palette") + 1] if "--palette" in sys.argv else "wild"
z = json.load(open(f"assets/zones/src/{key}.kitzone.json"))
b = json.load(open("data/campaign_built.json"))[key]
W, H = z["size"]; sx, sy = CW / W, CH / H
S = lambda p: [int(p[0] * sx), int(p[1] * sy)]
k = PW / CW
P = lambda p: (p[0] * k, p[1] * k)

def ellipse(c, rx, ry, n=20):
    return [[int(c[0] + rx * math.cos(2 * math.pi * i / n)), int(c[1] + ry * math.sin(2 * math.pi * i / n))] for i in range(n)]
def quad(a, c, w):
    dx, dy = c[0] - a[0], c[1] - a[1]; L = math.hypot(dx, dy) or 1
    nx, ny = -dy / L * w / 2, dx / L * w / 2
    ex, ey = dx / L * w * 0.3, dy / L * w * 0.3          # overlap the next segment a little so the walk is continuous
    return [[int(a[0] - ex + nx), int(a[1] - ey + ny)], [int(c[0] + ex + nx), int(c[1] + ey + ny)],
            [int(c[0] + ex - nx), int(c[1] + ey - ny)], [int(a[0] - ex - nx), int(a[1] - ey - ny)]]
def clampc(p, m=0):
    return [min(CW - 1 - m, max(m, p[0])), min(CH - 1 - m, max(m, p[1]))]

walk = []
for p in z["paths"]:
    pts = [S(q) for q in p["pts"]]
    for a, c in zip(pts, pts[1:]):
        if math.hypot(c[0] - a[0], c[1] - a[1]) > 10: walk.append([clampc(q) for q in quad(a, c, ROAD_W)])
for pt in z["patches"]:
    c = S(pt["at"]); r = pt["r"] * sx * 1.05; sq = pt.get("squash", 0.5)
    walk.append([clampc(q) for q in ellipse(c, r, r * sq * 1.15 * sy / sx)])
hub = S(b["hub"]); pois = [S(p) for p in b["pois"]]
walk.append(ellipse(hub, 520, 300))
for p in pois: walk.append([clampc(q) for q in ellipse(p, 560, 320)])
exits, arrive = {}, {}
for e in b["exits"]:
    a = S(e["at"]); x, y = a
    if x < CW * 0.04: x = 0; poly = [[0, y - 380], [260, y - 380], [260, y + 380], [0, y + 380]]; inn = [760, y]
    elif x > CW * 0.96: x = CW; poly = [[CW - 260, y - 380], [CW, y - 380], [CW, y + 380], [CW - 260, y + 380]]; inn = [CW - 760, y]
    elif y < CH * 0.06: poly = [[x - 420, 0], [x + 420, 0], [x + 420, 240], [x - 420, 240]]; inn = [x, 700]
    else: poly = [[x - 420, CH - 240], [x + 420, CH - 240], [x + 420, CH], [x - 420, CH]]; inn = [x, CH - 700]
    exits[e["to"]] = [clampc(q) for q in poly]; arrive[e["to"]] = inn
    walk.append([clampc(q) for q in quad(inn, [min(max(x, 0), CW), min(max(y, 0), CH)], ROAD_W + 80)])
    walk.append(ellipse(inn, 380, 220))
boss = S(b["boss"]) if b.get("boss") else None
seed = {"walkable": walk, "exits": exits, "arrive": arrive, "hub": hub, "pois": pois}
if boss: seed["boss"] = boss
os.makedirs(out, exist_ok=True)
json.dump(seed, open(f"{out}/walk_seed.json", "w"))

# ---- the plan picture
BG = {"wild": (70, 96, 58), "dungeon": (34, 30, 36), "coast": (70, 96, 58), "marsh": (52, 74, 64), "ruin": (92, 86, 74)}[pal]
FILL = {"wild": (52, 78, 44), "dungeon": (20, 18, 22), "coast": (48, 76, 44), "marsh": (40, 60, 50), "ruin": (70, 66, 58)}[pal]
ROAD = {"wild": (214, 190, 140), "dungeon": (176, 160, 140), "coast": (214, 196, 150), "marsh": (170, 150, 110), "ruin": (226, 214, 186)}[pal]
OPEN = {"wild": (190, 200, 120), "dungeon": (150, 136, 118), "coast": (210, 200, 150), "marsh": (150, 160, 110), "ruin": (236, 224, 196)}[pal]
im = Image.new("RGB", (PW, PH), BG); d = ImageDraw.Draw(im); rnd = random.Random(key)
for i in range(1400 if pal != "dungeon" else 0):
    x, y, r = rnd.randrange(PW), rnd.randrange(PH), rnd.randrange(8, 22)
    d.ellipse([x - r, y - r, x + r, y + r], fill=tuple(c + rnd.randrange(-10, 10) for c in FILL))
for poly in walk:
    d.polygon([P(q) for q in poly], fill=OPEN)
for p in z["paths"]:
    pts = [P(S(q)) for q in p["pts"]]
    d.line(pts, fill=ROAD, width=int(ROAD_W * k * 0.8), joint="curve")
F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
names = [q["name"] for q in z.get("map_pois", []) if not any(q["name"] == ex.get("name") for ex in z["exits"])]
for nm, p in zip(names, pois):
    x, y = P(p); d.text((x - 60, y - 40), nm.upper(), fill=(255, 255, 255), font=F, stroke_width=2, stroke_fill=(0, 0, 0))
for e in z["exits"]:
    x, y = P(exits[e["to"]][0]); d.text((min(max(x - 20, 6), PW - 330), min(max(y + 6, 6), PH - 30)), "exit: " + e["name"], fill=(255, 90, 90), font=F, stroke_width=2, stroke_fill=(0, 0, 0))
if boss:
    x, y = P(boss); d.ellipse([x - 14, y - 14, x + 14, y + 14], outline=(255, 60, 60), width=4)
im.save(f"{out}/plan_{key}.png")
print(key, "walk polys", len(walk), "exits", list(exits), "pois", len(pois), "boss", boss)
