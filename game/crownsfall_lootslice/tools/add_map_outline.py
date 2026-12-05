"""Tab overlay outline for kit-built zones (11-29): their walkable area is the whole canvas (trees and rocks are
obstacles), so the outline is drawn from the roads and clearings (splat R = flagstone, G = dirt), smoothed.
Painted zones get theirs from their walkable polygons in campaign_build.py.
usage: python tools/add_map_outline.py [zone ...]   (default: every kit zone with a splat)"""
import json, glob, os, sys
import numpy as np, cv2
from PIL import Image
zs = sys.argv[1:] or [os.path.basename(p)[:-5] for p in glob.glob("assets/zones/*.json")]
n = 0
for k in zs:
    p = f"assets/zones/{k}.json"
    try: z = json.load(open(p))
    except Exception: continue
    if not (z.get("kit") and z.get("splat")): continue
    a = np.asarray(Image.open("assets/zones/" + z["splat"]).convert("RGB"))
    m = ((a[..., 0] > 90) | (a[..., 1] > 90)) & (a[..., 2] < 128)
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    s = z["size"][0] / m.shape[1]
    cs, _ = cv2.findContours(m, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    out = []
    for c in cs:
        if cv2.contourArea(c) < 30: continue
        ap = cv2.approxPolyDP(c, 1.0, True).reshape(-1, 2)
        if len(ap) >= 3: out.append([[int(x * s), int(y * s)] for x, y in ap])
    z["map_outline"] = out; json.dump(z, open(p, "w"), indent=1); n += 1
print("map outlines for", n, "kit zones")
