"""Swap a hero's placeholder weapons for the owner-approved Tripo weapon models (free; no generation).

python swap_hero_weapons.py -- <hero> <armed source .blend> <out .glb> <out .blend>
hero: knight | mage | rogue | cleric

Each placeholder (already rigidly skinned to a hand / forearm / grip bone in the armed source .blend, and already
proven against every clip) defines where the new weapon goes:
  long weapons: the placeholder's principal axis (pointing away from the palm) and its second axis (blade width)
                give the orientation; the point on that axis nearest the palm is the grip. The new model's grip
                (a measured fraction of its length, see WEAPONS) lands there, scaled to its target length.
  shields:      NOT copied from the placeholder (it faced straight ahead at the hip and lay flat in the guard): strapped
                to the outer face of the left forearm, face out along the bone's -X, forearm across the back at
                SHIELD_DIAG, and skinned to the forearm bone.
The new mesh is skinned 100% to the placeholder's bone, takes over its name(s) so combat (the knight's
WEAPON_Crossguard / WEAPON_Tip blade segment), item tints (WEAPON_ / SHIELD_ / MAGE_Staff prefixes) and tests keep
working, and the placeholder is removed. Tripo models: +Z is the tip / head, +X the shield face.
"""
import bpy, sys, os, math
from mathutils import Vector, Matrix

SHIELD_DIAG = math.radians(45)   # forearm angle across the shield's back (0 = straight across, 90 = along the shield)
SHIELD_ALONG = 0.55              # strap point, fraction of the way elbow -> wrist
SHIELD_GAP = 0.075               # forearm (bracer) radius + strap, metres

HERE = os.path.dirname(os.path.abspath(__file__))
MODELS = os.path.normpath(os.path.join(HERE, "..", "..", "models", "weapons"))

# kind, model, target length (m: long weapons along the axis, shields along "up"), grip fraction from the bottom
WEAPONS = {
    "knight": [("long", "a1_relic_longsword.glb", 1.05, 0.125, ["WEAPON_Blade", "WEAPON_Crossguard", "WEAPON_Handle", "WEAPON_Tip"],
                {"WEAPON_Handle": (0.0, 0.175), "WEAPON_Crossguard": (0.175, 0.29), "WEAPON_Blade": (0.29, 0.9), "WEAPON_Tip": (0.9, 1.01)}),
               ("shield", "a2_relic_knight_shield.glb", 0.76, None, ["SHIELD_Shell", "SHIELD_Border", "SHIELD_Boss", "SHIELD_Front"], {"SHIELD_Shell": None})],
    "mage":   [("long", "c3_echo_staff.glb", 1.70, 0.42, ["MAGE_Staff"], {"MAGE_Staff": None})],
    "rogue":  [("long", "b4_rift_dagger.glb", 0.59, 0.20, ["WEAPON_DaggerR"], {"WEAPON_DaggerR": None}),
               ("long", "b4_rift_dagger.glb", 0.59, 0.20, ["WEAPON_DaggerL"], {"WEAPON_DaggerL": None})],
    "cleric": [("long", "a5_relic_mace.glb", 0.80, 0.22, ["WEAPON_Mace"], {"WEAPON_Mace": None}),
               ("shield", "a6_relic_sun_shield.glb", 0.58, None, ["SHIELD_Sun"], {"SHIELD_Sun": None})],
}


def pca(points):
    n = len(points)
    c = sum(points, Vector()) / n
    m = Matrix(((0.0,) * 3,) * 3)
    for p in points:
        d = p - c
        for i in range(3):
            for j in range(3):
                m[i][j] += d[i] * d[j]
    # power iteration with deflation (3x3, symmetric)
    axes, vals = [], []
    mm = m.copy()
    for _ in range(3):
        v = Vector((0.577, 0.577, 0.577)) if not axes else Vector((0.3, -0.8, 0.5))
        for a in axes:
            v -= a * v.dot(a)
        for _ in range(200):
            w = mm @ v
            for a in axes:
                w -= a * w.dot(a)
            if w.length < 1e-12:
                break
            v = w.normalized()
        lam = v.dot(mm @ v)
        axes.append(v.normalized()); vals.append(lam)
    return c, axes, vals          # largest variance first


def world_verts(o):
    return [o.matrix_world @ v.co for v in o.data.vertices]


argv = sys.argv[sys.argv.index("--") + 1:]
hero_name, src, out_glb, out_blend = argv[:4]
bpy.ops.wm.open_mainfile(filepath=src)
hero = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
for stray in [o for o in bpy.data.objects if o.name.startswith("Icosphere")]:
    bpy.data.objects.remove(stray, do_unlink=True)
bpy.context.view_layer.update()

