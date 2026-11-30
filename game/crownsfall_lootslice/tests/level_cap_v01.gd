extends SceneTree
const GD := preload("res://scripts/game_data.gd")
const S := preload("res://scripts/systems.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	if GD.MAX_LEVEL != 70: failures.append("level cap")
	for level in range(60,71):
		var item := S.clean_item({"slot":"weapon","level":level,"uid":"test"})
		if int(item.level)!=level: failures.append("item level "+str(level))
	if S.clean_item({"slot":"weapon","level":71}).level!=70: failures.append("upper item limit")
	if GD.xp_need(69)<=GD.xp_need(60): failures.append("xp curve")
	print("Level cap checks: ",failures)
	quit(0 if failures.is_empty() else 1)
