"""Build the neutral shared hero candidate from the pinned armed Warrior GLB.

blender -b --factory-startup --python build_shared_hero.py -- donor.glb output-directory
The donor supplies the face, hands and rig. The clothing and its UVs are new.
"""
import hashlib
import json
import struct
from copy import deepcopy
import math
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Vector

DONOR_SHA256 = "8e2e2bbdb9ded63ba0c0a59559420abb303bbb8fa1fe8075789ef1a23096fcc6"
ATLAS_SIZE = 1024
# Pixel rectangles with gutters, measured from the bottom left.
CHARTS = {
    "Torso": (528, 535, 1004, 1000),
    "LeftSleeve": (528, 276, 754, 514),
    "RightSleeve": (776, 276, 1004, 514),
    "LeftLeg": (528, 16, 673, 256),
    "RightLeg": (691, 16, 836, 256),
    "LeftBoot": (856, 136, 1004, 256),
    "RightBoot": (856, 16, 1004, 116),
}
PALETTE = {
    "Torso": (0.181, 0.196, 0.222),
    "LeftSleeve": (0.160, 0.175, 0.199),
    "RightSleeve": (0.160, 0.175, 0.199),
    "LeftLeg": (0.099, 0.111, 0.129),
    "RightLeg": (0.099, 0.111, 0.129),
    "LeftBoot": (0.100, 0.072, 0.055),
    "RightBoot": (0.100, 0.072, 0.055),
}

def donor_padding(mesh):
    """Keep only the used face/glove texels, plus a five-pixel mip gutter."""
    mask = np.zeros((512, 512), dtype=bool)
    uv = mesh.uv_layers.active.data
    mesh.calc_loop_triangles()
    for triangle in mesh.loop_triangles:
        a, b, c = [np.array(uv[loop].uv[:]) * ATLAS_SIZE for loop in triangle.loops]
        u, v = b - a, c - a
        det = u[0]*v[1] - u[1]*v[0]
        if abs(det) < 0.00001:
            continue
        x0, y0 = np.maximum(0, np.floor(np.minimum(np.minimum(a, b), c))).astype(int)
        x1, y1 = np.minimum(512, np.ceil(np.maximum(np.maximum(a, b), c))).astype(int)
        y, x = np.mgrid[y0:y1, x0:x1]
        x, y = x + .5 - a[0], y + .5 - a[1]
        s, t = (v[1]*x-v[0]*y)/det, (u[0]*y-u[1]*x)/det
        mask[y0:y1, x0:x1] |= (s >= 0) & (t >= 0) & (s+t <= 1)
    for _ in range(5):
        padded = np.pad(mask, 1)
        mask |= padded[2:,1:-1] | padded[:-2,1:-1] | padded[1:-1,2:] | padded[1:-1,:-2]
    return mask

def make_atlas(donor, donor_mesh):
    original = np.empty(512 * 512 * 4, dtype=np.float32)
    donor.pixels.foreach_get(original)
    atlas = np.empty((ATLAS_SIZE, ATLAS_SIZE, 4), dtype=np.float32)
    atlas[:, :, :3] = (0.065, 0.072, 0.085)
    atlas[:, :, 3] = 1.0
    mask = donor_padding(donor_mesh)
    atlas[:512, :512][mask] = original.reshape((512, 512, 4))[mask]
    for name, (x0, y0, x1, y1) in CHARTS.items():
        # Paint through the gutters to avoid mip bleed.
        x0, y0, x1, y1 = x0 - 6, y0 - 6, x1 + 6, y1 + 6
        y, x = np.mgrid[0:y1-y0, 0:x1-x0]
        u, v = x / (x1-x0-1), y / (y1-y0-1)
        shading = 0.94 + 0.07 * np.cos(u * math.tau) + 0.04 * np.cos(v * math.pi)
        # A restrained tonal seam and weave remain in the neutral base.
        shading += 0.025 * np.sin(x * 0.47) * np.sin(y * 0.51)
        shading -= 0.07 * np.exp(-((v-0.07)/0.018)**2)
        if name == "Torso":
            shading += 0.13 * np.exp(-((u-0.53)/0.014)**2)
        atlas[y0:y1, x0:x1, :3] = shading[..., None] * np.array(PALETTE[name])
    image = bpy.data.images.new("SharedHero_Neutral_Albedo", ATLAS_SIZE, ATLAS_SIZE)
    image.colorspace_settings.name = "sRGB"
    image.pixels.foreach_set(atlas.ravel())
    image.update()
    image.pack()
    return image

