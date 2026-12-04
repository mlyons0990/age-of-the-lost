#!/usr/bin/env python3
"""Build the campaign framework from the bible register + tools/campaign_design.py.

    python3 tools/campaign_build.py [--acts 1] [--zones key,key] [--no-maps]

For every designed zone: an organic kit-zone layout (wild / town / dungeon / between / arena) with exits placed
toward its neighbours, built by tools/build_kit_zone.py; monster families, packs, guardians and bosses
(data/monster_types.json, data/encounters.json); the campaign quest chain Q_A0x_yy with the bible's names and
text (data/quests.json); NPCs (data/npcs.json); lorecast sites and skills (data/lorecasts.json, data/skills/lore);
the per-act world map (assets/zones/world.json); and data/campaign_built.json (positions the tests use).
Greybox on the forest kit, each zone with its own biome grade; curated art comes later (owner 11-28).
"""
import argparse, copy, glob, json, math, os, random, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(here)
sys.path.insert(0, here)
import campaign_design as CD
os.chdir(root)

ap = argparse.ArgumentParser()
ap.add_argument("--acts", default="1")
ap.add_argument("--zones", default="")
ap.add_argument("--no-maps", action="store_true")
args = ap.parse_args()
ACTS = [int(a) for a in args.acts.split(",")]
ONLY = set(z for z in args.zones.split(",") if z)

REG = {z["id"]: z for z in json.load(open("data/campaign_zones.json"))}
def RG(zid):
    d = DESIGN.get(zid, {})
    if d.get("reg"): return dict(d["reg"], id=zid)
    return REG[zid]
DESIGN = {}; EDGES = []; POS = {}
for act in range(1, 8):
    d = getattr(CD, f"ACT{act}", None)
    if d is None: continue
    DESIGN.update(d); EDGES += getattr(CD, f"ACT{act}_EDGES", []); POS.update(getattr(CD, f"ACT{act}_POS", {}))
# Safe hubs (owner 11-28): cities, towns, refuges and camps are sanctuaries, as in other ARPGs: no monsters. They hold
# quest givers, traders and lore. Their campaign quest is delivered by talking to the hub's NPC. Combat stays in the
# wilds, dungeons, undercrofts and the bible's temporal "echo" or disaster set pieces (COMBAT_TOWNS below).
COMBAT_TOWNS = {"saltmirror_harbor", "artificers_ward", "moonfall_republic",           # bible: echo zones with temporal fights
                "last_dawn_station", "labor_quarter_siege", "senate_of_ash", "iron_sabbath", "crownsfall_under_siege"}  # disaster / war set pieces
HUB_EXTRA_NPCS = {"crownsfall_of_three_ages": [("mira_3a", "Mira Thorne", "mage", (0.82, 0.84, 1.0), "'Three versions of one plaza. Read the stones with me.'", False)]}
HUB_TRADER = {"town": ("Trader", "mage", (1.0, 0.92, 0.85), "Coin for steel, steel for coin.")}
# Sanctuary ambushes (owner 11-28): the hub stays safe until its NPC is spoken to; then a reality tear opens and its boss
# and adds attack the court; the hub is a sanctuary again once the boss falls.
AMBUSH_HUBS = {"crownsfall_citadel": dict(npc="maera", boss_at=[10800, 2620], npc_poi=0, trader_at=(6300, 2440),
               cry="A reality tear splits the Royal Court! Defend the Regent!",
               intro=["Regent Maera Ashford", "You carry proof from beneath my city? Then lay it before the whole court. Let them hear it from you.",
                      "Wait... do you feel that? The air is tearing, like it did at the First Rift."],
               fight=["Regent Maera Ashford", "It is opening again, here, in my own court! Wayfarer, hold them back!"],
               brief="Speak with Regent Maera in the Royal Court", objective="Defend the court: destroy the Court Tear")}
for _zid, _d in DESIGN.items():
    if _d["kind"] != "town" or _d["key"] in COMBAT_TOWNS: continue
    if _d["key"] in AMBUSH_HUBS:
        A = AMBUSH_HUBS[_d["key"]]
        _d.update(ambush=A, turnin=A["npc"], fixed_boss=A["boss_at"], npc_poi=A["npc_poi"], combat=False); _d.pop("boss_poi", None)
        if not any(len(n) > 5 and n[5] for n in _d["npcs"]):
            _d["npcs"] = list(_d["npcs"]) + [(_d["key"] + "_trader", RG(_zid)["name"].split(" ")[0] + " Trader", "mage", (1.0, 0.92, 0.85), "Coin for steel, steel for coin.", True) + tuple(A.get("trader_at", ()))]
        continue
    _d["npcs"] = list(_d.get("npcs") or []) + HUB_EXTRA_NPCS.get(_d["key"], [])
    if not _d["npcs"]: continue
    giver = _d.get("turnin") or _d["npcs"][0][0]
    if _d["mech"][0] not in ("talk", "arrive"):
        _d["mech"] = ("talk", giver); _d.pop("turnin", None); _d.pop("boss_poi", None)
    _d["combat"] = False
    if not any(len(n) > 5 and n[5] for n in _d["npcs"]):          # every hub sells and buys gear
        _d["npcs"].append((_d["key"] + "_trader", RG(_zid)["name"].split(" ")[0] + " Trader", "mage", (1.0, 0.92, 0.85), "Coin for steel, steel for coin.", True))
LEVELS = {1: (1, 10), 2: (11, 20), 3: (21, 30), 4: (31, 40), 5: (41, 50), 6: (51, 60), 7: (61, 70)}
ACT_NAMES = {1: "The Crown That Remembers", 2: "Scars of the World", 3: "The Age of Gold", 4: "The Day the World Ended",
             5: "The Unwritten Kingdoms", 6: "War Against the Hour", 7: "Age of the Lost"}

# ---------------------------------------------------------------- biomes (forest kit + grade until each has its own art)
TREES_ALL = ["oak_a", "oak_b", "gnarled_a", "gnarled_b", "silver"]
ROCKS_BIG = ["a_rock_flat", "b_rock_flat", "a_rock_pair", "b_rock_pair", "a_rock_tall", "b_rock_tall"]
BUSH = ["a_bush_round", "b_bush_round", "a_bush_yellow", "b_bush_yellow"]
FLOWERS = ["a_lavender", "b_lavender", "a_shrub_white", "b_shrub_white"]
FERNS = ["a_fern", "b_fern", "a_grass_tall", "b_grass_tall"]
def G(mul, desat, lift, mist, water): return {"mul": mul, "desat": desat, "lift": lift, "mist": mist, "water": water}
BIOMES = {
 # name: road, clear (clearing layer), ground, trees [(tree, w)], spacing, cut, rocks, clumps {kind: w}, pools (n, rmin, rmax), grade, dress props, rim props, mist
 "farmland":   dict(road="flagstone", clear="dirt", ground="grass", trees=[("oak_b", 3), ("oak_a", 2), ("silver", 1)], spacing=1300, cut=0.84, rocks=24,
                    clumps={"mixed": 3, "lavender": 2, "white": 3, "bushes": 2, "ferns": 1}, pools=(2, 260, 420), meadows=5,
                    grade=G([1.06, 1.02, 0.86], 0.08, [0.04, 0.03, 0.0, 1.0], [0.9, 0.86, 0.78], [0.3, 0.45, 0.5]), dress=ROCKS_BIG + BUSH, rim=BUSH + ["a_grass_tall"], mist=False),
 "orchard":    dict(road="dirt", clear="dirt", ground="grass_old", trees=[("oak_b", 4), ("oak_a", 3), ("gnarled_a", 1)], spacing=760, cut=0.62, rocks=20,
                    clumps={"bushes": 3, "white": 2, "mixed": 3, "lavender": 1}, pools=(1, 400, 600), meadows=3,
                    grade=G([1.12, 0.96, 0.78], 0.1, [0.06, 0.02, 0.0, 1.0], [0.95, 0.82, 0.7], [0.3, 0.42, 0.45]), dress=ROCKS_BIG + BUSH, rim=BUSH + FERNS, mist=False),
 "forest":     dict(road="dirt", clear="dirt", ground="grass_old", trees=[("oak_a", 3), ("oak_b", 3), ("gnarled_a", 2), ("gnarled_b", 2), ("silver", 2)], spacing=520, cut=0.55, rocks=30,
                    clumps={"ferns": 4, "lavender": 2, "white": 2, "bushes": 3, "mixed": 3}, pools=(2, 260, 380), meadows=2,
                    grade=G([1, 1, 1], 0.0, [0, 0, 0, 0], [0.74, 0.64, 0.88], [0.32, 0.48, 0.55]), dress=ROCKS_BIG, rim=FERNS + BUSH, mist=True),
 "hamlet":     dict(road="dirt", clear="dirt", ground="grass_old", trees=[("gnarled_a", 2), ("oak_b", 2), ("silver", 1)], spacing=900, cut=0.7, rocks=18,
                    clumps={"ferns": 3, "mixed": 3, "white": 2, "bushes": 2}, pools=(1, 700, 900), meadows=3,
                    grade=G([0.9, 1.02, 0.9], 0.18, [0.03, 0.06, 0.04, 1.0], [0.7, 0.82, 0.74], [0.24, 0.4, 0.4]), dress=ROCKS_BIG + ["a_mushrooms"], rim=FERNS + ["a_moss"], mist=True),
 "echo_grove": dict(road="dirt", clear="dirt", ground="grass_old", trees=[("silver", 5), ("oak_a", 2), ("oak_b", 1)], spacing=620, cut=0.55, rocks=16,
                    clumps={"white": 3, "ferns": 3, "lavender": 2, "mixed": 2}, pools=(1, 300, 400), meadows=1,
                    grade=G([1.16, 1.0, 0.72], 0.2, [0.08, 0.05, 0.0, 1.0], [1.0, 0.86, 0.6], [0.5, 0.45, 0.3]), dress=["a_shrub_white", "b_shrub_white", "a_rock_small"], rim=["a_shrub_white", "b_shrub_white"] + FERNS, mist=True),
 "ash_road":   dict(road="flagstone", clear="dirt", ground="grass_old", trees=[("gnarled_b", 3), ("gnarled_a", 2)], spacing=1250, cut=0.82, rocks=55,
                    clumps={"mixed": 2, "ferns": 1, "bushes": 1}, pools=(0, 0, 0), meadows=6,
                    grade=G([0.72, 0.66, 0.62], 0.62, [0.05, 0.03, 0.02, 1.0], [0.55, 0.5, 0.48], [0.2, 0.22, 0.24]), dress=ROCKS_BIG + ["a_rock_small", "b_rock_small"], rim=["a_rock_small", "b_rock_small", "a_grass_tall"], mist=False),
 "mill_river": dict(road="flagstone", clear="flagstone", ground="grass", trees=[("silver", 2), ("oak_b", 2), ("gnarled_a", 1)], spacing=1050, cut=0.76, rocks=22,
                    clumps={"ferns": 3, "mixed": 2, "white": 2, "bushes": 2}, pools=(3, 420, 700), meadows=2, canals=2,
                    grade=G([0.96, 1.0, 1.02], 0.12, [0.02, 0.04, 0.05, 1.0], [0.78, 0.84, 0.9], [0.24, 0.42, 0.52]), dress=ROCKS_BIG + BUSH, rim=FERNS, mist=True),
 "city":       dict(road="flagstone", clear="flagstone", ground="flagstone", trees=[("silver", 1), ("oak_b", 1)], spacing=1700, cut=0.88, rocks=10,
                    clumps={"white": 3, "lavender": 3, "bushes": 3}, pools=(2, 160, 240), meadows=0, beds=14, plaza=1100,
                    grade=G([1.08, 1.04, 0.96], 0.1, [0.06, 0.05, 0.04, 1.0], [0.9, 0.88, 0.84], [0.3, 0.5, 0.62]), dress=BUSH + FLOWERS, rim=FLOWERS + BUSH, mist=False, paved=True),
 "citadel":    dict(road="flagstone", clear="flagstone", ground="flagstone", trees=[("silver", 1)], spacing=1900, cut=0.9, rocks=12,
                    clumps={"white": 2, "lavender": 2, "bushes": 2}, pools=(1, 160, 220), meadows=0, beds=10, plaza=1200,
                    grade=G([1.02, 0.9, 0.88], 0.16, [0.08, 0.04, 0.06, 1.0], [0.86, 0.72, 0.86], [0.3, 0.4, 0.55]), dress=BUSH + FLOWERS, rim=FLOWERS, mist=False, paved=True),
 "merchant_crypt": dict(dungeon=True, ground="dirt", grade=G([0.7, 0.62, 0.52], 0.4, [0.04, 0.03, 0.01, 1.0], [0.6, 0.5, 0.4], [0.2, 0.2, 0.2]), wall=ROCKS_BIG),
 "cistern":    dict(dungeon=True, ground="dirt", water_rooms=True, grade=G([0.56, 0.66, 0.72], 0.4, [0.02, 0.04, 0.06, 1.0], [0.5, 0.6, 0.66], [0.12, 0.24, 0.3]), wall=ROCKS_BIG),
 "crypt":      dict(dungeon=True, ground="dirt", grade=G([0.6, 0.58, 0.7], 0.45, [0.03, 0.02, 0.06, 1.0], [0.56, 0.5, 0.7], [0.18, 0.16, 0.24]), wall=ROCKS_BIG),
 "cathedral":  dict(dungeon=True, ground="grass_old", grade=G([0.7, 0.6, 0.86], 0.4, [0.06, 0.02, 0.1, 1.0], [0.6, 0.45, 0.85], [0.4, 0.2, 0.6]), wall=["a_rock_tall", "b_rock_tall"]),
 "anchor":     dict(between=True, ground="dirt", grade=G([0.95, 0.82, 0.66], 0.3, [0.06, 0.04, 0.02, 1.0], [0.75, 0.6, 0.9], [0.22, 0.1, 0.34])),
}
# Crownsfall city kit (A1 / A1-T art, tools/build_city_kit.py): buildings along the streets, a landmark behind each
# square, lamps and banners at the roadside, market / garden props round the squares. Inherited by every city biome.
C_FLOWERS = ["c_hydrangea_blue", "c_flower_white", "c_lavender", "c_hydrangea_bush", "c_flower_basket"]
C_STREET = ["c_lamppost_double", "c_lamppost_single", "c_banner_pole", "c_banner_standard", "c_lamppost_single", "c_crystal_lamp", "c_lantern_float_mid"]
C_MARKET = ["c_market_stall_fruit", "c_market_stall_cloth", "c_covered_wagon", "c_crate_stack", "c_barrels_sacks", "c_crates_wisteria", "c_apple_basket", "c_flower_barrel"]
C_BEDS = ["c_bed_straight_long", "c_bed_corner", "c_bed_square", "c_bed_round_large", "c_bed_oval", "c_bed_round_small", "c_bed_crescent",
          "c_hedge_straight", "c_hedge_topiary_square", "c_wisteria_trellis", "c_wisteria_arch_bed", "c_bed_tree_ring"]
