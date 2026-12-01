extends SceneTree
## Run with isolated Godot user data and --shared-mage-review=/absolute/path after --.

const STATE := preload("res://scripts/game/game_state.gd")
const BOOT := preload("res://scripts/game/game_boot.gd")
const SYS := preload("res://scripts/systems.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
const PREVIEW := preload("res://scripts/game/shared_mage_preview.gd")

var checks := 0
var failures := 0
var capture_dir := ""

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots=") and DisplayServer.get_name() != "headless":
			capture_dir = arg.trim_prefix("--shots=")
			DirAccess.make_dir_recursive_absolute(capture_dir)
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func _run() -> void:
	var base: ClassData = SKILLS.class_data("mage")
	var warrior: ClassData = SKILLS.class_data("warrior")
	_check(PREVIEW.campaign_profile(warrior) == warrior, "The Mage review option does not affect Warrior")
	_check(PREVIEW.load_profile(base, "relative-path") == null, "The review loader rejects a relative folder")
	_check(PREVIEW.load_profile(base, OS.get_user_data_dir().path_join("missing_preview")) == null,
		"Missing preview files return no candidate")
	if PREVIEW.campaign_profile(base) == base:
		push_error("A compatible review package is required for this fixture.")
		quit(1)
		return
	_check(base.outfit == null and not base.gear_appearances.has("staff"), "The review profile does not mutate the normal class resource")

	root.size = Vector2i(1920, 1080)
	STATE.new_character("mage")
	BOOT.class_id = "mage"
	BOOT.new_game = true
	var lab = load("res://scenes/game.tscn").instantiate()
	root.add_child(lab)
	for frame in 10:
		await physics_frame
	var hero = lab.player
	var game = lab.game
	var state = game.state
	_check(game.zone_id() == "crownsfall" and state.class_id == "mage", "The real Mage campaign opens in Crownsfall")
	_check(hero.body.find_child("SharedHero", true, false) != null and hero.is_pilot_mage(),
		"The campaign chooses the shared body and Mage clips")
	_check(hero.terrain_ik_available and hero.external_costs, "Foot IK and campaign-owned skill costs are active")
	var sockets = hero.equipment_sockets
	var body := hero.body.find_child("char1") as MeshInstance3D
	var wardrobe := body.get_surface_override_material(0) as BaseMaterial3D
	_check(wardrobe != null and wardrobe.albedo_texture == hero.class_data.outfit.albedo
		and wardrobe.metallic_texture == hero.class_data.outfit.metallic_roughness,
		"The game director applies the painted Mage outfit and finish")

	var staff := _attachment(sockets, "weapon")
	_check(staff != null and staff.is_visible_in_tree() and sockets.get_socket("weapon").bone_name == &"MAGE_Staff_Grip",
		"The starter staff is equipped in the shared palm socket")
	await _capture("starter_staff")
	var starter: String = state.gear["weapon"].uid
	var wand := SYS.make_item(1, 0.0, "wand", "mage")
	_check(state.add_item(wand) and state.equip(wand.uid) == "", "The normal inventory swaps the starter staff for a wand")
	game.apply_stats()
	_check(_attachment(sockets, "weapon") != staff and is_instance_valid(staff) and not staff.visible,
		"The retired staff hides immediately")
	var focus := SYS.make_item(1, 0.0, "focus", "mage")
	_check(state.add_item(focus) and state.equip(focus.uid) == "", "Wand loadout can equip an offhand focus")
	game.apply_stats()
	var tome := _attachment(sockets, "offhand")
	_check(tome != null and tome.is_visible_in_tree(), "The focus mounts as a visible tome on the shared left hand")
	await _capture("wand_and_tome")
	_check(state.equip(starter) == "", "The normal inventory equips the starter staff again")
	var hood := SYS.make_item(1, 0.0, "hood", "mage")
	_check(state.add_item(hood) and state.equip(hood.uid) == "", "The normal inventory equips the Scholar Hood")
	game.apply_stats()
	_check(_attachment(sockets, "helm") != null, "The shared Mage visibly wears the Scholar Hood")
	_check(_attachment(sockets, "offhand") == null and is_instance_valid(tome) and not tome.visible,
		"Two-handed staff returns the focus to the bag and retires its model")

	# Advance only this isolated fixture to exercise the four actual SkillData releases.
	state.level = 8
	state.unlock_skills()
	game.apply_stats(true)
	await lab.travel_to("kingsroad_fields", [760, 1527])
	_check(game.zone_id() == "kingsroad_fields" and _attachment(sockets, "weapon") != null,
		"Kingsroad transition retains the shared Mage and staff")
	var target = _find_target(lab, game)
	_check(target != null, "Found an ordinary Act 1 enemy and clear casting ground")
	if target == null:
		quit(1)
		return
	# Keep positioning and damage repeatable. The separate Act 1 run leaves AI active.
	for enemy in game.monsters:
		enemy.set_physics_process(false)
	for entry in [["cinder_thread", "Bolt"], ["glacial_stitch", "Lance"],
			["ashen_ward", "Nova"], ["starfall_script", "Judgment"]]:
		await _cast(lab, game, target, entry[0], entry[1])

	game._on_hero_died()
	_check(game.dead and hero.animation.current_animation == "Dead", "The shared Mage enters the normal death pose")
	game.ui.close_panel()
	game.respawn()
	while lab.zone_traveling:
		await physics_frame
	_check(not game.dead and game.zone_id() == "crownsfall" and hero.hp == hero.max_hp,
		"Campaign respawn returns the shared Mage to Crownsfall")
	var saved := STATE.load_saved()
	_check(saved != null and saved.class_id == "mage" and saved.gear["weapon"].uid == starter
		and saved.gear["helm"].uid == hood.uid, "A normal save reload retains class and equipped item IDs")
	lab.queue_free()
	await create_timer(0.3).timeout
	var reloaded = load("res://scenes/game.tscn").instantiate()
	root.add_child(reloaded)
	for frame in 6:
		await physics_frame
	var restored = reloaded.player.equipment_sockets
	_check(reloaded.game.state.class_id == "mage" and reloaded.player.is_pilot_mage()
		and reloaded.player.body.find_child("SharedHero", true, false) != null
		and _attachment(restored, "weapon") != null and _attachment(restored, "helm") != null,
		"Resuming the saved campaign reconstructs the shared Mage and equipped art")
	reloaded.queue_free()
	await create_timer(0.3).timeout
	print("SHARED MAGE CAMPAIGN: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _capture(label: String) -> void:
	if capture_dir.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_jpg(capture_dir.path_join(label + ".jpg"), .93) == OK,
		"Saved a rendered Crownsfall " + label + " view")

func _attachment(sockets: Node, slot: String) -> Node3D:
	return sockets.inventory_models.get(slot, {}).get("node") as Node3D

func _find_target(lab: Node3D, game: Node):
	for enemy in game.monsters:
		if enemy.elite or enemy.boss or not enemy.is_alive():
			continue
		var at: Vector3 = enemy.global_position
		var end := Vector2(at.x, at.z)
		for direction in 8:
			var nearby := Vector2.RIGHT.rotated(TAU * direction / 8.0) * 2.0
			var start := end + nearby
			var position := Vector3(start.x, 0.08, start.y)
			if lab.zone_walkable(position) and lab.zone_line_clear(start, end):
				lab.player.global_position = position
				lab.zone_last_ok = position
				return enemy
	return null

func _cast(lab: Node3D, game: Node, target: Node3D, skill: String, spell: String) -> void:
	var actor = lab.player
	actor.hp = actor.max_hp
	actor.mana = actor.max_mana
	actor.aim_point = target.global_position
	actor.attack_target = target
	target.hp = 900.0
	target.max_hp = 900.0
	var before: float = actor.mana
	var expected_cost: float = game.skill_def(skill).cost
	var used: bool = game.use_skill(skill)
	_check(used and actor.animation.current_animation == "Mage_" + spell,
		"%s starts the retargeted %s from real SkillData" % [skill, spell])
	_check(is_equal_approx(actor.mana, before - expected_cost), skill + " spends the campaign mana cost once")
	var limit := Engine.get_physics_frames() + 250
	while actor.attack_t > 0.0 and Engine.get_physics_frames() < limit:
		await physics_frame
	if spell == "Judgment":
		await create_timer(1.0).timeout
	var applied: bool = game.ward > 0.0 if spell == "Nova" else float(target.hp) < 900.0
	_check(actor.has_impacted and applied, skill + " reaches its campaign effect")
	var expected_cd: float = game.skill_def(skill).cd
	if expected_cd > 0.0:
		_check(not game.use_skill(skill), skill + " respects the campaign cooldown")
