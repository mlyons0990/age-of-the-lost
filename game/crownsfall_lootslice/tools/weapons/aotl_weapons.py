"""AOTL hero weapons, built procedurally in Blender (bpy 5.x). Free; no generation credits.

Three lore themes per weapon (AOTL Seven-Act Bible, 06 Factions / 10 World Art):
  crown  - Crownsfall Guard: royal blue and gold, practical steel, civic crown heraldry
  aurel  - Aurelian Concord relic (Golden Age): ivory and gold, luminous sapphire glass, anchor rings
  veyr   - Veyr / Meridian keepers: silver and indigo, precise bronze rings, observatory motifs

Every weapon is modelled at real scale in metres, along +Z, with the centre of its grip at the origin
(so it can later be attached to a hand bone with a single offset). Shields: arm strap centre at origin,
face toward -Y.

  python tools/weapons/aotl_weapons.py --preview OUT_DIR      # renders one PNG per weapon/theme
  python tools/weapons/aotl_weapons.py --export OUT_DIR [ids] # writes .glb per weapon/theme
"""
import math
import sys

import bpy  # noqa: I001 (bpy must load before bmesh)
import bmesh
from mathutils import Matrix, Vector

# ---------------------------------------------------------------- materials
PAL = {
    "gold":     dict(c=(0.80, 0.56, 0.20), m=1.0, r=0.32),
    "oldgold":  dict(c=(0.62, 0.42, 0.15), m=1.0, r=0.42),
    "steel":    dict(c=(0.78, 0.80, 0.84), m=1.0, r=0.22),
    "darksteel": dict(c=(0.30, 0.31, 0.34), m=1.0, r=0.35),
    "silver":   dict(c=(0.90, 0.91, 0.94), m=1.0, r=0.16),
    "bronze":   dict(c=(0.62, 0.36, 0.16), m=1.0, r=0.36),
    "royal":    dict(c=(0.018, 0.05, 0.24), m=0.0, r=0.4),
    "royalleather": dict(c=(0.015, 0.035, 0.15), m=0.0, r=0.6),
    "ivory":    dict(c=(0.74, 0.68, 0.54), m=0.0, r=0.42),
    "indigo":   dict(c=(0.035, 0.022, 0.13), m=0.0, r=0.4),
    "leather":  dict(c=(0.22, 0.11, 0.05), m=0.0, r=0.65),
    "ebony":    dict(c=(0.07, 0.04, 0.03), m=0.0, r=0.5),
    "walnut":   dict(c=(0.26, 0.13, 0.06), m=0.0, r=0.55),
    "sapphire": dict(c=(0.20, 0.50, 1.00), m=0.0, r=0.05, e=(0.25, 0.6, 1.0), es=1.6),
    "blue_gem": dict(c=(0.08, 0.22, 0.85), m=0.0, r=0.05, e=(0.1, 0.3, 1.0), es=0.5),
    "amber":    dict(c=(1.00, 0.62, 0.18), m=0.0, r=0.05, e=(1.0, 0.62, 0.2), es=1.6),
    "lunar":    dict(c=(0.55, 0.45, 1.00), m=0.0, r=0.05, e=(0.5, 0.42, 1.0), es=1.5),
}


def mat(name):
    m = bpy.data.materials.get("AOTL_" + name)
    if m:
        return m
    p = PAL[name]
    m = bpy.data.materials.new("AOTL_" + name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*p["c"], 1)
    b.inputs["Metallic"].default_value = p["m"]
    b.inputs["Roughness"].default_value = p["r"]
    if "e" in p:
        b.inputs["Emission Color"].default_value = (*p["e"], 1)
        b.inputs["Emission Strength"].default_value = p["es"]
    m.diffuse_color = (*p["c"], 1)
    return m


# ---------------------------------------------------------------- geometry helpers
PARTS = []


def _obj(name, me, material):
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    me.materials.append(mat(material))
    for poly in me.polygons:
        poly.use_smooth = True
    PARTS.append(o)
    return o


def lathe(name, prof, material, seg=24, at=(0, 0, 0), rot=None, smooth=True):
    """Surface of revolution around Z. prof = [(radius, z), ...] bottom to top."""
    bm = bmesh.new()
    rings = []
    for r, z in prof:
        ring = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            ring.append(bm.verts.new((r * math.cos(a), r * math.sin(a), z)))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for i in range(seg):
            j = (i + 1) % seg
            bm.faces.new((a[i], a[j], b[j], b[i]))
    if prof[0][0] > 0:
        bm.faces.new(list(reversed(rings[0])))
    if prof[-1][0] > 0:
        bm.faces.new(rings[-1])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = _obj(name, me, material)
    if rot:
        o.rotation_euler = rot
    o.location = at
    if not smooth:
        for poly in me.polygons:
            poly.use_smooth = False
    return o


