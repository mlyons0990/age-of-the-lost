extends SceneTree
const Recovery = preload("res://scripts/game/quest_item_recovery.gd")
var n := 0
var failures := 0
func check(ok: bool, label: String):
	n += 1
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ", label)
func _initialize():
	var pages := [{"page":"a","guardian":"g1"},{"page":"b","guardian":"g2"},{"page":"c","guardian":"g3"}]
	var record := {"progress":0}
	check(Recovery.pending(record,pages,{},3).is_empty(),"Living guardians produce no recovery items")
	check(Recovery.pending(record,pages,{"g1":true},3).size()==1,"One dead guardian restores one uncollected item")
	record.collected_pages.a = true;record.progress=1
	check(Recovery.pending(record,pages,{"g1":true},3).is_empty(),"Confirmed collected item is not restored")
	check(Recovery.pending(record,pages,{"g1":true,"g2":true},3)[0].page=="b","Later guardian death restores only its uncollected item")
	var legacy := {"progress":1}
	var pending := Recovery.pending(legacy,pages,{"g1":true,"g2":true,"g3":true},3)
	check(pending.size()==2 and legacy.collected_pages.size()==1,"Legacy count preserves earned progress and restores only missing quota")
	check(Recovery.pending(legacy,pages,{"g1":true,"g2":true,"g3":true},3)==pending,"Legacy receipt migration is idempotent")
	check(Recovery.pending({"progress":3},pages,{"g1":true,"g2":true,"g3":true},3).is_empty(),"Full quota restores nothing")
	check(Recovery.pending({"progress":9},pages,{"g1":true},3).is_empty(),"Over-quota legacy state restores nothing")
	check(Recovery.pending({"progress":0},[pages[0],pages[0]],{"g1":true},3).size()==1,"Repeated marker cannot duplicate a restored page")
	check(Recovery.pending({"progress":0},pages,{"g1":true,"g2":true,"g3":true},1).size()==1,"Restored items cannot exceed remaining quota")
	print("RECEIPT RESULT: %d checks; %d failures" % [n,failures]);quit(1 if failures else 0)
