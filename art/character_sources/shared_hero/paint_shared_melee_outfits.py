"""Paint the Rogue and Cleric on the shared v2 atlas using AOTL's class portraits."""
import argparse
import hashlib
import math
from pathlib import Path

import numpy as np
from PIL import Image

from paint_shared_outfits import ATLAS_SHA256, CHARTS, SIZE, Panel

GOLD = "#b38a52"
GOLD_LIGHT = "#ddbc78"
GOLD_SHADOW = "#654529"
INDIGO = "#3d466d"
INDIGO_LIGHT = "#677aa4"
LEATHER = "#50382e"
LEATHER_EDGE = "#94664e"
IVORY = "#d8c9a8"
IVORY_SHADE = "#b5a388"
MAIL = "#949694"
MAIL_SHADOW = "#636b71"


class MeleePanel(Panel):
    def finish_for(self, color):
        if color in {GOLD, GOLD_LIGHT, GOLD_SHADOW}:
            return (255, 159, 118)
        if color in {MAIL, MAIL_SHADOW}:
            return (255, 171, 104)
        if color in {LEATHER, LEATHER_EDGE}:
            return (255, 192, 0)
        return (255, 223, 0)


def clasp(panel, x, y):
    panel.jewel(x, y, .023, (GOLD_SHADOW, GOLD, GOLD_LIGHT))


def sun(panel, x, y, radius):
    y_scale = panel.width / panel.height
    panel.circle(x, y, radius * .40, GOLD_LIGHT, .011)
    for ray in range(12):
        angle = math.tau * ray / 12
        dx, dy = math.cos(angle), math.sin(angle) * y_scale
        inner = radius * .54
        outer = radius if ray % 3 == 0 else radius * .82
        panel.line(((x + inner * dx, y + inner * dy),
                    (x + outer * dx, y + outer * dy)), GOLD, .009)
    clasp(panel, x, y)


def rogue_chest(panel):
    # The short indigo mantle and narrow leather torso match the Rogue portrait.
    panel.polygon(((0,0),(1,0),(1,.24),(.81,.27),(.63,.21),(.5,.30),
                   (.37,.21),(.19,.27),(0,.24)), INDIGO, GOLD, .012)
    panel.line(((0,.095),(.18,.109),(.34,.107),(.50,.18),(.66,.107),(.82,.109),(1,.095)),
               INDIGO_LIGHT,.022)
    panel.polygon(((.38,.27),(.50,.332),(.62,.27),(.60,.696),(.50,.73),(.40,.696)),
                  "#775246", GOLD_SHADOW, .013)
    panel.line(((.414,.315),(.425,.691)), LEATHER_EDGE, .009)
    panel.line(((.586,.315),(.575,.691)), LEATHER_EDGE, .009)
    for y in (.377,.449,.523,.601):
        panel.line(((.468,y),(.525,y+.045),(.538,y)), GOLD_LIGHT, .007)
    for x in (.385,.615):
        clasp(panel,x,.247)
    panel.band(.695,.769,"#3d2c27", LEATHER_EDGE)
    panel.polygon(((.456,.693),(.544,.693),(.544,.771),(.456,.771)), GOLD_SHADOW, GOLD_LIGHT, .010)
    panel.line(((.477,.732),(.529,.732)), GOLD, .014)
    for x in (.33,.62,.79):
        panel.polygon(((x,.756),(x+.085,.768),(x+.077,.907),(x+.008,.927)),LEATHER,LEATHER_EDGE,.009)
        clasp(panel,x+.043,.801)
    panel.polygon(((.429,.769),(.566,.769),(.559,.948),(.507,.986),(.435,.952)),INDIGO,GOLD,.008)
    panel.line(((.464,.816),(.507,.877),(.544,.815)),INDIGO_LIGHT,.011)


def cleric_chest(panel):
    # The pale vestment and central sun echo the class portrait and its shield.
    panel.polygon(((.305,.075),(.5,.028),(.695,.075),(.667,.69),
                   (.61,.935),(.50,.988),(.39,.935),(.333,.69)), IVORY, GOLD, .016)
    panel.line(((.346,.108),(.374,.683),(.423,.907),(.5,.942),(.577,.907),(.626,.683),(.654,.108)),
               IVORY_SHADE,.013)
    panel.polygon(((0,0),(1,0),(1,.16),(.83,.192),(.65,.193),(.5,.289),
                   (.35,.193),(.17,.192),(0,.16)),INDIGO,GOLD_LIGHT,.017)
    panel.line(((.261,.101),(.393,.134),(.50,.207),(.607,.134),(.739,.101)),INDIGO_LIGHT,.019)
    for x in (.33,.67):
        clasp(panel,x,.205)
    sun(panel,.5,.483,.112)
    panel.band(.697,.760,"#66503d",GOLD_SHADOW)
    panel.polygon(((.455,.697),(.546,.697),(.552,.753),(.451,.753)),GOLD,GOLD_LIGHT,.007)
    panel.line(((.482,.724),(.526,.724)),GOLD_SHADOW,.010)
    panel.line(((.474,.790),(.500,.841),(.530,.790)),GOLD,.011)
    panel.line(((.449,.852),(.501,.915),(.555,.852)),GOLD,.010)