def blade(name, length, width_fn, thick_fn, material, z0=0.0, bend_fn=None, n=40, ridge=True):
    """Double-edged blade along +Z from z0: diamond section; width_fn/thick_fn of t in [0,1]."""
    bm = bmesh.new()
    st = []
    for k in range(n + 1):
        t = k / n
        z = z0 + t * length
        w = width_fn(t)
        th = thick_fn(t)
        x0 = bend_fn(t) if bend_fn else 0.0
        if k == n:
            v = bm.verts.new((x0, 0, z))
            st.append([v] * 4)
            continue
        st.append([bm.verts.new((x0 - w, 0, z)), bm.verts.new((x0, th, z)),
                   bm.verts.new((x0 + w, 0, z)), bm.verts.new((x0, -th, z))])
    for a, b in zip(st, st[1:]):
        for i in range(4):
            j = (i + 1) % 4
            q = [a[i], a[j], b[j], b[i]]
            uniq = list(dict.fromkeys(q))
            if len(uniq) >= 3:
                bm.faces.new(uniq)
    bm.faces.new(list(reversed(st[0])))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = _obj(name, me, material)
    for poly in me.polygons:
        poly.use_smooth = not ridge
    return o


def tube(name, pts, radius, material, cyclic=False, res=6, taper=None, poly=False):
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = radius
    cu.bevel_resolution = 3
    cu.resolution_u = res
    cu.use_fill_caps = True
    if poly:
        sp = cu.splines.new("POLY")
        sp.points.add(len(pts) - 1)
        for p, q in zip(sp.points, pts):
            p.co = (*q, 1)
    else:
        sp = cu.splines.new("BEZIER")
        sp.bezier_points.add(len(pts) - 1)
        for bp, q in zip(sp.bezier_points, pts):
            bp.co = q
            bp.handle_left_type = bp.handle_right_type = "AUTO"
    sp.use_cyclic_u = cyclic
    if taper:
        for i, bp in enumerate(sp.bezier_points):
            bp.radius = taper(i / max(1, len(pts) - 1))
    o = bpy.data.objects.new(name, cu)
    bpy.context.scene.collection.objects.link(o)
    cu.materials.append(mat(material))
    # to mesh (so it exports and smooth-shades like everything else)
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    bpy.data.objects.remove(o)
    m = _obj(name, me, material)
    me.materials.clear()
    me.materials.append(mat(material))
    return m


def torus(name, R, r, material, at=(0, 0, 0), rot=(0, 0, 0), seg=40, mseg=10):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=seg, minor_segments=mseg,
                                     location=at, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.data.materials.append(mat(material))
    bpy.ops.object.shade_smooth()
    PARTS.append(o)
    return o


def gem(name, size, material, at=(0, 0, 0), stretch=(1, 1, 1), sub=1, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=size, location=at, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.scale = stretch
    o.data.materials.append(mat(material))
    PARTS.append(o)
    return o


def ball(name, size, material, at=(0, 0, 0), stretch=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=size, location=at, segments=24, ring_count=14)
    o = bpy.context.active_object
    o.name = name
    o.scale = stretch
    o.data.materials.append(mat(material))
    bpy.ops.object.shade_smooth()
    PARTS.append(o)
    return o


def cone(name, r1, depth, material, at, rot, seg=8):
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r1, radius2=0, depth=depth, location=at, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.data.materials.append(mat(material))
    PARTS.append(o)
    return o


def slab(name, outline, depth, material, curve_k=0.0, at=(0, 0, 0), bevel=0.006, cuts=4, smooth=True):
    """Flat plate from a 2D outline in the XZ plane, `depth` thick along Y, optionally bowed (shields)."""
    bm = bmesh.new()
    vs = [bm.verts.new((x, 0, z)) for x, z in outline]
    f = bm.faces.new(vs)
    bmesh.ops.triangulate(bm, faces=[f])
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    ext = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:])
    for v in [e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)]:
        v.co.y += depth
    for v in bm.verts:
        v.co.y += curve_k * (v.co.x ** 2)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = _obj(name, me, material)
    o.location = at
    if not smooth:
        for poly in me.polygons:
            poly.use_smooth = False
    if bevel:
        md = o.modifiers.new("bev", "BEVEL")
        md.width = bevel
        md.segments = 2
        md.limit_method = "ANGLE"
    return o


def outline_pts(fn, n=96):
    return [fn(i / n) for i in range(n)]


