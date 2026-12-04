"""Paint the Warrior and Mage class albedos on the shared v2 UV layout.

python paint_shared_outfits.py /path/to/AOTL_Shared_Hero_Albedo.png /path/to/output
Requires Pillow and NumPy. It writes derivative PNGs and leaves the source intact.
"""
import argparse
import hashlib
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageColor, ImageDraw

ATLAS_SHA256 = "3e7b7011f5b70bf01ff148a80d6c699182cc451a80c54904f58aa62916beea27"
SIZE = 1024
CHARTS = {
    "torso": (528, 535, 1004, 1000),
    "left_sleeve": (528, 276, 754, 514),
    "right_sleeve": (776, 276, 1004, 514),
    "left_leg": (528, 16, 673, 256),
    "right_leg": (691, 16, 836, 256),
    "left_boot": (856, 136, 1004, 256),
    "right_boot": (856, 16, 1004, 116),
}

# G holds roughness and B holds metallic to match glTF's material convention.
STEEL = {
    "#454956", "#4a4e5b", "#3d4352", "#2b313e", "#707888", "#383f4f",
    "#9ba2ad", "#505969", "#727887", "#626a79", "#4b5566", "#353c4e",
    "#646c7e", "#555e73", "#464f65", "#4e5565", "#657088", "#9e9586",
    "#b6b2a4", "#b0a794",
}
BRASS = {"#a78650", "#d9bb7c", "#604c34", "#ab925e", "#88704e", "#89704b"}