def make_material(atlas):
    material = bpy.data.materials.new("SharedHero_Atlas")
    material.use_nodes = True
    nodes = material.node_tree.nodes
    principled = nodes.get("Principled BSDF")
    principled.inputs["Roughness"].default_value = 0.87
    texture = nodes.new("ShaderNodeTexImage")
    texture.label = "Shared UV albedo"
    texture.image = atlas
    material.node_tree.links.new(texture.outputs["Color"], principled.inputs["Base Color"])
    return material

def make_loft(name, rings, material, rig, steps=20):
    """Rings are center, two cross-section vectors, and normalized weights."""
    vertices, faces = [], []
    for center, across, depth, _weights in rings:
        for step in range(steps):
            angle = math.tau * step / steps
            vertices.append(center + across * math.sin(angle) + depth * math.cos(angle))
    for row in range(len(rings)-1):
        for step in range(steps):
            a = row * steps + step
            b = row * steps + (step+1) % steps
            faces.append((a, b, b+steps, a+steps))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(material)
    uv = mesh.uv_layers.new(name="SharedHeroUV")
    x0, y0, x1, y1 = CHARTS[name]
    for face in mesh.polygons:
        face.use_smooth = True
        indices = [mesh.loops[i].vertex_index % steps for i in face.loop_indices]
        wrap = 0 in indices and steps-1 in indices
        for loop in face.loop_indices:
            vertex = mesh.loops[loop].vertex_index
            row, step = divmod(vertex, steps)
            u = 1.0 if step == 0 and wrap else step / steps
            v = row / (len(rings)-1)
            uv.data[loop].uv = ((x0+(x1-x0)*u)/ATLAS_SIZE, (y0+(y1-y0)*v)/ATLAS_SIZE)
    groups = {}
    for row, (_, _, _, weights) in enumerate(rings):
        for bone, weight in weights.items():
            if weight <= 0:
                continue
            if bone not in groups:
                groups[bone] = obj.vertex_groups.new(name=bone)
            groups[bone].add(list(range(row*steps, (row+1)*steps)), weight, "REPLACE")
    armature = obj.modifiers.new("SharedRigSkin", "ARMATURE")
    armature.object = rig
    return obj

def ring(center, width, depth, weights):
    return Vector(center), Vector((width, 0, 0)), Vector((0, -depth, 0)), weights

def joint(rig, name):
    return rig.matrix_world @ rig.data.bones[name].head_local

def armhole_perimeter(columns, low, high, first, last):
    """Counter-clockwise perimeter on the shirt's ring grid."""
    return ([low*columns + col for col in range(first, last+1)] +
            [row*columns + last for row in range(low+1, high+1)] +
            [high*columns + col for col in range(last-1, first-1, -1)] +
            [row*columns + first for row in range(high-1, low, -1)])

def blend_weights(first, second, amount):
    return {name: first.get(name, 0) * (1-amount) + second.get(name, 0) * amount
            for name in dict.fromkeys((*first, *second))}

