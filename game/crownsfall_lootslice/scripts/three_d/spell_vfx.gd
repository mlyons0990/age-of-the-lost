extends Node3D
## Particle spell effects (12-05, step 3): painted 4x4 flipbooks (assets/vfx/<element>_4x4.png, Higgsfield 12-05)
## driven by CPUParticles3D (works on the Compatibility renderer), plus glowing spark/ember/mote particles,
## a short point-light flash and lingering ground glows. Every effect frees itself.
##
## API (all positions in world space):
##   burst(at, element, size)          painted explosion + sparks + light flash
##   hit(at, element)                  small impact on a struck enemy
##   nova(at, element, radius)         expanding ground wave of the element + core burst
##   pillar(at, element, radius)       light/flame column falling from the sky onto a spot (ground skills)
##   aura(node, element, seconds)      motes rising around a moving node (buffs, wards)
##   trail(from, to, element)          particles strewn along a path (dashes, blinks)
##   linger(at, element, radius, s)    glowing ground patch that keeps emitting (consecration, burning ground)

const ELEMENTS := {
	#            flipbook     additive  core colour            spark colour           light
	"fire":      ["fire",      true,  Color(1.0, 0.62, 0.25), Color(1.0, 0.75, 0.35), Color(1.0, 0.55, 0.2)],
	"frost":     ["frost",     true,  Color(0.75, 0.92, 1.0), Color(0.8, 0.95, 1.0),  Color(0.55, 0.8, 1.0)],
	"arcane":    ["arcane",    true,  Color(0.82, 0.6, 1.0),  Color(0.85, 0.7, 1.0),  Color(0.7, 0.45, 1.0)],
	"holy":      ["holy",      true,  Color(1.0, 0.9, 0.6),   Color(1.0, 0.88, 0.55), Color(1.0, 0.85, 0.5)],
	"shadow":    ["shadow",    false, Color(0.75, 0.6, 1.0),  Color(0.66, 0.5, 1.0),  Color(0.5, 0.3, 1.0)],
	"smoke":     ["smoke",     false, Color(0.9, 0.9, 0.92),  Color(0.8, 0.8, 0.85),  Color(0, 0, 0, 0)],
	"lightning": ["lightning", true,  Color(0.8, 0.92, 1.0),  Color(0.85, 0.95, 1.0), Color(0.6, 0.8, 1.0)],
	"impact":    ["impact",    true,  Color(1.0, 0.85, 0.6),  Color(1.0, 0.7, 0.35),  Color(1.0, 0.7, 0.4)],
}

var _mats := {}       # cache: flipbook / dot / streak materials per element
func _el(element: String) -> Array:
	return ELEMENTS.get(element, ELEMENTS["impact"])

func _flip_mat(element: String) -> StandardMaterial3D:
	var key := "flip_" + element
	if _mats.has(key): return _mats[key]
	var e := _el(element)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.particles_anim_h_frames = 4
	m.particles_anim_v_frames = 4
	m.particles_anim_loop = false
	m.albedo_texture = load("res://assets/vfx/%s_4x4.png" % e[0])
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if e[1]: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.no_depth_test = false
	m.disable_receive_shadows = true
	_mats[key] = m
	return m

func _dot_mat(streak := false) -> StandardMaterial3D:
	var key := "streak" if streak else "dot"
	if _mats.has(key): return _mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES if not streak else BaseMaterial3D.BILLBOARD_FIXED_Y
	m.albedo_texture = load("res://assets/vfx/streak.png" if streak else "res://assets/vfx/soft_dot.png")
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.disable_receive_shadows = true
	_mats[key] = m
	return m

func _fade_ramp(c: Color, hold := 0.55) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(c.r, c.g, c.b, 1.0))
	g.set_color(1, Color(c.r, c.g, c.b, 0.0))
	g.add_point(hold, Color(c.r, c.g, c.b, 0.9))
	return g

## One-shot emitter that frees itself after its particles have died.
func _emitter(at: Vector3, mesh_size: float, mat: Material, amount: int, life: float, auto_free := true) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new(); q.size = Vector2(mesh_size, mesh_size); q.material = mat
	p.mesh = q
	p.amount = maxi(1, amount)
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.local_coords = false
	p.emitting = false
	add_child(p)
	p.global_position = at
	if auto_free: _after(p, life + 0.25, p.queue_free)
	return p

