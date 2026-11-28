extends SceneTree
const Host = preload("res://host.gd")
var results := []
func check(ok: bool, name: String):
	results.append({"passed":ok,"name":name}); print("PASS " if ok else "FAIL ", name)
func _initialize():
	var h = Host.new()
	h.quest = JSON.parse_string(FileAccess.get_file_as_string("res://quest.json"))
	h.state.set_quest(h.quest.id,"active")
	h.complete_quest(h.quest.id)
	check(h.state.gold == h.quest.reward.gold and h.state.xp == h.quest.reward.xp,"First completion awards exact Act 1 quest rewards")
	check(h.state.quest_state(h.quest.id) == "done","First completion marks quest done")
	check(h.state.quest_state("Q_A01_02") == "active" and h.state.quest_state("Q_A01_09") == "active","First completion opens main and side quests")
	h.state.set_quest("Q_A01_02","active",2)
	var calls: int = h.ui.calls
	h.complete_quest(h.quest.id)
	check(h.state.gold == h.quest.reward.gold and h.state.xp == h.quest.reward.xp,"Repeat completion cannot duplicate gold or XP")
	check(h.state.quests["Q_A01_02"].progress == 2,"Repeat completion preserves successor progress")
	check(h.saves == 1 and h.sounds == 1 and h.ui.calls == calls,"Repeat completion causes no save, reward toast or sound")
	h.state.set_quest("Q_A01_02","done",3)
	h.complete_quest(h.quest.id)
	check(h.state.quest_state("Q_A01_02") == "done","Repeat completion cannot reopen completed successor")
	var fresh = Host.new(); fresh.quest = h.quest
	fresh.complete_quest(fresh.quest.id)
	check(fresh.state.gold == 0 and fresh.saves == 0,"Unstarted quest cannot grant rewards")
	var ready = Host.new(); ready.quest = h.quest;ready.state.set_quest(ready.quest.id,"ready")
	ready.complete_quest(ready.quest.id)
	check(ready.state.quest_state(ready.quest.id) == "done" and ready.saves == 1,"Ready quest remains completable")
	var failures := results.filter(func(x):return not x.passed).size()
	var f := FileAccess.open("res://results.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":results.size(),"failures":failures,"results":results},"  "));f.close()
	print("RESULT: ",results.size()-failures,"/",results.size())
	quit(1 if failures else 0)
