"""Build an isolated Godot fixture using the production chase method."""
import argparse
import re
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("source", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
source = args.source.read_text()
chase = re.search(r"^func _chase\(.*?(?=^func _move_toward)", source, re.M | re.S)
assert chase is not None
args.output.mkdir(parents=True, exist_ok=True)
(args.output / "project.godot").write_text("config_version=5\n")
(args.output / "monster_fixture.gd").write_text(
    'extends Node3D\n'
    'var path_t := 0.0\n'
    'var path := PackedVector2Array()\n'
    'var director\n'
    'var steps := 0\n'
    'func _step(_to: Vector3, _delta: float, _mult: float) -> void:\n'
    '\tsteps += 1\n\n'
    + chase.group()
)
(args.output / "test.gd").write_bytes(Path(__file__).with_name("test.gd").read_bytes())