## Runs `what` after `seconds` on a Timer owned by `owner_node`, so it dies with that node (no dangling callbacks
## when a zone or the whole scene is torn down while an effect is still playing).
func _after(owner_node: Node, seconds: float, what: Callable) -> void:
	var t := Timer.new()
	t.one_shot = true; t.wait_time = maxf(0.01, seconds); t.autostart = true
	t.timeout.connect(what)
	owner_node.add_child(t)

static var lights_enabled := true
func _flash(at: Vector3, element: String, energy := 3.0, rng := 5.0, life := 0.28) -> void:
	var col: Color = _el(element)[4]
	if col.a <= 0.0 or not lights_enabled: return
	var l := OmniLight3D.new()
	l.light_color = col; l.light_energy = energy; l.omni_range = rng; l.shadow_enabled = false
	add_child(l)
	l.global_position = at + Vector3.UP * 0.8
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, life).set_ease(Tween.EASE_OUT)
	tw.tween_callback(l.queue_free)

## The painted flipbook: `count` overlapping copies, slightly scattered and rotated, playing once.
func _core(at: Vector3, element: String, size: float, life := 0.6, count := 2, spread := 0.15) -> void:
	var p := _emitter(at, size, _flip_mat(element), count, life)
	p.direction = Vector3.UP; p.spread = 180.0
	p.initial_velocity_min = 0.0; p.initial_velocity_max = 0.4
	p.gravity = Vector3.ZERO
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = spread
	p.angle_min = -180.0; p.angle_max = 180.0
	p.scale_amount_min = 0.85; p.scale_amount_max = 1.15
	p.anim_speed_min = 1.0; p.anim_speed_max = 1.0
	p.color = _el(element)[2].lerp(Color.WHITE, 0.25)
	p.emitting = true

func _sparks(at: Vector3, element: String, amount: int, speed := 5.0, life := 0.55, gravity := -7.0, size := 0.09, up := 0.6) -> void:
	var p := _emitter(at, size, _dot_mat(), amount, life)
	p.direction = Vector3(0, 1, 0); p.spread = 180.0 * (1.0 - up * 0.5)
	p.initial_velocity_min = speed * 0.4; p.initial_velocity_max = speed
	p.gravity = Vector3(0, gravity, 0)
	p.damping_min = 1.0; p.damping_max = 3.0
	p.scale_amount_min = 0.5; p.scale_amount_max = 1.4
	p.color_ramp = _fade_ramp(_el(element)[3].lerp(Color.WHITE, 0.2))
	p.emitting = true

func _motes(at: Vector3, element: String, amount: int, radius: float, life := 1.4, rise := 1.2, size := 0.12) -> CPUParticles3D:
	var p := _emitter(at, size, _dot_mat(), amount, life, false)
	p.explosiveness = 0.0
	p.one_shot = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP; p.emission_ring_height = 0.2
	p.emission_ring_radius = radius; p.emission_ring_inner_radius = radius * 0.3
	p.direction = Vector3.UP; p.spread = 12.0
	p.initial_velocity_min = rise * 0.5; p.initial_velocity_max = rise
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.5; p.scale_amount_max = 1.3
	p.color_ramp = _fade_ramp(_el(element)[3], 0.3)
	p.emitting = true
	return p

## Flat glowing disc on the ground that fades (the wave front / scorch of novas and ground skills).
func _ground_glow(at: Vector3, element: String, radius: float, life := 0.6, grow := 1.25) -> void:
	# one flat particle (same path as every other effect here): grows from 40% to `grow` and fades out
	var key := "glow_" + element
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_texture = load("res://assets/vfx/soft_dot.png")
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if _el(element)[1] else BaseMaterial3D.BLEND_MODE_MIX
		m.disable_receive_shadows = true
		_mats[key] = m
	var p := CPUParticles3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(2.0 * radius, 2.0 * radius); pm.material = _mats[key]
	p.mesh = pm
	p.amount = 1; p.lifetime = life; p.one_shot = true; p.explosiveness = 1.0; p.local_coords = false
	p.direction = Vector3.UP; p.spread = 0.0; p.initial_velocity_min = 0.0; p.initial_velocity_max = 0.0
	p.gravity = Vector3.ZERO
	var c := Curve.new(); c.add_point(Vector2(0, 0.4)); c.add_point(Vector2(1, grow))
	p.scale_amount_curve = c
	p.color_ramp = _fade_ramp(_el(element)[2], 0.35)
	p.emitting = false
	add_child(p)
	p.global_position = at + Vector3.UP * 0.06
	p.emitting = true
	_after(p, life + 0.25, p.queue_free)

