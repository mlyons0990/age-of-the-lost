extends SceneTree
const C := preload("res://scripts/resource_calibration.gd")
func _initialize() -> void:
	var failures: Array[String]=[]
	for id in ["warrior","mage"]:
		for level in [1,20,40,60,70]:
			var previous := 0.0
			for build in ["bare","typical","focused"]:
				var f := C.fixture(id,level,build)
				var pool := float(f.derived.maximum)
				if pool<previous: failures.append("build ordering")
				previous=pool
				print(id," L",level," ",build,": ",pool," regen ",f.derived.regeneration)
		var first := C.fixture(id,1,"bare")
		if first.derived.maximum!=(150.0 if id=="mage" else 100.0): failures.append("level one target")
	print("Calibration checks: ",failures)
	quit(0 if failures.is_empty() else 1)