def heater(w, h):
    """Heater shield outline (XZ): flat top at +0.4h, straight sides to the shoulder, curving to a point at -0.6h."""
    top, sh = 0.4 * h, 0.05 * h
    right = [(w, top)]
    for i in range(1, 21):
        t = i / 20
        right.append((w * math.cos(t * math.pi / 2) ** 0.9, sh - (sh + 0.6 * h) * math.sin(t * math.pi / 2) ** 1.3))
    left = [(-x, z) for x, z in reversed(right[:-1])]
    pts = right + left
    pts.append((-w, top))
    for i in range(1, 10):
        pts.append((-w + 2 * w * i / 10, top + 0.015 * math.sin(math.pi * i / 10)))
    return list(reversed(pts))


def crescent(R, r, d, rot=0.0, cx=0.0, cz=0.0, n=24):
    """Crescent (XZ): outer circle R at origin minus inner circle r at (d, 0); horns point toward +X before `rot`."""
    x = (R * R - r * r + d * d) / (2 * d)
    y = math.sqrt(max(1e-9, R * R - x * x))
    a = math.atan2(y, x)
    b = math.atan2(y, x - d)
    pts = [(R * math.cos(a + (2 * math.pi - 2 * a) * i / n), R * math.sin(a + (2 * math.pi - 2 * a) * i / n)) for i in range(n + 1)]
    pts += [(d + r * math.cos(2 * math.pi - b - (2 * math.pi - 2 * b) * i / n), r * math.sin(2 * math.pi - b - (2 * math.pi - 2 * b) * i / n))
            for i in range(1, n)]
    c, s_ = math.cos(rot), math.sin(rot)
    return [(cx + px * c - pz * s_, cz + px * s_ + pz * c) for px, pz in pts]


def ellipse(rx, rz, n=64, cz=0.0):
    return [(rx * math.cos(2 * math.pi * i / n), cz + rz * math.sin(2 * math.pi * i / n)) for i in range(n)]


def front(pts2d, y, k=0.0):
    """2D (x,z) points onto a bowed shield front at depth y (negative = toward viewer)."""
    return [(x, y + k * x * x, z) for x, z in pts2d]


# ---------------------------------------------------------------- shared grips
def grip(prefix, length, r, wrap, cap, z0=None, bands=0):
    z0 = -length / 2 if z0 is None else z0
    lathe(prefix + "_Grip", [(r * 0.92, z0), (r, z0 + 0.01), (r * 1.06, z0 + length * 0.5), (r, z0 + length - 0.01),
                             (r * 0.92, z0 + length)], wrap, seg=16)
    for i in range(bands):
        z = z0 + length * (i + 0.5) / bands
        torus(prefix + "_Band%d" % i, r * 1.05, r * 0.16, cap, at=(0, 0, z), seg=20, mseg=6)