C_DRIFTS = ["c_drift_lavender", "c_drift_white", "c_drift_mixed", "c_drift_wildflower", "c_drift_ivy"]
C_MAGIC = ["c_arcane_brazier", "c_crystal_float", "c_orb_levitating", "c_sigil_stone", "c_magic_spring", "c_wisteria_wisp", "c_lantern_float_large", "c_light_motes"]
C_GARDEN = ["c_stone_urn", "c_flower_pedestal", "c_topiary_urn", "c_bench"] + C_BEDS + C_DRIFTS
CITYKIT = dict(kit="assets/kit/city", ground="cobble_worn",
               buildings=["c_bld_citizen_home", "c_bld_citizen_home", "c_bld_merchant_guild", "c_bld_archive_hall", "c_bld_guard_barracks", "c_bld_royal_manor", "c_bld_temple_sanctum"],
               landmarks=["c_lm_fountain_a", "c_lm_fountain_b", "c_lm_fountain_c", "c_lm_statue_a", "c_lm_statue_b", "c_lm_gazebo_a", "c_lm_gazebo_b", "c_magic_spring", "c_crystal_float"],
               street=C_STREET, market=C_MARKET, garden=C_GARDEN,
               trees=[("c_tree_green", 2), ("c_tree_blossom", 2), ("c_tree_amber", 1)])
BIOMES["city"]["citykit"] = CITYKIT
BIOMES["citadel"]["citykit"] = dict(CITYKIT, ground="terrace",
               buildings=["c_bld_royal_manor", "c_bld_guard_barracks", "c_bld_temple_sanctum", "c_bld_archive_hall"],
               landmarks=["c_lm_statue_a", "c_lm_statue_b", "c_lm_fountain_c", "c_lm_gazebo_a"])
def mk(template, grade, **over):
    b = copy.deepcopy(BIOMES[template]); b["grade"] = grade; b.update(over); return b
