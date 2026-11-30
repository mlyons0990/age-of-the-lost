extends Node
## Two independent loop layers, each with one incoming and one outgoing voice.

const SAVE := preload("res://scripts/three_d/aotl_save.gd")
const LIBRARY := "res://assets/zone_audio/"
const FADE_SECONDS := 0.9
const EFFECTS_BUS := &"AOTL Effects"
const MUSIC_BUS := &"AOTL Music"
const AMBIENCE_BUS := &"AOTL Ambience"
const SETTINGS := {
	EFFECTS_BUS: ["effects_volume", 1.0],
	MUSIC_BUS: ["music_volume", 0.50],
	AMBIENCE_BUS: ["ambience_volume", 0.48],
}

var current_zone := ""
var _channels: Dictionary = {}

func _ready() -> void:
	var config := SAVE.open()
	for channel in SETTINGS:
		if AudioServer.get_bus_index(channel) < 0:
			AudioServer.add_bus()
			var last := AudioServer.bus_count - 1
			AudioServer.set_bus_name(last, channel)
			AudioServer.set_bus_send(last, &"Master")
		set_channel(channel, float(config.get_value("settings", SETTINGS[channel][0], SETTINGS[channel][1])))

	for layer in ["music", "ambience"]:
		var bus := MUSIC_BUS if layer == "music" else AMBIENCE_BUS
		var voices: Array[AudioStreamPlayer] = []
		for index in 2:
			var voice := AudioStreamPlayer.new()
			voice.name = "%s_%d" % [layer.capitalize(), index + 1]
			voice.bus = bus
			voice.volume_db = -80.0
			add_child(voice)
			voices.append(voice)
		_channels[layer] = {"voices": voices, "active": -1, "transition": null}

	var game := get_parent()
	game.connect("zone_changed", enter_zone)
	game.ready.connect(func(): enter_zone(String(game.get("painted_zone"))), CONNECT_ONE_SHOT)

func get_channel(channel: StringName) -> float:
	var bus := AudioServer.get_bus_index(channel)
	if bus < 0 or AudioServer.is_bus_mute(bus):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(bus))

func set_channel(channel: StringName, value: float) -> void:
	var bus := AudioServer.get_bus_index(channel)
	if bus < 0 or not SETTINGS.has(channel):
		return
	var level := clampf(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(level, 0.0001)))
	AudioServer.set_bus_mute(bus, level == 0.0)

func save_channel(channel: StringName, value: float) -> void:
	if not SETTINGS.has(channel):
		return
	set_channel(channel, value)
	var config := SAVE.open()
	config.set_value("settings", SETTINGS[channel][0], clampf(value, 0.0, 1.0))
	SAVE.commit(config)

func enter_zone(raw_zone: String) -> void:
	var zone := raw_zone.get_file().get_basename()
	if zone == current_zone:
		return
	current_zone = zone
	for layer in _channels:
		var path := LIBRARY + zone + "_" + String(layer) + ".ogg"
		var track: AudioStreamOggVorbis = load(path) if ResourceLoader.exists(path, "AudioStreamOggVorbis") else null
		if track != null:
			track.loop = true
		_crossfade(String(layer), track)

func _crossfade(layer: String, incoming: AudioStreamOggVorbis) -> void:
	var channel: Dictionary = _channels[layer]
	var previous: Tween = channel.transition
	if previous != null:
		previous.kill()

	var voices: Array[AudioStreamPlayer] = channel.voices
	var next := -1
	if incoming != null:
		next = 0 if not voices[0].playing or (voices[1].playing and voices[0].volume_db <= voices[1].volume_db) else 1
	if next >= 0:
		voices[next].stop()
		voices[next].stream = incoming
		voices[next].volume_db = -80.0
		voices[next].play()
	channel.active = next

	if not voices[0].playing and not voices[1].playing:
		channel.transition = null
		return
	var tween := create_tween().set_parallel(true)
	channel.transition = tween
	for index in voices.size():
		var voice := voices[index]
		if not voice.playing:
			continue
		var target := 1.0 if index == next else 0.0
		# Blend power so two unrelated loops do not dip at the midpoint.
		var initial_gain := db_to_linear(voice.volume_db)
		tween.tween_method(_apply_power.bind(voice), initial_gain * initial_gain, target, FADE_SECONDS)
	tween.chain().tween_callback(_finish_transition.bind(layer, next))

func _finish_transition(layer: String, active: int) -> void:
	var channel: Dictionary = _channels[layer]
	var voices: Array[AudioStreamPlayer] = channel.voices
	for index in voices.size():
		if index != active:
			voices[index].stop()
			voices[index].stream = null
	channel.transition = null

func _apply_power(power: float, voice: AudioStreamPlayer) -> void:
	voice.volume_db = linear_to_db(maxf(sqrt(power), 0.0001))

func _exit_tree() -> void:
	for channel in _channels.values():
		var transition: Tween = channel.transition
		if transition != null:
			transition.kill()
		channel.transition = null
		for voice in channel.voices:
			voice.stop()
			voice.stream = null
	_channels.clear()