# ================================================================ KNIGHT SWORD (one-handed longsword ~1.0 m)
def sword(theme):
    P = "WEAPON"
    if theme == "crown":      # Regent's Oath
        grip(P, 0.17, 0.016, "royalleather", "gold", bands=4)
        lathe(P + "_Pommel", [(0.0, -0.125), (0.022, -0.118), (0.03, -0.104), (0.022, -0.09), (0.012, -0.085)], "gold")
        gem(P + "_PommelGem", 0.012, "blue_gem", at=(0, -0.031, -0.104), stretch=(1, 0.5, 1))
        tube(P + "_Guard", [(-0.13, 0, 0.105), (-0.07, 0, 0.092), (0, 0, 0.092), (0.07, 0, 0.092), (0.13, 0, 0.105)], 0.011, "gold")
        for s in (-1, 1):
            gem(P + "_GuardTip%d" % s, 0.016, "gold", at=(0.135 * s, 0, 0.112), sub=2)
        lathe(P + "_Ricasso", [(0.02, 0.088), (0.026, 0.1), (0.018, 0.112)], "gold", seg=4, rot=(0, 0, math.pi / 4))
        blade(P + "_Blade", 0.78, lambda t: 0.024 * (1 - 0.25 * t) if t < 0.86 else 0.024 * 0.785 * (1 - (t - 0.86) / 0.14) ** 0.8,
              lambda t: 0.006 * (1 - 0.5 * t), "steel", z0=0.11)
        blade(P + "_Fuller", 0.5, lambda t: 0.005 * (1 - t ** 4), lambda t: 0.0064, "darksteel", z0=0.13, n=12)
    elif theme == "aurel":    # Concordblade (Golden Age relic)
        grip(P, 0.17, 0.016, "ivory", "gold", bands=2)
        torus(P + "_AnchorRing", 0.036, 0.007, "gold", at=(0, 0, -0.13), rot=(math.pi / 2, 0, 0))
        gem(P + "_AnchorCore", 0.016, "sapphire", at=(0, 0, -0.13), sub=2)
        for s in (-1, 1):
            tube(P + "_Wing%d" % s, [(0, 0, 0.09), (0.06 * s, 0, 0.095), (0.115 * s, 0, 0.13), (0.13 * s, 0, 0.18)], 0.01, "gold",
                 taper=lambda t: 1.2 - 0.8 * t)
        gem(P + "_GuardGem", 0.024, "sapphire", at=(0, 0, 0.105), stretch=(1, 0.55, 1.3), sub=2)
        blade(P + "_Blade", 0.78, lambda t: 0.03 * (1 + 0.25 * math.sin(math.pi * min(t / 0.8, 1))) * (1 if t < 0.8 else (1 - (t - 0.8) / 0.2) ** 0.7),
              lambda t: 0.006 * (1 - 0.5 * t), "ivory", z0=0.11)
        blade(P + "_Edge", 0.78, lambda t: 0.032 * (1 + 0.25 * math.sin(math.pi * min(t / 0.8, 1))) * (1 if t < 0.8 else (1 - (t - 0.8) / 0.2) ** 0.7),
              lambda t: 0.0035, "gold", z0=0.108)
        blade(P + "_Glass", 0.6, lambda t: 0.006 * (1 - t ** 3), lambda t: 0.0068, "sapphire", z0=0.14, n=12)
    else:                     # Meridian Edge (Veyr)
        grip(P, 0.17, 0.015, "indigo", "bronze", bands=3)
        torus(P + "_ArmA", 0.03, 0.004, "bronze", at=(0, 0, -0.12), rot=(math.pi / 2, 0, 0))
        torus(P + "_ArmB", 0.03, 0.004, "bronze", at=(0, 0, -0.12), rot=(math.pi / 2, 0, math.pi / 2))
        ball(P + "_ArmCore", 0.014, "lunar", at=(0, 0, -0.12))
        torus(P + "_GuardRing", 0.06, 0.007, "bronze", at=(0, 0, 0.12), rot=(math.pi / 2, 0, 0))
        tube(P + "_Guard", [(-0.1, 0, 0.12), (0.1, 0, 0.12)], 0.008, "silver", poly=True)
        for s in (-1, 1):
            gem(P + "_GuardEnd%d" % s, 0.012, "lunar", at=(0.105 * s, 0, 0.12), sub=2)
        blade(P + "_Blade", 0.82, lambda t: 0.02 * (1 - 0.5 * t) if t < 0.9 else 0.01 * (1 - (t - 0.9) / 0.1),
              lambda t: 0.006 * (1 - 0.4 * t), "silver", z0=0.12)
        for i in range(4):
            torus(P + "_Rune%d" % i, 0.012 - i * 0.0015, 0.0018, "lunar", at=(0, 0, 0.22 + i * 0.11), rot=(math.pi / 2, 0, 0), seg=16, mseg=4)


