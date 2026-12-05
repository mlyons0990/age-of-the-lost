extends SceneTree
## A synthetic authored skeleton exercises the real equipment visual path with the imported Knight shield.
const ITEM_VISUAL := preload("res://scripts/game/data/item_visual.gd")
const SOCKETS := preload("res://scripts/three_d/equipment_sockets3d.gd")
const VISUALS := preload("res://scripts/game/gear_visuals.gd")
const SYSTEMS := preload("res://scripts/systems.gd")

class Hero extends Node3D:
	var equipment_sockets_available := true
	var equipment_sockets: Node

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
	var hero := Hero.new()
	root.add_child(hero)
	var body := Node3D.new()
	hero.add_child(body)
	var skeleton := Skeleton3D.new()
	body.add_child(skeleton)
	skeleton.add_bone("LeftForeArm")
	var socket := BoneAttachment3D.new()
	skeleton.add_child(socket)
	socket.bone_name = "LeftForeArm"
	var grip := Node3D.new()
	grip.name = "SOCKET_offhand"
	socket.add_child(grip)
	var older := MeshInstance3D.new()
	older.name = "SHIELD_Shell"
	older.mesh = BoxMesh.new()
	body.add_child(older)

	var sockets := SOCKETS.new()
	hero.add_child(sockets)
	hero.equipment_sockets = sockets
	check(sockets.configure(body) and sockets.has_authored_grip("offhand"), "Recognizes an authored off-hand frame")
	var visuals := VISUALS.new()
	hero.add_child(visuals)
	var class_data := HeroData.new()
	var basic := ITEM_VISUAL.new()
	basic.id = "plain_shield"
	basic.slot = "offhand"
	basic.mesh_prefix = "SHIELD_"
	class_data.offhand_visuals = [basic]
	visuals.setup(body, class_data)
	var relic := SYSTEMS.make_item(8, 0.0, "offhand", "warrior", 10)
	relic["base_id"] = "crownsfall_relic_heater_shield"
	visuals.apply({"offhand": relic})
	var held := sockets.get_equipped("offhand")
	check(held != null and held.scene_file_path.ends_with("a2_relic_knight_shield_held.glb"),
		"Selecting the relic attaches its real imported shield scene")
	check(held != null and held.get_parent() == grip and held.transform.is_equal_approx(Transform3D.IDENTITY),
		"The fitted shield uses the authored frame at identity")
	check(not older.visible, "The baked shield is hidden under the selected held model")
	visuals.apply({"offhand": relic})
	check(sockets.get_equipped("offhand") == held, "Repeated stat refresh reuses the attached model")
	visuals.apply({"offhand": SYSTEMS.make_item(8, 0.0, "offhand", "warrior")})
	check(sockets.get_equipped("offhand") == null and older.visible, "Equipping an ordinary shield restores the baked model")
	await process_frame
	visuals.apply({"offhand": relic})
	visuals.apply({})
	check(sockets.get_equipped("offhand") == null and not older.visible, "Removing the relic clears the attachment and off-hand silhouette")
	var persisted := SYSTEMS.clean_item(relic)
	check(SYSTEMS.item_base(persisted)["held_model"].ends_with("a2_relic_knight_shield_held.glb"),
		"Save normalization preserves the named model selection")
	hero.queue_free()
	await process_frame
	print("AOTL RELIC ATTACHMENT %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
