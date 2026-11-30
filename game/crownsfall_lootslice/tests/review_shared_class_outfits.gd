extends SceneTree
## Godot review for the two painted outfits on the same neutral v2 body.
## Pass the local v2 GLB and the directory of outfit PNGs after --.
## A third argument enables capture with a graphical display.

const APPEARANCE := preload("res://scripts/game/gear_visuals.gd")
const SOCKETS := preload("res://scripts/three_d/equipment_sockets3d.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
const VIEWS := {
	"front": Vector3(0.0, 0.17, 1.0),
	"three_quarter": Vector3(0.77, 0.36, 1.0),
	"back": Vector3(0.0, 0.17, -1.0),
}
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + message)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		push_error("Pass the candidate GLB path and the two atlas files' directory.")
		quit(1)
		return
	var output := args[2] if args.size() > 2 else ""
	if not output.is_empty():
		if DisplayServer.get_name() == "headless" or DirAccess.make_dir_recursive_absolute(output) != OK:
			push_error("Captures require a graphical display and a writable directory.")
			quit(1)
			return

	var importer := GLTFDocument.new()
	var data := GLTFState.new()
	if importer.append_from_file(args[0], data) != OK:
		quit(1)
		return
	var body := importer.generate_scene(data) as Node3D
	root.add_child(body)
	var skin_mesh := body.find_child("char1") as MeshInstance3D
	var shared := skin_mesh.mesh
	var skin := skin_mesh.skin
	var material := shared.surface_get_material(0) as BaseMaterial3D
	var base := material.albedo_texture.get_image()
	base.convert(Image.FORMAT_RGB8)
	var sockets := SOCKETS.new()
	body.add_child(sockets)
	_check(sockets.configure(body) and sockets.sockets.size() == 4, "Shared model has all four visible equipment mounts")
	var rig: Skeleton3D = sockets.skeleton
	var animator := body.find_child("AnimationPlayer") as AnimationPlayer
	var appearance := APPEARANCE.new()
	body.add_child(appearance)
	appearance.setup(body, SKILLS.class_data("warrior"), sockets)

	var camera: Camera3D
	if not output.is_empty():
		camera = _stage()
	var whole := Rect2i(0, 0, 1024, 1024)
	var protected := Rect2i(0, 0, 512, 1024)
	var dressing := Rect2i(512, 0, 512, 1024)
	var first_pixels := PackedByteArray()

	for hero in ["warrior", "mage"]:
		var file := args[1].path_join("AOTL_Shared_" + hero.capitalize() + "_Albedo.png")
		var image := Image.load_from_file(file)
		_check(image != null and image.get_size() == whole.size, hero + ": class atlas is 1024 × 1024")
		if image == null or image.get_size() != whole.size:
			quit(1)
			return
		image.convert(Image.FORMAT_RGB8)
		_check(image.get_region(protected).get_data() == base.get_region(protected).get_data(), hero + ": preserves the face, gloves and reserved UV space")
		_check(image.get_region(dressing).get_data() != base.get_region(dressing).get_data(), hero + ": uses new painted clothing")
		if first_pixels.is_empty():
			first_pixels = image.get_data()
		else:
			_check(first_pixels != image.get_data(), "The two class looks have distinct artwork")
		var finish_path := args[1].path_join("AOTL_Shared_" + hero.capitalize() + "_Metallic_Roughness.png")
		var finish_image := Image.load_from_file(finish_path)
		_check(finish_image != null and finish_image.get_size() == image.get_size(), hero + ": metallic/roughness atlas aligns to the albedo")
		if finish_image == null or finish_image.get_size() != image.get_size():
			quit(1)
			return
		image.generate_mipmaps()
		finish_image.generate_mipmaps()
		var atlas := ImageTexture.create_from_image(image)
		var finish := ImageTexture.create_from_image(finish_image)
		var outfit := ItemVisual.new()
		outfit.id = "shared_" + hero
		outfit.slot = "armor"
		outfit.albedo = atlas
		outfit.metallic_roughness = finish
		var profile: ClassData = SKILLS.class_data(hero).duplicate()
		profile.outfit = outfit
		appearance.class_data = profile
		appearance.apply({})
		var painted := skin_mesh.get_surface_override_material(0) as BaseMaterial3D
		_check(painted != null and painted.albedo_texture == atlas and skin_mesh.mesh == shared
				and skin_mesh.skin == skin and sockets.skeleton == rig, hero + ": palette binds on the same mesh, skin and rig")

		_check(painted != null and painted.roughness_texture == finish and painted.metallic_texture == finish
				and painted.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				and painted.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE,
			hero + ": shared material reads the correct PBR channels")

		var helmet_family := "hood" if hero == "mage" else "helm"
		var chest_family := "robe" if hero == "mage" else "armor"
		appearance.apply({"helm": {"slot": helmet_family, "rarity": 0}, "armor": {"slot": chest_family, "rarity": 2}})
		var helmet := sockets.inventory_models.get("helm", {}).get("node") as Node3D
		var tier := skin_mesh.get_surface_override_material(0) as ShaderMaterial
		_check(helmet != null and helmet.visible and tier != null and tier.get_shader_parameter("albedo_tex") == atlas
				and tier.get_shader_parameter("metallic_roughness") == finish
				and tier.get_shader_parameter("use_metallic_roughness"),
			hero + ": headgear and chest-tier art work on the class palette")
		if camera != null:
			root.size = Vector2i(620, 700)
			var equipped_focus := Vector3(0, .89, .06)
			camera.size = 2.0
			camera.look_at_from_position(equipped_focus + (VIEWS["three_quarter"] as Vector3).normalized() * 5, equipped_focus)
			await _save(output.path_join(hero + "_equipped.jpg"))
		appearance.apply({"boots": {"slot": "boots"}, "gloves": {"slot": "gloves"}, "belt": {"slot": "belt"}})
		var restored := skin_mesh.get_surface_override_material(0) as BaseMaterial3D
		_check(restored != null and restored.albedo_texture == atlas and sockets.inventory_models.is_empty(),
			hero + ": stats-only gear leaves the class palette intact")

		if camera != null:
			root.size = Vector2i(620, 700)
			var focus := Vector3(0, .89, .06)
			camera.size = 2.0
			animator.stop()
			rig.reset_bone_poses()
			rig.force_update_all_bone_transforms()
			for view in VIEWS:
				camera.look_at_from_position(focus + (VIEWS[view] as Vector3).normalized() * 5, focus)
				await _save(output.path_join("%s_%s.jpg" % [hero, view]))
			camera.look_at_from_position(focus + (VIEWS["three_quarter"] as Vector3).normalized() * 5, focus)
			for shot in [["sprint", "RunFast", .17], ["slash", "Left_Slash", .61], ["roll", "Roll_Dodge", .38]]:
				animator.stop()
				rig.reset_bone_poses()
				animator.play(shot[1], 0)
				animator.advance(0)
				animator.seek(shot[2], true)
				animator.pause()
				await _save(output.path_join("%s_%s.jpg" % [hero, shot[0]]))

			# Use the painted-zone camera inputs and capture at native 1080p.
			animator.stop()
			rig.reset_bone_poses()
			rig.force_update_all_bone_transforms()
			var zone: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/zones/crownsfall.json"))
			var pitch := deg_to_rad(float(zone.get("pitch", 52.0)))
			var ppm := float(zone.hero_px_1080) / (1.75 * cos(pitch)) if zone.has("hero_px_1080") else float(zone.get("ppm", 93.0))
			root.size = Vector2i(1920, 1080)
			camera.size = 1080.0 / ppm
			camera.look_at_from_position(focus + Vector3(0, sin(pitch), cos(pitch)) * 60, focus)
			await _save(output.path_join(hero + "_game_scale.jpg"))
			var feet := camera.unproject_position(Vector3.ZERO)
			var head := camera.unproject_position(Vector3.UP * 1.75)
			print("%s gameplay-scale reference height %.1f px, pitch %.1f°" % [hero, feet.distance_to(head), rad_to_deg(pitch)])

	body.queue_free()
	await process_frame
	print("AOTL CLASS OUTFITS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _stage() -> Camera3D:
	var stage := WorldEnvironment.new()
	stage.environment = Environment.new()
	stage.environment.background_mode = Environment.BG_COLOR
	stage.environment.background_color = Color("#363239")
	stage.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	stage.environment.ambient_light_color = Color("#cad1e0")
	stage.environment.ambient_light_energy = .82
	root.add_child(stage)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-43, -27, 0)
	light.light_energy = .8
	light.light_color = Color("#ffeacf")
	root.add_child(light)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(camera)
	camera.make_current()
	return camera

func _save(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_jpg(path, .93) != OK:
		push_error("Could not save " + path)
		failures += 1
