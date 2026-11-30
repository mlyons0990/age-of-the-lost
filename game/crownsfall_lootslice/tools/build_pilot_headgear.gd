extends SceneTree
## Build the Sallet and Scholar Hood scenes. Form and offsets use metres
## around the head pivot. +Y is up and +Z faces forward in the bind pose.
## godot --headless --path . --script res://tools/build_pilot_headgear.gd

const SEGMENTS := 40
const OUTPUT := "res://scenes/hero_gear/"

func _initialize() -> void:
	var ok := _build_headgear(false) and _build_headgear(true)
	quit(0 if ok else 1)

func _build_headgear(hood: bool) -> bool:
	var helmet := Node3D.new()
	helmet.name = "ScholarHood" if hood else "CrownsfallSallet"
	var shell := SurfaceTool.new()
	var trim := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Bottom, face frame, brow, temple, dome and crown. Wrap around the
	# hair while keeping an open face and clearing the neck and shoulders.
	var rings := [
		Vector3(0.049, 0.146, 0.124), Vector3(0.107, 0.139, 0.129),
		Vector3(0.161, 0.140, 0.133), Vector3(0.212, 0.140, 0.135),
		Vector3(0.257, 0.112, 0.105), Vector3(0.282, 0.061, 0.057),
		Vector3(0.292, 0.0, 0.0)
	]
	if hood:
		rings = [
			Vector3(-0.004, 0.168, 0.145), Vector3(0.073, 0.155, 0.148),
			Vector3(0.183, 0.148, 0.146), Vector3(0.228, 0.144, 0.147),
			Vector3(0.265, 0.118, 0.115), Vector3(0.298, 0.063, 0.065),
			Vector3(0.317, 0.0, 0.0)
		]
	for ring in rings.size() - 1:
		for segment in SEGMENTS:
			if ring < 2 and _through_face(segment, hood):
				continue
			var a := _point(rings[ring], segment, hood)
			var b := _point(rings[ring], segment + 1, hood)
			var c := _point(rings[ring + 1], segment + 1, hood)
			var d := _point(rings[ring + 1], segment, hood)
			_quad(shell, a, b, c, d)
			# Paired trim rails around the eye opening and the lower rim.
			if (ring == 2 and not hood) or (ring == 0 and not _through_face(segment, hood)):
				var inset := (d - a) * (0.17 if ring == 2 else 0.13)
				_quad(trim, a * Vector3(1.012, 1, 1.012), b * Vector3(1.012, 1, 1.012),
					(b + inset) * Vector3(1.012, 1, 1.012), (a + inset) * Vector3(1.012, 1, 1.012))
	if hood:
		# The opening has a bound edge from the draped sides over the brow.
		for segment in range(-6, 6):
			var a := _point(rings[2], segment + SEGMENTS, true)
			var b := _point(rings[2], segment + 1 + SEGMENTS, true)
			var c := _point(rings[3], segment + 1 + SEGMENTS, true)
			var d := _point(rings[3], segment + SEGMENTS, true)
			var forward := Vector3(0.0, 0.0, 0.002)
			_quad(trim, a + forward, b + forward, b.lerp(c, 0.13) + forward, a.lerp(d, 0.13) + forward)
		for side in [6, SEGMENTS - 6]:
			for ring in 2:
				var inner: int = side + (1 if side == 6 else -1)
				var a := _point(rings[ring], side, true)
				var b := _point(rings[ring], inner, true)
				var c := _point(rings[ring + 1], inner, true)
				var d := _point(rings[ring + 1], side, true)
				var front := Vector3(0.0, 0.0, 0.003)
				_quad(trim, a + front, a.lerp(b, 0.21) + front, d.lerp(c, 0.21) + front, d + front)
	else:
		# T-shaped face guard, with a beveled central spine.
		for side in [-1.0, 1.0]:
			_quad(trim,
				Vector3(0, 0.079, 0.160), Vector3(0.014 * side, 0.088, 0.153),
				Vector3(0.019 * side, 0.166, 0.154), Vector3(0, 0.174, 0.162))

	for pair in [
		[shell, "Shell", Color("#202c43") if hood else Color("#596175"), 0.0 if hood else 0.68, 0.87 if hood else 0.42],
		[trim, "Edging", Color("#7f6847") if hood else Color("#a27f45"), 0.0 if hood else 0.62, 0.83 if hood else 0.46]
	]:
		var builder: SurfaceTool = pair[0]
		builder.generate_normals()
		var piece := MeshInstance3D.new()
		piece.name = pair[1]
		piece.mesh = builder.commit()
		var finish := StandardMaterial3D.new()
		finish.albedo_color = pair[2]
		finish.metallic = pair[3]
		finish.roughness = pair[4]
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		piece.material_override = finish
		helmet.add_child(piece)
		piece.owner = helmet
	var scene := PackedScene.new()
	var packed := scene.pack(helmet) == OK
	helmet.free()
	return packed and ResourceSaver.save(scene, OUTPUT + ("scholar_hood.tscn" if hood else "crownsfall_sallet.tscn")) == OK

func _through_face(segment: int, hood: bool) -> bool:
	var center := minf(segment + 0.5, SEGMENTS - segment - 0.5)
	return center < (6.0 if hood else 4.0)

func _point(ring: Vector3, segment: int, hood: bool) -> Vector3:
	var angle := TAU * float(segment % SEGMENTS) / SEGMENTS
	var wave := 1.0 + (sin(angle * 6.0) * 0.018 if hood else 0.0)
	var rake := -0.028
	var height := ring.x
	var overhang := 0.0
	if hood:
		rake = -0.018 - 0.045 * smoothstep(0.22, 0.33, ring.x)
		overhang = 0.044 * pow(maxf(0, cos(angle)), 2) * smoothstep(0.06, 0.18, ring.x) * (1.0 - smoothstep(0.23, 0.33, ring.x))
		height += 0.018 * cos(angle) * (1.0 - smoothstep(0.18, 0.26, ring.x))
	return Vector3(sin(angle) * ring.y * wave, height, rake + cos(angle) * ring.z * wave + overhang)

func _quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for point in [a, c, b, a, d, c]:
		tool.add_vertex(point)
