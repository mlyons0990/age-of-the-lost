"""Shrink a merged cast model's textures and write the game GLB (step 4).

python shrink_cast_textures.py -- <merged .blend> <out .glb> [max_px=1024]

Meshy textures are 2K; the cast is seen from the zone camera at well under 1K on screen, so every texture larger
than max_px is resampled down to it (aspect kept). Exports the armature, the mesh and every clip.
"""
import bpy, sys
argv = sys.argv[sys.argv.index("--") + 1:]
src, out = argv[:2]
mx = int(argv[2]) if len(argv) > 2 else 1024
bpy.ops.wm.open_mainfile(filepath=src)
for img in bpy.data.images:
    w, h = img.size
    if max(w, h) > mx:
        k = mx / max(w, h)
        img.scale(max(1, int(w * k)), max(1, int(h * k)))
        img.pack()
        print("resized", img.name, (w, h), "->", tuple(img.size))
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.data.objects:
    if o.type in ('ARMATURE', 'MESH'):
        o.select_set(True)
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='ACTIONS', export_force_sampling=True)
print("wrote", out, sorted(a.name for a in bpy.data.actions))
