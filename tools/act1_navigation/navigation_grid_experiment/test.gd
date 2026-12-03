extends SceneTree
var grid: AStarGrid2D
const CELL := 0.5
var zone: Dictionary
var zone_nav_nodes := PackedVector2Array()
var zone_nav_links: Array = []
var zone_route := PackedVector2Array()
var kit_grid = null
const NAV_CLEARANCE := 0.45
var ZONE_PPM := 120.0
var ZONE_PITCH := 31.0
var zone_walk: Array = []
var zone_block: Array = []
var checks := 0
var failures := 0
var project := ""
var previous_zone := ""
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
   if previous_zone != m.zone:
    _build_zone_nav()
    previous_zone = m.zone
   var entrance: Array = []
   var dir := DirAccess.open(project + "/assets/zones")
   for filename in dir.get_files():
    if not filename.ends_with(".json"): continue
    var other = JSON.parse_string(FileAccess.get_file_as_string(project + "/assets/zones/" + filename))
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
   var best_distance := INF
   var best_target := target
   var center := Vector2i(round(target.x/CELL),round(target.y/CELL))
   for x in range(-4,5):
    for y in range(-4,5):
     var id := center+Vector2i(x,y)
     var point := Vector2(id)*CELL
     var distance := target.distance_to(point)
     if grid.is_in_boundsv(id) and not grid.is_point_solid(id) and distance < 1.7 and distance < best_distance:
      best_distance=distance;best_target=point
   target=best_target
   var path := zone_find_path(origin, target)
   var ok: bool = not path.is_empty() and path[path.size()-1].distance_to(target) < 0.01
   var cursor := origin
   for corner in path:
    if not zone_line_clear(cursor, corner): ok = false
    cursor = corner
   checks += 1
   if not ok: failures += 1
   print(("PASS " if ok else "FAIL ") + String(m.page) + " route from " + str(entrance) + " corners=" + str(path.size()))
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

func _build_zone_nav() -> void:
 grid = AStarGrid2D.new()
 var width: float = float(zone.size[0]) / ZONE_PPM
 var height: float = float(zone.size[1]) / ZONE_PPM / sin(deg_to_rad(ZONE_PITCH))
 grid.region = Rect2i(Vector2i(floor(-width / 2 / CELL), floor(-height / 2 / CELL)), Vector2i(ceil(width / CELL)+2, ceil(height / CELL)+2))
 grid.cell_size = Vector2(CELL, CELL)
 grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
 grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
 grid.update()
 for x in range(grid.region.position.x, grid.region.end.x):
  for y in range(grid.region.position.y, grid.region.end.y):
   var id := Vector2i(x,y)
   grid.set_point_solid(id, not _walk_xz(Vector2(id) * CELL, NAV_CLEARANCE * 0.8))
 print("GRID READY ", zone.name, " ", grid.region.size)

func anchor(p: Vector2) -> Vector2i:
 var center := Vector2i(round(p.x/CELL), round(p.y/CELL))
 var best := Vector2i(999999,999999)
 var distance := INF
 for x in range(-3,4):
  for y in range(-3,4):
   var id := center + Vector2i(x,y)
   if not grid.is_in_boundsv(id) or grid.is_point_solid(id): continue
   var at := Vector2(id) * CELL
   var d := p.distance_squared_to(at)
   if d < distance and zone_line_clear(p,at): best=id;distance=d
 return best

func zone_find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
 if zone_line_clear(from,to): return PackedVector2Array([to])
 var start := anchor(from);var end := anchor(to)
 if not grid.is_in_boundsv(start) or not grid.is_in_boundsv(end):
  print("NO_ANCHOR start=",start," end=",end," endpoint_clearance=",_walk_xz(to,NAV_CLEARANCE*0.8));return PackedVector2Array()
 var raw := grid.get_point_path(start,end)
 if raw.is_empty():
  print("GRID_DISCONNECTED start=",start," end=",end);return PackedVector2Array()
 raw.append(to)
 var out := PackedVector2Array()
 var cursor := from
 var next := 0
 while next < raw.size():
  var best := next
  for j in range(raw.size()-1,next-1,-1):
   if zone_line_clear(cursor,raw[j]):best=j;break
  if not zone_line_clear(cursor,raw[best]):
   print("GRID_EDGE_NOT_CLEAR ",cursor," ",raw[best]);return PackedVector2Array()
  out.append(raw[best]);cursor=raw[best];next=best+1
 return out