GOLD = lambda m=1.0: G([1.12 * m, 1.06 * m, 0.9 * m], 0.05, [0.08, 0.07, 0.04, 1.0], [1.0, 0.94, 0.8], [0.32, 0.55, 0.7])
BIOMES.update({
 # Act II: frontier (Atlas: mists in the frontier; Veyr silver/indigo)
 "refuge":       mk("hamlet", G([0.96, 0.92, 0.86], 0.25, [0.05, 0.04, 0.03, 1.0], [0.8, 0.78, 0.74], [0.25, 0.35, 0.4]), pools=(0, 0, 0), meadows=6),
 "bog":          mk("hamlet", G([0.82, 0.92, 0.82], 0.32, [0.03, 0.06, 0.04, 1.0], [0.62, 0.74, 0.66], [0.18, 0.3, 0.27]), trees=[("gnarled_a", 3), ("gnarled_b", 3), ("silver", 1)], pools=(7, 380, 760), spacing=820),
 "echo_marsh":   mk("hamlet", G([0.86, 0.98, 1.06], 0.35, [0.05, 0.08, 0.1, 1.0], [0.8, 0.92, 1.0], [0.4, 0.62, 0.7]), trees=[("silver", 4)], pools=(8, 360, 700), spacing=900),
 "conifer":      mk("forest", G([0.72, 0.8, 0.74], 0.3, [0.0, 0.02, 0.02, 1.0], [0.5, 0.58, 0.56], [0.2, 0.3, 0.32]), trees=[("gnarled_b", 4), ("gnarled_a", 3)], spacing=560, cut=0.55),
 "mountain":     mk("ash_road", G([0.92, 0.94, 0.98], 0.4, [0.06, 0.06, 0.08, 1.0], [0.82, 0.84, 0.9], [0.3, 0.4, 0.5]), rocks=95, trees=[("gnarled_a", 1), ("silver", 1)], meadows=3),
 "veyr":         mk("city", G([0.88, 0.9, 1.08], 0.3, [0.04, 0.05, 0.1, 1.0], [0.72, 0.76, 0.95], [0.28, 0.36, 0.6])),
 "snow":         mk("ash_road", G([0.96, 0.98, 1.04], 0.55, [0.26, 0.28, 0.32, 1.0], [0.92, 0.94, 1.0], [0.5, 0.6, 0.7]), rocks=80, trees=[("gnarled_b", 2), ("silver", 1)], meadows=5),
 "quarry":       mk("ash_road", G([0.92, 0.82, 1.02], 0.35, [0.06, 0.03, 0.1, 1.0], [0.74, 0.6, 0.9], [0.45, 0.28, 0.65]), rocks=120, ground="dirt", meadows=7),
 "bastion":      mk("crypt", G([0.74, 0.8, 0.9], 0.4, [0.03, 0.04, 0.07, 1.0], [0.6, 0.68, 0.82], [0.2, 0.26, 0.36])),
 "coast":        mk("hamlet", G([0.94, 0.98, 1.02], 0.3, [0.04, 0.06, 0.08, 1.0], [0.8, 0.84, 0.9], [0.16, 0.32, 0.42]), sea="south", pools=(2, 260, 420), trees=[("silver", 2), ("gnarled_b", 1)], spacing=1100),
 "harbor_echo":  mk("city", GOLD(), sea="south"),
 "causeway":     mk("anchor", G([0.86, 0.88, 0.92], 0.4, [0.04, 0.05, 0.07, 1.0], [0.7, 0.74, 0.82], [0.24, 0.32, 0.4])),
 "between_rain": mk("anchor", G([0.76, 0.82, 0.9], 0.45, [0.02, 0.04, 0.07, 1.0], [0.6, 0.66, 0.78], [0.2, 0.26, 0.38])),
 "vault":        mk("crypt", G([0.8, 0.82, 0.96], 0.4, [0.04, 0.05, 0.08, 1.0], [0.66, 0.7, 0.9], [0.22, 0.26, 0.4])),
 "observatory":  mk("crypt", G([0.8, 0.82, 1.02], 0.35, [0.05, 0.05, 0.1, 1.0], [0.7, 0.72, 0.95], [0.24, 0.26, 0.5])),
 # Act III: the Golden Age (Atlas: ivory, white-gold, luminous, brilliant clarity)
 "golden_gate":    mk("city", GOLD(1.05)),
 "golden_city":    mk("city", GOLD()),
 "golden_canal":   mk("mill_river", GOLD(), canals=3, pools=(4, 380, 700)),
 "golden_orchard": mk("orchard", G([1.12, 1.06, 0.8], 0.05, [0.07, 0.06, 0.02, 1.0], [1.0, 0.94, 0.8], [0.3, 0.52, 0.68])),
 "golden_workshop":mk("city", G([1.1, 0.96, 0.78], 0.15, [0.07, 0.04, 0.0, 1.0], [0.95, 0.85, 0.7], [0.3, 0.42, 0.5])),
 "golden_academy": mk("crypt", G([0.86, 0.94, 1.14], 0.15, [0.04, 0.06, 0.12, 1.0], [0.8, 0.88, 1.0], [0.2, 0.4, 0.8])),
 "golden_garden":  mk("orchard", G([1.06, 1.08, 0.94], 0.05, [0.06, 0.06, 0.04, 1.0], [0.96, 0.96, 0.86], [0.3, 0.55, 0.68]), pools=(3, 200, 320)),
 "golden_foundry": mk("crypt", G([1.06, 0.84, 0.66], 0.25, [0.08, 0.03, 0.0, 1.0], [1.0, 0.7, 0.5], [0.5, 0.25, 0.1])),
 "golden_archive": mk("crypt", G([1.08, 1.0, 0.82], 0.2, [0.06, 0.05, 0.02, 1.0], [1.0, 0.92, 0.75], [0.3, 0.4, 0.5])),
 "golden_perimeter": mk("city", GOLD(0.98), rocks=40),
 "golden_lab":     mk("crypt", G([1.04, 1.04, 1.06], 0.35, [0.1, 0.1, 0.11, 1.0], [0.95, 0.95, 1.0], [0.4, 0.55, 0.6])),
 "golden_spire":   mk("crypt", GOLD(1.08)),
 # Act IV: the final day (Atlas: fire, fractures, ash, chronal stormlight)
 "golden_dawn":    mk("city", G([1.14, 0.98, 0.84], 0.1, [0.1, 0.05, 0.02, 1.0], [1.0, 0.85, 0.7], [0.32, 0.45, 0.6])),
 "cinder":         mk("orchard", G([1.02, 0.78, 0.6], 0.35, [0.08, 0.03, 0.0, 1.0], [0.7, 0.55, 0.45], [0.3, 0.25, 0.25])),
 "reservoir":      mk("mill_river", G([0.98, 0.94, 0.86], 0.3, [0.05, 0.04, 0.03, 1.0], [0.8, 0.78, 0.7], [0.3, 0.4, 0.48]), pools=(5, 420, 800)),
 "siege":          mk("city", G([0.86, 0.78, 0.74], 0.4, [0.04, 0.02, 0.02, 1.0], [0.6, 0.52, 0.5], [0.2, 0.24, 0.28])),
 "golden_hall":    mk("crypt", G([0.98, 0.9, 0.74], 0.3, [0.05, 0.03, 0.0, 1.0], [0.9, 0.78, 0.6], [0.3, 0.3, 0.3])),
 "burning":        mk("ash_road", G([0.95, 0.62, 0.56], 0.35, [0.1, 0.02, 0.06, 1.0], [0.7, 0.45, 0.7], [0.4, 0.2, 0.5])),
 "cathedral_intact": mk("crypt", G([0.92, 0.96, 1.12], 0.1, [0.06, 0.06, 0.1, 1.0], [0.85, 0.85, 1.0], [0.3, 0.4, 0.8]), wall=["a_rock_tall", "b_rock_tall"]),
 "ash_senate":     mk("city", G([0.8, 0.76, 0.74], 0.55, [0.06, 0.05, 0.05, 1.0], [0.6, 0.58, 0.58], [0.2, 0.2, 0.22])),
 "access":         mk("crypt", G([0.82, 0.78, 0.78], 0.45, [0.04, 0.02, 0.06, 1.0], [0.7, 0.5, 0.8], [0.3, 0.15, 0.45])),
 "sundering":      mk("ash_road", G([0.78, 0.62, 0.92], 0.5, [0.08, 0.02, 0.12, 1.0], [0.6, 0.45, 0.85], [0.5, 0.25, 0.75])),
 "between_empty":  mk("anchor", G([0.8, 0.82, 0.88], 0.7, [0.06, 0.06, 0.08, 1.0], [0.6, 0.62, 0.7], [0.18, 0.18, 0.24])),
 "between_court":  mk("anchor", G([0.86, 0.9, 1.0], 0.45, [0.05, 0.06, 0.08, 1.0], [0.75, 0.8, 0.95], [0.25, 0.3, 0.45])),
 "between_choir":  mk("anchor", G([0.6, 0.56, 0.7], 0.55, [0.02, 0.0, 0.05, 1.0], [0.4, 0.35, 0.55], [0.12, 0.08, 0.2])),
 "between_lantern": mk("anchor", G([1.08, 0.92, 0.72], 0.2, [0.08, 0.05, 0.0, 1.0], [0.9, 0.75, 0.5], [0.3, 0.2, 0.35])),
 "engine":         mk("crypt", G([1.04, 0.9, 0.7], 0.3, [0.08, 0.06, 0.03, 1.0], [0.95, 0.85, 0.7], [0.4, 0.3, 0.15])),
 # Act V: the Unwritten and the erased epochs (bible: Rain slate/canals, Verdant roots, Iron soot/kiln red, Moonfall silver)
 "broken_observatory": mk("ash_road", G([0.86, 0.86, 1.0], 0.4, [0.04, 0.04, 0.09, 1.0], [0.7, 0.7, 0.9], [0.3, 0.3, 0.55]), rocks=70),
 "between_glass":  mk("anchor", G([0.9, 0.95, 1.06], 0.5, [0.08, 0.09, 0.12, 1.0], [0.85, 0.9, 1.0], [0.3, 0.36, 0.5])),
 "epoch_rain":     mk("mill_river", G([0.72, 0.8, 0.9], 0.45, [0.02, 0.04, 0.07, 1.0], [0.6, 0.66, 0.78], [0.16, 0.26, 0.36]), canals=3, pools=(6, 420, 800)),
 "epoch_verdant":  mk("forest", G([0.86, 1.12, 0.8], 0.0, [0.0, 0.06, 0.02, 1.0], [0.7, 0.95, 0.7], [0.25, 0.45, 0.35]), spacing=460, cut=0.5),
 "epoch_iron":     mk("city", G([0.86, 0.66, 0.6], 0.45, [0.06, 0.01, 0.0, 1.0], [0.55, 0.45, 0.42], [0.3, 0.12, 0.08]), ground="dirt"),
 "epoch_moon":     mk("city", G([0.86, 0.9, 1.06], 0.55, [0.08, 0.09, 0.14, 1.0], [0.8, 0.85, 1.0], [0.3, 0.36, 0.55])),
 "between_orchard": mk("anchor", G([1.0, 1.04, 0.9], 0.2, [0.06, 0.07, 0.04, 1.0], [0.95, 0.95, 0.8], [0.25, 0.25, 0.4]), ground="grass"),
 "between_mirror": mk("anchor", G([0.94, 0.96, 1.04], 0.6, [0.1, 0.1, 0.12, 1.0], [0.9, 0.9, 1.0], [0.4, 0.42, 0.5])),
 "between_bridges": mk("anchor", G([0.9, 0.84, 0.96], 0.4, [0.05, 0.03, 0.08, 1.0], [0.75, 0.65, 0.9], [0.3, 0.18, 0.5])),
 "crownsfall_ages": mk("city", G([1.06, 1.0, 0.94], 0.2, [0.06, 0.05, 0.06, 1.0], [0.9, 0.86, 0.92], [0.3, 0.45, 0.62])),
 "royal_archive":  mk("crypt", G([0.86, 0.86, 1.04], 0.3, [0.04, 0.04, 0.08, 1.0], [0.75, 0.75, 0.95], [0.2, 0.25, 0.5])),
 # Act VI: war (Atlas: war camps, deserts, arsenals, relays)
 "siege_city":     mk("city", G([0.88, 0.82, 0.8], 0.35, [0.05, 0.03, 0.04, 1.0], [0.62, 0.56, 0.6], [0.2, 0.25, 0.32])),
 "fracture_forest": mk("forest", G([0.94, 0.98, 1.04], 0.3, [0.14, 0.15, 0.18, 1.0], [0.85, 0.88, 0.95], [0.32, 0.45, 0.55])),
 "flood":          mk("mill_river", G([0.82, 0.88, 0.92], 0.35, [0.02, 0.04, 0.06, 1.0], [0.66, 0.72, 0.8], [0.2, 0.3, 0.38]), pools=(8, 500, 900)),
 "between_futures": mk("anchor", G([0.84, 0.92, 0.98], 0.6, [0.1, 0.12, 0.14, 1.0], [0.8, 0.88, 0.95], [0.25, 0.3, 0.38])),
 "between_clock":  mk("anchor", G([1.0, 0.92, 0.78], 0.35, [0.07, 0.06, 0.03, 1.0], [0.9, 0.82, 0.65], [0.3, 0.22, 0.12])),
 "choir_march":    mk("ash_road", G([0.8, 0.7, 0.92], 0.45, [0.04, 0.02, 0.08, 1.0], [0.55, 0.45, 0.75], [0.35, 0.2, 0.55]), trees=[("gnarled_a", 2), ("oak_b", 1)], meadows=4),
 "camp":           mk("hamlet", G([1.0, 0.96, 0.88], 0.15, [0.06, 0.05, 0.03, 1.0], [0.88, 0.84, 0.78], [0.25, 0.38, 0.45]), pools=(0, 0, 0), meadows=7),
 "gate":           mk("anchor", G([1.02, 0.92, 0.72], 0.3, [0.08, 0.06, 0.02, 1.0], [0.95, 0.85, 0.65], [0.35, 0.25, 0.12])),
 "engine_horizon": mk("crypt", G([1.1, 1.0, 0.82], 0.25, [0.14, 0.12, 0.08, 1.0], [1.0, 0.95, 0.85], [0.45, 0.35, 0.2])),
 # Act VII: the Chronicle core (Atlas: cosmic engine-space, voids, regulator architecture; keep blue-gold/ivory)
 "engine_index":   mk("anchor", G([1.04, 1.02, 0.96], 0.35, [0.14, 0.14, 0.14, 1.0], [0.95, 0.95, 0.92], [0.15, 0.15, 0.2])),
 "engine_rings":   mk("anchor", G([1.06, 0.94, 0.72], 0.3, [0.1, 0.08, 0.04, 1.0], [0.95, 0.88, 0.7], [0.18, 0.14, 0.08])),
 "mercy":          mk("crypt", G([1.0, 1.02, 1.04], 0.55, [0.14, 0.14, 0.15, 1.0], [0.95, 0.95, 0.98], [0.4, 0.45, 0.5])),
 "oris_ruin":      mk("ash_road", G([1.02, 0.94, 0.78], 0.3, [0.06, 0.05, 0.02, 1.0], [0.9, 0.85, 0.7], [0.3, 0.35, 0.4]), road="flagstone"),
 "cathedral_restored": mk("crypt", G([0.94, 0.96, 1.12], 0.15, [0.08, 0.08, 0.12, 1.0], [0.88, 0.88, 1.0], [0.3, 0.4, 0.8]), wall=["a_rock_tall", "b_rock_tall"]),
 "shore":          mk("anchor", G([0.86, 0.94, 1.02], 0.35, [0.04, 0.07, 0.1, 1.0], [0.75, 0.85, 0.95], [0.25, 0.55, 0.75])),
 "engine_core":    mk("crypt", G([1.1, 1.04, 0.9], 0.3, [0.16, 0.15, 0.12, 1.0], [1.0, 0.98, 0.92], [0.45, 0.3, 0.6])),
 "decision":       mk("crypt", G([0.98, 0.98, 1.02], 0.5, [0.1, 0.1, 0.12, 1.0], [0.9, 0.9, 0.95], [0.3, 0.3, 0.4])),
 "crownsfall_reborn": mk("city", G([1.08, 1.04, 0.98], 0.08, [0.07, 0.06, 0.05, 1.0], [0.92, 0.9, 0.9], [0.3, 0.5, 0.65])),
 "frontier_new":   mk("farmland", G([1.04, 1.04, 0.96], 0.1, [0.05, 0.05, 0.04, 1.0], [0.9, 0.9, 0.88], [0.3, 0.48, 0.58])),
 "memorial":       mk("orchard", G([1.04, 1.0, 0.94], 0.15, [0.06, 0.05, 0.05, 1.0], [0.94, 0.9, 0.9], [0.3, 0.45, 0.6]), pools=(2, 220, 340)),
})
for _n in ("veyr", "epoch_iron", "epoch_moon"):   # not Crownsfall stone: keep the greybox forest kit until their own art
    BIOMES[_n].pop("citykit", None)
BIOMES.update({"bastion_ruin": mk("hamlet", G([0.86, 0.94, 0.96], 0.36, [0.05, 0.07, 0.08, 1.0], [0.66, 0.8, 0.86], [0.22, 0.34, 0.36]), rocks=80, pools=(5, 360, 520), meadows=4),
               "harbor": mk("city", G([0.98, 1.0, 1.02], 0.22, [0.05, 0.06, 0.08, 1.0], [0.8, 0.84, 0.88], [0.2, 0.36, 0.45]), sea="south")})