for kind, model, target, grip_f, old_names, parts in WEAPONS[hero_name]:
    olds = [bpy.data.objects[n] for n in old_names if n in bpy.data.objects]
    assert olds, (hero_name, old_names)
    group = olds[0].vertex_groups[0].name
    pts = [p for o in olds for p in world_verts(o)]
    c, (a0, a1, a2), _ = pca(pts)
    bone = hero.data.bones[group] if group in hero.data.bones else None
    hand_name = group if group.endswith("Hand") else ("RightHand" if "Right" in group or group.startswith("MAGE") else "LeftHand")
    hand = hero.matrix_world @ hero.data.bones[hand_name].head_local
    fore = hero.matrix_world @ hero.data.bones[hand_name.replace("Hand", "ForeArm")].head_local
    palm = hand + (hand - fore).normalized() * 0.07

    # new model in its own frame (Z-up, +Z = tip/head)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, model))
    new = [o for o in bpy.data.objects if o not in before]
    nm = [o for o in new if o.type == 'MESH'][0]
    nm.data = nm.data.copy()
    nm.data.transform(nm.matrix_world)
    nm.matrix_world = Matrix.Identity(4)
    nv = [v.co.copy() for v in nm.data.vertices]
    z0 = min(v.z for v in nv); z1 = max(v.z for v in nv); L = z1 - z0
    s = target / L

    if kind == "long":
        # the tip / head end reaches farther from the grip than the pommel end
        g0 = c + a0 * (palm - c).dot(a0)
        ext_pos = max((p - g0).dot(a0) for p in pts); ext_neg = max(-(p - g0).dot(a0) for p in pts)
        axis = a0 if ext_pos >= ext_neg else -a0
        width = a1 - axis * a1.dot(axis)
        width.normalize()
        xo = width.cross(axis)
        rot = Matrix((xo, width, axis)).transposed()          # columns: new X, Y, Z -> world
        grip_old = c + axis * (palm - c).dot(axis)
        zg = z0 + grip_f * L
        sl = [v for v in nv if abs(v.z - zg) < 0.02 * L] or nv
        grip_new = Vector((sum(v.x for v in sl) / len(sl), sum(v.y for v in sl) / len(sl), zg))
        place = Matrix.Translation(grip_old) @ rot.to_4x4() @ Matrix.Scale(s, 4) @ Matrix.Translation(-grip_new)
    else:
        # Strapped to the outer face of the left forearm like a real heater shield (owner 12-04: the placeholder's
        # placement faced straight ahead at the hip and lay flat in the guard). Meshy forearm bone frame: Y runs
        # elbow -> wrist, -X is the outer (back-of-forearm) side, Z the thumb side. The face looks out along -X; the
        # forearm crosses the back diagonally (SHIELD_DIAG), so the shield stands upright and faces forward in the
        # guard and faces out from his side with the arm lowered.
        group = hand_name.replace("Hand", "ForeArm")
        fb = hero.data.bones[group]
        fm = hero.matrix_world @ fb.matrix_local
        bx, by, bz = [(fm.to_3x3() @ Vector(v)).normalized() for v in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
        normal = -bx
        up = (bz * math.cos(SHIELD_DIAG) - by * math.sin(SHIELD_DIAG)).normalized()
        yo = up.cross(normal)
        rot = Matrix((normal, yo, up)).transposed()
        cn = Vector((sum(v.x for v in nv) / len(nv), sum(v.y for v in nv) / len(nv), (z0 + z1) * 0.5))
        back_new = min((v.x - cn.x) for v in nv) * s
        elbow = hero.matrix_world @ fb.head_local
        strap = elbow + (hand - elbow) * SHIELD_ALONG + normal * SHIELD_GAP
        place = Matrix.Translation(strap - normal * back_new) @ rot.to_4x4() @ Matrix.Scale(s, 4) @ Matrix.Translation(-cn)

    # split by height fraction (knight sword keeps hilt / tip meshes for the blade hit segment)
    made = []
    for pname, span in parts.items():
        o = nm.copy(); o.data = nm.data.copy(); bpy.context.scene.collection.objects.link(o)
        if span is not None:
            lo, hi = z0 + span[0] * L, z0 + span[1] * L
            import bmesh
            bm = bmesh.new(); bm.from_mesh(o.data)
            kill = [f for f in bm.faces if not (lo <= f.calc_center_median().z < hi)]
            bmesh.ops.delete(bm, geom=kill, context='FACES')
            bm.to_mesh(o.data); bm.free()
        o.data.transform(place)
        made.append((pname, o))
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    for o in olds:
        bpy.data.objects.remove(o, do_unlink=True)
    for pname, o in made:
        o.name = pname; o.data.name = pname
        o.parent = hero
        o.matrix_parent_inverse = hero.matrix_world.inverted()
        o.vertex_groups.clear()
        g = o.vertex_groups.new(name=group)
        g.add(list(range(len(o.data.vertices))), 1.0, 'REPLACE')
        m = o.modifiers.new("Armature", 'ARMATURE'); m.object = hero
        print("swapped %-18s <- %s  bone %s  faces %d" % (pname, model, group, len(o.data.polygons)))

def to_png(img, tmpdir):
    """Re-pack a weapon texture as lossless PNG (Tripo embeds JPEG colour / ORM maps; AOTL art is lossless)."""
    path = os.path.join(tmpdir, bpy.path.clean_name(img.name) + ".png")
    img.filepath_raw = path; img.file_format = 'PNG'; img.save()
    img.unpack(method='REMOVE') if img.packed_file else None
    img.filepath = path; img.source = 'FILE'; img.reload(); img.pack()


import tempfile
_tmp = tempfile.mkdtemp(prefix="aotl_wpn_")
for img in bpy.data.images:
    if img.name.lower().startswith(("color_", "orm_", "normalgl_")):
        to_png(img, _tmp)
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.context.view_layer.objects:
    if o == hero or o.parent == hero:
        o.select_set(True)
bpy.ops.export_scene.gltf(filepath=out_glb, export_format='GLB', use_selection=True, export_apply=False,
                          export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=True)
bpy.ops.wm.save_as_mainfile(filepath=out_blend, compress=True)
print("wrote", out_glb)
