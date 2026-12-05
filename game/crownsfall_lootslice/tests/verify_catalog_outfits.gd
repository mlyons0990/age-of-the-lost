extends SceneTree
## Model selection and mesh replacement use small test scenes. Full fitted-model QA is in verify_outfit_tiers.gd.
const SYSTEMS := preload("res://scripts/systems.gd")
const VISUALS := preload("res://scripts/game/gear_visuals.gd")
const ITEM_VISUAL := preload("res://scripts/game/data/item_visual.gd")

class Hero extends Node3D:
	var equipment_sockets_available := false

class HeroData extends Resource:
	var weapon_visuals: Array[Resource] = []
	var offhand_visuals: Array[Resource] = []
	var armor_visuals: Array[Resource] = []

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(passed: bool, detail: String) -> void:
	checks += 1
	if not passed: failures += 1
	print(("PASS " if passed else "FAIL ") + detail)

func _run() -> void:
	var found := {}
	var registry := SYSTEMS.equipment_bases()
	for cls in ["warrior", "mage", "rogue", "cleric"]:
		for rarity in [2, 3]:
			var lvl := 15 if rarity == 2 else 30
			for i in 220:
				var item := SYSTEMS.make_item(lvl, 0.0, "", cls, lvl, rarity)
				var base := SYSTEMS.item_base(item)
				if base.has("outfit_model"):
					assert(int(base["drop_rarity"]) == rarity and cls in base["classes"])
					found[item.base_id] = item
		for i in 180:
			var underleveled := SYSTEMS.make_item(14, 0.0, "", cls, 14, 3)
			assert(not SYSTEMS.item_base(underleveled).has("outfit_model"))
	check(found.size() == 8, "All eight outfit bases roll in their own class, level and rarity bands")
	for id in found:
		var item: Dictionary = found[id]
		var cleaned := SYSTEMS.clean_item(item)
		var base := SYSTEMS.item_base(cleaned)
		check(cleaned.get("base_id") == id and SYSTEMS.footprint(cleaned) == Vector2i(2, 3)
			and base.outfit_model.ends_with(base.source_asset_id + ".glb"), "Save normalization preserves the fitted outfit: " + str(id))
		var tex := load("res://assets/item_portraits/%s.png" % SYSTEMS.portrait_id(cleaned)) as Texture2D
		check(tex != null and Vector2i(tex.get_size()) == Vector2i(256, 384), "The painted portrait is the correct 2×3 texture: " + str(id))

	# Use contrasting small meshes to verify model selection without hydrating every rigged LFS asset.
	var veteran := _fixture_scene("user://veteran_preview.tscn", Vector3(1, 2, 1))
	var relic := _fixture_scene("user://relic_preview.tscn", Vector3(2, 3, 1))
	registry["crownsfall_veteran_plate"]["outfit_model"] = veteran
	registry["crownsfall_relic_cuirass"]["outfit_model"] = relic
	var hero := Hero.new()
	root.add_child(hero)
	var body := Node3D.new()
	hero.add_child(body)
	var char_mesh := MeshInstance3D.new()
	char_mesh.name = "char1"
	var original := BoxMesh.new()
	char_mesh.mesh = original
	body.add_child(char_mesh)
	var bone := Skeleton3D.new()
	body.add_child(bone)
	var visuals := VISUALS.new()
	hero.add_child(visuals)
	visuals.setup(body, HeroData.new())
	visuals.apply({"armor": found.get("crownsfall_veteran_plate")})
	var veteran_mesh := char_mesh.mesh as BoxMesh
	check(visuals.outfit_id == veteran and veteran_mesh != null and veteran_mesh.size == Vector3(1, 2, 1),
		"The named Veteran inventory item selects its own outfit mesh")
	visuals.apply({"armor": found.get("crownsfall_relic_cuirass")})
	var relic_mesh := char_mesh.mesh as BoxMesh
	check(visuals.outfit_id == relic and relic_mesh != null and relic_mesh.size == Vector3(2, 3, 1),
		"Equipping the named Relic item selects the distinct Relic mesh")
	check(bone.get_parent() == body, "The existing skeleton stays in place during an outfit swap")
	visuals.apply({})
	check(char_mesh.mesh == original and visuals.outfit_id == "", "Removing body armor restores the starting mesh")
	hero.queue_free()
	await process_frame
	print("AOTL OUTFIT CATALOG %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _fixture_scene(path: String, size: Vector3) -> String:
	var scene_root := Node3D.new()
	var mesh := MeshInstance3D.new()
	mesh.name = "char1"
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	scene_root.add_child(mesh)
	mesh.owner = scene_root
	var pack := PackedScene.new()
	assert(pack.pack(scene_root) == OK and ResourceSaver.save(pack, path) == OK)
	scene_root.free()
	return path
