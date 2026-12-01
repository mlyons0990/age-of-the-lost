"""Build the shared-body Mage review GLB from the two pinned runtime exports.

Requires NumPy and SciPy. The 24 body joints and geometry are preserved.
"""
import argparse
import hashlib
import json
from pathlib import Path
import struct

import numpy as np
from scipy.spatial.transform import Rotation, Slerp

SHARED_HASH = "d53fb491ce39ea8c9f170d1af3916eabb0c0adcc9500ab00c59636dff30dc31f"
MAGE_HASH = "7e983469cfa8e92343a9235fbe460bb89ee189ef558ea343ae9fcc760e46af66"
CASTS = ("Cast_Bolt", "Cast_Lunge", "Cast_Nova", "Cast_Sweep")
STAFF = "MAGE_Staff_Grip"
PALM = np.array([2.17, 8.65, -2.27])
TOES = ("LeftToeBase", "RightToeBase")

def open_glb(path, expected):
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != expected:
        raise ValueError(f"Unexpected donor revision: {path}")
    length = struct.unpack_from("<I", raw, 12)[0]
    return json.loads(raw[20:20+length]), bytearray(raw[28+length:])

def read_accessor(asset, payload, index):
    accessor = asset["accessors"][index]
    view = asset["bufferViews"][accessor["bufferView"]]
    components = {"SCALAR": 1, "VEC3": 3, "VEC4": 4, "MAT4":16}[accessor["type"]]
    if accessor["componentType"] != 5126 or "sparse" in accessor:
        raise ValueError("Pinned animation samplers must use dense float data.")
    return np.ndarray((accessor["count"],components), "<f4", buffer=payload,
        offset=view.get("byteOffset",0)+accessor.get("byteOffset",0),
        strides=(view.get("byteStride",components*4),4)).copy()

class Rig:
    def __init__(self, asset):
        self.nodes = {node["name"]:node for node in asset["nodes"]}
        parents = {}
        for node in asset["nodes"]:
            for child in node.get("children", []):
                parents[asset["nodes"][child]["name"]] = node["name"]
        names = {asset["nodes"][i]["name"] for i in asset["skins"][0]["joints"]}
        self.order = []
        self.parent = {}
        self.rotation = {}
        self.position = {}
        self.world_rest = {}
        pending = sorted(names)
        while pending:
            for name in list(pending):
                parent = parents.get(name) if parents.get(name) in names else None
                if parent is not None and parent not in self.order:
                    continue
                node = self.nodes[name]
                self.parent[name] = parent
                self.rotation[name] = Rotation.from_quat(node.get("rotation",[0,0,0,1]))
                self.position[name] = np.array(node.get("translation",[0.,0.,0.]))
                self.world_rest[name] = self.rotation[name] if parent is None else self.world_rest[parent]*self.rotation[name]
                self.order.append(name)
                pending.remove(name)

def sample_clip(asset, payload, clip, rig, time):
    rotation = {bone:rot for bone,rot in rig.rotation.items()}
    translation = {bone:np.tile(pos,(len(time),1)) for bone,pos in rig.position.items()}
    for channel in clip["channels"]:
        name = asset["nodes"][channel["target"]["node"]]["name"]
        kind = channel["target"]["path"]
        if name not in rig.parent or kind not in ("rotation","translation"):
            continue
        sampler = clip["samplers"][channel["sampler"]]
        keys = read_accessor(asset,payload,sampler["input"]).ravel()
        values = read_accessor(asset,payload,sampler["output"])
        method = sampler.get("interpolation","LINEAR")
        if method == "STEP" or len(keys)==1:
            indices = np.clip(np.searchsorted(keys,time,side="right")-1,0,len(keys)-1)
            values = values[indices]
        elif method == "LINEAR":
            if kind == "rotation":
                values = Slerp(keys,Rotation.from_quat(values))(np.clip(time,keys[0],keys[-1])).as_quat()
            else:
                values = np.column_stack([np.interp(time,keys,values[:,i]) for i in range(3)])
        else:
            raise ValueError(f"Unsupported interpolation {method} in {clip['name']}")
        if kind == "rotation":
            rotation[name] = Rotation.from_quat(values)
        else:
            translation[name] = values
    world_rotation = {}
    world_position = {}
    for name in rig.order:
        parent = rig.parent[name]
        if parent is None:
            world_rotation[name] = rotation[name]
            world_position[name] = translation[name]
        else:
            world_rotation[name] = world_rotation[parent]*rotation[name]
            world_position[name] = world_position[parent]+world_rotation[parent].apply(translation[name])
    return world_rotation,world_position

def add_accessor(asset, payload, values, kind):
    values = np.ascontiguousarray(values,dtype="<f4")
    payload.extend(b"\0"*(-len(payload)%4))
    view = len(asset["bufferViews"])
    asset["bufferViews"].append({"buffer":0,"byteOffset":len(payload),"byteLength":values.nbytes})
    payload.extend(values.tobytes())
    accessor = {"bufferView":view,"componentType":5126,"count":len(values),"type":kind}
    if kind == "SCALAR":
        accessor.update(min=[float(values.min())],max=[float(values.max())])
    asset["accessors"].append(accessor)
    return len(asset["accessors"])-1

def add_track(asset,payload,clip,node,kind,keys,values):
    if kind=="rotation":
        # Adjacent quaternion keys should travel the short arc.
        values=values.copy()
        for index in range(1,len(values)):
            if np.dot(values[index-1],values[index]) < 0:
                values[index] *= -1
    accessor=add_accessor(asset,payload,values,"VEC4" if kind=="rotation" else "VEC3")
    clip["channels"].append({"sampler":len(clip["samplers"]),"target":{"node":node,"path":kind}})
    clip["samplers"].append({"input":keys,"output":accessor,"interpolation":"LINEAR"})

