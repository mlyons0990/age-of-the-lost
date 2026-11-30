extends SceneTree

const Monster := preload("res://monster_fixture.gd")
const TARGET := Vector3(4.0, 0.0, 2.0)

class Routes:
	var requests := 0
	var direct := false
	var reachable := false

	func line_clear(_from: Vector2, _to: Vector2) -> bool:
		return direct

	func find_path(_from: Vector2, to: Vector2) -> PackedVector2Array:
		requests += 1
		return PackedVector2Array([to]) if reachable else PackedVector2Array()

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func _run() -> void:
	var monster := Monster.new()
	var routes := Routes.new()
	monster.director = routes
	root.add_child(monster)

	for frame in 20:
		monster._chase(TARGET, 1.0 / 60.0)
	_check(routes.requests == 1, "Blocked chase uses one search in the first 20 physics ticks (%d requests)" % routes.requests)
	_check(monster.steps == 0, "Failed search does not move the enemy")

	routes.reachable = true
	monster._chase(TARGET, 0.7)
	_check(monster.steps == 1, "The enemy retries after the cooldown and follows the new detour")

	monster.path.clear()
	routes.direct = true
	var prior_requests := routes.requests
	monster._chase(TARGET, 1.0 / 60.0)
	_check(routes.requests == prior_requests and monster.steps == 2, "Clear line lets the enemy resume immediately without a search")

	monster.free()
	print("CHASE RETRY RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