# ================================================================ KNIGHT SHIELD (~0.75 m)
def knight_shield(theme):
    P = "SHIELD"
    k = 0.35
    if theme == "crown":      # Guard heater: blue field, gold rim, crown
        o = heater(0.28, 0.74)
        slab(P + "_Front", o, 0.035, "royal", curve_k=k)
        tube(P + "_Rim", front(o, -0.002, k), 0.012, "gold", cyclic=True, poly=True)
        crown = [(-0.11, 0.02), (-0.11, 0.14), (-0.055, 0.08), (0.0, 0.17), (0.055, 0.08), (0.11, 0.14), (0.11, 0.02), (-0.11, 0.02)]
        tube(P + "_Crown", front(crown, -0.008, k), 0.008, "gold", poly=True)
        for x, z in [(-0.11, 0.15), (0, 0.185), (0.11, 0.15)]:
            gem(P + "_CrownGem", 0.012, "gold", at=(x, -0.012 + k * x * x, z), sub=2)
        tube(P + "_Chief", front([(-0.27, 0.23), (0.27, 0.23)], -0.004, k), 0.008, "gold", poly=True)
        tube(P + "_Pale", front([(0, -0.02), (0, -0.33)], -0.005, k), 0.007, "gold", poly=True)
        gem(P + "_Boss", 0.032, "gold", at=(0, -0.03, -0.12), stretch=(1, 0.6, 1), sub=2)
        gem(P + "_BossGem", 0.016, "blue_gem", at=(0, -0.05, -0.12), sub=2)
        for x, z in [(-0.2, 0.27), (0.2, 0.27), (-0.15, -0.1), (0.15, -0.1)]:
            gem(P + "_Stud", 0.012, "gold", at=(x, -0.004 + k * x * x, z), sub=1)
    elif theme == "aurel":    # Concord ward: ivory kite with sapphire sunburst
        o = ellipse(0.27, 0.36, 80, cz=0.0)
        o = [(x * (1 - 0.35 * max(0, -z / 0.36) ** 2), z if z > 0 else z * 1.15) for x, z in o]
        slab(P + "_Front", o, 0.035, "ivory", curve_k=k)
        tube(P + "_Rim", front(o, -0.002, k), 0.013, "gold", cyclic=True, poly=True)
        for i in range(12):
            a = 2 * math.pi * i / 12
            r1, r2 = 0.07, 0.2 if i % 2 == 0 else 0.15
            tube(P + "_Ray%d" % i, front([(r1 * math.cos(a), r1 * math.sin(a)), (r2 * math.cos(a), r2 * math.sin(a))], -0.006, k), 0.006, "gold",
                 poly=True)
        torus(P + "_Anchor", 0.07, 0.01, "gold", at=(0, -0.012, 0), rot=(math.pi / 2, 0, 0))
        gem(P + "_Core", 0.05, "sapphire", at=(0, -0.02, 0), stretch=(1, 0.5, 1), sub=2)
    else:                     # Epoch Sentinel ward: indigo oval, silver rim, orbit rings, crescent
        o = ellipse(0.24, 0.38, 80)
        slab(P + "_Front", o, 0.035, "indigo", curve_k=k)
        tube(P + "_Rim", front(o, -0.002, k), 0.012, "silver", cyclic=True, poly=True)
        for i, (rx, rz) in enumerate(((0.19, 0.31), (0.13, 0.21))):
            tube(P + "_Orbit%d" % i, front(ellipse(rx, rz, 48), -0.004, k), 0.005, "bronze", cyclic=True, poly=True)
        slab(P + "_Moon", crescent(0.1, 0.08, 0.05, rot=math.radians(30)), 0.012, "silver", at=(0, -0.035, 0.0), bevel=0.003, cuts=0, smooth=False)
        gem(P + "_Star", 0.02, "lunar", at=(0.09, -0.03, 0.2), sub=1)


# ================================================================ MAGE STAFF (~1.75 m, grip at origin)
def staff(theme):
    P = "MAGE_Staff"
    lo, hi = -0.62, 1.05
    if theme == "crown":      # Court Magister's staff: walnut, gold ferrules, crown claws cradling a sapphire
        lathe(P + "_Shaft", [(0.014, lo), (0.019, lo + 0.04), (0.02, 0.4), (0.022, hi)], "walnut", seg=12)
        cone(P + "_Ferrule", 0.016, 0.06, "gold", at=(0, 0, lo - 0.02), rot=(math.pi, 0, 0))
        for z in (-0.1, 0.12, 0.6):
            torus(P + "_Band", 0.019, 0.004, "gold", at=(0, 0, z), seg=20, mseg=6)
        lathe(P + "_Collar", [(0.019, hi - 0.02), (0.03, hi + 0.01), (0.024, hi + 0.04)], "gold")
        for i in range(4):
            a = math.pi / 2 * i + math.pi / 4
            c, s = math.cos(a), math.sin(a)
            tube(P + "_Claw%d" % i, [(0.02 * c, 0.02 * s, hi + 0.03), (0.08 * c, 0.08 * s, hi + 0.08), (0.07 * c, 0.07 * s, hi + 0.17),
                                     (0.02 * c, 0.02 * s, hi + 0.23)], 0.008, "gold", taper=lambda t: 1 - 0.6 * t)
        gem(P + "_Orb", 0.062, "sapphire", at=(0, 0, hi + 0.13), sub=2)
        tube(P + "_CrownTop", [(0.025 * math.cos(a), 0.025 * math.sin(a), hi + 0.23) for a in [2 * math.pi * i / 8 for i in range(8)]], 0.004, "gold",
             cyclic=True)
    elif theme == "aurel":    # Anchor Staff (Golden Age): ivory shaft, gold anchor rings, floating crystal
        lathe(P + "_Shaft", [(0.014, lo), (0.019, lo + 0.04), (0.019, hi - 0.05), (0.025, hi)], "ivory", seg=12)
        cone(P + "_Ferrule", 0.016, 0.07, "gold", at=(0, 0, lo - 0.03), rot=(math.pi, 0, 0))
        for z in (-0.12, 0.12, 0.45, 0.8):
            torus(P + "_Band", 0.018, 0.005, "gold", at=(0, 0, z), seg=20, mseg=6)
        lathe(P + "_Cup", [(0.022, hi), (0.04, hi + 0.03), (0.03, hi + 0.05)], "gold")
        torus(P + "_RingOuter", 0.16, 0.013, "gold", at=(0, 0, hi + 0.2), rot=(math.pi / 2, 0, 0))
        torus(P + "_RingInner", 0.115, 0.009, "gold", at=(0, 0, hi + 0.2), rot=(math.pi / 2, 0, math.pi / 2))
        gem(P + "_Crystal", 0.07, "sapphire", at=(0, 0, hi + 0.2), stretch=(0.7, 0.7, 1.6), sub=1)
        for s in (-1, 1):
            gem(P + "_Shard", 0.024, "sapphire", at=(0.16 * s, 0, hi + 0.2), stretch=(0.6, 0.6, 1.4), sub=1)
    else:                     # Astrolabe Staff (Veyr): silver shaft, bronze crescent and armillary sphere
        lathe(P + "_Shaft", [(0.013, lo), (0.018, lo + 0.04), (0.018, hi)], "indigo", seg=12)
        for z in (-0.1, 0.1, 0.5, hi - 0.02):
            torus(P + "_Band", 0.017, 0.005, "silver", at=(0, 0, z), seg=20, mseg=6)
        cone(P + "_Ferrule", 0.015, 0.07, "silver", at=(0, 0, lo - 0.03), rot=(math.pi, 0, 0))
        slab(P + "_Crescent", crescent(0.2, 0.165, 0.09, rot=math.pi / 2, cz=hi + 0.2), 0.016, "bronze", at=(0, 0.008, 0), bevel=0.003, cuts=0, smooth=False)
        for i, rot in enumerate([(math.pi / 2, 0, 0), (math.pi / 2, 0, math.pi / 2), (0, 0, 0)]):
            torus(P + "_Arm%d" % i, 0.085, 0.006, "silver", at=(0, 0, hi + 0.2), rot=rot, seg=32, mseg=6)
        ball(P + "_Core", 0.045, "lunar", at=(0, 0, hi + 0.2))