def build_shirt(rig, material, torso):
    """Stitch both sleeves into the torso. Geometry crosses the UV seams."""
    columns = 28
    low, high = 8, 11
    openings = {"Left": (4, 9), "Right": (18, 23)}
    vertices, weights, faces, uvs = [], [], [], []
    shoulder_blend = {}

    def push(point, influences):
        index = len(vertices)
        vertices.append(point)
        weights.append(influences)
        return index

    def add_quad(indices, chart, coords):
        x0, y0, x1, y1 = CHARTS[chart]
        faces.append(indices)
        uvs.append([((x0+u*(x1-x0))/ATLAS_SIZE, (y0+v*(y1-y0))/ATLAS_SIZE) for u, v in coords])

    for z, w, d, influences in torso:
        for col in range(columns):
            phase = math.tau * col / columns
            push(Vector((-.004 + w*math.sin(phase), -.08 - d*math.cos(phase), z)), influences)
    for row in range(len(torso)-1):
        for col in range(columns):
            if low <= row < high and any(first <= col < last for first, last in openings.values()):
                continue
            a, b = row*columns + col, row*columns + (col+1) % columns
            u0, u1 = col/columns, (col+1)/columns
            v0, v1 = row/(len(torso)-1), (row+1)/(len(torso)-1)
            add_quad((a,b,b+columns,a+columns), "Torso", [(u0,v0),(u1,v0),(u1,v1),(u0,v1)])

    for side, (first, last) in openings.items():
        port = armhole_perimeter(columns, low, high, first, last)
        count = len(port)
        shoulder, upper, forearm, hand = [side + suffix for suffix in ("Shoulder","Arm","ForeArm","Hand")]
        b, c, d = [joint(rig, name) for name in (upper, forearm, hand)]
        axis = (d-b).normalized()
        width = axis.cross(Vector((0,-1,0))).normalized()
        depth = width.cross(axis).normalized()
        center = sum((vertices[i] for i in port), Vector()) / count

        # Fit a regular sleeve ring to the ordered armhole in its local plane.
        # Choose the direction and phase that best preserve edge correspondence.
        observed = [math.atan2((vertices[i]-center).dot(width), (vertices[i]-center).dot(depth)) for i in port]
        fits = []
        for direction in (1,-1):
            differences = [angle-direction*math.tau*j/count for j, angle in enumerate(observed)]
            x, y = sum(map(math.cos,differences)), sum(map(math.sin,differences))
            fits.append((math.hypot(x,y), direction, math.atan2(y,x)))
        _, direction, phase = max(fits)
        angles = [phase+direction*math.tau*j/count for j in range(count)]
        # Retain the upper-arm volume and taper into the elbow and wrist loops.
        sleeve = [
            (b + axis*.030, .075, .082, {shoulder: .34, upper: .66}),
            (b.lerp(c,.46), .071, .068, {upper: 1.0}),
            (c-axis*.050, .057, .055, {upper: .83, forearm: .17}),
            (c, .058, .058, {upper: .46, forearm: .54}),
            (c+axis*.047, .058, .054, {upper: .13, forearm: .87}),
            (c.lerp(d,.50), .057, .049, {forearm: 1.0}),
            (d-axis*.025, .044, .042, {forearm: .73, hand: .27}),
            (d+axis*.015, .042, .040, {forearm: .31, hand: .69}),
            (d+axis*.037, .041, .039, {forearm: .12, hand: .88}),
            (d+axis*.048, .040, .038, {hand: 1.0}),
        ]
        for index in port:
            z = vertices[index].z
            mix = .35 if z > 1.39 else .55
            weights[index] = blend_weights(weights[index], {shoulder: .70, upper: .30}, mix)
        first_center, w, t, first_weights = sleeve[0]
        first_ring = [first_center + width*w*math.sin(a) + depth*t*math.cos(a) for a in angles]
        bridge = [push(vertices[index].lerp(point, .54), blend_weights(weights[index], first_weights, .54))
                  for index, point in zip(port, first_ring)]
        rings = [port, bridge]
        for location, w, t, influences in sleeve:
            rings.append([push(location + width*w*math.sin(a) + depth*t*math.cos(a), influences) for a in angles])
        for seam, strength in [(port, .47), (bridge, .55), (rings[2], .34)]:
            shoulder_blend.update(dict.fromkeys(seam, strength))
        # The original atlas rectangles are retained. The
        # blend rings use the proximal part of the sleeve chart.
        for row, (a_ring, b_ring) in enumerate(zip(rings, rings[1:])):
            v0, v1 = row/(len(rings)-1), (row+1)/(len(rings)-1)
            for col in range(count):
                next_col = (col+1) % count
                u0, u1 = col/count, (col+1)/count
                add_quad((a_ring[col],a_ring[next_col],b_ring[next_col],b_ring[col]), side+"Sleeve",
                         [(u0,v0),(u1,v0),(u1,v1),(u0,v1)])

    # Soften the angular corners of the grid cutout and carry the clavicle
    # weights into the neighboring torso quads. The sleeve and torso charts
    # keep their own UV loops on the welded vertices.
    neighbors = [set() for _ in vertices]
    for face in faces:
        for a, b in zip(face, face[1:] + face[:1]):
            neighbors[a].add(b)
            neighbors[b].add(a)
    for index in list(shoulder_blend):
        for near in neighbors[index]:
            shoulder_blend.setdefault(near, .14)
    for _ in range(4):
        updated = {}
        for index, strength in shoulder_blend.items():
            average = sum((vertices[j] for j in neighbors[index]), Vector()) / len(neighbors[index])
            updated[index] = vertices[index].lerp(average, strength)
        for index, position in updated.items():
            vertices[index] = position
    for _ in range(4):
        updated = {}
        for index, strength in shoulder_blend.items():
            joint_weights = {}
            links = neighbors[index]
            for nearby in links:
                for bone, weight in weights[nearby].items():
                    joint_weights[bone] = joint_weights.get(bone, 0) + weight / len(links)
            mixed = blend_weights(weights[index], joint_weights, .75 * strength)
            trimmed = sorted(mixed.items(), key=lambda pair: pair[1], reverse=True)[:4]
            total = sum(weight for _, weight in trimmed)
            updated[index] = {bone: weight/total for bone, weight in trimmed}
        for index, influences in updated.items():
            weights[index] = influences

    # Eliminate the original interior points of the two cut-out torso patches.
    used = dict.fromkeys(index for face in faces for index in face)
    remap = {old: new for new, old in enumerate(used)}
    mesh = bpy.data.meshes.new("Shirt_Connected")
    mesh.from_pydata([vertices[i] for i in used], [], [[remap[i] for i in face] for face in faces])
    mesh.update()
    uv = mesh.uv_layers.new(name="SharedHeroUV")
    for polygon, coords in zip(mesh.polygons, uvs):
        polygon.use_smooth = True
        for index, point in zip(polygon.loop_indices, coords):
            uv.data[index].uv = point
    # Explicit topology assures a manifold armhole; mark chart split edges for
    # paint authoring without splitting their vertices.
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    uv_layer = bm.loops.layers.uv.active
    for edge in bm.edges:
        loops = list(edge.link_loops)
        if len(loops) == 2:
            a, b_loop = loops
            seam = (a[uv_layer].uv-b_loop.link_loop_next[uv_layer].uv).length > .001
            seam = seam or (a.link_loop_next[uv_layer].uv-b_loop[uv_layer].uv).length > .001
            edge.seam = seam
    bm.to_mesh(mesh)
    bm.free()
    shirt = bpy.data.objects.new("Torso", mesh)
    bpy.context.collection.objects.link(shirt)
    shirt.data.materials.append(material)
    groups = {}
    for index, old in enumerate(used):
        for bone, weight in weights[old].items():
            if weight <= 0:
                continue
            if bone not in groups:
                groups[bone] = shirt.vertex_groups.new(name=bone)
            groups[bone].add([index], weight, "REPLACE")
    modifier = shirt.modifiers.new("SharedRigSkin", "ARMATURE")
    modifier.object = rig
    return shirt

