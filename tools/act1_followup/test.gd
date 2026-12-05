extends SceneTree
const Host = preload("res://host.gd")
var failures := 0
var checks := 0
func check(ok: bool, label: String):
	checks += 1
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ",label)
func _initialize(): call_deferred("run")
func run():
	var host = Host.new();root.add_child(host)
	host.root=Control.new();root.add_child(host.root)
	for i in 9:
		var panel:=Control.new();host.root.add_child(panel)
		host.schedule(panel,"dialogue");panel.free()
	await process_frame
	for kind in ["dialogue","shop","epilogue"]:
		var panel:=Control.new();panel.size=Vector2(240,100);host.root.add_child(panel)
		host.schedule(panel,kind)
		await process_frame
		var vs: Vector2=host.root.get_viewport_rect().size
		var expected: Vector2 = Vector2((vs.x-240)*0.5,vs.y-100-210) if kind=="dialogue" else Vector2(40,(vs.y-100)*0.5-30) if kind=="shop" else (vs-Vector2(240,100))*0.5
		check(panel.position.is_equal_approx(expected),kind+" live layout remains correct")
		panel.free()
	var queued:=Control.new();host.root.add_child(queued);queued.queue_free();host.schedule(queued,"dialogue")
	await process_frame
	check(not is_instance_valid(queued),"Queued-for-deletion panel is freed normally")
	host.root.free();host.free()
	print("PANEL RESULT: %d checks; %d assertion failures; runtime errors must also be zero" % [checks,failures])
	quit(1 if failures else 0)