# ================================================================ ROGUE DAGGER (~0.38 m)
def dagger(theme):
    P = "WEAPON_Dagger"
    if theme == "crown":      # Guard parrying dagger
        grip(P, 0.1, 0.012, "royalleather", "gold", bands=2)
        gem(P + "_Pommel", 0.018, "gold", at=(0, 0, -0.06), sub=2)
        tube(P + "_Guard", [(-0.05, 0, 0.06), (-0.02, 0, 0.052), (0.02, 0, 0.052), (0.05, 0, 0.06)], 0.006, "gold")
        blade(P + "_Blade", 0.22, lambda t: 0.017 * (1 - 0.3 * t) if t < 0.8 else 0.017 * 0.76 * (1 - (t - 0.8) / 0.2),
              lambda t: 0.004, "steel", z0=0.055)
    elif theme == "aurel":    # Concord kris: curved gold-edged ivory blade with sapphire inlay
        grip(P, 0.1, 0.012, "ivory", "gold", bands=1)
        torus(P + "_Ring", 0.018, 0.004, "gold", at=(0, 0, -0.065), rot=(math.pi / 2, 0, 0))
        gem(P + "_RingGem", 0.008, "sapphire", at=(0, 0, -0.065), sub=2)
        tube(P + "_Guard", [(-0.035, 0, 0.07), (-0.015, 0, 0.055), (0.015, 0, 0.055), (0.035, 0, 0.07)], 0.006, "gold")
        bend = lambda t: 0.03 * t * t
        blade(P + "_Blade", 0.23, lambda t: 0.018 * (1 - t) ** 0.6, lambda t: 0.0045, "ivory", z0=0.06, bend_fn=bend)
        blade(P + "_Edge", 0.23, lambda t: 0.02 * (1 - t) ** 0.6, lambda t: 0.0025, "gold", z0=0.058, bend_fn=bend)
        blade(P + "_Glass", 0.15, lambda t: 0.004 * (1 - t), lambda t: 0.005, "sapphire", z0=0.07, bend_fn=lambda t: 0.03 * (t * 0.65) ** 2, n=10)
    else:                     # Veyr stiletto
        grip(P, 0.1, 0.011, "indigo", "bronze", bands=3)
        ball(P + "_Pommel", 0.013, "lunar", at=(0, 0, -0.062))
        torus(P + "_GuardRing", 0.028, 0.004, "bronze", at=(0, 0, 0.06), rot=(math.pi / 2, 0, 0))
        blade(P + "_Blade", 0.25, lambda t: 0.01 * (1 - t), lambda t: 0.005 * (1 - 0.5 * t), "silver", z0=0.055)