def build_clothing(rig, material):
    torso = [
        (0.879, 0.170, 0.109, {"Hips": 1.0}),
        (0.880, 0.181, 0.120, {"Hips": 1.0}),
        (0.903, 0.180, 0.119, {"Hips": 1.0}),
        (0.964, 0.169, 0.106, {"Hips": 1.0}),
        (1.025, 0.147, 0.102, {"Hips": .70, "Spine02": .30}),
        (1.085, 0.137, 0.095, {"Hips": .22, "Spine02": .78}),
        (1.152, 0.152, 0.104, {"Spine02": .55, "Spine01": .45}),
        (1.217, 0.171, 0.114, {"Spine01": 1.0}),
        (1.285, 0.185, 0.120, {"Spine01": .51, "Spine": .49}),
        (1.351, 0.188, 0.116, {"Spine": 1.0}),
        (1.390, 0.171, 0.093, {"Spine": 1.0}),
        (1.420, 0.119, 0.072, {"Spine": .82, "neck": .18}),
        (1.438, 0.074, 0.063, {"Spine": .44, "neck": .56}),
        (1.465, 0.069, 0.060, {"neck": 1.0}),
        (1.483, 0.058, 0.052, {"neck": .56, "Head": .44}),
        (1.501, 0.053, 0.045, {"neck": .15, "Head": .85}),
    ]
    pieces = [build_shirt(rig, material, torso)]
    for side in ("Left", "Right"):
        outward = 1 if side == "Left" else -1
        thigh, shin, foot, toe = [side + part for part in ("UpLeg", "Leg", "Foot", "ToeBase")]
        h, k, a, t = [joint(rig, key) for key in (thigh, shin, foot, toe)]
        leg = [
            (h + Vector((-outward*.021, 0, .080)), .039, .060, {"Hips": 1.0}),
            (h + Vector((-outward*.008, 0, .026)), .078, .088, {"Hips": .83, thigh: .17}),
            (h - Vector((0, 0, .027)), .086, .098, {"Hips": .42, thigh: .58}),
            (h.lerp(k, .31), .083, .088, {thigh: 1.0}),
            (h.lerp(k, .70), .068, .074, {thigh: 1.0}),
            (k + Vector((0, 0, .048)), .059, .063, {thigh: .80, shin: .20}),
            (k, .058, .062, {thigh: .48, shin: .52}),
            (k - Vector((0, 0, .051)), .059, .064, {thigh: .16, shin: .84}),
            (k.lerp(a, .48), .065, .071, {shin: 1.0}),
            (k.lerp(a, .76), .053, .058, {shin: 1.0}),
            (a + Vector((0, 0, .020)), .043, .048, {shin: .64, foot: .36}),
        ]
        pieces.append(make_loft(side+"Leg", [ring(*row) for row in leg], material, rig, 20))
        # The base shoes are constant artwork. Foot and toe weights follow the
        # original locomotion rather than making the entire shoe rigid.
        boot = [
            ((a.x, a.y, .206), .052, .061, {shin: .84, foot: .16}),
            ((a.x, a.y-.014, .166), .053, .064, {shin: .70, foot: .30}),
            ((a.x, a.y-.026, .118), .053, .091, {shin: .30, foot: .70}),
            ((t.x, t.y+.026, .080), .061, .117, {foot: 1.0}),
            ((t.x, t.y+.023, .035), .061, .123, {foot: 1.0}),
            ((t.x, t.y+.022, .013), .059, .118, {foot: 1.0}),
            ((t.x, t.y+.022, .012), .001, .001, {foot: 1.0}),
        ]
        shoe = make_loft(side+"Boot", [ring(*row) for row in boot], material, rig, 22)
        toe_group = shoe.vertex_groups.new(name=toe)
        foot_group = shoe.vertex_groups[foot]
        for vertex in shoe.data.vertices:
            if vertex.co.z < 0.087:
                toe_weight = max(0.0, min(0.95, (-vertex.co.y + t.y + .034) / .094))
                if toe_weight:
                    toe_group.add([vertex.index], toe_weight, "REPLACE")
                    foot_group.add([vertex.index], 1.0-toe_weight, "REPLACE")
        pieces.append(shoe)
    return pieces