def add_staff_socket(asset, payload, rig, named):
    binding = asset["skins"][0]
    index = len(asset["nodes"])
    hand = named["RightHand"]
    asset["nodes"][hand].setdefault("children",[]).append(index)
    grip_rest = rig.world_rest["RightHand"].inv()
    asset["nodes"].append({"name":STAFF,"translation":PALM.tolist(),"rotation":grip_rest.as_quat().tolist()})
    # Unlike the body joints, the socket is unweighted. Its bind still has
    # to be present for Godot to include it in Skeleton3D.
    pos = np.zeros(3)
    cursor = "RightHand"
    pos += rig.world_rest[cursor].apply(PALM)
    while cursor is not None:
        parent = rig.parent[cursor]
        pos += rig.position[cursor] if parent is None else rig.world_rest[parent].apply(rig.position[cursor])
        cursor = parent
    inverse = np.eye(4)
    inverse[:3,:3] *= 100.0
    inverse[:3,3] = -pos
    original = read_accessor(asset,payload,binding["inverseBindMatrices"])
    binding["inverseBindMatrices"] = add_accessor(asset,payload,
        np.vstack((original,inverse.T.reshape(-1))),"MAT4")
    binding["joints"].append(index)
    return index

def times(asset,payload,clip):
    duration=max(float(read_accessor(asset,payload,s["input"])[-1,0]) for s in clip["samplers"])
    return np.linspace(0,duration,max(2,int(np.ceil(duration*60))+1))

def write_glb(path,asset,payload):
    payload.extend(b"\0"*(-len(payload)%4))
    asset["buffers"][0]["byteLength"]=len(payload)
    structure=json.dumps(asset,separators=(",",":")).encode()
    structure+=b" "*(-len(structure)%4)
    with path.open("wb") as out:
        out.write(struct.pack("<4sII",b"glTF",2,28+len(structure)+len(payload)))
        out.write(struct.pack("<I4s",len(structure),b"JSON"))
        out.write(structure)
        out.write(struct.pack("<I4s",len(payload),b"BIN\0"))
        out.write(payload)

def retarget(source,source_bytes,target,target_bytes):
    mage, shared = Rig(source), Rig(target)
    named={node["name"]:i for i,node in enumerate(target["nodes"])}
    if set(shared.order)|{STAFF} != set(mage.order):
        raise ValueError("The two rigs no longer have the expected named joints.")
    grip = add_staff_socket(target,target_bytes,shared,named)

    for clip in target["animations"]:
        samples = times(target,target_bytes,clip)
        orientation,_ = sample_clip(target,target_bytes,clip,shared,samples)
        # Keep the class staff upright during shared stance/locomotion.
        # Death has the shaft lie flat as the body comes to rest.
        angle = 90. if clip["name"] == "Dead" else 0.
        desired=Rotation.from_euler("x",np.linspace(0,angle,len(samples))[:,None],degrees=True)
        local=orientation["RightHand"].inv()*desired
        time=add_accessor(target,target_bytes,samples,"SCALAR")
        add_track(target,target_bytes,clip,grip,"rotation",time,local.as_quat())

    reports={}
    for name in CASTS:
        original=next(clip for clip in source["animations"] if clip["name"]==name)
        samples=times(source,source_bytes,original)
        posed,position=sample_clip(source,source_bytes,original,mage,samples)
        target_rotation,target_position={},{}
        clip={"name":name,"channels":[],"samplers":[]}
        time=add_accessor(target,target_bytes,samples,"SCALAR")
        hips=position["Hips"]-mage.position["Hips"]+shared.position["Hips"]
        # The actual controller owns actor travel. Retain vertical motion
        # and use the shared base's horizontal pivot.
        hips[:,[0,2]]=shared.position["Hips"][[0,2]]
        for bone in shared.order:
            parent=shared.parent[bone]
            world=posed[bone]*mage.world_rest[bone].inv()*shared.world_rest[bone]
            local=world if parent is None else target_rotation[parent].inv()*world
            target_rotation[bone]=world
            target_position[bone]=hips if parent is None else target_position[parent]+target_rotation[parent].apply(shared.position[bone])
            add_track(target,target_bytes,clip,named[bone],"rotation",time,local.as_quat())
        low=np.minimum(*(target_position[bone][:,1] for bone in TOES))
        lift=np.maximum(0.,1.0-low)
        keyed_hips=hips.copy()
        keyed_hips[:,1]+=lift
        add_track(target,target_bytes,clip,named["Hips"],"translation",time,keyed_hips)
        staff_local=target_rotation["RightHand"].inv()*posed[STAFF]
        add_track(target,target_bytes,clip,grip,"rotation",time,staff_local.as_quat())
        target["animations"].append(clip)
        reports[name]={"seconds":float(samples[-1]),"samples":len(samples),"maximum_toe_floor_correction_m":float(np.max(lift)*.01)}
    return reports

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("shared",type=Path)
    parser.add_argument("mage",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    target,target_bytes=open_glb(args.shared,SHARED_HASH)
    source,source_bytes=open_glb(args.mage,MAGE_HASH)
    reports=retarget(source,source_bytes,target,target_bytes)
    write_glb(args.output,target,target_bytes)
    print(json.dumps(reports,indent=2))

if __name__=="__main__":
    main()
