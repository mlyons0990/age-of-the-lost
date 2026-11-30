extends SceneTree

const MESH := preload("res://scripts/three_d/painted_navigation_mesh.gd")
const PROJECT := "res:/"

func _initialize() -> void:
	call_deferred("_run")

func _json(path: String):
	return JSON.parse_string(FileAccess.get_file_as_string(PROJECT + path))

func _run() -> void:
	var mesh := MESH.new()
	var records: Dictionary = _json("/data/campaign_built.json")
	var checks := 0
	var failures := 0
	for key in records:
		if key != "crownsfall" and not String(records[key].zid).begins_with("ACT01_"):
			continue
		var zone: Dictionary = _json("/assets/zones/" + key + ".json")
		if zone.has("kit"):
			print("SKIP ", key, " uses kit grid")
			continue
		print("BAKE START ", key)
		var start := Time.get_ticks_usec()
		mesh.rebuild(_polygons(zone, "walkable"), _polygons(zone, "blocked"), 0.36)
		var ready := mesh.is_ready()
		checks += 1
		if not ready:
			failures += 1
		print(("PASS " if ready else "FAIL ") + key + " bake_us=" + str(Time.get_ticks_usec() - start))
	mesh.clear()
	print("SUMMARY ", checks, " painted zones, ", failures, " bake failures")
	quit(1 if failures else 0)

func _polygons(zone: Dictionary, kind: String) -> Array:
	var result := []
	var ppm := float(zone.get("ppm", 120.0))
	var pitch := sin(deg_to_rad(float(zone.get("pitch", 52.0))))
	for outline in zone.get(kind, []):
		var polygon := PackedVector2Array()
		for p in outline:
			polygon.append(Vector2((float(p[0]) - float(zone.size[0]) * 0.5) / ppm,
				(float(p[1]) - float(zone.size[1]) * 0.5) / (ppm * pitch)))
		result.append(polygon)
	return result