class Panel:
    """Normalized art coordinates. Draw at double resolution for clean seams."""
    def __init__(self, width, height, color, seed, mage):
        self.width, self.height = width*2, height*2
        y, x = np.mgrid[0:self.height, 0:self.width]
        variation = .95 + .09 * np.cos((x/self.width-.5)*math.tau)
        variation += .022 * np.sin(x*.59) * np.sin(y*.61)
        variation += np.random.default_rng(seed).normal(0, .010, x.shape)
        rgb = np.array(ImageColor.getrgb(color))
        self.image = Image.fromarray(np.uint8(np.clip(variation[...,None]*rgb, 0, 255)))
        self.draw = ImageDraw.Draw(self.image)
        self.mage = mage
        self.seed = seed
        self.material = Image.new("RGB", self.image.size, (255, 221, 0))
        self.material_draw = ImageDraw.Draw(self.material)

    def finish_for(self, color):
        if not self.mage and color in STEEL:
            return (255, 153, 132)
        if color in BRASS:
            return (255, 183, 24) if self.mage else (255, 161, 110)
        return (255, 220, 0)

    def coords(self, points):
        return [(x*self.width,y*self.height) for x,y in points]

    def polygon(self, points, fill, edge=None, width=.006):
        p=self.coords(points)
        self.draw.polygon(p,fill=fill)
        self.material_draw.polygon(p,fill=self.finish_for(fill))
        if edge:
            line_width=max(1,round(width*self.width))
            self.draw.line(p+[p[0]],fill=edge,width=line_width,joint="curve")
            self.material_draw.line(p+[p[0]],fill=self.finish_for(edge),width=line_width,joint="curve")

    def line(self, points, color, width=.005):
        points=self.coords(points)
        line_width=max(1,round(width*self.width))
        self.draw.line(points,fill=color,width=line_width,joint="curve")
        self.material_draw.line(points,fill=self.finish_for(color),width=line_width,joint="curve")

    def band(self, top, bottom, color, edge=None):
        self.polygon(((0,top),(1,top),(1,bottom),(0,bottom)),color,edge)

    def jewel(self, x, y, radius, colors):
        # Use pixel-scaled y offsets so a stud stays round in the atlas.
        h=radius*self.width/self.height
        self.polygon(((x-radius,y),(x,y-h),(x+radius,y),(x,y+h)),colors[0],colors[1])
        self.polygon(((x-radius*.42,y),(x,y-h*.53),(x+radius*.40,y),(x,y+h*.28)),colors[2])

    def circle(self,x,y,r,color,width=.005,stretch=1.0):
        rx=r*self.width
        ry=rx*stretch
        box=(x*self.width-rx,y*self.height-ry,x*self.width+rx,y*self.height+ry)
        line_width=max(1,round(width*self.width))
        self.draw.ellipse(box,outline=color,width=line_width)
        self.material_draw.ellipse(box,outline=self.finish_for(color),width=line_width)

    def finish(self, width, height, front_center=False):
        # A restrained grain over the painted fields keeps the panel detail
        # legible without painting a light source into the atlas.
        y,x=np.mgrid[0:self.height, 0:self.width]
        grain=.98 + .018*np.cos(x*.061+y*.038) + .018*np.sin(x*.027-y*.042)
        grain += np.random.default_rng(self.seed+32).normal(0,.007,x.shape)
        paint=Image.fromarray(np.uint8(np.clip(np.asarray(self.image)*grain[...,None],0,255)))
        panels=[]
        for image in (paint,self.material):
            out=image.resize((width,height),Image.Resampling.LANCZOS)
            if front_center:
                # The front sits on the U wrap. Split the painted front
                # only after drawing the motifs on one contiguous panel.
                out=Image.fromarray(np.roll(np.asarray(out),width//2,axis=1))
            panels.append(out)
        return panels

GOLD="#a78650"
GOLD_LIGHT="#d9bb7c"
GOLD_DARK="#604c34"
PALE="#d4c5a3"
INK="#21243a"

def warrior_chest(p):
    # Blue tabard over a riveted, cool forged cuirass. Back straps repeat at
    # the circumferential atlas boundary.
    for edge in (0.0,1.0):
        inward=1 if edge==0 else -1
        for i in range(6):
            y=.22+i*.074
            p.polygon(((edge,y),(edge+inward*.158,y-.013),(edge+inward*.164,y+.035),(edge,y+.059)),
                      ["#454956","#4a4e5b","#3d4352"][i%3],"#262b3a",.004)
        p.line(((edge+inward*.065,.1),(edge+inward*.085,.50),(edge+inward*.15,.79)),
               "#2d2632",.032)
        p.line(((edge+inward*.056,.1),(edge+inward*.075,.50),(edge+inward*.14,.79)),
               "#89704b",.005)

    chest=[(.29,.29),(.344,.205),(.411,.18),(.50,.23),(.589,.18),(.656,.205),(.71,.29),
           (.70,.55),(.63,.70),(.50,.76),(.37,.70),(.30,.55)]
    p.polygon(chest,"#2b313e","#242636",.015)
    for side in (-1,1):
        def q(x,y): return .5+side*x,y
        face=[q(.009,.24),q(.090,.197),q(.152,.22),q(.193,.31),q(.182,.51),q(.122,.61),q(.009,.64)]
        p.polygon(face,"#707888","#383f4f",.009)
        p.polygon([q(.015,.251),q(.092,.211),q(.143,.232),q(.172,.302),q(.114,.289),q(.019,.329)],
                  "#9ba2ad")
        p.polygon([q(.012,.62),q(.117,.59),q(.168,.51),q(.182,.390),q(.140,.490),q(.022,.534)],
                  "#505969")
        p.line([q(.175,.31),q(.164,.477),q(.110,.557),q(.017,.600)],"#b6b2a4",.004)
        for row in range(3):
            y=.615+row*.054
            p.polygon([q(.008,y),q(.129-row*.018,y-.030),q(.114-row*.018,y+.026),q(.008,y+.042)],
                      ["#727887","#626a79","#4b5566"][row],"#353c4e",.006)
        for x,y in [(0.149,.256),(.17,.43),(.126,.62)]:
            p.jewel(*q(x,y),.011,(GOLD_DARK,GOLD,GOLD_LIGHT))
    p.line(((.50,.237),(.50,.744)),"#b0a794",.008)
    p.polygon(((.451,.23),(.50,.258),(.549,.23),(.553,.935),(.50,.981),(.447,.935)),
              "#263665","#192543",.009)
    p.line(((.452,.245),(.449,.928),(.50,.966),(.551,.928),(.548,.245)),GOLD,.008)
    # Crown-and-sword badge, large enough for the gameplay camera.
    p.polygon(((.50,.32),(.537,.346),(.529,.399),(.50,.431),(.471,.399),(.463,.346)),"#192744",GOLD,.006)
    p.line(((.477,.366),(.476,.345),(.489,.357),(.5,.336),(.511,.357),(.524,.345),(.523,.366)),
           GOLD_LIGHT,.004)
    p.line(((.480,.374),(.520,.374)),GOLD_LIGHT,.004)
    p.line(((.50,.376),(.50,.412)),GOLD_LIGHT,.005)
    p.band(.795,.833,"#352d31","#695140")
    p.polygon(((.471,.786),(.529,.786),(.529,.838),(.471,.838)),GOLD_DARK,GOLD_LIGHT,.006)
    p.polygon(((.482,.799),(.518,.799),(.518,.827),(.482,.827)),"#2a2933",GOLD,.004)
    p.line(((.502,.802),(.502,.826)),GOLD_LIGHT,.003)
    p.band(.030,.072,"#303b63",GOLD)

def mage_chest(p):
    # Crossed cloth panels and paired gold orrery embroidery give a different
    # read from the hard metal plates. The back has its own broad sigil.
    for edge in (0.0,1.0):
        inward=1 if edge==0 else -1
        p.polygon(((edge,.10),(edge+inward*.169,.20),(edge+inward*.173,.69),(edge,.902)),
                  "#3d335c","#665887",.005)
        p.polygon(((edge,.073),(edge+inward*.143,.15),(edge+inward*.145,.238),
                   (edge,.289)),"#ad9e84","#5e4d6f",.008)
        p.line(((edge+inward*.146,.234),(edge,.283)),GOLD_LIGHT,.006)
        p.circle(edge,.427,.116,GOLD,.006,1.07)
        p.circle(edge,.427,.085,"#6e6289",.004,1.07)
        for i in range(6):
            ang=math.tau*i/12
            p.jewel(edge+inward*.09*math.cos(ang),.427+.094*math.sin(ang),.006,(PALE,GOLD,PALE))
    front=[(.301,.173),(.38,.13),(.50,.233),(.62,.13),(.699,.173),(.677,.628),(.605,.884),
           (.500,.982),(.395,.884),(.323,.628)]
    p.polygon(front,"#39305a","#211d3b",.011)
    p.polygon(((.314,.179),(.385,.140),(.56,.356),(.636,.895),(.527,.952),(.512,.542),(.414,.370)),
              "#564872","#75688e",.005)
    p.polygon(((.684,.181),(.621,.138),(.402,.418),(.370,.904),(.455,.946),(.490,.560),(.564,.374)),
              "#4d416b","#796889",.005)
    p.polygon(((.327,.181),(.379,.146),(.535,.342),(.502,.389),(.430,.308)), "#b0a085",GOLD_DARK,.005)
    p.polygon(((.673,.181),(.621,.146),(.476,.326),(.502,.380),(.574,.300)), "#c4b59a",GOLD_DARK,.005)
    p.polygon(((.324,.188),(.378,.153),(.507,.311),(.536,.375),(.499,.414),(.458,.363),(.407,.299)),
              "#bbae96","#70658a",.007)
    p.polygon(((.676,.188),(.623,.153),(.492,.310),(.465,.362),(.500,.400),(.542,.352),(.588,.298)),
              "#d5c7ad","#716986",.007)
    p.line(((.314,.185),(.385,.147),(.502,.306),(.621,.150),(.680,.184)),GOLD_LIGHT,.006)
    for side in (-1,1):
        def q(x,y): return .5+side*x,y
        border=[q(.144,.284),q(.169,.49),q(.125,.815),q(.045,.959)]
        p.line(border,"#252038",.019)
        p.line(border,GOLD,.005)
        for i in range(7):
            y=.430+i*.062
            x=.168-(i/6)**1.4*.079
            p.jewel(*q(x,y),.006,(GOLD_DARK,GOLD,GOLD_LIGHT))
    p.circle(.5,.527,.078,GOLD,.006)
    p.circle(.5,.527,.064,"#756991",.004)
    points=[(.5,.475),(.531,.527),(.5,.579),(.469,.527)]
    p.polygon(points,"#2e264e",GOLD_LIGHT,.006)
    p.circle(.5,.527,.025,"#b7a1cc",.005)
    p.jewel(.50,.527,.014,("#6d6898",GOLD_LIGHT,"#d1c2ec"))
    p.band(.75,.805,"#34263d",GOLD_DARK)
    for i in range(12):
        x=.24+i*.048
        p.jewel(x,.777,.008,(GOLD_DARK,GOLD,GOLD_LIGHT))
    p.band(.032,.077,"#5b4e78",GOLD)
    p.line(((.431,.826),(.5,.882),(.572,.825)),GOLD_LIGHT,.006)

def decorate_sleeve(p, mage):
    if mage:
        p.band(.0,.103,"#b8a78b",GOLD)
        p.band(.111,.191,"#65567c","#9481a4")
        p.band(.22,.254,"#a18761",GOLD_DARK)
        for x in np.linspace(.08,.92,7):
            p.jewel(x,.238,.025,(GOLD_DARK,GOLD,GOLD_LIGHT))
        p.line(((0,.53),(.25,.44),(.50,.53),(.75,.44),(1,.53)),"#76658d",.025)
        p.line(((0,.61),(.25,.52),(.50,.61),(.75,.52),(1,.61)),GOLD,.012)
        p.band(.700,.727,"#322945",GOLD)
    else:
        p.band(.014,.090,"#786145","#ab925e")
        for i in range(3):
            y=.096+i*.105
            p.polygon(((0,y),(.24,y+.028),(.5,y+.012),(.76,y+.028),(1,y),(1,y+.092),
                       (.7,y+.105),(.5,y+.087),(.30,y+.105),(0,y+.092)),
                      ["#646c7e","#555e73","#464f65"][i],"#2c344b",.013)
            p.line(((0,y+.009),(.25,y+.038),(.5,y+.021),(.75,y+.038),(1,y+.009)),GOLD,.008)
        for x in (.15,.49,.85):
            p.jewel(x,.146,.027,(GOLD_DARK,GOLD,GOLD_LIGHT))
        p.line(((0,.655),(.22,.655),(.32,.708),(.67,.708),(.78,.655),(1,.655)),"#657088",.02)

def decorate_legs(p, mage):
    # Class baseline cloth only. The inventory's leg slot has no visual data.
    if mage:
        p.polygon(((.326,.06),(.45,.09),(.544,.08),(.669,.05),(.646,.77),(.509,.94),(.372,.77)),
                  "#4e426d","#2a2443",.012)
        p.line(((.346,.08),(.382,.77),(.507,.916),(.631,.770),(.65,.08)),GOLD,.013)
        p.line(((.411,.180),(.505,.269),(.590,.180)),"#837297",.016)
    else:
        p.polygon(((.323,.174),(.50,.120),(.678,.174),(.662,.490),(.50,.578),(.337,.49)),
                  "#4e5565","#303744",.018)
        p.line(((.342,.192),(.50,.14),(.661,.192)),"#9e9586",.016)
        p.jewel(.50,.199,.036,(GOLD_DARK,GOLD,GOLD_LIGHT))
    p.band(.820,.866,"#2d2938","#75624c")

def decorate_boot(p, mage):
    strap="#645071" if mage else "#624735"
    p.band(.17,.298,strap,GOLD_DARK)
    p.band(.698,.837,"#302939" if mage else "#382c2b","#88704e")
    p.line(((.0,.934),(1,.934)),"#2b2530",.022)

def paint(base, mage):
    out=base.copy()
    material=Image.new("RGB",base.size,(255,221,0))
    for seed,(name,(x0,y0,x1,y1)) in enumerate(CHARTS.items()):
        width,height=x1-x0,y1-y0
        if name=="torso":
            panel=Panel(width,height,"#28243e" if mage else "#263755",seed,mage)
            (mage_chest if mage else warrior_chest)(panel)
        elif name.endswith("sleeve"):
            panel=Panel(width,height,"#383052" if mage else "#26334d",seed,mage)
            decorate_sleeve(panel,mage)
        elif name.endswith("leg"):
            panel=Panel(width,height,"#272337" if mage else "#262b36",seed,mage)
            decorate_legs(panel,mage)
        else:
            panel=Panel(width,height,"#332a3e" if mage else "#382d2b",seed,mage)
            decorate_boot(panel,mage)
        painted=panel.finish(width,height,name=="torso" or name.endswith("leg"))
        for atlas,result in zip((out,material),painted):
            # Extend fields into the existing six-pixel gutters for mipmaps.
            gutter=np.pad(np.asarray(result),((6,6),(6,6),(0,0)),mode="edge")
            atlas.paste(Image.fromarray(gutter),(x0-6,SIZE-y1-6))
    return out,material

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("atlas",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    if hashlib.sha256(args.atlas.read_bytes()).hexdigest()!=ATLAS_SHA256:
        parser.error("Use the verified shared neutral v2 atlas.")
    base=Image.open(args.atlas).convert("RGB")
    args.output.mkdir(parents=True,exist_ok=True)
    for key in ("warrior","mage"):
        albedo,finish=paint(base,key=="mage")
        stem=f"AOTL_Shared_{key.title()}"
        albedo.save(args.output/(stem+"_Albedo.png"),optimize=True)
        finish.save(args.output/(stem+"_Metallic_Roughness.png"),optimize=True)

if __name__=="__main__":
    main()
