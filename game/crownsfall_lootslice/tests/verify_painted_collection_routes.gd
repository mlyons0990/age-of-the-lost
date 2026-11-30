extends SceneTree
## Tests each Act 1 entrance to a collection zone against the authored item locations.

const Rig := preload("res://scripts/three_d/rig_lab.gd")
const MeshPlanner := preload("res://scripts/three_d/painted_navigation_mesh.gd")
const PICKUP_REACH := 1.7

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var rig := Rig.new()
	var mesh := MeshPlanner.new()
	var arrivals := _act_arrivals()
	var checks := 0
	var failures := 0
	var loaded_zone := ""
	for quest in _json("res://data/quests.json").quests:
		if not String(quest.id).begins_with("Q_A01_"):
			continue
		for marker in quest.get("steps", {}).get("active", {}).get("markers", []):
			if not marker.has("page"):
				continue
			var zone_id := String(marker.zone)
			if loaded_zone != zone_id:
				_set_zone(rig, zone_id)
				mesh.rebuild(rig.zone_walk, rig.zone_block, rig.NAV_CLEARANCE * 0.8)
				loaded_zone = zone_id
			var target := _item_location(rig, marker.at)
			var units: float = MeshPlanner.UNITS_PER_METRE
			var entries: Array = arrivals.get(zone_id, [])
			if entries.is_empty() or not mesh.is_ready() or not target.is_finite():
				checks += 1
				failures += 1
				print("FAIL ", marker.page, " requires an entrance, a mesh and a walkable item location")
				continue
			var approach := NavigationServer2D.map_get_closest_point(mesh._map, target * units) / units
			for entrance in entries:
				var origin := _xz(rig.zone_px_to_world(float(entrance.at[0]), float(entrance.at[1])))
				var started := Time.get_ticks_usec()
				var path := mesh.route(origin, approach, rig.zone_line_clear)
				var ok := not path.is_empty() and path[-1].distance_to(target) < PICKUP_REACH
				checks += 1
				if not ok:
					failures += 1
				print(("PASS " if ok else "FAIL "), marker.page, " from ", entrance.source,
					" corners=", path.size(), " validation_us=", Time.get_ticks_usec() - started)
	mesh.clear()
	rig.free()
	print("COLLECTION ROUTES: ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 and checks > 0 else 1)

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _set_zone(rig: Node, id: String) -> void:
	var zone := _json("res://assets/zones/%s.json" % id)
	rig.set("zone", zone)
	rig.set("ZONE_PPM", float(zone.get("ppm", 120.0)))
	rig.set("ZONE_PITCH", float(zone.get("pitch", 52.0)))
	for kind in ["walkable", "blocked"]:
		var polygons: Array = []
		for outline in zone.get(kind, []):
			var polygon := PackedVector2Array()
			for point in outline:
				polygon.append(_xz(rig.call("zone_px_to_world", float(point[0]), float(point[1]))))
			polygons.append(polygon)
		rig.set("zone_walk" if kind == "walkable" else "zone_block", polygons)

func _item_location(rig: Node, location: Array) -> Vector2:
	var origin: Vector3 = rig.call("zone_px_to_world", float(location[0]), float(location[1]))
	if rig.call("zone_walkable", origin):
		return _xz(origin)
	# Match the bounded search used when a required item needs to be restored.
	for radius in [0.8, 1.6, 2.4, 3.2, 4.0]:
		for direction in 12:
			var offset := Vector2.RIGHT.rotated(TAU * direction / 12.0) * float(radius)
			var candidate := origin + Vector3(offset.x, 0.0, offset.y)
			if rig.call("zone_walkable", candidate):
				return _xz(candidate)
	return Vector2.INF

func _act_arrivals() -> Dictionary:
	var records := _json("res://data/campaign_built.json")
	var arrivals := {}
	for source in records:
		if source != "crownsfall" and not String(records[source].zid).begins_with("ACT01_"):
			continue
		for connection in _json("res://assets/zones/%s.json" % source).get("exits", []):
			var destination := String(connection.to)
			if not arrivals.has(destination):
				arrivals[destination] = []
			arrivals[destination].append({"source": source, "at": connection.arrive})
	return arrivals

func _xz(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)