def retain_face_and_hands(donor, rig, donor_atlas):
    """Keep the approved likeness and glove geometry with their original skin."""
    heads = {side: joint(rig, side+"Hand") for side in ("Left", "Right")}
    directions = {side: (heads[side]-joint(rig, side+"ForeArm")).normalized() for side in heads}
    bm = bmesh.new()
    bm.from_mesh(donor.data)
    deform = bm.verts.layers.deform.active
    uv = bm.loops.layers.uv.active
    width, height = donor_atlas.size
    colors = np.empty(width * height * 4, dtype=np.float32)
    donor_atlas.pixels.foreach_get(colors)
    colors = colors.reshape(height, width, 4)
    head_group = donor.vertex_groups["Head"].index
    hand_groups = {
        side: [donor.vertex_groups[side+joint_name].index for joint_name in ("Hand", "ForeArm")]
        for side in heads
    }
    remove = []
    for vertex in bm.verts:
        p = donor.matrix_world @ vertex.co
        weights = vertex[deform]
        in_head = p.z > 1.523 and abs(p.x) < .15
        # Preserve the low anterior jaw and cheeks without the blue scarf
        # baked into the former chest mesh near the same head pivot.
        if not in_head and p.z > 1.465 and abs(p.x) < .093 and p.y < -.078 and weights.get(head_group, 0) > .60:
            for loop in vertex.link_loops:
                u, v = loop[uv].uv
                r, g, b, _ = colors[min(height-1, int(v*height)), min(width-1, int(u*width))]
                if r > .21 and r > g*1.037 and g > b*1.03:
                    in_head = True
                    break
        in_glove = any((p - origin).dot(directions[side]) > .033 and
                       (p-origin).length < .226 and abs(p.x) > .35 and
                       sum(weights.get(group, 0) for group in hand_groups[side]) > .55
                       for side, origin in heads.items())
        if not (in_head or in_glove):
            remove.append(vertex)
    bmesh.ops.delete(bm, geom=remove, context="VERTS")
    bm.to_mesh(donor.data)
    bm.free()
    for coordinates in donor.data.uv_layers.active.data:
        coordinates.uv *= .5
    donor.data.uv_layers.active.name = "SharedHeroUV"
    return donor