# ================================================================ CLERIC MACE (~0.7 m)
def mace(theme):
    P = "WEAPON_Mace"
    grip_mat, cap = {"crown": ("royalleather", "gold"), "aurel": ("ivory", "gold"), "veyr": ("indigo", "silver")}[theme]
    grip(P, 0.16, 0.016, grip_mat, cap, bands=3)
    shaft_mat = {"crown": "darksteel", "aurel": "gold", "veyr": "silver"}[theme]
    lathe(P + "_Shaft", [(0.014, 0.08), (0.013, 0.42), (0.02, 0.44)], shaft_mat, seg=12)
    lathe(P + "_Pommel", [(0.0, -0.13), (0.022, -0.115), (0.02, -0.09), (0.016, -0.08)], cap)
    hz = 0.5
    if theme == "crown":      # Guard flanged mace
        lathe(P + "_Core", [(0.02, hz - 0.08), (0.035, hz - 0.05), (0.035, hz + 0.06), (0.012, hz + 0.1)], "darksteel")
        for i in range(7):
            a = 2 * math.pi * i / 7
            fl = [(0.0, hz - 0.07), (0.06, hz - 0.03), (0.075, hz + 0.02), (0.05, hz + 0.07), (0.0, hz + 0.09)]
            o = slab(P + "_Flange%d" % i, fl, 0.008, "steel", bevel=0.002, cuts=1)
            o.location = (0, 0, 0)
            o.rotation_euler = (0, 0, a)
        torus(P + "_Collar", 0.024, 0.008, "gold", at=(0, 0, hz - 0.075), seg=24, mseg=8)
        gem(P + "_Top", 0.02, "blue_gem", at=(0, 0, hz + 0.1), sub=2)
    elif theme == "aurel":    # Dawnfall sun-mace: gold sunburst around an amber heart
        ball(P + "_Heart", 0.05, "amber", at=(0, 0, hz))
        torus(P + "_Halo", 0.07, 0.008, "gold", at=(0, 0, hz), rot=(math.pi / 2, 0, 0))
        for i in range(10):
            a = 2 * math.pi * i / 10
            d = Vector((math.cos(a), 0, math.sin(a)))
            ln = 0.06 if i % 2 else 0.09
            o = cone(P + "_Ray%d" % i, 0.014, ln, "gold", at=Vector((0, 0, hz)) + d * (0.075 + ln / 2), rot=(0, 0, 0), seg=6)
            o.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
        lathe(P + "_Cup", [(0.02, hz - 0.09), (0.03, hz - 0.07), (0.02, hz - 0.055)], "gold")
    else:                     # Veyr gyroscope mace: silver orb in bronze gimbals with a lunar core
        ball(P + "_Orb", 0.045, "silver", at=(0, 0, hz))
        for i, rot in enumerate([(math.pi / 2, 0, 0), (math.pi / 2, 0, math.pi / 2), (0, 0, 0)]):
            torus(P + "_Gimbal%d" % i, 0.07, 0.008, "bronze", at=(0, 0, hz), rot=rot, seg=36, mseg=8)
        for v in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1)]:
            gem(P + "_Stud", 0.014, "lunar", at=Vector((0, 0, hz)) + Vector(v) * 0.075, sub=1)


# ================================================================ CLERIC SHIELD (~0.6 m round)
def cleric_shield(theme):
    P = "SHIELD"
    k = 0.45
    if theme == "crown":      # Crownsfall chapel heater: blue, gold sunburst
        o = heater(0.25, 0.66)
        slab(P + "_Front", o, 0.03, "royal", curve_k=k)
        tube(P + "_Rim", front(o, -0.002, k), 0.011, "gold", cyclic=True, poly=True)
        for i in range(16):
            a = 2 * math.pi * i / 16
            r2 = 0.16 if i % 2 == 0 else 0.11
            tube(P + "_Ray%d" % i, front([(0.05 * math.cos(a), 0.04 + 0.05 * math.sin(a)), (r2 * math.cos(a), 0.04 + r2 * math.sin(a))], -0.006, k),
                 0.006, "gold", poly=True)
        gem(P + "_Sun", 0.045, "gold", at=(0, -0.02, 0.04), stretch=(1, 0.5, 1), sub=2)
    elif theme == "aurel":    # Dawn disc: ivory, gold rays, amber heart
        o = ellipse(0.3, 0.3, 80)
        slab(P + "_Front", o, 0.03, "ivory", curve_k=k * 0.6)
        tube(P + "_Rim", front(o, -0.002, k * 0.6), 0.014, "gold", cyclic=True, poly=True)
        for i in range(24):
            a = 2 * math.pi * i / 24
            r2 = 0.26 if i % 2 == 0 else 0.19
            tube(P + "_Ray%d" % i, front([(0.07 * math.cos(a), 0.07 * math.sin(a)), (r2 * math.cos(a), r2 * math.sin(a))], -0.006, k * 0.6),
                 0.005, "gold", poly=True)
        torus(P + "_Halo", 0.07, 0.01, "gold", at=(0, -0.012, 0), rot=(math.pi / 2, 0, 0))
        gem(P + "_Heart", 0.055, "amber", at=(0, -0.02, 0), stretch=(1, 0.5, 1), sub=2)
    else:                     # Keeper's ward: round indigo, silver crescent and stars
        o = ellipse(0.29, 0.29, 80)
        slab(P + "_Front", o, 0.03, "indigo", curve_k=k * 0.6)
        tube(P + "_Rim", front(o, -0.002, k * 0.6), 0.013, "silver", cyclic=True, poly=True)
        tube(P + "_Inner", front(ellipse(0.24, 0.24, 64), -0.004, k * 0.6), 0.005, "bronze", cyclic=True, poly=True)
        slab(P + "_Moon", crescent(0.14, 0.11, 0.07, rot=math.radians(25)), 0.012, "silver", at=(0, -0.045, 0), bevel=0.003, cuts=0, smooth=False)
        for x, z, s in [(0.12, 0.12, 0.022), (0.17, -0.05, 0.014), (0.05, 0.19, 0.012)]:
            gem(P + "_Star", s, "lunar", at=(x, -0.035, z), sub=1)


