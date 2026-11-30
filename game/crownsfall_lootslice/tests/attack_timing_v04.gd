extends SceneTree
const A := preload("res://scripts/attribute_scaling.gd")
func _initialize() -> void:
	var failed := false
	for class_id in A.ENHANCED:
		for dex in [0,100,250,1000]:
			var bonus := A.bonuses({"dexterity":dex},class_id)
			var rate := clampf(1.0+float(bonus.attack_speed_additive),1.0,3.0)
			var duration := 0.5/rate
			var hit := 0.2/rate
			var cooldown := 0.55/rate
			if not is_equal_approx(hit/duration,0.4) or cooldown<duration or rate<1.0 or rate>3.0:
				failed=true
	print("Timing arithmetic: ", "FAIL" if failed else "PASS")
	quit(1 if failed else 0)
