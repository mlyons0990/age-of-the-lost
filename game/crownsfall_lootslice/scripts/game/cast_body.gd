extends Node3D
## Step 4 (owner 12-05, "Approve all 661"): a rigged 3D Act I cast member (key NPC or boss model, models/cast/<key>.glb)
## standing in for a painting. Every cast GLB carries the same clip set on its own Meshy rig (tools/build_cast_model.sh):
## Idle, Walk, Talk, Stance, Attack, Hit, Dead, Roar. Which model each NPC / monster type uses, and its recolour, is
## data/cast_models.json. Toon shaded like the heroes; tint, glow and the hit flash go through the toon material.
const HERO_TOON := preload("res://scripts/three_d/hero_toon.gd")
const MODEL_DIR := "res://models/cast/"
const RIG_HEIGHT_M := 1.8          # every cast model is rigged 1.8 m tall (multi_image_to_3d rigging_height_meters)

static var _data := {}
static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/cast_models.json"))
	return _data

static func _spec(entry) -> Dictionary:
	if entry is String: return {"model": entry}
	return entry if entry is Dictionary else {}

static func _exists(spec: Dictionary) -> bool:
	return spec.has("model") and ResourceLoader.exists(MODEL_DIR + String(spec["model"]) + ".glb")

## The cast model for an NPC (by display name, so the same person in later acts keeps their model), or {}.
static func npc_spec(npc_name: String) -> Dictionary:
	var s := _spec(data().get("npcs", {}).get(npc_name))
	return s if _exists(s) else {}

## The cast model for a monster: its own type entry first (bosses, echoes), else elites of a family that has a boss
## model (recoloured by the type's tint and given an affix glow). {} keeps the painting.
static func monster_spec(type_key: String, art: String, elite: bool) -> Dictionary:
	var s := _spec(data().get("monsters", {}).get(type_key))
	if _exists(s): return s
	if elite:
		var f := _spec(data().get("elite_families", {}).get(art))
		if _exists(f):
			f = f.duplicate(); f["elite"] = true
			return f
	return {}

var spec := {}
var model: Node3D
var anim: AnimationPlayer
var mats: Array = []               # toon ShaderMaterials (tint / glow / flash)
var base_tint := Color.WHITE
var base_glow := Color(0, 0, 0, 0)
var current := ""
var height_m := 1.8

func build(s: Dictionary, h: float) -> void:
	spec = s
	height_m = h
	model = (load(MODEL_DIR + String(s["model"]) + ".glb") as PackedScene).instantiate()
	add_child(model)
	model.scale = Vector3.ONE * (h / RIG_HEIGHT_M)
	var t: Array = s.get("tint", [1, 1, 1])
	base_tint = Color(t[0], t[1], t[2])
	var g: Array = s.get("glow", [0, 0, 0, 0])
	base_glow = Color(g[0], g[1], g[2], g[3])
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null: continue
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i)
			var tm: Material = HERO_TOON.make(src, {"tint": base_tint, "glow": base_glow}) if HERO_TOON.enabled else null
			if tm != null:
				m.set_surface_override_material(i, tm); mats.append(tm)
	anim = model.find_child("AnimationPlayer", true, false)
	if anim != null:
		for a in ["Idle", "Walk", "Stance", "Talk"]:
			if anim.has_animation(a): anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
		for a in ["Dead"]:
			if anim.has_animation(a): anim.get_animation(a).loop_mode = Animation.LOOP_NONE
	play("Idle")

func has(clip: String) -> bool:
	return anim != null and anim.has_animation(clip)

## Plays a clip once it changes (blended); clips the model lacks fall back to Idle.
func play(clip: String, speed := 1.0, restart := false) -> void:
	if anim == null: return
	if not anim.has_animation(clip): clip = "Idle"
	if clip == current and not restart:
		anim.speed_scale = speed
		return
	current = clip
	anim.play(clip, 0.18)
	anim.speed_scale = speed

## Turn to face a ground direction (cast models face +Z).
func face(dir: Vector3) -> void:
	if Vector2(dir.x, dir.z).length() < 0.05: return
	rotation.y = atan2(dir.x, dir.z)

## Colour state per frame: `mod` is the monster's sprite colour (tint x flash x status); flash adds a bright glow.
func shade(mod: Color, flash01: float) -> void:
	var tint := Color(base_tint.r * mod.r, base_tint.g * mod.g, base_tint.b * mod.b, 1.0)
	var glow := base_glow
	if flash01 > 0.0: glow = glow.lerp(Color(1.0, 0.9, 0.75, 0.9), flash01)
	for m in mats:
		(m as ShaderMaterial).set_shader_parameter("tint", tint)
		(m as ShaderMaterial).set_shader_parameter("glow", glow)
