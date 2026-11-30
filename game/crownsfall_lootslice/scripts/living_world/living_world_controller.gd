extends Node3D
## Cosmetic environment effects for the current painted zone.

const PROFILE_DIR := "res://data/living_world/"
const PARTICLE_COUNTS := [0, 6, 12, 20]
const MAX_EMITTERS := 8

var quality := 2
var reduced_motion := false
var _rig: Node3D
var _emitters: Dictionary = {}

func _ready() -> void:
	if not "--living-world-preview" in OS.get_cmdline_user_args():
		set_process(false)
		return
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
	var zone: Dictionary = _rig.get("zone")
	var entries = profile.get("emitters", [])
	if not entries is Array:
		return
	for entry in entries:
		if _emitters.size() >= MAX_EMITTERS:
			break
		if not entry is Dictionary or entry.get("kind") != "fall_mist":
			continue
		var id := String(entry.get("id", ""))
		if id.is_empty() or _emitters.has(id):
			continue
		for poi in zone.get("map_pois", []):
			if poi.name != entry.get("landmark"):
				continue
			var position_on_ground: Vector3 = _rig.call("zone_px_to_world", float(poi.at[0]), float(poi.at[1]))
			var mist := _make_mist(int(entry.get("seed", 0)))
			add_child(mist)
			mist.global_position = position_on_ground + Vector3.UP * clampf(float(entry.get("height_m", 0.35)), 0.0, 4.0)
			_emitters[id] = {"node": mist, "radius": clampf(float(entry.get("radius_m", 17.0)), 1.0, 25.0)}
			break
	_refresh_emitters()

func configure(quality_level: int, reduce_motion: bool) -> void:
	quality = clampi(quality_level, 0, PARTICLE_COUNTS.size() - 1)
	reduced_motion = reduce_motion
	_refresh_emitters()

func _process(_delta: float) -> void:
	_refresh_emitters()

func _refresh_emitters() -> void:
	if _emitters.is_empty():
		return
	var hero := _rig.get("player") as Node3D
	for id in _emitters:
		var record: Dictionary = _emitters[id]
		var mist: CPUParticles3D = record.node
		var count: int = PARTICLE_COUNTS[quality]
		var active: bool = count > 0 and not reduced_motion and is_instance_valid(hero) and 			hero.global_position.distance_squared_to(mist.global_position) <= float(record.radius) ** 2.0
		if active and mist.amount != count:
			mist.amount = count
		if mist.emitting != active:
			mist.emitting = active
		mist.visible = active

func _clear_emitters() -> void:
	for record in _emitters.values():
		var mist: CPUParticles3D = record.node
		mist.emitting = false
		mist.visible = false
		mist.queue_free()
	_emitters.clear()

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
