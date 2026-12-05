extends SceneTree

const BOOT := preload("res://scripts/game/game_boot.gd")
const GAME := preload("res://scenes/game.tscn")
const STATE := preload("res://scripts/game/game_state.gd")
const SYS := preload("res://scripts/systems.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	BOOT.class_id = "mage"
	BOOT.new_game = true
	var lab := GAME.instantiate()
	root.add_child(lab)
	for i in 12:
		await physics_frame
	var game = lab.game
	var wanted := {"hood": "aurelian_hood", "wraps": "aurelian_gloves", "slippers": "aurelian_slippers", "belt": "aurelian_sash"}
	var rolled := {}
	seed(273)
	for n in 260:
		var item := SYS.make_item(1, 0.0, "", "mage", 8, 2)
		if wanted.has(item.slot) and wanted[item.slot] == item.get("base_id"):
			rolled[item.slot] = item
	check(rolled.size() == wanted.size(), "Mage can roll all four cloth accessory bases")
	for item in rolled.values():
		var drop: Node3D = game.spawn_loot({"kind": "item", "item": item}, lab.player.global_position + Vector3(1, 0, 0))
		var portrait := "%s.png" % item.base_id
		check(drop.icon != null and drop.icon.texture.resource_path.ends_with(portrait), "Ground portrait matches " + String(item.base_id))
		check(game._pickup(drop) and game.state.equip(item.uid) == "", "Pick up and equip " + String(item.base_id))
		var worn: Dictionary = game.state.gear.get(SYS.default_slot(item), {})
		check(worn.get("uid") == item.uid and game.ui._portrait(worn).resource_path.ends_with(portrait), "Equipped slot uses its own portrait")
	game.apply_stats()
	check(game.state.save(), "Campaign writes the equipped accessory set")
	var loaded := STATE.load_saved()
	for item in rolled.values():
		var saved: Dictionary = loaded.gear.get(SYS.default_slot(item), {})
		check(saved.get("uid") == item.uid and saved.get("base_id") == item.base_id, "Campaign reload preserves " + String(item.base_id))
	lab.queue_free()
	await process_frame
	print("CAMPAIGN ACCESSORIES RESULT %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func check(passed: bool, detail: String) -> void:
	checks += 1
	if not passed: failures += 1
	print(("PASS " if passed else "FAIL ") + detail)
