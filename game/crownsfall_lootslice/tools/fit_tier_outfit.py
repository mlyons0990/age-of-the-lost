"""Fit a new outfit-tier body (Meshy rigged GLB) onto a hero's existing skeleton (free; no generation).

python fit_tier_outfit.py -- <hero source .blend> <tier rigged .glb> <out .blend>

Step 3 (owner 12-05, "Approve all 344"): each class gets T2 Veteran and T3 Relic outfits. Every Meshy hero shares
the same 24-bone rig layout, but each auto-rig has its own rest pose. So the tier body is first posed so that every
bone matches the hero's rest bone (head, direction and roll), that pose is applied to the mesh, and the
mesh is re-skinned to the hero's armature with its own weights (same bone names). The result fits the hero's
skeleton exactly, so in game an armour change only swaps the body mesh: the clips, weapons and sockets stay.
The hero's old body is replaced in place (named char1), so tools/weapons/swap_hero_weapons.py can then curl the
new hands around the grips exactly as it does for the base outfit.
"""
import bpy, sys
from mathutils import Matrix, Vector

argv = sys.argv[sys.argv.index("--") + 1:]
src_blend, tier_glb, out_blend = argv[:3]
bpy.ops.wm.open_mainfile(filepath=src_blend)
hero = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
old_body = bpy.data.objects["char1"]
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=tier_glb)
new = [o for o in bpy.data.objects if o not in before]
tarm = [o for o in new if o.type == 'ARMATURE'][0]
tmesh = max([o for o in new if o.type == 'MESH'], key=lambda o: len(o.data.vertices))
bpy.context.view_layer.update()
print("tier mesh", tmesh.name, len(tmesh.data.vertices), "verts; bones", len(tarm.data.bones))

# pose the tier armature onto the hero's rest skeleton (world space), parents before children
missing = [b.name for b in tarm.data.bones if b.name not in hero.data.bones]
if missing:
    print("bones without a hero match (left at rest):", missing)
Hw = hero.matrix_world
Tw_inv = tarm.matrix_world.inverted()
for pb in tarm.pose.bones:
    pb.matrix_basis = Matrix.Identity(4)
bpy.context.view_layer.update()


def depth(b):
    n = 0
    while b.parent:
        b = b.parent; n += 1
    return n


for b in sorted(tarm.data.bones, key=depth):
    if b.name not in hero.data.bones:
        continue
    hb = hero.data.bones[b.name]
    target = Tw_inv @ Hw @ hb.matrix_local            # hero rest bone in tier-armature space
    # rigid: each bone moves onto the hero's (the auto-rigs agree within a few cm; Meshy bone lengths are not
    # reliable - the head bone is 3.6 cm on one rig and 12 cm on another, the hands copy the forearm length)
    loc, rot, _ = target.decompose()
    tw_s = Hw.to_scale()[0] / tarm.matrix_world.to_scale()[0]
    pb = tarm.pose.bones[b.name]
    # keep the tier bone's own length ratio along Y so the limb stretches to the hero's bone length
    pb.matrix = Matrix.LocRotScale(loc, rot, Vector((tw_s, tw_s, tw_s)))
    bpy.context.view_layer.update()

# bake that pose into the tier mesh
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active = tmesh
tmesh.select_set(True)
mod = next(m for m in tmesh.modifiers if m.type == 'ARMATURE')
mod.object = tarm
bpy.ops.object.modifier_apply(modifier=mod.name)
mw = tmesh.matrix_world.copy()
tmesh.parent = None
tmesh.matrix_world = mw
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

# re-skin to the hero: same parenting and object transform as the old body, same vertex-group names
hero_mw = old_body.matrix_world.copy()
tmesh.data.transform(hero_mw.inverted())
tmesh.parent = old_body.parent
tmesh.matrix_parent_inverse = old_body.matrix_parent_inverse.copy()
tmesh.matrix_world = hero_mw
m = tmesh.modifiers.new("Armature", 'ARMATURE')
m.object = hero
for coll in list(tmesh.users_collection):
    coll.objects.unlink(tmesh)
for coll in old_body.users_collection:
    coll.objects.link(tmesh)
old_name = old_body.name
bpy.data.objects.remove(old_body, do_unlink=True)
tmesh.name = old_name
tmesh.data.name = old_name
for o in new:
    if o.name in bpy.data.objects and o is not tmesh:
        bpy.data.objects.remove(o, do_unlink=True)
for a in list(bpy.data.actions):
    if a.users == 0:
        bpy.data.actions.remove(a)
bpy.context.view_layer.update()
bb = [tmesh.matrix_world @ Vector(c) for c in tmesh.bound_box]
print("fitted body height %.3f m" % (max(v.z for v in bb) - min(v.z for v in bb)))
bpy.ops.wm.save_as_mainfile(filepath=out_blend)
print("saved", out_blend)
