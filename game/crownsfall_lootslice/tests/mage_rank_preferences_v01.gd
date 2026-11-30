extends SceneTree
const R := preload("res://scripts/mage_spell_ranks.gd")
func _initialize() -> void:
	var errors: Array[String]=[]
	if not R.valid_preferences({},"mage",1): errors.append("legacy save")
	if not R.valid_preferences({"starfall_script":6.0},"mage",40): errors.append("JSON numeric rank")
	for invalid in [{"starfall_script":10},{"starfall_script":1.5},{"starfall_script":0},{"unknown":1},{"starfall_script":"1"}]:
		if R.valid_preferences(invalid,"mage",40): errors.append("invalid rank accepted")
	if R.valid_preferences({"starfall_script":1},"warrior",70): errors.append("cross class preference")
	var original := {"id":"starfall_script","mana":24.0,"dmg":2.4,"cd":7.0,"type":"ground"}
	var low := R.apply(original,70,1)
	var high := R.apply(original,70,10)
	if low.mana!=24.0 or high.mana!=600.0 or low.id!=high.id or low.cd!=high.cd: errors.append("rank or shared identity")
	if original.mana!=24.0 or original.has("spell_rank"): errors.append("source mutation")
	print("Rank preference checks: ",errors)
	quit(0 if errors.is_empty() else 1)
