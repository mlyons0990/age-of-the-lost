extends SceneTree
# Targeted real-world regression: a guardian's required item survives leaving/re-entering its zone.
var checks := 0
var failures := 0
func check(ok: bool, label: String):
	checks += 1
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",label)
func _initialize(): call_deferred("run")
func run():
	var State = load("res://scripts/game/game_state.gd")
	var Boot = load("res://scripts/game/game_boot.gd")
	State.new_character("warrior")
	Boot.class_id = "warrior"; Boot.new_game = true
	var lab = load("res://scenes/game.tscn").instantiate()
	root.add_child(lab)
	for i in 12: await physics_frame
	var g = lab.game
	g.complete_quest("Q_A01_01")
	check(g.state.quest_state("Q_A01_02") == "active","Normal first turn-in opens collection quest")
	var built = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign_built.json"))
	lab.travel_to("kingsroad_fields",built.kingsroad_fields.exits[0].inside)
	await create_timer(2.0).timeout
	var guardian = null
	for m in g.monsters:
		if is_instance_valid(m) and m.drops_page == "Q_A01_02_1": guardian = m; break
	check(guardian != null,"Collection guardian exists")
	if guardian == null: quit(1);return
	var uid: String = guardian.unique_id
	guardian.hit(1000000.0)
	await process_frame
	var count := 0
	for l in g.loot:
		if is_instance_valid(l) and l.kind == "quest" and l.item.get("page","") == "Q_A01_02_1": count += 1
	check(count == 1,"Guardian leaves exactly one required quest item before pickup")
	check(g.state.dead_uniques.has(uid),"Guardian death recorded before pickup")
	check(g.state.save(),"Checkpoint saves successfully")
	var saved = State.load_saved()
	check(saved.dead_uniques.has(uid) and int(saved.quest("Q_A01_02").get("progress",0)) == 0,"Continue checkpoint has dead guardian and uncollected progress")
	g._enter_zone(false)
	await process_frame
	count = 0
	for l in g.loot:
		if is_instance_valid(l) and l.kind == "quest" and l.item.get("page","") == "Q_A01_02_1": count += 1
	var live_guardian := false
	for m in g.monsters:
		if is_instance_valid(m) and m.unique_id == uid: live_guardian = true
	check(count == 1 or live_guardian,"Required quest item remains obtainable after zone reconstruction")
	print("QUEST DROP RECOVERY RESULT: %d checks; %d failures" % [checks,failures])
	quit(1 if failures else 0)
