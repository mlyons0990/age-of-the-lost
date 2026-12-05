"""Export just the fitted outfit body (armature + char1, no clips, no weapons) for the in-game outfit-tier swap.

python export_outfit_body.py -- <armed .blend from swap_hero_weapons.py> <out .glb>

gear_visuals.gd puts this GLB's body mesh and skin on the hero's own char1 node; the hero keeps its skeleton, clips
and weapons. The armature must be the hero's (tools/fit_tier_outfit.py), so the skin's bone order matches.
"""
import bpy, sys

argv = sys.argv[sys.argv.index("--") + 1:]
src, out = argv[:2]
bpy.ops.wm.open_mainfile(filepath=src)
arm = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
for o in list(bpy.data.objects):
    if o is arm or o.name == "char1":
        continue
    bpy.data.objects.remove(o, do_unlink=True)
if arm.animation_data:
    arm.animation_data.action = None
    for t in list(arm.animation_data.nla_tracks):
        arm.animation_data.nla_tracks.remove(t)
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
for pb in arm.pose.bones:
    pb.matrix_basis.identity()
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=False, export_skins=True,
                          export_apply=False, export_yup=True)
print("wrote", out)
