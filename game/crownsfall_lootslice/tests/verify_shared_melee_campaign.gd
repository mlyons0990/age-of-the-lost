extends SceneTree
## Use an isolated save and pass the class ID and --shared-melee-review=/absolute/path after --.

const BOOT := preload("res://scripts/game/game_boot.gd")
const STATE := preload("res://scripts/game/game_state.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
const SYSTEMS := preload("res://scripts/systems.gd")
const PREVIEW := preload("res://scripts/game/shared_melee_review.gd")
const CAMPAIGN := preload("res://scenes/game.tscn")
var checks := 0
var failures := 0
var shots := ""

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func _run() -> void:
	var class_id := ""
	for arg in OS.get_cmdline_user_args():
		if arg in ["rogue", "cleric"]:
			class_id = arg
		elif arg.begins_with("--shots=") and DisplayServer.get_name() != "headless":
			shots = arg.trim_prefix("--shots=")
			if DirAccess.make_dir_recursive_absolute(shots) != OK:
				quit(1)
				return
	if class_id.is_empty():
		push_error("Pass rogue or cleric to the campaign fixture.")
		quit(1)
		return
	var base: ClassData = SKILLS.class_data(class_id)
	var profile := PREVIEW.campaign_profile(base)
	_check(profile != base and profile.outfit != null, class_id + ": complete preview pack passes validation")
	if profile == base:
		quit(1)
		return
	_check(PREVIEW.load_profile(base, "relative") == null
		and PREVIEW.load_profile(base, OS.get_user_data_dir().path_join("missing")) == null,
		class_id + ": unavailable packages cannot replace the class")
	for unchanged in ["warrior", "mage"]:
		var other: ClassData = SKILLS.class_data(unchanged)
		_check(PREVIEW.campaign_profile(other) == other, class_id + ": review flag leaves " + unchanged + " alone")
	_check(not base.gear_appearances.has("weapon"), class_id + ": review leaves the cached class resource alone")
	STATE.new_character(class_id)
	BOOT.new_game = true
	BOOT.class_id = class_id
	root.size = Vector2i(1920, 1080)
	var lab = CAMPAIGN.instantiate()
	root.add_child(lab)
	for frame in 10:
		await physics_frame
	var hero = lab.player
	var game = lab.game
	var state = game.state
	_check(game.zone_id() == "crownsfall" and state.class_id == class_id, "Campaign starts in Crownsfall")
	_check(_shared_loadout(hero), "Campaign uses the shared rig, outfit and both hand props")
	if not _shared_loadout(hero):
		quit(1)
		return
	await _capture(class_id + "_crownsfall")

	var weapon: String = state.gear["weapon"]["uid"]
	var has_offhand := class_id == "cleric"
	_check(state.gear.has("offhand") == has_offhand, "Starter items use the regular inventory slots")
	_check(state.unequip("weapon").is_empty(), "Unequips the weapon through inventory")
	game.apply_stats()
	_check(_prop(hero, "weapon") == null and (_prop(hero, "offhand") != null) == has_offhand,
		"Weapon unequip clears the corresponding hand props")
	_check(state.equip(weapon).is_empty(), "Re-equips the original weapon through inventory")
	game.apply_stats()
	_check(_shared_loadout(hero), "Weapon re-equip restores the same class look")

	var helmet := SYSTEMS.make_item(1, 0.0, "helm", class_id)
	_check(state.add_item(helmet) and state.equip(helmet.uid).is_empty(), "Equips the sallet through inventory")
	game.apply_stats()
	_check(_prop(hero, "helm") != null, "Sallet mounts on the shared head")
	# Lift only the disposable fixture to exercise all six authored skills.
	state.level = 12
	state.skill_points = 2
	state.unlock_skills()
	var starter_id := "twin_cut" if class_id == "rogue" else "smite"
	var modifier := "venom" if class_id == "rogue" else "searing"
	_check(state.rank_up(starter_id).is_empty() and state.rank_up(starter_id).is_empty()
		and state.choose_mod(starter_id, modifier).is_empty(), "Adds skill ranks and selects the existing rank-three upgrade")
	game.apply_stats(true)
	await lab.travel_to("kingsroad_fields", [760, 1527])
	_check(game.zone_id() == "kingsroad_fields" and _shared_loadout(hero), "Kingsroad transition keeps the class appearance")
	var target = _find_target(lab)
	_check(target != null, "Finds clear ground beside an ordinary Act 1 enemy")
	if target == null:
		quit(1)
		return
	for enemy in game.monsters:
		enemy.set_physics_process(false)
	var start: Vector3 = hero.global_position
	await _dodge(lab, start, target.global_position)
	for definition in SKILLS.defs(class_id):
		await _use_skill(lab, target, start, definition["id"])

	game._on_hero_died()
	_check(game.dead and hero.animation.current_animation == "Dead", "Death uses the shared rig's death animation")
	game.ui.close_panel()
	game.respawn()
	while lab.zone_traveling:
		await physics_frame
	_check(not game.dead and game.zone_id() == "crownsfall" and hero.hp == hero.max_hp, "Respawns in Crownsfall at full health")
	var saved := STATE.load_saved()
	_check(saved != null and saved.class_id == class_id and saved.gear["weapon"].uid == weapon
		and saved.gear["helm"].uid == helmet.uid and saved.gear.has("offhand") == has_offhand,
		"Save retains the class and actual equipped item IDs")
	_check(saved != null and saved.rank(starter_id) == 3 and saved.skill_mod(starter_id) == modifier
		and saved.bar.has(starter_id), "Save retains skill rank, upgrade and action bar binding")
	lab.queue_free()
	await create_timer(.3).timeout
	var reloaded = CAMPAIGN.instantiate()
	root.add_child(reloaded)
	for frame in 8:
		await physics_frame
	_check(reloaded.game.state.class_id == class_id and _shared_loadout(reloaded.player) and _prop(reloaded.player, "helm") != null,
		"Normal resume reconstructs the outfit, hand props and sallet")
	await _capture(class_id + "_resumed")
	reloaded.queue_free()
	await create_timer(.3).timeout
	print("SHARED MELEE CAMPAIGN %s: %d checks, %d failures" % [class_id, checks, failures])
	quit(1 if failures else 0)

func _shared_loadout(hero: Node) -> bool:
	if hero.class_data.outfit == null or hero.body.find_child("SharedHero", true, false) == null or not hero.terrain_ik_available:
		return false
	var body := hero.body.find_child("char1", true, false) as MeshInstance3D
	var material := body.get_surface_override_material(0) as BaseMaterial3D
	return (material != null and material.albedo_texture == hero.class_data.outfit.albedo
		and material.metallic_texture == hero.class_data.outfit.metallic_roughness
		and _prop(hero, "weapon") != null and _prop(hero, "offhand") != null)

func _prop(hero: Node, slot: String) -> Node3D:
	return hero.equipment_sockets.inventory_models.get(slot, {}).get("node") as Node3D

func _track_palms(hero: Node) -> bool:
	for slot in ["weapon", "offhand"]:
		var model := _prop(hero, slot)
		var palm := PREVIEW.RIGHT_PALM if slot == "weapon" else PREVIEW.LEFT_PALM
		var hand: BoneAttachment3D = hero.equipment_sockets.get_socket(slot)
		if model == null or not model.is_visible_in_tree() or model.global_position.distance_to(hand.to_global(palm)) > .002:
			return false
	return true

func _dodge(lab: Node3D, start: Vector3, enemy_at: Vector3) -> void:
	var hero = lab.player
	var away := (start - enemy_at) * Vector3(1.0, 0.0, 1.0)
	hero.aim_point = start + away.normalized() * 3.0
	hero.last_face = away.normalized()
	hero.dodge_toward_aim()
	var started: bool = hero.dodge_t > 0.0 and hero.animation.current_animation == "Roll_Dodge"
	var followed := true
	while hero.dodge_t > 0.0:
		await physics_frame
		followed = followed and _track_palms(hero)
	_check(started and followed, "Both hand props track the palms through the normal dodge")
	hero.global_position = start
	hero.velocity = Vector3.ZERO
	lab.zone_last_ok = start

func _find_target(lab: Node3D):
	for enemy in lab.game.monsters:
		if enemy.elite or enemy.boss or not enemy.is_alive():
			continue
		var end := Vector2(enemy.global_position.x, enemy.global_position.z)
		for direction in 8:
			var start := end + Vector2.RIGHT.rotated(TAU * direction / 8.0) * 1.4
			var position := Vector3(start.x, 0.08, start.y)
			if lab.zone_walkable(position) and lab.zone_line_clear(start, end):
				lab.player.global_position = position
				lab.zone_last_ok = position
				return enemy
	return null

func _use_skill(lab: Node3D, target: Node3D, start: Vector3, id: String) -> void:
	var hero = lab.player
	var game = lab.game
	while hero.attack_t > 0.0 or hero.attack_cd > 0.0:
		await physics_frame
	hero.global_position = start
	hero.velocity = Vector3.ZERO
	lab.zone_last_ok = start
	hero.stop_moving()
	hero.aim_point = target.global_position
	hero.hp = hero.max_hp * 0.50
	hero.mana = hero.max_mana
	target.hp = 5000.0
	target.max_hp = 5000.0
	game.buff_t = 0.0
	game.ward = 0.0
	var definition: Dictionary = game.skill_def(id)
	var before_mana: float = hero.mana
	var used: bool = game.use_skill(id)
	var expected_cooldown := float(definition["cd"])
	var started_cooldown: float = game.skill_cd_frac(id)
	_check(used and is_equal_approx(hero.mana, before_mana - float(definition["cost"]))
		and (started_cooldown > 0.0) == (expected_cooldown > 0.0), id + " starts with its configured mana cost and cooldown")
	if not used:
		return
	var kind := String(definition["anim"])
	if kind in ["Slash", "Cleave"]:
		_check(hero.animation.current_animation == "Move_" + kind, id + " uses its class-specific attack trim")
	var tracked := _track_palms(hero)
	while hero.attack_t > 0.0:
		await physics_frame
		tracked = tracked and _track_palms(hero)
	if definition["shape"] == "ground":
		await create_timer(float(definition.get("delay", .5)) + .17).timeout
	var resolved := false
	match definition["shape"]:
		"blink":
			resolved = hero.global_position.distance_to(start) >= 1.0 and lab.zone_walkable(hero.global_position)
		"buff":
			resolved = game.buff_t > 0.0 and hero.hp > hero.max_hp * .50
		"ward":
			resolved = game.ward > 0.0
		_:
			resolved = target.hp < 5000.0
	_check(resolved, id + " applies its real effect to the campaign state")
	_check(tracked, id + " keeps both props mounted throughout the move")

func _capture(label: String) -> void:
	if shots.is_empty():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_jpg(shots.path_join(label + ".jpg"), .87) == OK, label + ": rendered campaign capture")
