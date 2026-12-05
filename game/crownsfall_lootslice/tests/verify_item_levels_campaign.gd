extends SceneTree
## The authenticated Campaign fixture must run with disposable XDG_DATA_HOME.
const BOOT := preload("res://scripts/game/game_boot.gd")
const GAME := preload("res://scenes/game.tscn")
const STATE := preload("res://scripts/game/game_state.gd")
const SYSTEMS := preload("res://scripts/systems.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(passed: bool, message: String) -> void:
	checks += 1
	if not passed: failures += 1
	print(("PASS " if passed else "FAIL ") + message)

func _run() -> void:
	BOOT.class_id = "warrior"
	BOOT.new_game = true
	var lab := GAME.instantiate()
	root.add_child(lab)
	for frame in 12:
		await physics_frame
	var game = lab.game
	var state = game.state
	var reward_id := "Q_A01_02"
	var rarity_expected := int(game.quest_def(reward_id)["reward"]["item_rarity"])
	# Force the existing Ready state to test actual reward creation without running the full route.
	state.set_quest(reward_id, "ready")
	var initial_size: int = state.bag.size()
	game.complete_quest(reward_id)
	check(state.bag.size() == initial_size + 1, "Campaign turn-in inserts one equipment reward")
	if state.bag.size() > initial_size:
		var reward: Dictionary = state.bag.back()
		check(reward.rarity == rarity_expected, "Campaign turn-in uses the authored rarity")
		check(reward.item_level == reward.level, "A reward without an authored item level uses the current character level")
		game.ui._show_tip(reward)
		await process_frame
		var copy := ""
		for label in game.ui.tip.find_children("*", "RichTextLabel", true, false):
			copy += label.get_parsed_text()
		check("Item Level %d" % reward.item_level in copy and "Requires Level %d" % reward.level in copy,
			"Campaign item tooltip reads the real item level and equip requirement")
		var boosted := SYSTEMS.make_item(1, 0.0, "weapon", "warrior", 4, 2)
		check(state.add_item(boosted) and state.save(), "The real save writes a higher item level")
		var reloaded := STATE.load_saved()
		var slot: int = reloaded.bag.find_custom(func(item): return item.uid == boosted.uid)
		check(slot >= 0 and reloaded.bag[slot].item_level == 4 and reloaded.bag[slot].level == 1,
			"The real save reloads both levels independently")
	var wanted := {"weapon": "crownguard_sword", "armor": "citadel_cuirass"}
	var pieces := {}
	seed(94)
	for i in 180:
		var item := SYSTEMS.make_item(1, 0.0, "", "warrior", 6, 2)
		if wanted.get(item.slot, "") == item.get("base_id", "") and wanted.has(item.slot):
			pieces[item.slot] = item
	check(pieces.size() == 2, "The playable campaign rolls both a painted sword and a painted cuirass")
	for slot in pieces:
		var item: Dictionary = pieces[slot]
		var drop: Node3D = game.spawn_loot({"kind": "item", "item": item}, lab.player.global_position + Vector3(1, 0, 0))
		var expected := "%s.png" % item.base_id
		check(drop.icon != null and drop.icon.texture.resource_path.ends_with(expected), "Ground drop shows " + expected)
		check(game._pickup(drop) and state.equip(item.uid) == "", "Player picks up and equips " + String(item.base_id))
		check(game.ui._portrait(state.gear[slot]).resource_path.ends_with(expected), "The equipped slot shows " + expected)
	game.apply_stats()
	state.save()
	var equipped := STATE.load_saved()
	check(equipped.gear.get("weapon", {}).get("base_id") == "crownguard_sword"
		and equipped.gear.get("armor", {}).get("base_id") == "citadel_cuirass",
		"Equipped sword and armor retain their exact variant IDs after save and reload")
	print("AOTL ITEM CAMPAIGN RESULT %d checks, %d failures" % [checks, failures])
	lab.queue_free()
	await process_frame
	quit(1 if failures else 0)
