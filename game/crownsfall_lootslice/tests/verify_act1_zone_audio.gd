extends SceneTree

const SAVE := preload("res://scripts/three_d/aotl_save.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print(("PASS " if condition else "FAIL ") + message)

func _active(mixer: Node, layer: String) -> AudioStreamPlayer:
	var channel: Dictionary = mixer.get("_channels")[layer]
	return channel.voices[channel.active] if channel.active >= 0 else null

func _playing(mixer: Node, bus: StringName) -> int:
	var total := 0
	for voice in mixer.get_children():
		if voice is AudioStreamPlayer and voice.bus == bus and voice.playing:
			total += 1
	return total

func _voice_power(mixer: Node, bus: StringName) -> float:
	var power := 0.0
	for voice in mixer.get_children():
		if voice is AudioStreamPlayer and voice.bus == bus and voice.playing:
			var gain := db_to_linear(voice.volume_db)
			power += gain * gain
	return power

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var built: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign_built.json"))
	var unique := {}
	var zones := 0
	for zone in built:
		if zone != "crownsfall" and not String(built[zone].zid).begins_with("ACT01_"):
			continue
		zones += 1
		for layer in ["ambience", "music"]:
			var path := "res://assets/zone_audio/%s_%s.ogg" % [zone, layer]
			var stream := load(path) as AudioStreamOggVorbis
			var digest := FileAccess.get_sha256(path)
			var unique_clip := not digest.is_empty() and not unique.has(digest)
			_check(stream != null and stream.get_length() > 8.0 and unique_clip, "%s has a distinct %s loop" % [zone, layer])
			unique[digest] = true
	_check(zones == 28 and unique.size() == 56, "All 28 Act 1 zones have both loops")

	var state = load("res://scripts/game/game_state.gd")
	var boot = load("res://scripts/game/game_boot.gd")
	state.new_character("warrior")
	boot.class_id = "warrior"
	boot.new_game = true
	var lab = load("res://scenes/game.tscn").instantiate()
	root.add_child(lab)
	await create_timer(1.1).timeout
	var mixer: Node = lab.get_node("ZoneAudio")
	var music := _active(mixer, "music")
	var ambience := _active(mixer, "ambience")
	_check(music != null and ambience != null and music.playing and ambience.playing, "Crownsfall starts music and ambience together")
	_check(music.stream.loop and ambience.stream.loop, "Both layers remain looped")
	var effects_index := AudioServer.get_bus_index(&"AOTL Effects")
	_check(lab.game.sfx[0].bus == &"AOTL Effects", "Existing player and combat effects use their own bus")
	_check(AudioServer.get_bus_volume_db(effects_index) > AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"AOTL Music")) and
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"AOTL Music")) >= AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"AOTL Ambience")),
		"Default mixer puts effects first and music slightly above ambience")

	lab.game.ui.open_options("audio")
	await process_frame
	var controls: Array = lab.game.ui.panel.find_children("*", "Slider", true, false)
	_check(controls.size() == 4, "Audio Options has Master, Effects, Music and Ambience sliders")
	if controls.size() == 4:
		controls[1].value = 0.86
		controls[2].value = 0.0
		controls[3].value = 0.47
	lab.game.ui.close_panel()
	var saved := SAVE.open()
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"AOTL Music")) and not AudioServer.is_bus_mute(AudioServer.get_bus_index(&"AOTL Ambience")),
		"Muting music leaves ambience audible")
	_check(is_equal_approx(float(saved.get_value("settings", "effects_volume", -1.0)), 0.86) and
		is_equal_approx(float(saved.get_value("settings", "music_volume", -1.0)), 0.0) and
		is_equal_approx(float(saved.get_value("settings", "ambience_volume", -1.0)), 0.47), "Audio sliders persist independently")
	mixer.call("set_channel", &"AOTL Music", 0.68)

	await lab.travel_to("kingsroad_fields", [760, 1527])
	_check(mixer.get("current_zone") == "kingsroad_fields" and _active(mixer, "music") != music and _active(mixer, "ambience") != ambience,
		"Actual zone travel selects the Kingsroad pair")
	_check(_playing(mixer, &"AOTL Music") == 2 and _playing(mixer, &"AOTL Ambience") == 2,
		"Both layers crossfade with outgoing and incoming voices")
	for bus in [&"AOTL Music", &"AOTL Ambience"]:
		var power := _voice_power(mixer, bus)
		_check(absf(power - 1.0) < 0.05, "%s stays within 5%% of its settled power during travel (%.3f)" % [bus, power])
	await create_timer(1.0).timeout
	_check(_playing(mixer, &"AOTL Music") == 1 and _playing(mixer, &"AOTL Ambience") == 1,
		"Completed fades stop the outgoing voices")
	var kingsroad_music := _active(mixer, "music")
	mixer.call("enter_zone", "kingsroad_fields")
	_check(_active(mixer, "music") == kingsroad_music, "Entering the same zone ID keeps the score playing")
	mixer.call("enter_zone", "sunken_chapel")
	mixer.call("enter_zone", "saltmarrow")
	await create_timer(1.0).timeout
	_check(_playing(mixer, &"AOTL Music") == 1 and _playing(mixer, &"AOTL Ambience") == 1,
		"Rapid changes do not leave stacked voices")
	mixer.call("enter_zone", "unknown_test_zone")
	await create_timer(1.0).timeout
	_check(_playing(mixer, &"AOTL Music") == 0 and _playing(mixer, &"AOTL Ambience") == 0,
		"A zone without an Act 1 profile fades both layers out")
	mixer.call("enter_zone", "crownsfall")
	await create_timer(0.3).timeout
	lab.queue_free()
	await create_timer(0.4).timeout
	_check(not is_instance_valid(mixer), "Freeing the scene retires the active loop players")
	print("ACT 1 ZONE AUDIO: ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)