def read_glb(path):
    raw = path.read_bytes()
    json_length = struct.unpack_from("<I", raw, 12)[0]
    return json.loads(raw[20:20+json_length]), raw[28+json_length:]

def preserve_donor_motion(source_path, target_path, joints):
    """Copy source sampler bytes losslessly and target the same named joints."""
    source, source_bytes = read_glb(source_path)
    target, target_bytes = read_glb(target_path)
    source_accessors, source_views = source["accessors"], source["bufferViews"]
    bytes_out = bytearray(target_bytes)
    target_indices = {node["name"]: i for i, node in enumerate(target["nodes"]) if node.get("name") in joints}
    for old in source["nodes"]:
        if old.get("name") not in target_indices:
            continue
        node = target["nodes"][target_indices[old["name"]]]
        for component in ("translation", "rotation", "scale", "matrix"):
            node.pop(component, None)
            if component in old:
                node[component] = old[component]
    moved_accessors, moved_views = {}, {}

    def move_accessor(old_index):
        if old_index in moved_accessors:
            return moved_accessors[old_index]
        accessor = deepcopy(source_accessors[old_index])
        old_view = accessor["bufferView"]
        if old_view not in moved_views:
            view = deepcopy(source_views[old_view])
            first = view.get("byteOffset", 0)
            bytes_out.extend(b"\0" * (-len(bytes_out) % 4))
            view["byteOffset"] = len(bytes_out)
            bytes_out.extend(source_bytes[first:first+view["byteLength"]])
            moved_views[old_view] = len(target["bufferViews"])
            target["bufferViews"].append(view)
        accessor["bufferView"] = moved_views[old_view]
        moved_accessors[old_index] = len(target["accessors"])
        target["accessors"].append(accessor)
        return moved_accessors[old_index]

    target["animations"] = []
    for clip in source["animations"]:
        channels, samplers = [], []
        for channel in clip["channels"]:
            name = source["nodes"][channel["target"]["node"]].get("name")
            if name not in target_indices:
                continue
            sampler = deepcopy(clip["samplers"][channel["sampler"]])
            sampler["input"] = move_accessor(sampler["input"])
            sampler["output"] = move_accessor(sampler["output"])
            channels.append({"sampler": len(samplers), "target": {
                "node": target_indices[name], "path": channel["target"]["path"]}})
            samplers.append(sampler)
        target["animations"].append({"name": clip["name"], "channels": channels, "samplers": samplers})

    bytes_out.extend(b"\0" * (-len(bytes_out) % 4))
    target["buffers"][0]["byteLength"] = len(bytes_out)
    json_out = json.dumps(target, separators=(",", ":")).encode()
    json_out += b" " * (-len(json_out) % 4)
    header = struct.pack("<4sII", b"glTF", 2, 28 + len(json_out) + len(bytes_out))
    with target_path.open("wb") as file:
        file.write(header)
        file.write(struct.pack("<I4s", len(json_out), b"JSON"))
        file.write(json_out)
        file.write(struct.pack("<I4s", len(bytes_out), b"BIN\0"))
        file.write(bytes_out)