BIOMES.update({"coast_war":      mk("coast", G([0.84, 0.84, 0.88], 0.45, [0.05, 0.04, 0.05, 1.0], [0.62, 0.6, 0.64], [0.16, 0.24, 0.3]))})
BIOMES.update({"winter":         mk("snow", G([0.94, 0.98, 1.06], 0.5, [0.3, 0.32, 0.36, 1.0], [0.9, 0.94, 1.0], [0.5, 0.6, 0.72]))})
BIOMES.update({"caldera":        mk("quarry", G([1.0, 0.72, 0.92], 0.3, [0.1, 0.02, 0.1, 1.0], [0.8, 0.5, 0.85], [0.75, 0.3, 0.8]))})
BIOMES.update({"wall":           mk("mountain", G([0.9, 0.9, 0.92], 0.4, [0.05, 0.05, 0.06, 1.0], [0.75, 0.75, 0.8], [0.25, 0.3, 0.38]), road="flagstone")})
KIND_ICON = {"farmland": "heath", "orchard": "forest", "forest": "forest", "hamlet": "town", "echo_grove": "forest", "ash_road": "heath", "mill_river": "marsh",
             "city": "town", "citadel": "town", "merchant_crypt": "dungeon", "cistern": "dungeon", "crypt": "dungeon", "cathedral": "dungeon", "anchor": "archive"}

SIZES = {"L": (11520, 4944), "S": (7680, 4944)}

# acts without hand-placed map positions: lay them out along the route, register order left to right
import math as _m
for _act in range(1, 8):
    _z = [z for z in sorted(DESIGN) if int(z[3:5]) == _act]
    for _i, _zid in enumerate(_z):
        _k = DESIGN[_zid]["key"]
        if _k not in POS:
            POS[_k] = (round(0.07 + 0.86 * _i / max(1, len(_z) - 1), 3), round(0.5 + 0.3 * _m.sin(_i * 1.7 + _act), 3))
def key_of(zid): return DESIGN[zid]["key"]
ZID_OF = {d["key"]: zid for zid, d in DESIGN.items()}

def neighbours(key):
    out = []
    for a, b in EDGES:
        if a == key: out.append(b)
        elif b == key: out.append(a)
    return out

def side_toward(a, b):
    ax, ay = POS[a]; bx, by = POS[b]
    dx, dy = bx - ax, (by - ay) * 1.6
    if abs(dx) >= abs(dy): return "E" if dx > 0 else "W"
    return "S" if dy > 0 else "N"

# ---------------------------------------------------------------- fixed (hand-built) zones: their exits
FIXED_EXITS = {
 "crownsfall": {"highward_steps": {"at": [6250, 135], "arrive": [6250, 700]}, "kingsroad_fields": {"at": [6820, 5720], "arrive": [6800, 5250]}},   # Grand City (11-28)
 "whisperwood_forest": {"kingsroad_fields": {"at": [140, 2630], "arrive": [700, 2630]}, "hollowmere": {"at": [10720, 4190], "arrive": [10300, 3950]},
                        "mossbarrow_crypts": {"at": [9250, 700], "arrive": [9250, 1000]}, "silverroot_grove": {"at": [6450, 4420], "arrive": [6450, 4050]}},
}

def lerp(a, b, t): return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]

def exit_point(side, W, H, rng, used):
    for _ in range(50):
        if side == "W": p = [140, rng.uniform(1100, H - 900)]
        elif side == "E": p = [W - 140, rng.uniform(1100, H - 900)]
        elif side == "N": p = [rng.uniform(1600, W - 1600), 190]
        else: p = [rng.uniform(1600, W - 1600), H - 170]
        if all(math.hypot(p[0] - q[0], (p[1] - q[1]) / 0.55) > 1800 for q in used): return [int(p[0]), int(p[1])]
    return [int(p[0]), int(p[1])]

def inward(p, W, H, d=480):
    x, y = p
    if x < 300: return [x + d, y]
    if x > W - 300: return [x - d, y]
    if y < 400: return [x, y + d * 0.8]
    return [x, y - d * 0.8]

def dist_to_polyline(p, pts):
    best = 1e9
    for a, b in zip(pts, pts[1:]):
        ax, ay = a; bx, by = b; px, py = p
        dx, dy = bx - ax, by - ay; L2 = dx * dx + dy * dy or 1
        t = max(0, min(1, ((px - ax) * dx + (py - ay) * dy) / L2))
        qx, qy = ax + t * dx, ay + t * dy
        best = min(best, math.hypot(px - qx, (py - qy) / 0.55))
    return best

def nearest_on(p, pts):
    best = None; bd = 1e9
    for a, b in zip(pts, pts[1:]):
        for t in [i / 10 for i in range(11)]:
            q = lerp(a, b, t); dd = math.hypot(p[0] - q[0], (p[1] - q[1]) / 0.55)
            if dd < bd: bd, best = dd, q
    return best

# ---------------------------------------------------------------- layouts
def layout_open(zid, d, rng, W, H, exits):
    """wild / town: roads from every exit to a hub, points of interest off the roads on trails, organic clearings."""
    bio = BIOMES[d.get("biome", "forest")]
    town = d["kind"] == "town"
    hub = [int(rng.uniform(W * 0.38, W * 0.62)), int(rng.uniform(H * 0.4, H * 0.6))]
    roads = []
    for e in exits:
        a = e["at"]; b = hub
        n = rng.randint(2, 3)
        pts = [a, inward(a, W, H, 380)]
        for i in range(1, n + 1):
            t = i / (n + 1); m = lerp(pts[1], b, t)
            dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1
            off = rng.uniform(-0.22, 0.22) * L
            pts.append([m[0] - dy / L * off, m[1] + dx / L * off * 0.55])
        pts.append(b)
        roads.append([[int(x), int(y)] for x, y in pts])
    if len(exits) == 1:   # a dead-end zone still needs a road through it: carry it on past the hub
        far = [W - exits[0]["at"][0], H - exits[0]["at"][1]]
        far = [min(W - 900, max(900, far[0])), min(H - 900, max(900, far[1]))]
        roads.append([hub, lerp(hub, far, 0.5), [int(far[0]), int(far[1])]])
    # points of interest: far from roads and from each other
    pois = []
    names = d.get("pois", [])
    for i, nm in enumerate(names):
        best = None; bs = -1
        for _ in range(500):
            p = [rng.uniform(700, W - 700), rng.uniform(650, H - (1500 if bio.get("sea") else 550))]
            dr = min(dist_to_polyline(p, r) for r in roads)
            if dr < (500 if town else 700) or dr > 2600: continue
            dp = min([math.hypot(p[0] - q[0], (p[1] - q[1]) / 0.55) for q in pois] + [9e9])
            de = min(math.hypot(p[0] - e["at"][0], (p[1] - e["at"][1]) / 0.55) for e in exits)
            if de < 1400: continue
            sc = min(dp, 4000) + rng.uniform(0, 400)
            if sc > bs: bs, best = sc, p
        if best is None: best = [rng.uniform(900, W - 900), rng.uniform(900, H - 900)]
        pois.append([int(best[0]), int(best[1])])
    trails = []
    for p in pois:
        allr = [pt for r in roads for pt in r]
        q = min(((math.hypot(p[0] - a[0], (p[1] - a[1]) / 0.55), a) for a in allr))[1]
        q = nearest_on(p, min(roads, key=lambda r: dist_to_polyline(p, r)))
        m = lerp(p, q, 0.5); m = [m[0] + rng.uniform(-300, 300), m[1] + rng.uniform(-180, 180)]
        trails.append([[int(x), int(y)] for x, y in (q, m, p)])
    paths = [{"pts": r, "width": (320 if town else 240) if bio["road"] == "flagstone" else 210, "layer": bio["road"]} for r in roads]
    # each landmark gets its own treatment so no two read as the same stamp: an open clearing, a grove (trees and rocks
    # close around a small glade), a ring of standing stones, or nothing at all (the trail just fades out at a feature)
    boss_poi = d.get("boss_poi", -1)
    styles = []
    for i, p in enumerate(pois):
        st = "clearing" if (i == boss_poi or i == d.get("npc_poi") or town) else rng.choice(["clearing", "grove", "ring", "open"])
        styles.append(st)
    paths += [{"pts": t, "width": int(rng.uniform(130, 190)) if not town else 220, "layer": "dirt" if not town else "flagstone", "style": "trail",
               "taper_end": styles[i] in ("open", "grove")} for i, t in enumerate(trails)]
    patches = [{"at": hub, "r": bio.get("plaza", 440), "layer": "flagstone", "squash": 0.515}]
    for i, p in enumerate(pois):
        st = styles[i]
        if st == "open": continue
        r = rng.uniform(360, 520) * (1.5 if i == boss_poi else 1.0) * (0.6 if st == "grove" else 1.0)
        patches.append({"at": p, "r": int(r), "layer": bio["clear"] if st != "ring" else rng.choice(["dirt", "flagstone"]), "squash": 0.515})
    # meadows / ash fields / salt pans: loose dirt patches that break the green
    for _ in range(bio.get("beds", 0)):
        p = [rng.uniform(600, W - 600), rng.uniform(600, H - 500)]
        if min(dist_to_polyline(p, r) for r in roads) < 420: continue
        patches.insert(0, {"at": [int(p[0]), int(p[1])], "r": int(rng.uniform(260, 480)), "layer": "dirt", "squash": 0.5})
    for _ in range(bio.get("meadows", 0)):
        p = [rng.uniform(600, W - 600), rng.uniform(600, H - 500)]
        patches.insert(0, {"at": [int(p[0]), int(p[1])], "r": int(rng.uniform(380, 760)), "layer": "dirt", "squash": 0.5, "no_rim": True})
    pools = []
    sea = [[x, H + 60, 1000] for x in range(0, W + 900, 900)] if bio.get("sea") == "south" else []
    n, rmin, rmax = bio.get("pools", (0, 0, 0))
    for _ in range(n * 6):
        if len(pools) >= n: break
        p = [rng.uniform(700, W - 700), rng.uniform(700, H - 600)]; r = rng.uniform(rmin, rmax)
        if min(dist_to_polyline(p, rr) for rr in [x["pts"] for x in paths]) < r + 300: continue
        if any(math.hypot(p[0] - q[0], (p[1] - q[1]) / 0.55) < r + 700 for q in pois + [hub]): continue
        pools.append([int(p[0]), int(p[1]), int(r)])
    patches += [{"at": p[:2], "r": p[2], "layer": "water", "squash": 0.52} for p in pools + sea]
    canals = []
    for _ in range(bio.get("canals", 0)):   # mill races: dead-end channels from the zone edge into a pond, never across a road
        if not pools: break
        p = rng.choice(pools); top = [p[0] + rng.uniform(-500, 500), 40 if p[1] < H / 2 else H - 40]
        if min(dist_to_polyline(top, x["pts"]) for x in paths) < 400: continue
        canals.append([[int(top[0]), int(top[1])], [int(p[0] + rng.uniform(-200, 200)), int((top[1] + p[1]) / 2)], [p[0], p[1]]])
    paths += [{"pts": c, "width": 150, "layer": "water", "wander": 0.4} for c in canals if all(dist_to_polyline(q, x["pts"]) > 260 for x in paths if x["layer"] != "water" for q in c[:2])]
    return dict(hub=hub, pois=pois, paths=paths, patches=patches, pools=pools, roads=roads, styles=styles)

