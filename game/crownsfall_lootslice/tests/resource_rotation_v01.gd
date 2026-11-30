extends SceneTree
const C := preload("res://scripts/resource_calibration.gd")
func _initialize() -> void:
	var errors: Array[String]=[]
	for id in ["warrior","mage"]:
		for level in [1,20,40,60,70]:
			for build in ["bare","typical","focused"]:
				for duration in [10,30,60]:
					var s := C.simulate(id,level,build,duration)
					if s.remaining<0.0 or s.remaining>s.maximum or s.casts.is_empty(): errors.append("invalid simulation")
					print(id," ",level," ",build," ",duration,"s ",s)
	print("Rotation checks: ",errors)
	quit(0 if errors.is_empty() else 1)
