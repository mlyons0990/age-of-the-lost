extends SceneTree
## Runs the actual game scene with isolated saves for both playable pilot rigs.
## Optional --screenshots=<dir> captures normal gameplay in a graphical run.

var checks := 0
var failures := 0
var screenshots := ""

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshots="):
			screenshots = arg.trim_prefix("--screenshots=")
	call_deferred("_run")

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + description)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	for class_id in ["warrior", "mage"]:
		await _verify_hero(class_id)
	print("HERO EQUIPMENT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

const SYS := preload("res://scripts/systems.gd")

func _verify_hero(class_id: String) -> void:
	var state_script = load("res://scripts/game/game_state.gd")
	var boot = load("res://scripts/game/game_boot.gd")
	state_script.new_character(class_id)
	boot.new_game = true
	boot.class_id = class_id
	var game_scene = load("res://scenes/game.tscn").instantiate()
	root.add_child(game_scene)
	for frame in 12:
		await physics_frame
	var player = game_scene.player
	var game = game_scene.game
	var expected_source := "pilot_knight_opt_in" if class_id == "warrior" else "pilot_mage_opt_in"
	_check(player.active_model_source == expected_source, class_id + ": boot selects the authored rig")
	var sockets = player.equipment_sockets
	var status: Dictionary = sockets.status()
	var weapon_bone := "RightHand" if class_id == "warrior" else "MAGE_Staff_Grip"
	_check(status["weapon"].socket == weapon_bone and status["weapon"].builtin_mesh_count > 0,
		class_id + ": baked main hand and weapon socket resolve")
	_check(status["offhand"].socket == "LeftHand" and status["offhand"].builtin_mesh_count > 0,
		class_id + ": baked offhand and socket resolve")
	if status["weapon"].builtin_mesh_count == 0 or status["offhand"].builtin_mesh_count == 0:
		game_scene.queue_free()
		await create_timer(0.25).timeout
		return
	var weapon: MeshInstance3D = sockets.built_in["weapon"][0]
	var offhand: MeshInstance3D = sockets.built_in["offhand"][0]
	_check(weapon.is_visible_in_tree() and offhand.is_visible_in_tree() == (class_id == "warrior"),
		class_id + ": starter gear is shown and empty slots are hidden")
	await _capture(class_id + "_starter")

	var uid: String = game.state.gear["weapon"].uid
	_check(game.state.unequip("weapon") == "", class_id + ": inventory accepts main-hand unequip")
	game.apply_stats()
	_check(not weapon.is_visible_in_tree(), class_id + ": empty main hand hides the baked prop")
	await _capture(class_id + "_empty_main_hand")
	_check(game.state.equip(uid) == "", class_id + ": inventory accepts main-hand re-equip")
	game.apply_stats()
	_check(weapon.is_visible_in_tree(), class_id + ": re-equip restores the baked prop")

	for slot in ["weapon", "offhand"]:
		var prop := weapon if slot == "weapon" else offhand
		var replacement := MeshInstance3D.new()
		replacement.mesh = BoxMesh.new()
		_check(sockets.equip_node(slot, replacement), class_id + ": " + slot + " accepts a scene attachment")
		game.apply_stats()
		_check(replacement.get_parent() == sockets.get_socket(slot) and replacement.is_visible_in_tree() and not prop.is_visible_in_tree(),
			class_id + ": " + slot + " replacement takes precedence over the baked prop")
		sockets.unequip(slot)
		_check(not replacement.is_visible_in_tree(), class_id + ": " + slot + " hides the removed attachment immediately")
		_check(prop.is_visible_in_tree() == game.state.gear.has(slot),
			class_id + ": " + slot + " only restores the baked prop if the inventory slot is equipped")
	var headgear := SYS.make_item(1, 0.0, "hood" if class_id == "mage" else "helm", class_id)
	_check(game.state.add_item(headgear) and game.state.equip(headgear.uid) == "",
		class_id + ": the game inventory equips headgear")
	game.apply_stats()
	var helmet := sockets.inventory_models.get("helm", {}).get("node") as Node3D
	_check(is_instance_valid(helmet) and helmet.is_visible_in_tree(),
		class_id + ": the game appearance pipeline mounts headgear")
	_check(game.state.unequip("helm") == "", class_id + ": the game inventory removes headgear")
	game.apply_stats()
	_check(not sockets.inventory_models.has("helm") and is_instance_valid(helmet) and not helmet.is_visible_in_tree(),
		class_id + ": unequipping in the game retires the headgear mesh")
	if class_id == "mage":
		var wand := SYS.make_item(1, 0.0, "wand", class_id)
		_check(game.state.add_item(wand) and game.state.equip(wand.uid) == "", "mage: the game inventory swaps staff for a wand")
		game.apply_stats()
		var model := sockets.inventory_models.get("weapon", {}).get("node") as Node3D
		var geometry := model.find_child("MAGE_Staff", true, false) as MeshInstance3D if is_instance_valid(model) else null
		_check(is_instance_valid(geometry) and geometry.is_visible_in_tree() and not weapon.is_visible_in_tree(),
			"mage: the game shows wand geometry and hides the staff")
		_check(game.state.equip(uid) == "", "mage: the game inventory swaps back to the staff")
		game.apply_stats()
		_check(weapon.is_visible_in_tree() and not sockets.inventory_models.has("weapon"),
			"mage: switching back restores the staff and retires the wand")
	var removed_with_replacement := MeshInstance3D.new()
	removed_with_replacement.mesh = BoxMesh.new()
	sockets.equip_node("weapon", removed_with_replacement)
	_check(game.state.unequip("weapon") == "", class_id + ": inventory can clear a slot with an active attachment")
	game.apply_stats()
	sockets.unequip("weapon")
	_check(not weapon.is_visible_in_tree(), class_id + ": removing a replacement keeps an empty baked slot hidden")
	game_scene.queue_free()
	await create_timer(0.25).timeout

func _capture(label: String) -> void:
	if screenshots.is_empty():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(screenshots.path_join(label + ".jpg"), 0.92)
