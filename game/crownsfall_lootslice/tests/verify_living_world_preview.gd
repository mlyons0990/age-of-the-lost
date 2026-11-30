extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print(("PASS " if condition else "FAIL ") + label)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var state = load("res://scripts/game/game_state.gd")
	var boot = load("res://scripts/game/game_boot.gd")
	state.new_character("warrior")
	boot.class_id = "warrior"
	boot.new_game = true
	var lab = load("res://scenes/game.tscn").instantiate()
	root.add_child(lab)
	var controller = lab.get_node("LivingWorldController")
	await process_frame
	_check(controller.get_child_count() == 12, "Crownsfall binds its authored effects")
	if controller.get_child_count() != 12:
		lab.free()
		quit(1)
		return
	var mist := controller.get_node("citadel_falls_drift") as CPUParticles3D
	lab.player.global_position = mist.global_position
	controller.configure(3, false)
	_check(mist.emitting and mist.amount == 20, "Nearby mist uses the high-quality particle budget")
	controller.configure(1, false)
	_check(mist.emitting and mist.amount == 6, "Low quality uses the lower particle budget")
	controller.configure(3, true)
	_check(not mist.emitting and not mist.visible, "Reduced motion hides the cosmetic effect")
	controller.configure(0, false)
	_check(not mist.emitting, "Turning ambience off disables emission")
	lab.player.global_position = mist.global_position + Vector3.RIGHT * 30.0
	controller.configure(2, false)
	_check(not mist.emitting, "Distant emitters stay inactive")

	var opening_quest: String = lab.game_state.quest_state("Q_A01_01")
	await lab.travel_to("highward_steps", [6700, 5300])
	await process_frame
	_check(not is_instance_valid(mist) and controller.get_child_count() == 0, "Leaving the zone frees its emitter")
	await lab.travel_to("crownsfall", [6250, 700])
	await process_frame
	_check(controller.get_child_count() == 12, "Returning recreates the profile once")
	_check(lab.game_state.quest_state("Q_A01_01") == opening_quest, "The cosmetic lifecycle preserves the opening quest")
	lab.free()
	await process_frame
	print("LIVING WORLD PREVIEW: ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)
