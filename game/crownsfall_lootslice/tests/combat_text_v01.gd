extends SceneTree
const Fx := preload("res://scripts/fx.gd")
const Schools := preload("res://scripts/damage_schools.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var failures: Array[String]=[]
	var fx := Fx.new()
	fx.mode=Fx.TEXT
	root.add_child(fx)
	fx.set_process(false)
	if fx.damage_font==null:
		failures.append("Cinzel font missing")
	else:
		if not fx.damage_font.get_font_name().to_lower().contains("cinzel"): failures.append("font family")
		for digit in "0123456789":
			if not fx.damage_font.has_char(digit.unicode_at(0)): failures.append("missing digit "+digit)
	for school in Schools.SCHOOLS:
		fx.items.clear()
		fx.damage_text(Vector2(400,400),"123",Schools.color_for(school),false)
		fx.damage_text(Vector2(400,400),"456",Schools.color_for(school),true)
		if fx.items.size()!=2:
			failures.append("mixed display "+school)
			continue
		if fx.items[0].color!=fx.items[1].color or not fx.items[1].big: failures.append("critical color "+school)
		if fx.items[0].pos==fx.items[1].pos: failures.append("identical spawn positions")
	fx.items.clear()
	for i in range(100):
		fx.damage_text(Vector2(400,400),str(i+1),Schools.color_for("fire"),false)
	if fx.items.size()>16: failures.append("lane saturation")
	fx.damage_text(Vector2(400,400),"999",Schools.color_for("fire"),true)
	var critical_found := false
	for item in fx.items:
		if item.big and item.str=="999": critical_found=true
	if not critical_found: failures.append("critical priority")
	fx._process(2.0)
	if not fx.items.is_empty(): failures.append("expiry")
	print("Combat text checks: ",failures)
	quit(0 if failures.is_empty() else 1)
