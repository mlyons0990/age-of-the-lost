extends Node3D
## Cosmetic environment effects for the current painted zone.

const PROFILE_DIR := "res://data/living_world/"
const PARTICLE_COUNTS := [0, 6, 12, 20]
const MAX_EMITTERS := 12
const SAVE := preload("res://scripts/three_d/aotl_save.gd")
const WATER_SHADER := preload("res://shaders/living_world_water.gdshader")
const WATER_LOOP := preload("res://scripts/living_world/water_loop.gd")

var preview_enabled := false
var quality := 2
var reduced_motion := false
var ambience_volume := 0.65
var _rig: Node3D
var _emitters: Dictionary = {}
var _loops: Dictionary = {}

func _ready() -> void:
	if not "--living-world-preview" in OS.get_cmdline_user_args():
		set_process(false)
		return
	preview_enabled = true
	var config := SAVE.open()
	configure(int(config.get_value("settings", "ambience_quality", 2)),
		bool(config.get_value("settings", "ambience_reduced_motion", false)))
	set_ambience_volume(float(config.get_value("settings", "ambience_volume", 0.65)))
	_rig = get_parent()
	_rig.connect("zone_changed", _enter_zone)
	_rig.ready.connect(_initial_zone, CONNECT_ONE_SHOT)

func _initial_zone() -> void:
	_enter_zone(String(_rig.get("painted_zone")))

func _enter_zone(zone_id: String) -> void:
	_clear_emitters()
	var path := PROFILE_DIR + zone_id.get_file().get_basename() + ".json"
	if not FileAccess.file_exists(path):
		return
	var profile = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not profile is Dictionary or profile.get("schema") != 1 or profile.get("zone") != zone_id:
		push_warning("Invalid Living World profile: " + path)
		return
	var entries = profile.get("emitters", [])
	if not entries is Array:
		return
	for entry in entries:
		if _emitters.size() >= MAX_EMITTERS:
			break
		if not entry is Dictionary:
			continue
		var id := String(entry.get("id", ""))
		if id.is_empty() or _emitters.has(id):
			continue
		var record := _make_emitter(entry)
		if not record.is_empty():
			record.node.name = id
			_emitters[id] = record
	_refresh_emitters(0.0)

func _make_emitter(entry: Dictionary) -> Dictionary:
	var kind := String(entry.get("kind", ""))
	var record := {
		"kind": kind,
		"radius": clampf(float(entry.get("radius_m", 17.0)), 1.0, 28.0),
		"phase": 0.0,
		"offset": float(int(entry.get("seed", 0)) % 10000) * 0.018,
	}
	match kind:
		"fall_mist":
			var at := _art_position(entry.get("at_px", []))
			if not at.is_finite():
				return {}
			var mist := _make_mist(int(entry.get("seed", 0)))
			add_child(mist)
			mist.global_position = at + Vector3.UP * clampf(float(entry.get("height_m", 0.35)), 0.0, 4.0)
			record.node = mist
		"fall_water", "fountain_water":
			var water := _make_water(entry.get("polygon_px", []), kind == "fall_water")
			if water == null:
				return {}
			record.node = water
			record.intensity = 0.26 if kind == "fall_water" else 0.34
			if entry.get("audio", false):
				record.audio = _add_water_audio(water, kind == "fall_water", record.radius)
		"lamp", "sconce", "canal_lantern", "brazier":
			var bulb := _art_position(entry.get("at_px", []))
			var base := _art_position(entry.get("base_px", []))
			if not bulb.is_finite() or not base.is_finite():
				return {}
			var emitter := Node3D.new()
			add_child(emitter)
			emitter.global_position = base
			var light := OmniLight3D.new()
			light.name = "ActorLight"
			light.light_color = Color("#ffad66") if kind in ["sconce", "brazier"] else Color("#ffcb86")
			light.light_energy = 0.25
			light.omni_range = 4.0 if kind == "brazier" else 3.2
			light.shadow_enabled = false
			light.position.y = clampf(float(entry.get("height_m", 1.5)), 0.2, 4.0)
			emitter.add_child(light)
			var halo := _make_halo()
			halo.name = "PaintedGlow"
			emitter.add_child(halo)
			halo.global_position = bulb + Vector3.UP * 0.016
			record.node = emitter
			record.light = light
			record.halo = halo
			record.tint = light.light_color
			record.energy = 0.34 if kind == "brazier" else 0.25
		_:
			return {}
	return record

func _art_position(point: Array) -> Vector3:
	if point.size() != 2:
		return Vector3.INF
	var zone: Dictionary = _rig.get("zone")
	var size: Array = zone.get("size", [])
	if size.size() != 2 or not Rect2(0, 0, float(size[0]), float(size[1])).has_point(Vector2(float(point[0]), float(point[1]))):
		return Vector3.INF
	return _rig.call("zone_px_to_world", float(point[0]), float(point[1]))

func configure(quality_level: int, reduce_motion: bool) -> void:
	quality = clampi(quality_level, 0, PARTICLE_COUNTS.size() - 1)
	reduced_motion = reduce_motion
	_refresh_emitters(0.0)

func set_ambience_volume(level: float) -> void:
	ambience_volume = clampf(level, 0.0, 1.0)

func _process(delta: float) -> void:
	_refresh_emitters(delta)

