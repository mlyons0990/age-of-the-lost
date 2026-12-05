extends SceneTree
## Probe: how the knight's sword sits in his hand per clip (wrist bend, blade vs forearm, blade pitch).
func _initialize() -> void:
	call_deferred("_run")

func _report(p, tag: String) -> void:
	var sk := p.body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var fa := sk.find_bone("RightForeArm"); var h := sk.find_bone("RightHand")
	var gf := sk.global_transform * sk.get_bone_global_pose(fa)
	var gh := sk.global_transform * sk.get_bone_global_pose(h)
	var seg: Dictionary = p.blade_segment()
	var blade: Vector3 = ((seg["tip"] as Vector3) - (seg["hilt"] as Vector3)).normalized()
	var fore := (gh.origin - gf.origin).normalized()
	var bend := rad_to_deg(gf.basis.get_rotation_quaternion().angle_to(gh.basis.get_rotation_quaternion()))
	var fwd: Vector3 = p.last_face.normalized()
	print("%-14s wrist=%5.1f° blade·fore=%5.1f° pitch=%5.1f° fwd=%5.2f infl=%.2f" % [tag, bend, rad_to_deg(blade.angle_to(fore)), rad_to_deg(asin(clampf(blade.y, -1, 1))), blade.dot(fwd), p.wrist_rest.influence if p.wrist_rest else -1.0])

func _run() -> void:
	root.size = Vector2i(640, 360)
	load("res://scripts/game/game_state.gd").new_character("warrior", "Aldric")
	var boot = load("res://scripts/game/game_boot.gd"); boot.class_id = "warrior"; boot.new_game = true
	var lab = (load("res://scenes/game.tscn") as PackedScene).instantiate(); root.add_child(lab)
	for i in 12: await physics_frame
	var p = lab.player
	await create_timer(1.0).timeout
	for i in 4:
		_report(p, "idle %d" % i); await create_timer(0.4).timeout
	p.combat_t = 30.0; await create_timer(0.8).timeout
	_report(p, "guard"); p.combat_t = 0.0
	await create_timer(1.0).timeout
	p.attack_t = 0.0; p.attack_cd = 0.0; p._attack("Slash", 0.72)
	for i in 6:
		await create_timer(p.attack_duration / 6.0).timeout; _report(p, "slash %d" % i)
	quit(0)
