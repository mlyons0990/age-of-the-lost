extends SceneTree
## Uses the real campaign scene with a disposable save directory.
const BOOT := preload("res://scripts/game/game_boot.gd")
const GAME := preload("res://scenes/game.tscn")
const SYS := preload("res://scripts/systems.gd")
const STATE := preload("res://scripts/game/game_state.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	BOOT.class_id = "warrior"
	BOOT.new_game = true
	var lab := GAME.instantiate()
	root.add_child(lab)
	for i in 12:
		await physics_frame
	var game = lab.game
	var item := SYS.make_item(1, 0.0, "weapon", "warrior", 22, 2)
	check(game.state.add_item(item) and game.state.equip(item.uid) == "", "Campaign inventory equips the rolled weapon")
	game.apply_stats()
	var expected: Dictionary = game.state.stats()
	check(is_equal_approx(float(game.stats.dmg), float(expected.dmg)), "Live combat reads the affixed player's derived damage")
	var without: Dictionary = game.state.gear.duplicate(true)
	without["weapon"].erase("affixes")
	check(expected.dmg > SYS.derive(game.state.level, without, {}, "warrior").dmg, "The affix contributes to the equipped player's damage")
	game.ui._show_tip(item)
	await process_frame
	var copy := ""
	for node in game.ui.tip.find_children("*", "RichTextLabel", true, false):
		copy += node.get_parsed_text()
	check("Physical Damage" in copy and "Tier " in copy and "Item Level 22" in copy, "The campaign tooltip displays the validated tier and item level")
	check(game.state.save(), "Campaign save writes the equipped affixes")
	var reloaded := STATE.load_saved()
	check(reloaded.gear.weapon.uid == item.uid and reloaded.gear.weapon.affixes == item.affixes, "Campaign reload preserves the UID and exact rolls")
	lab.queue_free()
	await process_frame
	print("CAMPAIGN AFFIX RESULT %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func check(passed: bool, text: String) -> void:
	checks += 1
	if not passed: failures += 1
	print(("PASS " if passed else "FAIL ") + text)
