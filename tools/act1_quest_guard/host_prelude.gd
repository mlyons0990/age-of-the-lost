extends RefCounted
class State extends RefCounted:
	var gold := 0
	var xp := 0
	var level := 1
	var class_id := "warrior"
	var quests := {}
	func set_quest(id: String, status: String, progress := -1) -> void:
		var q: Dictionary = quests.get(id, {"state": status, "progress": 0})
		q.state = status
		if progress >= 0: q.progress = progress
		quests[id] = q
	func quest_state(id: String) -> String: return quests.get(id, {}).get("state", "")
	func add_xp(n: int) -> int: xp += n; return 0
	func add_item(_it: Dictionary) -> bool: return true
class Ui extends RefCounted:
	var calls := 0
	func toast(_a, _b, _c, _d): calls += 1
	func show_epilogue(_q): calls += 1
class SYS:
	const MULT = [1,2,3,4]
	const NAMES = {"weapon": "Sword"}
	static func make_item(_a,_b,_c,_d): return {"rarity":0,"slot":"weapon"}
var state = State.new()
var ui = Ui.new()
var lab
var boss = null
var quest_dirty := false
var saves := 0
var sounds := 0
var quest: Dictionary
func quest_def(id: String) -> Dictionary:
	if id == quest.id: return quest
	if id in ["Q_A01_02", "Q_A01_09"]: return {"name": id}
	return {}
func in_town() -> bool: return true
func zone_id() -> String: return "crownsfall"
func _spawn_encounters(_a,_b): pass
func _level_up(_a): pass
func spawn_loot(_a,_b): pass
func play(_a): sounds += 1
func autosave(): saves += 1
