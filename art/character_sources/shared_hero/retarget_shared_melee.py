"""Retarget the existing Rogue or Cleric weapon actions to shared hero v2.

The compiler reuses the shared Mage build's GLB sampler and writer. It adds
body motion only. Prop attachments and contact review are separate stages.
"""
import argparse
import json
from pathlib import Path

import numpy as np

from retarget_shared_mage import (
    SHARED_HASH, TOES, Rig, add_accessor, add_track, open_glb, sample_clip, times, write_glb,
)

DONORS = {
    "rogue": (
        "0f525d452edbcf304fb5a183cd30550e403d6d03b725cf251544270913997822",
        ("Blade_Spin",),
    ),
    "cleric": (
        "3fe21bc97a0ba3843c10308ff1616b191837f0ce62e555d154f165bb68c31b3f",
        ("Hammer_Swing", "Double_Combo"),
    ),
}

def transfer(source, source_bytes, target, target_bytes, names):
    donor = Rig(source)
    shared = Rig(target)
    if donor.parent != shared.parent:
        raise ValueError("The authored melee donor and shared rig must have the same named hierarchy.")
    indices = {node["name"]: i for i, node in enumerate(target["nodes"])}
    report = {}
    for name in names:
        clip = next(animation for animation in source["animations"] if animation["name"] == name)
        timeline = times(source, source_bytes, clip)
        rotation, positions = sample_clip(source, source_bytes, clip, donor, timeline)
        output = {"name": name, "samplers": [], "channels": []}
        time_index = add_accessor(target, target_bytes, timeline, "SCALAR")
        target_rotation, target_position = {}, {}
        hips = positions["Hips"] - donor.position["Hips"] + shared.position["Hips"]
        hips[:, [0, 2]] = shared.position["Hips"][[0, 2]]
        for bone in shared.order:
            parent = shared.parent[bone]
            world = rotation[bone] * donor.world_rest[bone].inv() * shared.world_rest[bone]
            local = world if parent is None else target_rotation[parent].inv() * world
            target_rotation[bone] = world
            target_position[bone] = hips if parent is None else (
                target_position[parent] + target_rotation[parent].apply(shared.position[bone]))
            add_track(target, target_bytes, output, indices[bone], "rotation", time_index, local.as_quat())
        lowest = np.minimum(*(target_position[bone][:, 1] for bone in TOES))
        floor_lift = np.maximum(0.0, 1.0 - lowest)
        hips[:, 1] += floor_lift
        add_track(target, target_bytes, output, indices["Hips"], "translation", time_index, hips)
        target["animations"].append(output)
        report[name] = {
            "seconds": float(timeline[-1]),
            "samples": len(timeline),
            "maximum_toe_floor_correction_m": float(floor_lift.max() * 0.01),
        }
    return report

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("hero", choices=DONORS)
    parser.add_argument("shared", type=Path)
    parser.add_argument("donor", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    expected, names = DONORS[args.hero]
    source, source_bytes = open_glb(args.donor, expected)
    target, target_bytes = open_glb(args.shared, SHARED_HASH)
    report = transfer(source, source_bytes, target, target_bytes, names)
    write_glb(args.output, target, target_bytes)
    print(json.dumps(report, indent=2))

if __name__ == "__main__":
    main()
