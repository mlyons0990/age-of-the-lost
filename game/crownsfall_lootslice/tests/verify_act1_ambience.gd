extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var state = load("res://scripts/game/game_state.gd")
	var boot = load("res://scripts/game/game_boot.gd")
	state.new_character("warrior")
	boot.class_id = "warrior"
	boot.new_game = true
	var lab = load("res://scenes/game.tscn").instantiate()
	root.add_child(lab)
	for frame in 6:
		await physics_frame
	var controller = lab.get_node("LivingWorldController")
	_check(controller.get_child_count() == 12, "Crownsfall builds twelve authored effects")
	var falls := controller.get_node_or_null("citadel_falls_water") as MeshInstance3D
	var mist := controller.get_node_or_null("citadel_falls_drift") as CPUParticles3D
	var lamp := controller.get_node_or_null("bluebanner_lamp_1/ActorLight") as OmniLight3D
	var voice: AudioStreamPlayer3D = falls.get_node_or_null("WaterAudio") if falls != null else null
	if falls == null or mist == null or lamp == null or voice == null:
		lab.queue_free()
		quit(1)
		return
	var material := falls.material_override as ShaderMaterial
	_check(falls.mesh.get_surface_count() == 1, "The animated water uses a triangulated artwork mask")
	_check(voice.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "The falls use a looping positional stream")
	_focus(lab, falls.global_position)
	controller.configure(3, false)
	await create_timer(0.36).timeout
	_check(falls.visible and float(material.get_shader_parameter("phase")) > 0.1, "Nearby water animates")
	_check(voice.playing and voice.volume_db > -28.0, "Nearby water audio fades in")
	_check(mist.emitting and mist.amount == 20, "High quality uses the full mist particle budget")
	var phase: float = material.get_shader_parameter("phase")
	controller.configure(3, true)
	await create_timer(0.12).timeout
	_check(not falls.visible and float(material.get_shader_parameter("phase")) == phase, "Reduced motion stops water movement")
	_check(voice.playing, "Reduced motion preserves ambient audio")
	controller.set_ambience_volume(0.0)
	await create_timer(1.4).timeout
	_check(not voice.playing, "Muting ambience fades and stops the voice")
	controller.set_ambience_volume(0.65)
	await create_timer(0.36).timeout
	_check(voice.playing, "Restoring ambience volume restarts the nearby stream")
	_focus(lab, falls.global_position + Vector3.RIGHT * 30.0)
	await create_timer(1.5).timeout
	_check(not voice.playing and not falls.visible, "Distant water stops drawing and the voice fades out")
	_focus(lab, lamp.global_position)
	controller.configure(3, false)
	await create_timer(0.12).timeout
	var energy := lamp.light_energy
	await create_timer(0.28).timeout
	_check(lamp.is_visible_in_tree() and absf(energy - lamp.light_energy) > 0.001, "The nearby lamp varies its warm actor light")
	controller.configure(3, true)
	await create_timer(0.15).timeout
	_check(is_equal_approx(lamp.light_energy, 0.25), "Reduced motion keeps lamp light steady")
	controller.configure(1, false)
	_check(not lamp.visible and lamp.get_parent().get_node("PaintedGlow").is_visible_in_tree(), "Low quality retains the painted glow and omits local actor lighting")

	# Exercise the same option callbacks a player changes through the settings panel.
	lab.game.ui.open_options("game")
	var panel: Control = lab.game.ui.panel
	var sliders := panel.find_children("*", "Slider", true, false)
	_check(sliders.size() >= 3, "Game options exposes the ambience volume and quality sliders")
	if sliders.size() >= 3:
		sliders[1].value = 0.4
		sliders[2].value = 2
	for checkbox in panel.find_children("*", "CheckBox", true, false):
		if checkbox.text == "Reduce environmental motion":
			checkbox.button_pressed = true
			break
	lab.game.ui.close_panel()
	var save = load("res://scripts/three_d/aotl_save.gd").open()
	_check(save.get_value("settings", "ambience_reduced_motion", false) and controller.reduced_motion and
		is_equal_approx(float(save.get_value("settings", "ambience_volume", 0.0)), 0.4),
		"Ambience volume and reduced motion persist through the existing settings store")
	_check(is_equal_approx(controller.ambience_volume, 0.4) and controller.quality == 2, "Changing the options applies ambience settings")
	_check(not paused, "Closing options resumes the game")
	await lab.travel_to("highward_steps", [6700, 5300])
	await process_frame
	_check(not is_instance_valid(voice) and controller.get_child_count() == 0, "Leaving Crownsfall frees its water audio and effects")
	await lab.travel_to("sunken_chapel", [760, 1866])
	await process_frame
	_check(controller.get_child_count() == 7 and controller.has_node("chapel_basin"), "Sunken Chapel loads its own flooded-scene profile")
	var brazier := controller.get_node_or_null("altar_brazier/ActorLight") as OmniLight3D
	_check(brazier != null and is_equal_approx(brazier.omni_range, 4.0), "The chapel altar brazier has its own light range")
	await lab.travel_to("crownsfall", [6250, 700])
	await process_frame
	_check(controller.get_child_count() == 12, "Returning rebuilds each authored effect once")
	lab.queue_free()
	for frame in 3:
		await process_frame
	print("CROWNSFALL AMBIENCE: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)

func _focus(lab: Node3D, point: Vector3) -> void:
	lab.set_physics_process(false)
	lab.get("player").global_position = point + Vector3.UP * 0.08
	lab.set("zone_last_ok", point)
	lab.set("zone_cam_focus", Vector3.INF)