WEAPONS = {
    "knight_sword": sword, "knight_shield": knight_shield, "mage_staff": staff,
    "rogue_dagger": dagger, "cleric_mace": mace, "cleric_shield": cleric_shield,
}
THEMES = ["crown", "aurel", "veyr"]


# ---------------------------------------------------------------- scene / render / export
def reset():
    PARTS.clear()
    bpy.ops.wm.read_factory_settings(use_empty=True)


def build(wid, theme):
    reset()
    WEAPONS[wid](theme)
    root = bpy.data.objects.new("%s_%s" % (wid, theme), None)
    bpy.context.scene.collection.objects.link(root)
    for o in PARTS:
        o.parent = root
    return root


def bbox(objs):
    lo = Vector((1e9, 1e9, 1e9))
    hi = -lo
    for o in objs:
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            lo = Vector(map(min, lo, w))
            hi = Vector(map(max, hi, w))
    return lo, hi


def render(root, path, size=640, shield=False):
    sc = bpy.context.scene
    bpy.context.view_layer.update()
    # view: shields face -Y (front), weapons turned 3/4 and tilted
    root.rotation_euler = (0, 0, math.radians(-25)) if shield else (math.radians(-12), math.radians(-35), math.radians(30))
    bpy.context.view_layer.update()
    lo, hi = bbox(PARTS)
    c = (lo + hi) / 2
    ext = max(hi.x - lo.x, hi.z - lo.z) * 1.12
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = ext
    cam.location = c + Vector((0, -5, 0))
    cam.rotation_euler = (math.pi / 2, 0, 0)
    sc.camera = cam
    for name, rot, e in [("key", (math.radians(50), math.radians(-30), math.radians(-35)), 4.0),
                         ("fill", (math.radians(70), math.radians(40), math.radians(40)), 1.4),
                         ("rim", (math.radians(-60), 0, math.radians(180)), 3.0)]:
        lt = bpy.data.objects.new(name, bpy.data.lights.new(name, "SUN"))
        lt.data.energy = e
        lt.data.color = (1.0, 0.95, 0.86) if name != "rim" else (0.75, 0.82, 1.0)
        lt.rotation_euler = rot
        sc.collection.objects.link(lt)
    w = bpy.data.worlds.new("w")
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.6, 0.56, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.8
    sc.world = w
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 48
    sc.cycles.use_denoising = True
    try:
        sc.cycles.denoiser = "OPENIMAGEDENOISE"
    except Exception:
        pass
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x = size
    sc.render.resolution_y = size
    sc.render.filepath = path
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    bpy.ops.render.render(write_still=True)


def export(root, path):
    for o in bpy.data.objects:
        o.select_set(o == root or o.parent == root)
    root.rotation_euler = (0, 0, 0)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True)


if __name__ == "__main__":
    args = sys.argv[1:]
    mode = args[0]
    out = args[1]
    only = args[2:] or [f"{w}:{t}" for w in WEAPONS for t in THEMES]
    for spec in only:
        wid, theme = spec.split(":")
        root = build(wid, theme)
        if mode == "--preview":
            render(root, f"{out}/{wid}_{theme}.png", shield="shield" in wid)
        else:
            export(root, f"{out}/{wid}_{theme}.glb")
        print("ok", wid, theme, len(PARTS), "parts", flush=True)
