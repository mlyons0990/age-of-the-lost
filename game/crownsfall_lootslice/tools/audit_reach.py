"""Reachability audit for Act I zones (free, local, 11-29): from each zone's arrival points, can the hero walk to every
exit, landmark, waypoint, quest marker / boss spot, NPC and monster pack? Grid flood fill over the walkable polygons
eroded by the hero's radius (what the game's navigation can use). Prints only problems.
usage: python tools/audit_reach.py [zone ...]"""
import json, sys, os
import numpy as np, cv2

K = 8                      # canvas px per grid cell
HERO_R_M = 0.36
built = json.load(open("data/campaign_built.json"))
quests = json.load(open("data/quests.json"))["quests"]
npcs = json.load(open("data/npcs.json"))["zones"]
enc = json.load(open("data/encounters.json"))
zones = sys.argv[1:] or [k for k, v in built.items() if str(v.get("zid", "")).startswith("ACT01")]
bad_total = 0
for key in zones:
    p = f"assets/zones/{key}.json"
    if not os.path.exists(p): continue
    z = json.load(open(p)); W, H = z["size"]
    if not z.get("walkable") or z.get("kit"): continue                 # kit zones use their own grid
    m = np.zeros((H // K + 2, W // K + 2), np.uint8)
    for poly in z["walkable"]: cv2.fillPoly(m, [(np.array(poly) / K).round().astype(np.int32)], 1)
    r = max(1, int(round(HERO_R_M * float(z.get("ppm", 120)) / K)))
    er = cv2.erode(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1)))
    n, cc = cv2.connectedComponents(er)
    def comp(pt, slack=160):
        x, y = int(pt[0] / K), int(pt[1] / K); s = int(slack / K)
        win = cc[max(0, y - s):y + s + 1, max(0, x - s):x + s + 1]
        ids = set(np.unique(win)) - {0}
        return ids
    starts = [e["arrive"] for e in z.get("exits", []) if False] or []
    # arrivals into this zone = every other zone's exit arrive coords pointing here, plus the spawn
    arr = [z.get("spawn")] if z.get("spawn") else []
    for e in z.get("exits", []): pass
    for other in built:
        q = f"assets/zones/{other}.json"
        if other == key or not os.path.exists(q): continue
        for e in json.load(open(q)).get("exits", []):
            if e.get("to") == key: arr.append(e["arrive"])
    main = set(); first = comp(arr[0], 120) if arr else set(); split = []
    for a in arr:
        c = comp(a, 120); main |= c
        if first and c and not (c & first): split.append([int(a[0]), int(a[1])])
    for _ in range(3):                                   # in-zone passages link the areas they join
        for e in z.get("exits", []):
            if e.get("passage") and e["to"] == key:
                a_ids = comp(np.array(e["poly"]).mean(0), 260); b_ids = comp(e["arrive"], 160)
                if a_ids & main or b_ids & main: main |= a_ids | b_ids
    if not main:
        print(f"{key}: NO arrival point on walkable ground {arr[:3]}"); bad_total += 1; continue
    if split: print(f"{key}: arrivals NOT connected to the first arrival: {split}")
    probs = []
    def need(label, pt, slack=200):
        if not (comp(pt, slack) & main): probs.append(f"{label} @{[int(pt[0]), int(pt[1])]}")
    for e in z.get("exits", []):
        c = np.array(e["poly"]).mean(0); need("exit " + e["name"], c, 450)
    for w in z.get("waypoints", []): need("waypoint", w["at"])
    for poi in z.get("map_pois", []):
        if poi.get("kind") in ("landmark", None) and not poi["name"].startswith("To "): need("poi " + poi["name"], poi["at"], 260)
    for q in quests:
        for st in q.get("steps", {}).values():
            for mk in st.get("markers", []):
                if mk.get("zone") == key and "at" in mk: need(f"quest {q['id']} {mk.get('label','')}", mk["at"], 260)
        if q.get("boss_at") and q.get("boss", "").startswith(key): need(f"boss {q['id']}", q["boss_at"], 200)
    for npc in npcs.get(key, []): need("npc " + npc["name"], npc["at"], 120)
    for i, pk in enumerate(enc.get(key, {}).get("packs", [])): need(f"pack {i}", pk["at"], 150)
    if probs:
        bad_total += len(probs)
        print(f"{key}: {len(probs)} unreachable ->", "; ".join(probs[:12]))
print("AUDIT done, problems:", bad_total)