def layout_rooms(zid, d, rng, W, H, exits, between=False):
    """dungeon / between / arena: rooms (islands) joined by bending corridors (bridges); exits on the room nearest each edge."""
    n = {"arena": 4, "between": 7, "dungeon": 8}[d["kind"]]
    rooms = []
    for i in range(n * 40):
        if len(rooms) >= n: break
        big = d["kind"] == "arena" and len(rooms) == n - 1
        r = rng.uniform(820, 1000) if big else rng.uniform(430, 640)
        p = [rng.uniform(r + 500, W - r - 500), rng.uniform(r * 0.6 + 600, H - r * 0.6 - 500)]
        if big: p = [W - r - 700, H / 2 + rng.uniform(-400, 400)]
        if all(math.hypot(p[0] - q[0], (p[1] - q[1]) / 0.55) > r + q[2] + 650 for q in rooms):
            rooms.append([int(p[0]), int(p[1]), int(r)])
    # minimum spanning tree + a few loops
    links = []; inside = {0}
    while len(inside) < len(rooms):
        best = min(((math.hypot(rooms[a][0] - rooms[b][0], (rooms[a][1] - rooms[b][1]) / 0.55), a, b) for a in inside for b in range(len(rooms)) if b not in inside))
        links.append((best[1], best[2])); inside.add(best[2])
    for _ in range(2 if d["kind"] != "arena" else 1):
        a, b = rng.sample(range(len(rooms)), 2)
        if (a, b) not in links and (b, a) not in links: links.append((a, b))
    paths = []
    for i, (a, b) in enumerate(links):
        A, Bb = rooms[a], rooms[b]
        mx, my = (A[0] + Bb[0]) / 2, (A[1] + Bb[1]) / 2; dx, dy = Bb[0] - A[0], Bb[1] - A[1]; L = math.hypot(dx, dy) or 1
        off = rng.uniform(-0.25, 0.25) * L
        paths.append({"pts": [A[:2], [int(mx - dy / L * off), int(my + dx / L * off * 0.55)], Bb[:2]], "width": int(rng.uniform(260, 340)), "layer": "flagstone" if not between else "dirt", "wander": 0.8})
    for e in exits:   # corridor from the nearest room to the exit
        r = min(rooms, key=lambda q: math.hypot(q[0] - e["at"][0], (q[1] - e["at"][1]) / 0.55))
        # the last stretch to the exit is straight, so the arrival point just inside it always lands on the corridor
        paths.append({"pts": [e["at"], inward(e["at"], W, H, 700)], "width": 320, "layer": "flagstone" if not between else "dirt", "straight": True})
        paths.append({"pts": [inward(e["at"], W, H, 650), r[:2]], "width": 300, "layer": "flagstone" if not between else "dirt", "wander": 0.6})
    patches = [{"at": r[:2], "r": r[2], "layer": "flagstone" if not between else rng.choice(["flagstone", "dirt"]), "squash": 0.515} for r in rooms]
    pools = []
    if BIOMES[d["biome"]].get("water_rooms"):
        for r in rooms[1:]:
            if rng.random() < 0.6:
                pools.append([r[0] + int(rng.uniform(-r[2] * 0.3, r[2] * 0.3)), r[1] + int(r[2] * 0.25), int(r[2] * 0.32)])
        patches += [{"at": p[:2], "r": p[2], "layer": "water", "squash": 0.52} for p in pools]
    entry = exits[0]["at"] if exits else [0, H / 2]
    order = sorted(range(len(rooms)), key=lambda i: math.hypot(rooms[i][0] - entry[0], rooms[i][1] - entry[1]))
    hub = rooms[order[len(order) // 2]][:2]
    # points of interest: the farthest rooms first (boss last-but-farthest), the hub room keeps the waypoint
    far = [rooms[i][:2] for i in reversed(order) if rooms[i][:2] != hub]
    pois = far[:max(1, len(d.get("pois", [])))]
    boss_room = far[0]
    return dict(hub=hub, pois=pois, paths=paths, patches=patches, pools=pools, rooms=rooms, boss_room=boss_room)

def city_dress(z, ck, lay, exits, key):
    """Crownsfall city kit: paved ground, the street lined with buildings set back from the road, lamps and banners
    at the kerb, a landmark at the back of each square (the square itself stays open for NPCs, packs and bosses),
    market or garden props round it, and the kit's own trees and flowers in the beds."""
    rs = random.Random(abs(hash(key + "city")) % 99991)
    z["kit"] = ck["kit"]; z["ground_base"] = ck["ground"]; z["max_paving_overlap"] = 1.0; z["place_keep"] = True
    f = z["forest"]
    f["trees"] = [list(t) for t in ck["trees"]]; f["spacing"] = 950; f["cut"] = 0.78
    for c in f["clumps"].values(): c["props"] = ck["garden"][-5:]
    f["rock_clusters"] = 0; f["tufts_per_mpx"] = 0; f["litter_per_mpx"] = 0; f["cover"]["per_mpx"] = 0; f["clumps_per_mpx"] = 2
    z["light"].update({"overhead": 0.0, "over_density": 0, "canopy": 0.18, "tree_mist": 0.0, "mist": []})
    z["root_dressing"] = {"decals": 0, "tufts": 0, "decal_props": ["a_leaves"], "tuft_props": ["a_grass_tall"]}
    z["rim"] = {"props": ck["garden"], "density": 0.8, "chance": 0.45}
    # a dense city: paved ground everywhere (lawn only in park pockets: the kit's "dirt" layer is lawn), buildings
    # packed as blocks between the streets (largest first), the streets lined with lamps, banners and stalls, and the
    # gaps between buildings filled with crates, barrels, benches and flower beds (owner 11-28: "much more density")
    f["frame"] = 0.08; f["spacing"] = 2600; f["cut"] = 0.92
    z["edges"] = []
    for i in range(len(lay["paths"])):
        z["edges"].append({"path": i, "spacing": 230, "offset": 40, "jitter": 25, "density": 0.8, "min_gap": 20, "props": ck["street"], "scale": [0.95, 1.05]})
        z["edges"].append({"path": i, "spacing": 190, "offset": 150, "jitter": 70, "density": 0.75, "min_gap": 90, "props": ck["market"] + C_BEDS[:6] + ["c_bench", "c_stone_urn"], "scale": [0.9, 1.05]})
    big = {"c_bld_temple_sanctum": (2, 1300), "c_bld_royal_manor": (5, 1000), "c_bld_merchant_guild": (8, 930),
           "c_bld_archive_hall": (6, 880), "c_bld_guard_barracks": (5, 900), "c_bld_citizen_home": (110, 520)}
    if "c_bld_citizen_home" not in ck["buildings"]:      # a citadel quarter: many more of its grand buildings instead
        big = {b: (n * 4, int(md * 0.9)) for b, (n, md) in big.items()}
    z["scatter"] = [{"prop": b, "count": n, "min_dist": md, "scale": [0.95, 1.08], "keep_off_paths": 190}
                    for b, (n, md) in big.items() if b in ck["buildings"]]
    z["scatter"] += [{"prop": pr, "count": 14, "min_dist": 170, "scale": [0.9, 1.1], "keep_off_paths": 70}
                     for pr in ["c_crate_stack", "c_barrels_sacks", "c_crates_wisteria", "c_flower_barrel", "c_bench", "c_bed_square",
                                "c_bed_round_small", "c_hedge_topiary_square", "c_lamppost_single", "c_stone_urn", "c_drift_mixed", "c_drift_lavender"]]
    # a landmark behind each square and the hub; market or garden props round the squares
    z["place"] = []
    for j, p in enumerate([lay["hub"]] + lay["pois"]):
        lm = ck["landmarks"][(j + rs.randrange(len(ck["landmarks"]))) % len(ck["landmarks"])]
        z["place"].append([lm, p[0] + rs.randint(-120, 120), p[1] - (520 if j == 0 else 430), 1.0, rs.random() < 0.5])
    z["dress"] = [{"at": p, "r": 560, "props": (ck["market"] if j % 3 == 0 else (ck["garden"] if j % 3 == 1 else C_MAGIC + C_BEDS)), "n": 9, "scale": [0.9, 1.1]}
                  for j, p in enumerate(lay["pois"])]
    z["dress"].append({"at": lay["hub"], "r": 700, "props": C_DRIFTS, "n": 10, "scale": [0.9, 1.1]})
    # streets and squares only: no ponds or loose lawn blobs from the wild layout; squares a little tighter
    z["patches"] = [dict(p_, layer="flagstone", r=int(min(p_["r"], 720))) for p_ in z["patches"] if p_["layer"] != "water"]
    # stalls, lamps and beds round the edge of the hub square (its centre stays open for the waypoint)
    z["dress"].append({"at": lay["hub"], "r": 760, "props": ck["market"] + ["c_lamppost_double", "c_banner_standard", "c_crystal_lamp"] + C_BEDS[:4], "n": 22, "scale": [0.95, 1.05]})
    # one park pocket: lawn (the kit's "dirt" layer) round the last square, with its trees, a gazebo and beds
    if lay["pois"]:
        pk = lay["pois"][-1]
        z["patches"] = [{"at": pk, "r": 760, "layer": "dirt", "squash": 0.55, "no_rim": True}] + [p_ for p_ in z["patches"] if p_["at"] != pk]
        z["dress"].append({"at": pk, "r": 760, "props": [t_[0] for t_ in ck["trees"]] * 2 + C_BEDS + ["c_lm_gazebo_a", "c_bench"], "n": 14, "scale": [0.9, 1.1], "on_path": True})

def write_spec(zid, d, lay, W, H, exits):
    bio = BIOMES[d["biome"]]
    base = json.load(open("assets/zones/src/greyfen_causeway.kitzone.json"))
    z = copy.deepcopy(base)
    key = d["key"]
    z.update({"name": RG(zid)["name"], "world_id": key, "seed": abs(hash(key)) % 9973, "size": [W, H], "ground_base": bio.get("ground", "grass_old")})
    for k in ("enclose", "void", "setpieces"): z.pop(k, None)
    z["paths"] = lay["paths"]; z["patches"] = lay["patches"]
    z["clear"] = [[e["at"][0], e["at"][1], 380] for e in exits] + [[p[0], p[1], 300] for p in lay["pois"]]
    z["place"] = []
    f = z["forest"]
    if bio.get("dungeon") or bio.get("between"):
        f.update({"spacing": 99999, "trees": [["silver", 1]], "rock_clusters": 0, "clumps_per_mpx": 0, "tufts_per_mpx": 0, "litter_per_mpx": 0})
        f["cover"]["per_mpx"] = 10 if bio.get("dungeon") else 0
        z["edges"] = []; z["root_dressing"] = {"decals": 0, "tufts": 0, "decal_props": ["a_leaves"], "tuft_props": ["a_grass_tall"]}
        if bio.get("dungeon"):
            z["enclose"] = {"props": bio["wall"], "spacing": 240, "fill": 0.5, "scale": [1.0, 1.5]}
        else:
            z["void"] = True
        z["light"] = {"canopy": 0.5, "contact": 0.4, "pools": 0.3, "dapple_px": 40, "shift": [0.3, 0.16], "exposure": 0.78, "overhead": 0.0, "over_density": 0,
                      "tree_mist": 0.0, "open": [[r[0], r[1], r[2] * 0.85, 0.6] for r in lay.get("rooms", [])], "shafts": [[lay["boss_room"][0], lay["boss_room"][1] - 220, 420]],
                      "prop_mist": False, "mist": []}
        # rooms / islands carry small debris and decals along their edges (on the walkable floor, kept off the centre)
        z["dress"] = [{"at": r[:2], "r": r[2] * 0.95, "props": ["a_pebbles", "a_moss", "a_leaves", "a_pebbles"] + (["a_mushrooms"] if bio.get("dungeon") else ["a_edgestones"]),
                       "n": 10, "on_path": True, "scale": [0.7, 1.1]} for r in lay.get("rooms", [])]
    else:
        f["trees"] = [list(t) for t in bio["trees"]]; f["spacing"] = bio["spacing"]; f["cut"] = bio["cut"]; f["rock_clusters"] = bio["rocks"]
        cl = {"ferns": FERNS[:2], "lavender": ["a_lavender", "b_lavender"], "white": ["a_shrub_white", "b_shrub_white"], "bushes": BUSH,
              "mixed": ["a_fern", "a_grass_tall", "b_grass_tall", "a_lavender", "b_shrub_white", "b_bush_round"]}
        f["clumps"] = {k: {"w": w, "n": [2, 6], "r": 170, "props": cl[k]} for k, w in bio["clumps"].items()}
        z["light"]["open"] = [[p[0], p[1], 560, 0.45] for p in lay["pois"]] + [[lay["hub"][0], lay["hub"][1], 600, 0.5]]
        z["light"]["shafts"] = [[lay["hub"][0], lay["hub"][1] - 220, 420]]
        z["light"]["canopy"] = 0.22 if bio["spacing"] > 1000 else 0.34
        z["light"]["mist"] = [[p[0], p[1], p[2] * 1.6] for p in lay["pools"]] if bio.get("mist") else []
        z["rim"] = {"props": bio["rim"], "density": 1.0, "chance": 0.5}
        if bio.get("paved"):    # streets and squares: planting stays in the beds and along the edges
            f["clumps_per_mpx"] = 3; f["tufts_per_mpx"] = 0; f["litter_per_mpx"] = 4; f["cover"]["per_mpx"] = 4; f["rock_clusters"] = 4
        dress = []
        for p, st in zip(lay["pois"], lay.get("styles", ["clearing"] * len(lay["pois"]))):
            if st == "grove":
                dress.append({"at": p, "r": 520, "props": [t[0] for t in bio["trees"]] + bio["dress"], "n": 9})
            elif st == "ring":
                dress.append({"at": p, "r": 470, "props": ["a_rock_tall", "b_rock_tall", "a_rock_pair"], "n": 8, "scale": [0.7, 1.0]})
            elif st == "open":
                dress.append({"at": p, "r": 380, "props": bio["dress"] + ["a_moss", "a_pebbles"], "n": 10})
            else:
                dress.append({"at": p, "r": 420, "props": bio["dress"], "n": 6})
        z["dress"] = dress
        z["edges"] = [{"path": 0, "spacing": 170, "offset": 120, "jitter": 120, "density": 0.7, "min_gap": 40, "props": bio["rim"], "scale": [0.85, 1.2]}]
    ck = bio.get("citykit")
    if ck and not (bio.get("dungeon") or bio.get("between")):
        city_dress(z, ck, lay, exits, key)
    z["exits"] = [{"name": e["name"], "to": e["to"], "at": e["at"], "r": 170, "arrive": e["arrive"]} for e in exits]
    z["waypoints"] = [{"id": key + "_wp", "name": RG(zid)["name"], "at": lay["hub"], "radius_px": 200}]
    z["spawn"] = exits[0]["inside"] if exits else lay["hub"]
    z["map_pois"] = [{"name": nm, "kind": "landmark", "at": p, "blurb": RG(zid)["look"]} for nm, p in zip(d.get("pois", []), lay["pois"])]
    z["map_pois"] += [{"name": e["name"], "kind": "landmark", "at": e["at"], "blurb": "To " + e["name"] + "."} for e in exits]
    z["grade"] = bio["grade"]
    json.dump(z, open(f"assets/zones/src/{key}.kitzone.json", "w"), indent=1)

# ---------------------------------------------------------------- run
built = json.load(open("data/campaign_built.json")) if os.path.exists("data/campaign_built.json") else {}
todo = [zid for zid in DESIGN if int(zid[3:5]) in ACTS and (not ONLY or DESIGN[zid]["key"] in ONLY)]

# exits for every designed zone, both ways
EXITS = {}
for zid in DESIGN:
    key = DESIGN[zid]["key"]; d = DESIGN[zid]
    if d["kind"] == "fixed": continue
    W, H = SIZES[d.get("size", "L" if d["kind"] in ("wild",) else "S")]
    rng = random.Random(abs(hash(key + "exits")) % 99991)
    used = []; ex = []
    for nb in neighbours(key):
        sd = side_toward(key, nb)
        if sd == "S" and BIOMES.get(d.get("biome", ""), {}).get("sea"):   # the south edge is sea: leave east or west
            sd = "E" if POS[nb][0] >= POS[key][0] else "W"
        if d["kind"] in ("dungeon", "between", "arena") and not ex: sd = "W"   # the way in is on the west
        p = exit_point(sd, W, H, rng, used); used.append(p)
        ex.append({"to": nb, "at": p, "inside": [int(v) for v in inward(p, W, H, 420)]})
    EXITS[key] = dict(W=W, H=H, list=ex)
# painted districts (owner 11-28: unique, packed cityscapes): a stitched Higgsfield painting + hand-traced walkable
# streets (walk.json: walkable polygons, exit polygons, arrival points, hub, points of interest) replace the kit layout
PAINTED = {"highward_steps": "../../art/higgsfield_2026-11/crownsfall_districts/hw",
           "crownsfall_citadel": "../../art/higgsfield_2026-11/crownsfall_districts/cit",
           "saltmarrow": "../../art/higgsfield_2026-11/act1_towns/salt",
           "oldwatch": "../../art/higgsfield_2026-11/act1_towns/old"}
for _d in sorted(glob.glob("../../art/higgsfield_2026-11/act1_zones/*/walk.json")):     # Act I zones painted 11-28
    PAINTED.setdefault(os.path.basename(os.path.dirname(_d)), os.path.dirname(_d))
PAINTED = {k: v for k, v in PAINTED.items() if os.path.exists(v + "/walk.json") and (os.path.exists(v + "/stitched.png") or os.path.exists(f"assets/zones/{k}/t_0_0.png") or os.path.exists(f"assets/art/tiles/{k}/t_0_0.png") or k in ("highward_steps", "crownsfall_citadel", "saltmarrow", "oldwatch"))}
PW = {k: json.load(open(v + "/walk.json")) for k, v in PAINTED.items()}
def _centre(poly): return [int(sum(q[0] for q in poly) / len(poly)), int(sum(q[1] for q in poly) / len(poly))]
for key, w in PW.items():
    EXITS[key] = dict(W=13533, H=5808, list=[{"to": to, "at": _centre(poly), "inside": w["arrive"][to]} for to, poly in w["exits"].items()])
def map_outline(walkable, W=13533, H=5808, k=8):
    """Outline of the union of a zone's walkable polygons (outer edges and holes), for the Tab overlay map."""
    import numpy as np, cv2
    m = np.zeros((H // k + 2, W // k + 2), np.uint8)
    for p in walkable: cv2.fillPoly(m, [(np.array(p) / k).round().astype(np.int32)], 1)
    cs, _ = cv2.findContours(m, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    out = []
    for c in cs:
        if cv2.contourArea(c) < 40: continue
        ap = cv2.approxPolyDP(c, 1.2, True).reshape(-1, 2)
        if len(ap) >= 3: out.append([[int(x * k), int(y * k)] for x, y in ap])
    return out
def exit_aura(poly, W=13533, H=5808, hw=300, e=170, far=650):
    """Threshold portal for a painted exit (rig_lab _build_threshold_portal: [edge_l, edge_r, far_r, far_l]): a veil
    across the road mouth just inside the map edge, its glow and mist fading inward along the road."""
    xs = [q[0] for q in poly]; ys = [q[1] for q in poly]; cx = (min(xs) + max(xs)) / 2; cy = (min(ys) + max(ys)) / 2
    if min(xs) <= 1:        return [[e, cy + hw], [e, cy - hw], [far, cy - hw], [far, cy + hw]]
    if max(xs) >= W - 1:    return [[W - e, cy - hw], [W - e, cy + hw], [W - far, cy + hw], [W - far, cy - hw]]
    if min(ys) <= 1:        return [[cx - hw, e], [cx + hw, e], [cx + hw, far], [cx - hw, far]]
    return [[cx + hw, H - e], [cx - hw, H - e], [cx - hw, H - far], [cx + hw, H - far]]
def build_painted(zid, d, key):
    w = PW[key]; src = PAINTED[key]
    z = {"size": [13533, 5808], "name": RG(zid)["name"], "world_id": key, "ppm": 120.0, "hero_px_1080": 110.0, "pitch": 31.0, "ground_ratio": 0.43,
         "scale_note": "Painted district (Higgsfield master + 9-section upscale, 11-28), same scale as the Crownsfall Grand City.",
         "sources": [{"image": src + "/stitched.png", "at": [0, 0], "feather": 0}],
         "tile_format": "png",      # owner 11-28: no lossy art anywhere
         **({"tile_root": f"assets/art/tiles/{key}"} if "act1_zones" in src else {}),
         "walkable": w["walkable"], "map_outline": map_outline(w["walkable"]), "spawn": next(iter(w["arrive"].values())), "targets": w["pois"][:4], "occluders": [],
         "exits": [{"name": zname(to), "to": to, "poly": poly, "aura": {"poly": exit_aura(poly)}, "arrive": arrive_in(to, key)} for to, poly in w["exits"].items()],
         "waypoints": [{"id": key + "_wp", "name": RG(zid)["name"], "at": w["hub"], "centre_of": w["hub"], "radius_px": 200}],
         "map_pois": [{"name": nm, "kind": "landmark", "at": p, "blurb": RG(zid)["look"]} for nm, p in zip(d.get("pois", []), w["pois"])]
                     + [{"name": zname(to), "kind": "landmark", "at": _centre(poly), "blurb": "To " + zname(to) + "."} for to, poly in w["exits"].items()]}
    json.dump(z, open(f"assets/zones/src/{key}.zone.json", "w"), indent=1)
    rt = f"assets/zones/{key}.json"
    if os.path.exists(src + "/stitched.png") and not args.no_maps:
        for f in glob.glob(f"assets/zones/{key}/*") + glob.glob(f"assets/art/tiles/{key}/*"):
            if not f.endswith(".import"): os.remove(f)
        r = subprocess.run([sys.executable, "tools/build_zone_tiles.py", f"assets/zones/src/{key}.zone.json"], capture_output=True, text=True)
        print(r.stdout.strip().splitlines()[-1] if r.returncode == 0 else ("BUILD FAILED " + key + "\n" + r.stderr[-1500:]))
    elif os.path.exists(rt):            # painting not on disk (it is rebuilt from the sections): refresh the runtime JSON only
        old = json.load(open(rt)); old.update({k: v for k, v in z.items() if k != "sources"}); json.dump(old, open(rt, "w"), indent=1)
    return {"zid": zid, "W": 13533, "H": 5808, "hub": w["hub"], "pois": w["pois"], "boss": w.get("boss"),
            "exits": [{"to": to, "at": _centre(poly), "inside": w["arrive"][to]} for to, poly in w["exits"].items()], "kind": d["kind"]}
def arrive_in(target, from_key):
    """Where a hero lands in `target` coming from `from_key`: just inside target's exit back to from_key."""
    if target in FIXED_EXITS: return FIXED_EXITS[target][from_key]["arrive"]
    for e in EXITS[target]["list"]:
        if e["to"] == from_key: return e["inside"]
    return [620, 2470]
def is_safe(d, key):
    return (d["kind"] == "town" and not d.get("combat") and (d["mech"][0] in ("talk", "arrive") or bool(d.get("ambush")))) or key == "crownsfall"
def zname(key):
    return RG(ZID_OF[key])["name"] if key in ZID_OF else key

maps = {}
for zid in todo:
    d = DESIGN[zid]; key = d["key"]
    if d["kind"] == "fixed": continue
    if key in PAINTED:
        built[key] = build_painted(zid, d, key); continue
    E = EXITS[key]; W, H = E["W"], E["H"]
    exits = [{"name": zname(e["to"]), "to": e["to"], "at": e["at"], "inside": e["inside"], "arrive": arrive_in(e["to"], key)} for e in E["list"]]
    rng = random.Random(abs(hash(key)) % 99991)
    if d["kind"] in ("wild", "town"): lay = layout_open(zid, d, rng, W, H, exits)
    else: lay = layout_rooms(zid, d, rng, W, H, exits, d["kind"] == "between")
    write_spec(zid, d, lay, W, H, exits)
    maps[key] = lay
    built[key] = {"zid": zid, "W": W, "H": H, "hub": lay["hub"], "pois": lay["pois"], "boss": lay.get("boss_room"),
                  "exits": [{"to": e["to"], "at": e["at"], "inside": e["inside"]} for e in exits], "kind": d["kind"]}
    if not args.no_maps:
        r = subprocess.run([sys.executable, "tools/build_kit_zone.py", f"assets/zones/src/{key}.kitzone.json"], capture_output=True, text=True)
        print(r.stdout.strip().splitlines()[-1] if r.returncode == 0 else ("BUILD FAILED " + key + "\n" + r.stderr[-1500:]))

# fixed zones: patch their exits to the campaign graph
for zid in todo:
    d = DESIGN[zid]
    if d["kind"] != "fixed": continue
    key = d["key"]
    p = f"assets/zones/{key}.json"; z = json.load(open(p))
    if key == "whisperwood_forest":
        new = []
        for to, fx in FIXED_EXITS[key].items():
            x, y = fx["at"]; r = 150
            poly = [[x - r, y - r * 0.55], [x + r, y - r * 0.55], [x + r, y + r * 0.55], [x - r, y + r * 0.55]]
            new.append({"name": zname(to), "to": to, "arrive": arrive_in(to, key), "poly": poly, "aura": {"poly": poly}})
        z["exits"] = new
        z["name"] = RG(zid)["name"]
        z["map_pois"] = [q for q in z.get("map_pois", []) if q["name"] not in ("Mossy Arch", "Barrow Stair", "Greyfen Road", "Fae Ring") and q["name"] not in [zname(t) for t in FIXED_EXITS[key]]]
        z["map_pois"] += [{"name": zname(to), "kind": "landmark", "at": fx["at"], "blurb": "To " + zname(to) + "."} for to, fx in FIXED_EXITS[key].items()]
        json.dump(z, open(p, "w"), indent=1)
        built[key] = {"zid": zid, "W": z["size"][0], "H": z["size"][1], "hub": [5650, 3000], "pois": d.get("fixed_pois", []), "boss": None,
                      "exits": [{"to": to, "at": fx["at"], "inside": fx["arrive"]} for to, fx in FIXED_EXITS[key].items()], "kind": "fixed"}
    elif key == "crownsfall":
        for e in z["exits"]:
            if e["to"] in FIXED_EXITS[key]: e["arrive"] = arrive_in(e["to"], key); e["name"] = zname(e["to"])
        z["map_outline"] = map_outline(z["walkable"])
        json.dump(z, open(p, "w"), indent=1)
        built[key] = {"zid": zid, "W": 13533, "H": 5808, "hub": [6640, 2920], "pois": [], "boss": None,
                      "exits": [{"to": to, "at": fx["at"], "inside": fx["arrive"]} for to, fx in FIXED_EXITS[key].items()], "kind": "fixed"}

json.dump(built, open("data/campaign_built.json", "w"), indent=1)
subprocess.run([sys.executable, "tools/add_map_outline.py"] + [k for k in built if k not in PAINTED])     # Tab overlay outlines for kit zones

# ---------------------------------------------------------------- content: monsters, encounters, NPCs, quests, lorecasts, world map
ART_BASE = {"revenant": dict(hp=66.0, dmg=13.0, speed=2.4, range=1.3, atk_cd=1.7, wind=0.5, rad=0.42, xp=1.4, height=1.95, speed_m=3.3),
            "slime": dict(hp=30.0, dmg=9.0, speed=2.5, range=1.0, atk_cd=1.2, wind=0.4, rad=0.36, xp=1.0, height=1.05, speed_m=3.4),
            "brute": dict(hp=130.0, dmg=20.0, speed=1.6, range=1.7, atk_cd=2.4, wind=0.75, rad=0.65, xp=2.4, height=2.55, speed_m=2.5),
            # mundane starter foes painted 12-03 (Act I outside the echo / rift zones)
            "wolf": dict(hp=34.0, dmg=9.0, speed=2.8, range=1.0, atk_cd=1.1, wind=0.35, rad=0.4, xp=1.0, height=1.05, speed_m=4.2),
            "bandit": dict(hp=52.0, dmg=11.0, speed=2.4, range=1.2, atk_cd=1.4, wind=0.45, rad=0.4, xp=1.2, height=1.85, speed_m=3.4),
            "bruiser": dict(hp=120.0, dmg=19.0, speed=1.7, range=1.6, atk_cd=2.3, wind=0.75, rad=0.6, xp=2.2, height=2.3, speed_m=2.6),
            "rat": dict(hp=22.0, dmg=6.0, speed=2.7, range=0.9, atk_cd=1.0, wind=0.3, rad=0.32, xp=0.7, height=0.75, speed_m=3.9),
            "boar": dict(hp=70.0, dmg=14.0, speed=2.6, range=1.2, atk_cd=1.8, wind=0.6, rad=0.55, xp=1.5, height=1.25, speed_m=3.8),
            "skeleton": dict(hp=56.0, dmg=12.0, speed=2.2, range=1.3, atk_cd=1.6, wind=0.5, rad=0.4, xp=1.3, height=1.9, speed_m=3.0),
            "archer": dict(hp=40.0, dmg=10.0, speed=2.3, range=1.2, atk_cd=2.2, wind=0.8, rad=0.4, xp=1.3, height=1.85, speed_m=3.2, ranged=True),
            "spider": dict(hp=44.0, dmg=10.0, speed=2.7, range=1.1, atk_cd=1.3, wind=0.4, rad=0.5, xp=1.2, height=1.0, speed_m=4.0)}
# Act I families painted 12-04: each keeps the stats of the stand-in it replaces (balance unchanged), with its own size
for _art, _like, _h, _sp in [("golem", "brute", 2.6, 2.5), ("clockwork", "revenant", 2.0, 3.1), ("ghoul", "revenant", 1.9, 3.2),
                             ("wisp", "slime", 0.95, 3.6), ("acolyte", "revenant", 2.0, 3.3), ("eel", "slime", 1.35, 3.4),
                             ("crab", "slime", 0.95, 3.5), ("treant", "brute", 2.7, 2.4), ("riftbeast", "brute", 1.6, 3.0)]:
    ART_BASE[_art] = dict(ART_BASE[_like], height=_h, speed_m=_sp)
HEAVY = ("brute", "bruiser", "golem", "treant", "riftbeast")
# foes that took new art but keep the stats of their old stand-in (heavy hitters drawn as clockwork soldiers)
STATS_FROM = {"Unmade Guard": "brute", "The Clockwork Centurion": "brute"}
def foe_base(name, art):
    b = dict(ART_BASE[STATS_FROM.get(name, art)])
    b["height"] = ART_BASE[art]["height"]; b["speed_m"] = ART_BASE[art]["speed_m"]
    return b
mt = json.load(open("data/monster_types.json")) if os.path.exists("data/monster_types.json") else {}
enc = json.load(open("data/encounters.json"))
npcs = json.load(open("data/npcs.json")) if os.path.exists("data/npcs.json") else {"safe_zones": ["crownsfall"], "zones": {}}
qdoc = json.load(open("data/quests.json"))
lore = json.load(open("data/lorecasts.json"))
lore["requires_quest"] = "Q_A01_06"
world = json.load(open("assets/zones/world.json"))

def main_route(act):
    zs = [z for z in DESIGN if int(z[3:5]) == act and not DESIGN[z].get("side")]
    if any("order" in DESIGN[z] for z in zs): return sorted(zs, key=lambda z: DESIGN[z].get("order", 99))
    return sorted(zs)
def level_band(zid):
    act = int(zid[3:5]); lo, hi = LEVELS[act]
    if DESIGN[zid].get("levels"): return list(DESIGN[zid]["levels"])
    mr = main_route(act)
    if "order" in DESIGN[zid]:
        i = max(0, mr.index(zid) - 1); n = max(1, len(mr) - 2)
        a = lo + (hi - lo) * i / n
        return [max(lo, int(a)), min(hi, int(a) + 1)]
    combat = [z for z in sorted(DESIGN) if int(z[3:5]) == act and DESIGN[z]["kind"] != "fixed" or (int(z[3:5]) == act and z != f"ACT0{act}_Z01" and DESIGN[z]["kind"] == "fixed")]
    i = combat.index(zid) if zid in combat else 0
    n = max(1, len(combat) - 1)
    a = lo + (hi - lo) * i / n
    return [max(lo, int(a)), min(hi, int(a) + 1)]

def xp_need(level): return int(60.0 * level ** 1.6)

QUESTS = []
for zid in sorted(DESIGN):
    if int(zid[3:5]) not in ACTS: continue
    d = DESIGN[zid]; key = d["key"]; reg = RG(zid); b = built.get(key, {})
    act = int(zid[3:5]); lv = level_band(zid)
    safe = is_safe(d, key)
    # monster families
    fam = []
    for i, foe in enumerate(d.get("foes", [])):
        nm, art, tint = foe[:3]                     # optional 4th element: height override (a taller warden)
        k = f"{key}_{i}"; base = foe_base(nm, art)
        mt[k] = {"name": nm, **{kk: base[kk] for kk in ("hp", "dmg", "speed", "range", "atk_cd", "wind", "rad", "xp")}, "art": art, "tint": list(tint), "height": foe[3] if len(foe) > 3 else base["height"], "speed_m": base["speed_m"]}
        if base.get("ranged"): mt[k]["ranged"] = True
        fam.append(k)
    mech = d["mech"]; qid = reg["quest"]
    boss_key = None
    if mech[0] == "boss":
        boss_key = f"{key}_boss"; art = mech[2]; base = foe_base(mech[1], art)
        mt[boss_key] = {"name": mech[1], "hp": round(base["hp"] * (2.6 if STATS_FROM.get(mech[1], art) not in HEAVY else 1.4) + 20 * act, 1), "dmg": round(base["dmg"] * 1.6, 1), "speed": base["speed"], "range": base["range"] + 0.2,
                        "atk_cd": base["atk_cd"], "wind": base["wind"], "rad": base["rad"] + 0.1, "xp": 3.4 + 0.2 * act, "art": art,
                        "tint": list(d.get("boss_tint", d["foes"][0][2] if d.get("foes") else (1, 1, 1))), "height": d.get("boss_height", base["height"] * 1.18), "speed_m": base["speed_m"]}
        if fam: mt[boss_key]["adds"] = fam[0]
    # NPCs
    zl = []
    for i, n in enumerate(d.get("npcs", [])):
        nid, nm, model, tint, idle, vendor = n[:6]
        if len(n) > 7: at = [n[6], n[7]]
        elif d.get("npc_poi") is not None and b.get("pois"): at = b["pois"][min(d["npc_poi"], len(b["pois"]) - 1)]
        else: at = b.get("hub", [1920, 1200])
        at = [int(at[0] + 160 * i), int(at[1] + 60)]
        nd = {"id": nid, "name": nm, "model": model, "at": at, "tint": list(tint), "height": 1.8 if model == "knight" else 1.7, "idle": idle}
        if vendor: nd["vendor"] = True
        if d.get("art", {}).get(nid): nd["art"] = d["art"][nid]
        zl.append(nd)
    if zl: npcs["zones"][key] = zl
    if safe and key not in npcs["safe_zones"]: npcs["safe_zones"].append(key)
    # encounters
    pois = b.get("pois", [])
    fixed = []
    q = {"id": qid, "name": reg["quest_name"], "zone_id": zid, "giver": d.get("turnin", ""), "auto": not d.get("turnin") and mech[0] != "talk",
         "steps": {"active": {"objective": reg["quest_text"][:1].upper() + reg["quest_text"][1:], "markers": []}},
         "reward": {"xp": int(xp_need(lv[1]) * 0.6), "gold": 30 * lv[1] + 20},
         "talk": {}}
    if mech[0] == "talk":
        q["giver"] = mech[1]; q["talk_complete"] = True
        q["steps"]["active"]["markers"] = [{"zone": key, "npc": mech[1]}]
        nn = next(n for n in d["npcs"] if n[0] == mech[1])
        q["talk"]["active"] = [nn[1], reg["quest_text"][:1].upper() + reg["quest_text"][1:] + ".", reg["reveal"]]
    elif mech[0] == "collect":
        q["count"] = 3; q["item_name"] = mech[1]
        spots = (d.get("fixed_pois") or pois)[:3]
        while len(spots) < 3: spots.append(b.get("hub"))
        for i, gname in enumerate(mech[2]):
            at = spots[i]; page = f"{qid}_{i + 1}"
            fixed.append({"at": [at[0], at[1] + 60], "types": fam[1:2] * 2 if len(fam) > 1 else [], "elite": False, "guardian": f"{key}_g{i + 1}",
                          "elite_type": fam[i % len(fam)] if fam else "slime", "elite_name": gname, "page": page})
            q["steps"]["active"]["markers"].append({"zone": key, "at": at, "r": 430, "label": gname, "page": page})
    elif mech[0] == "boss":
        q["boss"] = f"{key}_boss_u"; q["count"] = 1
        at = d.get("fixed_boss") or (pois[d["boss_poi"]] if d.get("boss_poi") is not None and pois else (b.get("boss") or (pois[0] if pois else b.get("hub"))))
        fixed.append({"at": at, "types": [], "boss": f"{key}_boss_u", "boss_type": boss_key, "boss_name": mech[1], "needs_quest": qid})
        q["steps"]["active"]["markers"] = [{"zone": key, "at": at, "r": 560, "label": mech[1]}]
        q["boss_at"] = at
    elif mech[0] == "arrive":
        q["arrive_zone"] = key
    if d.get("turnin"):
        tn = next(n for n in d["npcs"] if n[0] == d["turnin"])
        q["steps"]["ready"] = {"objective": "Speak with " + tn[1], "markers": [{"zone": key, "npc": d["turnin"]}]}
        q["talk"]["active"] = [tn[1], reg["quest_text"][:1].upper() + reg["quest_text"][1:] + "."]
        q["talk"]["ready"] = [tn[1], reg["reveal"]]
    if d.get("ambush"):
        A = d["ambush"]; tn = next(n for n in d["npcs"] if n[0] == A["npc"])
        q["ambush"] = {"npc": A["npc"], "zone": key, "cry": A["cry"]}
        q["steps"]["active"] = {"objective": A["brief"], "markers": [{"zone": key, "npc": A["npc"]}]}
        q["steps"]["ambush"] = {"objective": A["objective"], "markers": [{"zone": key, "at": A["boss_at"], "r": 560, "label": mech[1]}]}
        q["talk"]["active"] = list(A["intro"])
        q["talk"]["ambush"] = list(A["fight"])
        for f_ in fixed:
            if f_.get("boss"): f_["ambush"] = True; f_["types"] = [fam[0], fam[0], fam[1], fam[1]] if len(fam) > 1 else []    # the tear's escort
    if mech[0] in ("collect", "boss"):
        q["reward"]["item_rarity"] = 1 if mech[0] == "collect" else (2 if d.get("epilogue") is None else 3)
    if d.get("memory"): q["epilogue"] = d["memory"]
    if d.get("also"): q["also"] = list(d["also"])
    if d.get("side"): q["side"] = True
    if d.get("epilogue"): q["epilogue"] = d["epilogue"]
    QUESTS.append(q)
    if d["kind"] != "fixed" or key == "whisperwood_forest":
        if not safe or d.get("ambush"):
            keep = [[n["at"][0], n["at"][1], 700] for n in zl] + [[f_["at"][0], f_["at"][1], 700] for f_ in fixed]
            if d.get("lorecast") and pois: lp = pois[min(d["lorecast"]["poi"], len(pois) - 1)]; keep.append([lp[0], lp[1], 800])
            big = b.get("kind") in ("wild", "fixed") or key == "whisperwood_forest"
            small = b.get("W", 11520) < 10000
            spec = {"zone": key, "levels": lv, "packs": (20 if small else 30) if big else (14 if b.get("kind") != "town" else 18), "seed": abs(hash(key)) % 997,
                    "spacing": 1050 if big else 700,
                    "groups": [[5, [fam[0], fam[0]]], [3, [fam[1]] * 3], [3, [fam[0], fam[1], fam[1]]], [2, [fam[2]], True], [2, [fam[2], fam[0]]], [1, [fam[0]] * 3, True]] if len(fam) == 3 else [],
                    "fixed": fixed, "keep_clear": keep}
            if d.get("ambush"): spec["packs"] = 0
            json.dump(spec, open(f"data/encounter_specs/{key}.json", "w"), indent=1)
        else:
            enc.pop(key, None)
    # lorecast site
    if d.get("lorecast"):
        L = d["lorecast"]; lp = pois[min(L["poi"], len(pois) - 1)] if pois else b["hub"]
        res = L.get("skill_res")
        if not res:
            s = L["skill"]; res = f"res://data/skills/lore/{s['id']}.tres"
            nums = ",\n".join(f'"{k}": {v}' for k, v in s["nums"].items())
            open(f"data/skills/lore/{s['id']}.tres", "w").write(f'''[gd_resource type="Resource" script_class="SkillData" format=3]

[ext_resource type="Texture2D" path="res://assets/skill_tiles/{s['icon']}.png" id="1_lc"]
[ext_resource type="Script" path="res://scripts/game/data/skill_data.gd" id="2_lc"]

[resource]
script = ExtResource("2_lc")
id = "{s['id']}"
display_name = "{s['name']}"
icon = ExtResource("1_lc")
description = "{s['desc']}"
animation = "{s['anim']}"
shape = "{s['shape']}"
mana_cost = {s['cost']}
cooldown = {s['cd']}
numbers = {{
{nums}
}}
''')
            etype = f"{key}_echo"
        etype = f"{key}_echo"
        mt[etype] = {"name": L["echo"], "hp": 130.0, "dmg": 16.0 + 2 * act, "speed": 2.3, "range": 1.6, "atk_cd": 1.8, "wind": 0.55, "rad": 0.5, "xp": 3.0, "art": "revenant",
                     "tint": [1.0, 0.9, 0.62], "height": 2.2, "speed_m": 3.2}
        lore["sites"] = [x for x in lore["sites"] if x["id"] != L["id"]] + [{"id": L["id"], "zone": key, "at": lp, "figure": L["figure"], "remains": L["remains"],
            "skill": res, "echo": {"type": etype, "name": L["echo"]}, "lore": L["lore"]}]

# keep only lorecast sites whose zone is in the campaign (older placeholder dungeons are retired)
camp_keys = {d["key"] for d in DESIGN.values()}
lore["sites"] = [s for s in lore["sites"] if s["zone"] in camp_keys]

# chain the quests in register order: each quest's "next" is the next zone's quest
main_ids = []
for _a in range(1, 8): main_ids += [RG(z)["quest"] for z in main_route(_a)]
byid = {q["id"]: q for q in QUESTS}
for q in QUESTS:
    if q["id"] in main_ids:
        i = main_ids.index(q["id"])
        if i + 1 < len(main_ids): q["next"] = main_ids[i + 1]
QUESTS.sort(key=lambda q: (main_ids.index(q["id"]) if q["id"] in main_ids else 999, q["zone_id"]))
keep_ids = {q["id"] for q in QUESTS}
others = [q for q in qdoc["quests"] if q["id"].startswith("Q_A") and q["id"] not in keep_ids and int(q["id"][3:5]) not in ACTS]
qdoc["quests"] = QUESTS + others
qdoc["first"] = "Q_A01_01"
json.dump(qdoc, open("data/quests.json", "w"), indent=1)
json.dump(mt, open("data/monster_types.json", "w"), indent=1)
json.dump(npcs, open("data/npcs.json", "w"), indent=1)
json.dump(lore, open("data/lorecasts.json", "w"), indent=1)
json.dump(enc, open("data/encounters.json", "w"), indent=1)
for zid in todo:
    key = DESIGN[zid]["key"]
    if os.path.exists(f"data/encounter_specs/{key}.json") and (not is_safe(DESIGN[zid], key) or DESIGN[zid].get("ambush")):
        r = subprocess.run([sys.executable, "tools/gen_encounters.py", f"data/encounter_specs/{key}.json"], capture_output=True, text=True)
        print(r.stdout.strip() if r.returncode == 0 else "ENCOUNTERS FAILED " + key + r.stderr[-800:])

# world map: one act per page
nodes = [n for n in world["map"]["nodes"] if int(n.get("act", 1)) not in ACTS]
for zid in sorted(DESIGN):
    act = int(zid[3:5])
    if act not in ACTS: continue
    d = DESIGN[zid]; key = d["key"]; lv = level_band(zid)
    safe = is_safe(d, key)
    kind = "town" if key == "crownsfall" else KIND_ICON.get(d.get("biome", "forest"), "forest")
    nid = "whisperwood" if key == "whisperwood_forest" else key
    nodes.append({"id": nid, "zone": key, "name": RG(zid)["name"], "kind": kind, "at": list(POS[key]), "act": act, "locked": False,
                  "levels": "Sanctuary" if safe else "Monster level %d–%d" % (lv[0], lv[1]), "blurb": RG(zid)["look"] + ". " + RG(zid)["state"].capitalize() + "."})
world["map"]["nodes"] = nodes
nid_of = lambda k: "whisperwood" if k == "whisperwood_forest" else k
world["map"]["links"] = [[nid_of(a), nid_of(b)] for a, b in EDGES]
world["map"]["title"] = "Crownsfall and the Known Lands"
world["map"]["acts"] = [{"act": a, "name": ACT_NAMES[a]} for a in range(1, 8)]
world["lab_zones"] = sorted(set(world.get("lab_zones", [])) | {DESIGN[z]["key"] for z in DESIGN if DESIGN[z]["kind"] != "fixed" and int(z[3:5]) in ACTS} | {"whisperwood_forest"})
world["lab_zones"] = [z for z in world["lab_zones"] if z in camp_keys]
json.dump(world, open("assets/zones/world.json", "w"), indent=1, ensure_ascii=False)
print("campaign: %d quests, %d monster types, %d NPC zones, %d lorecast sites" % (len(QUESTS), len(mt), len(npcs["zones"]), len(lore["sites"])))
