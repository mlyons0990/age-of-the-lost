extends SceneTree
var zone: Dictionary
var ZONE_PPM := 120.0
var ZONE_PITCH := 31.0
var zone_walk: Array = []
var zone_block: Array = []
var checks := 0
var failures := 0
var project := ""
func _initialize():
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--project="): project = arg.substr(10)
 if project == "":
  push_error("Supply -- --project=/absolute/path/to/crownsfall_lootslice"); quit(2); return
 var quests = JSON.parse_string(FileAccess.get_file_as_string(project + "/data/quests.json"))["quests"]
 for q in quests:
  if not String(q.id).begins_with("Q_A01_"): continue
  for m in q.get("steps", {}).get("active", {}).get("markers", []):
   if not m.has("page"): continue
   zone = JSON.parse_string(FileAccess.get_file_as_string(project + "/assets/zones/" + m.zone + ".json"))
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
   var at: Vector3 = zone_px_to_world(float(m.at[0]), float(m.at[1]))
   if not zone_walkable(at):
    for radius in [0.8, 1.6, 2.4, 3.2, 4.0]:
     var found := false
     for k in 12:
      var candidate: Vector3 = at + Vector3(cos(TAU * k / 12.0), 0, sin(TAU * k / 12.0)) * radius
      if zone_walkable(candidate): at = candidate; found = true; break
     if found: break
   checks += 1
   if not zone_walkable(at): failures += 1
   print(("PASS " if zone_walkable(at) else "FAIL ") + String(m.page) + " recoverable on current walkable geometry")
 print("SUMMARY %d checks %d failures" % [checks, failures])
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