# ---------------- public effects ----------------

func burst(at: Vector3, element: String, size := 1.6) -> void:
	_core(at + Vector3.UP * 1.0, element, size, 0.55, 2)
	_sparks(at + Vector3.UP * 1.0, element, int(22 * size), 4.5 * size, 0.6)
	_flash(at, element, 2.5, 3.0 + 2.0 * size)

func hit(at: Vector3, element: String) -> void:
	_core(at, element, 1.1, 0.35, 1, 0.05)
	_sparks(at, element, 12, 4.0, 0.35, -9.0, 0.07)

func nova(at: Vector3, element: String, radius: float) -> void:
	_core(at + Vector3.UP * 0.9, element, 1.2 + radius * 0.7, 0.7, 3, 0.3)
	_ground_glow(at, element, radius, 0.55, 1.1)
	# a ring of the flipbook racing outward along the ground
	var p := _emitter(at + Vector3.UP * 0.35, 1.0 + radius * 0.25, _flip_mat(element), 14, 0.55)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP; p.emission_ring_radius = 0.3; p.emission_ring_inner_radius = 0.25; p.emission_ring_height = 0.0
	p.direction = Vector3(1, 0, 0); p.spread = 180.0; p.flatness = 1.0
	p.initial_velocity_min = radius * 1.7; p.initial_velocity_max = radius * 1.9
	p.gravity = Vector3.ZERO; p.damping_min = radius * 2.0; p.damping_max = radius * 2.4
	p.angle_min = -180.0; p.angle_max = 180.0
	p.anim_speed_min = 1.0; p.anim_speed_max = 1.0
	p.color = _el(element)[2]
	p.emitting = true
	_sparks(at + Vector3.UP * 0.5, element, int(18 + radius * 10), 3.0 + radius * 1.5, 0.7, -4.0)
	_flash(at, element, 3.5, radius * 2.5 + 2.0, 0.4)

func pillar(at: Vector3, element: String, radius: float) -> void:
	# falling column: streaks dropping out of the sky onto the spot, then a burst and a ground wave
	var p := _emitter(at + Vector3.UP * 6.0, 0.5, _dot_mat(true), 26, 0.35)
	p.explosiveness = 0.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = radius * 0.5
	p.direction = Vector3.DOWN; p.spread = 2.0
	p.initial_velocity_min = 16.0; p.initial_velocity_max = 20.0
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 1.5; p.scale_amount_max = 3.0
	p.color_ramp = _fade_ramp(_el(element)[3].lerp(Color.WHITE, 0.4), 0.8)
	p.emitting = true
	nova(at, element, radius)

func aura(node: Node3D, element: String, seconds: float, radius := 0.7) -> void:
	if node == null or not is_instance_valid(node): return
	var p := _motes(node.global_position + Vector3.UP * 0.1, element, 34, radius, 1.2, 1.6)
	p.local_coords = true
	remove_child(p); node.add_child(p); p.position = Vector3.UP * 0.1
	_after(p, seconds, p.set.bind("emitting", false))
	_after(p, seconds + 1.6, p.queue_free)
	_core(node.global_position + Vector3.UP * 1.1, element, 1.8, 0.7, 2, 0.1)
	_ground_glow(node.global_position, element, radius * 2.0, 0.8, 1.3)
	_flash(node.global_position, element, 2.0, 4.0, 0.6)

func trail(from: Vector3, to: Vector3, element: String) -> void:
	var d := to - from
	var n := clampi(int(d.length() * 2.0), 2, 14)
	for i in n:
		var at := from + d * (float(i) / float(n - 1))
		_core(at + Vector3.UP * 0.9, element, 0.9, 0.45 + 0.03 * i, 1, 0.1)
	_sparks(from + Vector3.UP * 0.9, element, 14, 3.0, 0.5)
	_sparks(to + Vector3.UP * 0.9, element, 18, 3.5, 0.5)

func linger(at: Vector3, element: String, radius: float, seconds: float) -> void:
	var p := _motes(at, element, int(20 + radius * 12), radius, 1.0, 1.0, 0.14)
	p.emission_ring_inner_radius = 0.0
	_after(p, seconds, p.set.bind("emitting", false))
	_after(p, seconds + 1.2, p.queue_free)
	_ground_glow(at, element, radius, seconds, 1.0)
