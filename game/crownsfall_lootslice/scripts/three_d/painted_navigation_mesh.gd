extends RefCounted
## Candidate for traced paintings. NavigationServer2D uses a scaled copy of the world XZ polygons.

const UNITS_PER_METRE := 100.0
const CELL_SIZE := 5.0
# Merge only sub-millimetre duplicates left by the bake.
const WELD_DISTANCE := 0.05
const RASTER_CELL_SCALE := 0.002

var _map: RID
var _region: RID

func rebuild(walkable: Array, blocked: Array, clearance: float) -> void:
	clear()
	if walkable.is_empty():
		return

	var geometry := NavigationMeshSourceGeometryData2D.new()
	for polygon in walkable:
		geometry.add_traversable_outline(_scaled(polygon))
	for polygon in blocked:
		geometry.add_obstruction_outline(_scaled(polygon))

	var mesh := NavigationPolygon.new()
	mesh.agent_radius = clearance * UNITS_PER_METRE
	mesh.cell_size = CELL_SIZE
	NavigationServer2D.bake_from_source_geometry_data(mesh, geometry)
	_weld_baked_vertices(mesh)
	if mesh.get_polygon_count() == 0:
		return

	_map = NavigationServer2D.map_create()
	NavigationServer2D.map_set_use_async_iterations(_map, false)
	NavigationServer2D.map_set_cell_size(_map, CELL_SIZE)
	NavigationServer2D.map_set_merge_rasterizer_cell_scale(_map, RASTER_CELL_SCALE)
	NavigationServer2D.map_set_active(_map, true)
	_region = NavigationServer2D.region_create()
	NavigationServer2D.region_set_use_async_iterations(_region, false)
	NavigationServer2D.region_set_navigation_polygon(_region, mesh)
	NavigationServer2D.region_set_map(_region, _map)
	NavigationServer2D.map_force_update(_map)

func clear() -> void:
	if _region.is_valid():
		NavigationServer2D.free_rid(_region)
		_region = RID()
	if _map.is_valid():
		NavigationServer2D.free_rid(_map)
		_map = RID()

func is_ready() -> bool:
	return _map.is_valid() and NavigationServer2D.map_get_iteration_id(_map) > 0

func route(from: Vector2, to: Vector2, line_clear: Callable) -> PackedVector2Array:
	if not is_ready() or not line_clear.call(from, from) or not line_clear.call(to, to):
		return PackedVector2Array()

	var start := from * UNITS_PER_METRE
	var goal := to * UNITS_PER_METRE
	var smoothed := NavigationServer2D.map_get_path(_map, start, goal, true)
	if smoothed.is_empty():
		return smoothed
	var validated := _validate(smoothed, from, to, line_clear)
	if not validated.is_empty():
		return validated

	# The funnel can cut closer to a polygon corner than the game's clearance checks allow.
	# Retry through portal centres and validate those segments against the same rule.
	var portal_path := NavigationServer2D.map_get_path(_map, start, goal, false)
	if portal_path.is_empty():
		return portal_path
	return _validate(portal_path, from, to, line_clear)

func _validate(raw: PackedVector2Array, from: Vector2, to: Vector2, line_clear: Callable) -> PackedVector2Array:
	var result := PackedVector2Array()
	var cursor := from
	for point in raw:
		var next := point / UNITS_PER_METRE
		if cursor.distance_squared_to(next) < 0.000001:
			continue
		if not line_clear.call(cursor, next):
			return PackedVector2Array()
		result.append(next)
		cursor = next

	# The server may return a partial path to the closest reachable polygon. Preserve
	# the gameplay contract by accepting that path only if the final segment is clear.
	if cursor.distance_squared_to(to) >= 0.000001:
		if not line_clear.call(cursor, to):
			return PackedVector2Array()
		result.append(to)
	return result

func _scaled(polygon: PackedVector2Array) -> PackedVector2Array:
	var result := polygon.duplicate()
	for i in result.size():
		result[i] *= UNITS_PER_METRE
	return result


func _weld_baked_vertices(mesh: NavigationPolygon) -> void:
	var vertices := mesh.vertices
	var groups := {}
	var remap := PackedInt32Array()
	remap.resize(vertices.size())
	for i in vertices.size():
		var vertex := vertices[i]
		var cell := Vector2i((vertex / WELD_DISTANCE).floor())
		var match_index := -1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				for previous in groups.get(cell + Vector2i(dx, dy), []):
					if vertex.distance_squared_to(vertices[previous]) <= WELD_DISTANCE * WELD_DISTANCE:
						if match_index == -1 or previous < match_index:
							match_index = previous
		if match_index == -1:
			match_index = i
			if not groups.has(cell):
				groups[cell] = []
			groups[cell].append(i)
		remap[i] = match_index

	var polygons: Array[PackedInt32Array] = []
	for i in mesh.get_polygon_count():
		var polygon := PackedInt32Array()
		for vertex in mesh.get_polygon(i):
			var mapped := remap[vertex]
			if not polygon.has(mapped):
				polygon.append(mapped)
		if polygon.size() >= 3:
			polygons.append(polygon)

	mesh.clear_polygons()
	for polygon in polygons:
		mesh.add_polygon(polygon)
