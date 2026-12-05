#!/usr/bin/env python3
"""Owner 12-04: recolour the in-game HUD art from bright bronze to the approved dark iron + darker gold palette.

Free (PIL), lossless. Reads the original bronze PNGs from git (commit BASE) so it can be re-run safely and writes
over assets/ui/arpg_hud/<name>.png. Each pixel's luminance goes through a gradient map: shadows become near-black
iron, midtones dark warm iron, and only the brightest highlights (bevel edges, filigree) keep a dark gold.
The corner pieces (statue + globe ring) use a softer map so the statues still read as aged stone/bronze.

Usage: python3 tools/recolor_hud_iron.py [--preview OUT.png]
"""
import io
import subprocess
import sys
from pathlib import Path

import json

from PIL import Image, ImageDraw, ImageFilter

BASE = "4c62ab4"
GAME = Path(__file__).resolve().parent.parent
DIR = "assets/ui/arpg_hud"

# luminance stop -> RGB. ui_skin.gd: IRON ~ (17,16,15), IRON_EDGE ~ (51,47,43), GOLD d4b06a, GOLD_DIM 7d6338
IRON_RAMP = [
    (0.00, (6, 5, 5)),
    (0.18, (16, 15, 14)),
    (0.38, (34, 31, 28)),
    (0.55, (56, 50, 42)),
    (0.70, (92, 74, 46)),
    (0.84, (138, 108, 60)),
    (1.00, (200, 164, 100)),
]
STATUE_RAMP = [
    (0.00, (7, 6, 6)),
    (0.20, (22, 20, 18)),
    (0.40, (46, 42, 37)),
    (0.60, (80, 72, 60)),
    (0.78, (122, 104, 76)),
    (0.90, (160, 132, 84)),
    (1.00, (206, 172, 112)),
]
FILES = {
    "hud2_frame": IRON_RAMP, "hud2_rail": IRON_RAMP, "hud2_pilaster": IRON_RAMP,
    "hud2_cap_belt": IRON_RAMP, "hud2_cap_skill": IRON_RAMP,
    "hud2_socket_potion": IRON_RAMP, "hud2_socket_skill": IRON_RAMP,
    "hud2_corner_left": STATUE_RAMP, "hud2_corner_right": STATUE_RAMP,
}


def lut(ramp):
    out = []
    for i in range(256):
        t = i / 255.0
        for (a, ca), (b, cb) in zip(ramp, ramp[1:]):
            if t <= b:
                k = (t - a) / (b - a) if b > a else 0.0
                out.append(tuple(round(ca[j] + (cb[j] - ca[j]) * k) for j in range(3)))
                break
    return out


def recolor(im: Image.Image, ramp) -> Image.Image:
    im = im.convert("RGBA")
    r, g, b, a = im.split()
    lum = Image.merge("RGB", (r, g, b)).convert("L")
    # stretch: the bronze art sits mostly in 0.15-0.85 luminance; normalise on its own opaque range
    px = [v for v, al in zip(lum.get_flattened_data(), a.get_flattened_data()) if al > 128]
    px.sort()
    lo = px[int(len(px) * 0.02)] if px else 0
    hi = px[int(len(px) * 0.995)] if px else 255
    span = max(1, hi - lo)
    lum = lum.point(lambda v: max(0, min(255, round((v - lo) * 255 / span))))
    table = lut(ramp)
    rr = lum.point([c[0] for c in table])
    gg = lum.point([c[1] for c in table])
    bb = lum.point([c[2] for c in table])
    return Image.merge("RGBA", (rr, gg, bb, a))


def keep_globe(src: Image.Image, out: Image.Image, side: str) -> Image.Image:
    """The life/mana globe glass is baked into the corner art: keep it in its original red/blue."""
    meta = json.loads((GAME / DIR / "hud2.json").read_text())[side]
    k = src.width / meta["size"][0]
    cx, cy, rx, ry = (v * k for v in meta["disc"])
    mask = Image.new("L", src.size, 0)
    pad = 3 * k
    ImageDraw.Draw(mask).ellipse((cx - rx - pad, cy - ry - pad, cx + rx + pad, cy + ry + pad), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(1.5 * k))
    return Image.composite(src, out, mask)


def original(path: str) -> Image.Image:
    data = subprocess.run(["git", "show", f"{BASE}:./{path}"], cwd=GAME, check=True, capture_output=True).stdout
    if data.startswith(b"version https://git-lfs"):
        data = subprocess.run(["git", "lfs", "smudge"], cwd=GAME, input=data, check=True, capture_output=True).stdout
    return Image.open(io.BytesIO(data))


def main() -> None:
    preview = sys.argv[sys.argv.index("--preview") + 1] if "--preview" in sys.argv else ""
    tiles = []
    for name, ramp in FILES.items():
        for suffix in ("", "@2x"):
            rel = f"{DIR}/{name}{suffix}.png"
            src = original(rel)
            out = recolor(src, ramp)
            if name.startswith("hud2_corner_"):
                out = keep_globe(src.convert("RGBA"), out, name.rsplit("_", 1)[1])
            if preview:
                if suffix == "@2x":
                    tiles.append((src.convert("RGBA"), out))
            else:
                out.save(GAME / rel, optimize=True)
                print("wrote", rel, out.size)
    if preview:
        w = sum(max(s.width, o.width) for s, o in tiles) + 10 * len(tiles)
        h = max(s.height for s, _ in tiles) * 2 + 10
        sheet = Image.new("RGBA", (w, h), (90, 90, 90, 255))
        x = 0
        for s, o in tiles:
            sheet.alpha_composite(s, (x, 0))
            sheet.alpha_composite(o, (x, h // 2 + 5))
            x += max(s.width, o.width) + 10
        sheet.save(preview)
        print("preview", preview, sheet.size)


if __name__ == "__main__":
    main()
