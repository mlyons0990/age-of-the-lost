import bpy
import json

body = bpy.data.objects["char1"]
rig = bpy.data.objects["Armature"]
mesh = body.data
names = {b.name for b in rig.data.bones}
unweighted = []
non_normal = []
max_influences = 0
for v in mesh.vertices:
    weights = [g.weight for g in v.groups if body.vertex_groups[g.group].name in names and g.weight > 0]
    max_influences = max(max_influences, len(weights))
    if not weights:
        unweighted.append(v.index)
    if abs(sum(weights) - 1) > .005:
        non_normal.append(v.index)
uv = mesh.uv_layers.active
uv_bounds = [min(item.uv[i] for item in uv.data) for i in (0, 1)] + [max(item.uv[i] for item in uv.data) for i in (0, 1)]
report = {
    "body_mesh": mesh.name,
    "vertices": len(mesh.vertices),
    "faces": len(mesh.polygons),
    "quad_faces": sum(len(f.vertices) == 4 for f in mesh.polygons),
    "skeleton_joints": len(names),
    "unweighted_vertices": len(unweighted),
    "weight_sum_outliers": len(non_normal),
    "max_bone_weights_per_vertex": max_influences,
    "uv_layer": uv.name,
    "uv_bounds": uv_bounds,
    "material_slots": len(body.material_slots),
    "atlas_dimensions": list(bpy.data.images["SharedHero_Neutral_Albedo"].size),
    "packed_atlas": bpy.data.images["SharedHero_Neutral_Albedo"].packed_file is not None,
    "editable_actions": sorted(a.name for a in bpy.data.actions)
}
print("SHARED_BODY_SOURCE_AUDIT " + json.dumps(report))
assert not unweighted and not non_normal and max_influences <= 4
assert min(uv_bounds) >= 0 and max(uv_bounds) <= 1
assert report["material_slots"] == 1 and report["packed_atlas"]
