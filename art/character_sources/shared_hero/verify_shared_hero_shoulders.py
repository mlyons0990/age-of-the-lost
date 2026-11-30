"""Check the connected armholes in the saved Blender source and sample their skinning."""
import json

import bmesh
import bpy
import numpy as np

body = bpy.data.objects["char1"]
rig = bpy.data.objects["Armature"]
mesh = body.data
bm = bmesh.new()
bm.from_mesh(mesh)
layer = bm.loops.layers.uv.active

def chart(face):
    u = sum(loop[layer].uv.x for loop in face.loops) / len(face.loops)
    v = sum(loop[layer].uv.y for loop in face.loops) / len(face.loops)
    if u < 0.512:
        return "donor"
    if v > 0.52:
        return "torso"
    if v > 0.26:
        return "left" if u < 0.75 else "right"
    return "lower_body"

armholes = {"left": [], "right": []}
rings = set()
for edge in bm.edges:
    if len(edge.link_faces) != 2:
        continue
    charts = {chart(face) for face in edge.link_faces}
    for side in armholes:
        if charts == {"torso", side}:
            armholes[side].append(edge)
            rings.add(edge)
            for vertex in edge.verts:
                rings.update(vertex.link_edges)
assert all(len(edges) == 16 for edges in armholes.values()), "Both 16-edge armholes must be welded."
assert all(len(edge.link_faces) == 2 for edge in rings), "Armholes and their transition rings must be manifold."
assert all(edge.seam for edges in armholes.values() for edge in edges), "Keep the separate sleeve UV charts."
edge_indices = np.array([[v.index for v in edge.verts] for edge in rings])
bm.free()
rest = np.array([vertex.co[:] for vertex in mesh.vertices])
base_length = np.linalg.norm(rest[edge_indices[:,0]] - rest[edge_indices[:,1]], axis=1)
assert np.min(base_length) > .001, "Unexpected collapsed edge in the armhole transitions."

anim = rig.animation_data
for track in anim.nla_tracks:
    track.mute = True
report = {}
observed_motion = False
coordinates = np.zeros((len(mesh.vertices),3), dtype=np.float32)
scene = bpy.context.scene
for action in sorted(bpy.data.actions, key=lambda item: item.name):
    anim.action = action
    if getattr(action, "slots", None):
        anim.action_slot = action.slots[0]
    first, last = action.frame_range
    ratios = []
    for time in np.linspace(first, last, 13):
        tick = int(time)
        scene.frame_set(tick, subframe=float(time-tick))
        evaluated = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
        evaluated.data.vertices.foreach_get("co", coordinates.ravel())
        animated_length = np.linalg.norm(coordinates[edge_indices[:,0]] - coordinates[edge_indices[:,1]], axis=1)
        ratios.extend(animated_length / base_length)
    report[action.name] = {
        "shortest_ratio": round(float(np.min(ratios)), 3),
        "p95_stretch_ratio": round(float(np.percentile(ratios, 95)), 3),
        "maximum_ratio": round(float(np.max(ratios)), 3),
    }
    assert np.all(np.isfinite(ratios))
    assert np.min(ratios) > .05 and np.max(ratios) < 5.0, f"{action.name}: near collapse or extreme stretch"
    per_frame = np.asarray(ratios).reshape(-1, len(edge_indices))
    observed_motion |= bool(np.max(np.ptp(per_frame, axis=0)) > .05)
assert observed_motion, "Reference motion did not reach the evaluated armhole vertices."

print("SHARED_ARMHOLE_AUDIT " + json.dumps({
    "armhole_edges": {side: len(edges) for side, edges in armholes.items()},
    "evaluated_edges": len(edge_indices),
    "samples_per_clip": 13,
    "clips": report,
}))
