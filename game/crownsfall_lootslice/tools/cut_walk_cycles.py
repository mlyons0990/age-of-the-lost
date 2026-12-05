#!/usr/bin/env python3
"""Cut a looping walk cycle out of an enemy's walk video (art/higgsfield_2026-11/enemies/anim/<enemy>_walk.mp4:
the idle painting on flat green as the first frame, the creature walking in place, 12-04) into game frames:
find the stride that loops best, key out the green, crop every frame to one shared box (feet stay put), scale so the
creature matches its painted poses (frame 0 ~ the idle pose, IDLE_PX tall) and save
assets/enemies/poses/<enemy>_walk_NN.png. The monster plays them in order while it moves.

    python3 tools/cut_walk_cycles.py wolf bandit
"""
import json, os, subprocess, sys, tempfile, glob
import numpy as np
from PIL import Image

here = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.normpath(os.path.join(here, "../../../art/higgsfield_2026-11/enemies/anim"))
OUT = os.path.normpath(os.path.join(here, "../assets/enemies/poses"))
IDLE_PX = 512
FRAMES = 12

def key(rgb):
    a = rgb.astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    spill = g - np.maximum(r, b)
    alpha = np.clip(1.0 - (spill - 18.0) / 40.0, 0.0, 1.0)          # strong green -> transparent, soft edge
    g2 = np.minimum(g, np.maximum(r, b) + 6.0)                        # despill the fringe
    out = np.dstack([r, g2, b, alpha * 255.0])
    out[alpha < 0.06] = 0
    return out.clip(0, 255).astype(np.uint8)

meta_path = os.path.join(OUT, "poses.json")
meta = json.load(open(meta_path))
for enemy in sys.argv[1:]:
    tmp = tempfile.mkdtemp()
    subprocess.run(["ffmpeg", "-v", "error", "-i", os.path.join(SRC, enemy + "_walk.mp4"), os.path.join(tmp, "%03d.png")], check=True)
    fs = sorted(glob.glob(os.path.join(tmp, "*.png")))
    small = np.stack([np.asarray(Image.open(f).convert("L").resize((160, 160)), dtype=np.float32) for f in fs])
    best = min((np.abs(small[s] - small[s + p]).mean(), p, s) for p in range(10, 48) for s in range(4, len(fs) - p))
    _, period, start = best
    keyed = [key(np.asarray(Image.open(f).convert("RGB"))) for f in fs]
    h0 = Image.fromarray(keyed[0]).getbbox()
    k = IDLE_PX / float(h0[3] - h0[1])                                 # frame 0 is the idle painting
    pick = [start + round(i * period / FRAMES) for i in range(FRAMES)]
    ims = [Image.fromarray(keyed[i]) for i in pick]
    boxes = [im.getbbox() for im in ims]
    box = (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))
    for old in glob.glob(os.path.join(OUT, enemy + "_walk_[0-9][0-9].png")): os.remove(old)
    for i, im in enumerate(ims):
        im = im.crop(box)
        im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
        im.save(os.path.join(OUT, "%s_walk_%02d.png" % (enemy, i)))
    meta.setdefault("walk_cycles", {})[enemy] = {"frames": FRAMES, "size": [im.width, im.height], "stride_s": period / 24.0,
                                               "source": enemy + "_walk.mp4", "loop_frames": [start, start + period]}
    print(enemy, "period", period, "start", start, "frames", FRAMES, "size", im.size, "loop diff %.2f" % best[0])
json.dump(meta, open(meta_path, "w"), indent=1)
