extends SceneTree
const M := preload("res://scripts/mage_spell_ranks.gd")
func _initialize() -> void:
	var failures: Array[String]=[]
	for id in M.BASE:
		var previous := {}
		for level in M.GATES:
			var rank := M.maximum_rank(level)
			var q := M.quote(id,level,rank)
			if q.is_empty(): failures.append("missing quote "+id)
			elif not previous.is_empty():
				if q.flat<previous.flat or q.damage<previous.damage or q.cd!=previous.cd: failures.append("nonmonotonic rank "+id)
			previous=q
	if M.quote("starfall_script",40,10)!={}: failures.append("locked rank")
	if M.quote("starfall_script",70,10).flat!=600.0: failures.append("endgame cost")
	if M.quote("starfall_script",36,6).flat!=225.0: failures.append("midgame cost")
	if M.quote("cinder_thread",70,10).flat!=0.0: failures.append("builder cost")
	print("Mage rank checks: ",failures)
	quit(0 if failures.is_empty() else 1)