func _refresh_emitters(delta: float) -> void:
	if _emitters.is_empty():
		return
	var hero := _rig.get("player") as Node3D
	for id in _emitters:
		var record: Dictionary = _emitters[id]
		var node: Node3D = record.node
		var radius: float = record.radius
		var distance := INF
		if is_instance_valid(hero):
			var difference := hero.global_position - node.global_position
			distance = Vector2(difference.x, difference.z).length()
		var active := quality > 0 and distance < radius
		if active and not reduced_motion:
			record.phase += delta
		match record.kind:
			"fall_mist":
				var mist := node as CPUParticles3D
				var emit := active and not reduced_motion
				var count: int = PARTICLE_COUNTS[quality]
				if emit and mist.amount != count:
					mist.amount = count
				if mist.emitting != emit:
					mist.emitting = emit
				mist.visible = emit
			"fall_water", "fountain_water":
				node.visible = active and not reduced_motion
				if node.visible:
					var material: ShaderMaterial = node.material_override
					material.set_shader_parameter("phase", record.phase)
					material.set_shader_parameter("intensity", float(record.intensity) * (0.65 + quality * 0.115))
				_update_audio(record, distance, radius, active, delta)
			"lamp", "sconce", "canal_lantern", "brazier":
				node.visible = active
				record.light.visible = active and quality >= 2
				if active:
					var flicker := 1.0
					if not reduced_motion:
						var phase: float = record.phase + record.offset
						flicker += 0.08 * sin(phase * 3.1) + 0.035 * sin(phase * 5.3)
					record.light.light_energy = float(record.energy) * flicker
					var tint: Color = record.tint
					tint.a = 0.26 * flicker
					record.halo.material_override.albedo_color = tint

func _update_audio(record: Dictionary, distance: float, radius: float, active: bool, delta: float) -> void:
	var voice: AudioStreamPlayer3D = record.get("audio")
	if voice == null:
		return
	var target := 0.0
	if active:
		target = ambience_volume * (1.0 - smoothstep(radius * 0.28, radius, distance)) * 0.40
	var current := db_to_linear(voice.volume_db)
	var gain := lerpf(current, target, 1.0 - exp(-delta * 5.0))
	voice.volume_db = linear_to_db(maxf(gain, 0.0001))
	if target > 0.001 and not voice.playing:
		voice.play()
	elif target <= 0.001 and gain < 0.002 and voice.playing:
		voice.stop()

func _clear_emitters() -> void:
	for record in _emitters.values():
		var node: Node3D = record.node
		node.hide()
		if node is CPUParticles3D:
			node.emitting = false
		var voice: AudioStreamPlayer3D = record.get("audio")
		if voice != null:
			voice.stop()
		node.queue_free()
	_emitters.clear()

func _make_water(points: Array, is_falls: bool) -> MeshInstance3D:
	if points.size() < 3 or points.size() > 16:
		return null
	var polygon := PackedVector2Array()
	for point in points:
		var wp := _art_position(point)
		if not wp.is_finite():
			return null
		polygon.append(Vector2(wp.x, wp.z))
	var triangles := Geometry2D.triangulate_polygon(polygon)
	if triangles.is_empty():
		return null
	var bounds := Rect2(polygon[0], Vector2.ZERO)
	for point in polygon:
		bounds = bounds.expand(point)
	if bounds.size.x < 0.01 or bounds.size.y < 0.01:
		return null
	var center := bounds.get_center()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in triangles:
		var point := polygon[index]
		surface.set_uv((point - bounds.position) / bounds.size)
		surface.add_vertex(Vector3(point.x - center.x, 0.0, point.y - center.y))
	var overlay := MeshInstance3D.new()
	overlay.mesh = surface.commit()
	overlay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = WATER_SHADER
	material.set_shader_parameter("falls", is_falls)
	material.set_shader_parameter("intensity", 0.26 if is_falls else 0.34)
	overlay.material_override = material
	add_child(overlay)
	overlay.global_position = Vector3(center.x, 0.015, center.y)
	return overlay

func _add_water_audio(node: Node3D, is_falls: bool, extent: float) -> AudioStreamPlayer3D:
	if not _loops.has(is_falls):
		_loops[is_falls] = WATER_LOOP.make(is_falls)
	var voice := AudioStreamPlayer3D.new()
	voice.name = "WaterAudio"
	voice.stream = _loops[is_falls]
	voice.unit_size = 5.0 if is_falls else 2.6
	voice.max_distance = extent + 1.0
	voice.volume_db = -80.0
	node.add_child(voice)
	return voice

func _make_halo() -> MeshInstance3D:
	var halo := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.78, 1.38)
	halo.mesh = plane
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = fade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 32
	texture.height = 32
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_texture = texture
	halo.material_override = material
	return halo

func _make_mist(seed_value: int) -> CPUParticles3D:
	var mist := CPUParticles3D.new()
	mist.emitting = false
	mist.amount = 12
	mist.lifetime = 3.0
	mist.use_fixed_seed = true
	mist.seed = seed_value
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	mist.emission_box_extents = Vector3(0.9, 0.04, 0.36)
	mist.direction = Vector3(0.15, 0.8, 0.4)
	mist.spread = 21.0
	mist.gravity = Vector3.ZERO
	mist.initial_velocity_min = 0.1
	mist.initial_velocity_max = 0.45
	mist.scale_amount_min = 0.32
	mist.scale_amount_max = 0.85
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var radial := Gradient.new()
	radial.set_color(0, Color(0.73, 0.82, 0.84, 0.42))
	radial.set_color(1, Color(0.73, 0.82, 0.84, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = radial
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 32
	texture.height = 32

	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.add_point(0.3, Color(1, 1, 1, 0.65))
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
	mist.color_ramp = fade

	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = texture
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	quad.material = material
	mist.mesh = quad
	return mist
