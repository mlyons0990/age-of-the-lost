extends SceneTree
const MESH := preload("res://scripts/three_d/painted_navigation_mesh.gd")
var mesh := MESH.new()
var zone: Dictionary
const NAV_CLEARANCE := 0.45
var ZONE_PPM := 120.0
var ZONE_PITCH := 31.0
var zone_walk: Array = []
var zone_block: Array = []
var checks := 0
var failures := 0
const PROJECT := "res:/"
var previous_zone := ""
func _initialize():
	call_deferred("_run")

func _run():
	var quests = JSON.parse_string(FileAccess.get_file_as_string(PROJECT + "/data/quests.json"))["quests"]
	for q in quests:
		if not String(q.id).begins_with("Q_A01_"): continue
		for m in q.get("steps", {}).get("active", {}).get("markers", []):
			if not m.has("page"): continue
			zone = JSON.parse_string(FileAccess.get_file_as_string(PROJECT + "/assets/zones/" + m.zone + ".json"))
			assert(not zone.has("kit"), "Kit geometry requires the full runtime")
			ZONE_PPM = float(zone.get("ppm", 120.0)); ZONE_PITCH = float(zone.get("pitch", 52.0))
			zone_walk.clear(); zone_block.clear()
			for kind in ["walkable", "blocked"]:
				for poly in zone.get(kind, []):
					var points := PackedVector2Array()
					for p in poly:
						var wp := zone_px_to_world(float(p[0]), float(p[1]))
						points.append(Vector2(wp.x, wp.z))
					if kind == "walkable": zone_walk.append(points)
					else: zone_block.append(points)
			if previous_zone != m.zone:
				var bake_started := Time.get_ticks_usec()
				mesh.rebuild(zone_walk, zone_block, NAV_CLEARANCE * 0.8)
				print("BAKE ", m.zone, " us=", Time.get_ticks_usec() - bake_started)
				previous_zone = m.zone
			var entrance: Array = []
			var dir := DirAccess.open(PROJECT + "/assets/zones")
			for filename in dir.get_files():
				if not filename.ends_with(".json"): continue
				var other = JSON.parse_string(FileAccess.get_file_as_string(PROJECT + "/assets/zones/" + filename))
				if not other is Dictionary: continue
				for e in other.get("exits", []):
					if e.get("to", "") == m.zone and e.has("arrive"): entrance = e.arrive; break
				if not entrance.is_empty(): break
			assert(not entrance.is_empty(), "Collection zone needs an incoming entrance")
			var from3 := zone_px_to_world(float(entrance[0]), float(entrance[1]))
			var origin := Vector2(from3.x, from3.z)
			var at: Vector3 = zone_px_to_world(float(m.at[0]), float(m.at[1]))
			if not zone_walkable(at):
				for radius in [0.8, 1.6, 2.4, 3.2, 4.0]:
					var found := false
					for k in 12:
						var candidate: Vector3 = at + Vector3(cos(TAU * k / 12.0), 0, sin(TAU * k / 12.0)) * radius
						if zone_walkable(candidate): at = candidate; found = true; break
					if found: break
			var target := Vector2(at.x, at.z)
			var units: float = MESH.UNITS_PER_METRE
			var snapped := NavigationServer2D.map_get_closest_point(mesh._map, target * units) / units
			var started := Time.get_ticks_usec()
			var path := mesh.route(origin, snapped, zone_line_clear)
			print("ROUTE ", m.page, " search_and_validation_us=", Time.get_ticks_usec() - started, " pickup_gap=", snapped.distance_to(target))
			var ok: bool = not path.is_empty() and path[path.size()-1].distance_to(target) < 1.7
			if not ok and not path.is_empty(): print("UNREACHED gap=", path[path.size()-1].distance_to(target))
			var cursor := origin
			for corner in path:
				if not zone_line_clear(cursor, corner):
					print("INVALID SEGMENT ", cursor, " -> ", corner)
					ok = false
				cursor = corner
			checks += 1
			if not ok: failures += 1
			print(("PASS " if ok else "FAIL ") + String(m.page) + " route from " + str(entrance) + " corners=" + str(path.size()))
	print("SUMMARY %d checks %d failures" % [checks, failures])
	mesh.clear()
	quit(1 if failures else 0)
func zone_px_to_world(u: float, v: float) -> Vector3:
	var size: Array = zone["size"]
	return Vector3((u - float(size[0]) * 0.5) / ZONE_PPM, 0.0, (v - float(size[1]) * 0.5) / ZONE_PPM / sin(deg_to_rad(ZONE_PITCH)))

func zone_walkable(at: Vector3) -> bool:
	for poly in zone_block:
		if Geometry2D.is_point_in_polygon(Vector2(at.x, at.z), poly):
			return false
	for poly in zone_walk:
		if Geometry2D.is_point_in_polygon(Vector2(at.x, at.z), poly):
			return true
	return zone_walk.is_empty()

func zone_line_clear(a: Vector2, b: Vector2) -> bool:
	var n := int(ceil(a.distance_to(b) / 0.2)) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / float(n))
		if not _walk_xz(p, NAV_CLEARANCE * 0.8): return false
	return true

func _walk_xz(p: Vector2, clearance := 0.0) -> bool:
	if not zone_walkable(Vector3(p.x, 0, p.y)): return false
	if clearance <= 0.0: return true
	for k in 8:
		var o := Vector2.RIGHT.rotated(TAU * float(k) / 8.0) * clearance
		if not zone_walkable(Vector3(p.x + o.x, 0, p.y + o.y)): return false
	return true