def main():
    donor_file, output = map(Path, sys.argv[sys.argv.index("--")+1:])
    if hashlib.sha256(donor_file.read_bytes()).hexdigest() != DONOR_SHA256:
        raise SystemExit("The shared body is fitted to the pinned Warrior export.")
    output.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.context.scene.unit_settings.system = "METRIC"
    bpy.ops.import_scene.gltf(filepath=str(donor_file))
    rig = next(x for x in bpy.context.scene.objects if x.type == "ARMATURE")
    donor = bpy.data.objects["char1"]
    neutral = bpy.data.objects.new("SharedHero", None)
    bpy.context.collection.objects.link(neutral)
    for obj in list(bpy.context.scene.objects):
        if obj not in (rig, donor, neutral):
            bpy.data.objects.remove(obj, do_unlink=True)
    source_material = donor.data.materials[0]
    image_source = next(n.image for n in source_material.node_tree.nodes if n.type == "TEX_IMAGE")
    image_source.scale(512, 512)
    donor = retain_face_and_hands(donor, rig, image_source)
    material = make_material(make_atlas(image_source, donor.data))
    donor.data.materials.clear()
    donor.data.materials.append(material)
    pieces = build_clothing(rig, material)

    # Join in model space. The resulting mesh is the single UV/material surface.
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = pieces[0]
    for part in pieces + [donor]:
        part.select_set(True)
    bpy.ops.object.join()
    body = bpy.context.object
    body.name = "char1"
    body.data.name = "SharedHero_Body"
    body.parent = rig
    body.matrix_parent_inverse = rig.matrix_world.inverted()
    rig.parent = neutral
    rig.data.display_type = "STICK"
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    # Importer-made bone tails are very long. Shorten display lengths only.
    for bone in rig.data.edit_bones:
        bone.length = min(bone.length, 10.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    for action in bpy.data.actions:
        action.name = action.name.removesuffix("_Armature")
        action.use_fake_user = True
    if rig.animation_data:
        for track in rig.animation_data.nla_tracks:
            track.name = track.name.removesuffix("_Armature")
        rig.animation_data.action = None
    rig.data.pose_position = "POSE"
    bpy.ops.object.select_all(action="DESELECT")
    for item in (neutral, rig, body):
        item.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.data.orphans_purge(do_local_ids=True, do_linked_ids=False, do_recursive=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(output/"AOTL_Shared_Hero_Neutral.blend"), compress=True)
    runtime = output/"shared_hero_neutral.glb"
    bpy.ops.export_scene.gltf(filepath=str(runtime), export_format="GLB",
                            use_selection=True, export_animations=False)
    preserve_donor_motion(donor_file, runtime, {bone.name for bone in rig.data.bones})
    print(f"SHARED_BODY {len(body.data.vertices)} vertices, {len(body.data.polygons)} faces, {len(rig.data.bones)} bones")

if __name__ == "__main__":
    main()