def sleeve(panel, cleric):
    panel.band(.015,.209, IVORY_SHADE if cleric else INDIGO, GOLD)
    if cleric:
        panel.band(.22,.58, MAIL, MAIL_SHADOW)
        for row in range(6):
            y=.26+row*.053
            for col in range(8):
                x=(col+.5*(row%2)+.27)/8
                panel.circle(x,y,.056,MAIL_SHADOW,.005,stretch=.62)
    else:
        panel.line(((0,.222),(.25,.288),(.5,.317),(.76,.288),(1,.222)),INDIGO_LIGHT,.014)
        panel.band(.38,.47,"#40302b",LEATHER_EDGE)
        panel.line(((0,.537),(.33,.573),(.65,.547),(1,.589)),GOLD_SHADOW,.018)
    for top in (.047,.143):
        panel.band(top,top+.058,LEATHER,LEATHER_EDGE)
        clasp(panel,.5,top+.030)
    # The shared sleeve charts place the shoulder at the lower atlas edge.
    shoulder = IVORY if cleric else INDIGO
    lining = IVORY_SHADE if cleric else INDIGO_LIGHT
    panel.polygon(((0,.743),(.25,.695),(.5,.668),(.75,.695),(1,.743),(1,1),(0,1)),
                  shoulder,GOLD,.013)
    panel.line(((0,.785),(.25,.743),(.5,.720),(.75,.743),(1,.785)),lining,.016)


def lower_body(panel, cleric, boot):
    if boot:
        panel.band(.16,.31,MAIL if cleric else LEATHER,GOLD)
        panel.band(.56,.63,LEATHER,LEATHER_EDGE)
        panel.band(.81,.86,IVORY_SHADE if cleric else "#2e2423",GOLD_SHADOW)
    else:
        panel.polygon(((.33,.09),(.5,.06),(.67,.09),(.65,.86),(.50,.945),(.35,.86)),
                      INDIGO if cleric else LEATHER, GOLD_SHADOW, .013)
        panel.line(((.36,.11),(.39,.805),(.50,.891),(.60,.805),(.64,.11)),
                   IVORY_SHADE if cleric else LEATHER_EDGE,.014)
        panel.band(.685,.729,LEATHER,GOLD_SHADOW)


def paint(base, cleric):
    albedo = base.copy()
    material = Image.new("RGB",base.size,(255,221,0))
    for seed,(name,(x0,y0,x1,y1)) in enumerate(CHARTS.items()):
        width,height = x1-x0,y1-y0
        if name == "torso":
            panel = MeleePanel(width,height,INDIGO if cleric else LEATHER,seed,False)
            (cleric_chest if cleric else rogue_chest)(panel)
        elif name.endswith("sleeve"):
            panel = MeleePanel(width,height,IVORY_SHADE if cleric else LEATHER,seed,False)
            sleeve(panel,cleric)
        else:
            panel = MeleePanel(width,height,"#524940" if cleric else "#382b26",seed,False)
            lower_body(panel,cleric,name.endswith("boot"))
        for atlas,result in zip((albedo,material),panel.finish(width,height,name=="torso" or name.endswith("leg"))):
            gutter = np.pad(np.asarray(result),((6,6),(6,6),(0,0)),mode="edge")
            atlas.paste(Image.fromarray(gutter),(x0-6,SIZE-y1-6))
    return albedo,material


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("atlas",type=Path)
    parser.add_argument("output",type=Path)
    args = parser.parse_args()
    if hashlib.sha256(args.atlas.read_bytes()).hexdigest() != ATLAS_SHA256:
        parser.error("Use the verified shared neutral v2 atlas.")
    base = Image.open(args.atlas).convert("RGB")
    args.output.mkdir(parents=True,exist_ok=True)
    for class_name in ("Rogue","Cleric"):
        albedo,material = paint(base,class_name=="Cleric")
        stem = "AOTL_Shared_" + class_name
        albedo.save(args.output/(stem+"_Albedo.png"),optimize=True)
        material.save(args.output/(stem+"_Metallic_Roughness.png"),optimize=True)


if __name__ == "__main__":
    main()
