extends RefCounted
## Builds a review profile from the shared v2 candidate and the original armed class.
## Uses the original painted props, rigidly mounted to the candidate's live hands.

const FLAG := "--shared-melee-review="
const RIGHT_PALM := Vector3(4.0, 10.5, -2.0)
const LEFT_PALM := Vector3(-4.0, 10.5, -2.0)
const CENTIMETRES_TO_METRES := 0.01

static func campaign_profile(base: ClassData) -> ClassData:
	if base.id not in ["rogue", "cleric"]:
		return base
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(FLAG):
			var candidate := load_profile(base, arg.trim_prefix(FLAG))
			if candidate != null:
				return candidate
			push_warning("Shared %s review assets were missing or incompatible. Using the current campaign model." % base.display_name)
			break
	return base

static func load_profile(base: ClassData, directory: String) -> ClassData:
	if base.id not in ["rogue", "cleric"] or not directory.is_absolute_path():
		return null
	var path := directory.path_join("shared_%s_moves_v1.glb" % base.id)
	if not FileAccess.file_exists(path):
		return null
	var gltf := GLTFDocument.new()
	var data := GLTFState.new()
	if gltf.append_from_file(path, data) != OK:
		return null
	var scene := gltf.generate_scene(data)
	if scene == null:
		return null
	var packed := PackedScene.new()
	var compatible := _compatible(scene, base) and packed.pack(scene) == OK
	scene.free()
	return profile_with_gear(base, packed, directory) if compatible else null

static func _compatible(model: Node, base: ClassData) -> bool:
	var rigs := model.find_children("*", "Skeleton3D", true, false)
	if ((model.name != &"SharedHero" and model.find_child("SharedHero", true, false) == null)
			or rigs.size() != 1 or model.find_children("*", "MeshInstance3D", true, false).size() != 1):
		return false
	var rig := rigs[0] as Skeleton3D
	if rig.get_bone_count() != 24:
		return false
	for joint in ["Hips", "Spine", "Head", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot", "LeftHand", "RightHand"]:
		if rig.find_bone(joint) < 0:
			return false
	var player := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if player == null:
		return false
	for clip in ["Idle", "Walk", "Run", "Roll_Dodge", "Slash", "Cast", "Dead"]:
		if not player.has_animation(clip):
			return false
	for move in base.weapon_moves.values():
		var clip := StringName(move["clip"])
		if not player.has_animation(clip) or player.get_animation(clip).length < float(move["t1"]):
			return false
	return true

static func profile_with_gear(base: ClassData, candidate: PackedScene, outfit_directory := "") -> ClassData:
	if base.id not in ["rogue", "cleric"] or base.hero_model == null or candidate == null:
		return null
	var outfit: ItemVisual
	if not outfit_directory.is_empty():
		outfit = _load_outfit(base.id, outfit_directory)
		if outfit == null:
			return null
	var donor := base.hero_model.instantiate()
	var shared := candidate.instantiate()
	var donor_rig := donor.find_child("Skeleton3D", true, false) as Skeleton3D
	var shared_rig := shared.find_child("Skeleton3D", true, false) as Skeleton3D
	var rogue := base.id == "rogue"
	var weapon := ItemVisual.new()
	weapon.id = "shared_rogue_daggers" if rogue else "shared_cleric_mace"
	weapon.model = _prop(donor, donor_rig, shared_rig, "WEAPON_DaggerR" if rogue else "WEAPON_Mace",
		&"RightHand", Vector3(2.75, 4.47, -2.82) if rogue else Vector3(0.7, 6.5, 2.2))
	weapon.offset.origin = RIGHT_PALM * CENTIMETRES_TO_METRES
	var left := _prop(donor, donor_rig, shared_rig, "WEAPON_DaggerL" if rogue else "SHIELD_Sun",
		&"LeftHand", Vector3(-3.1, 4.36, -2.64) if rogue else Vector3(2.0, 0.4, 5.4))
	donor.free()
	shared.free()
	if weapon.model == null or left == null:
		return null

	var profile := base.duplicate() as ClassData
	profile.hero_model = candidate
	if outfit != null:
		profile.outfit = outfit
	var appearances: Dictionary[String, ItemVisual] = {}
	appearances.assign(base.gear_appearances)
	appearances["weapon"] = weapon
	if rogue:
		weapon.paired_model = left
		weapon.paired_offset.origin = LEFT_PALM * CENTIMETRES_TO_METRES
	else:
		var shield := ItemVisual.new()
		shield.id = "shared_cleric_sun_shield"
		shield.slot = "offhand"
		shield.model = left
		shield.offset.origin = LEFT_PALM * CENTIMETRES_TO_METRES
		appearances["offhand"] = shield
	profile.gear_appearances = appearances
	return profile

static func _load_outfit(class_id: String, directory: String) -> ItemVisual:
	if not directory.is_absolute_path():
		return null
	var prefix := directory.path_join("AOTL_Shared_" + class_id.capitalize())
	var albedo := _texture(prefix + "_Albedo.png")
	var finish := _texture(prefix + "_Metallic_Roughness.png")
	if albedo == null or finish == null:
		return null
	var outfit := ItemVisual.new()
	outfit.id = "shared_" + class_id + "_outfit"
	outfit.slot = "armor"
	outfit.albedo = albedo
	outfit.metallic_roughness = finish
	return outfit

static func _texture(path: String) -> ImageTexture:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.load_from_file(path)
	if image == null or image.get_size() != Vector2i(1024, 1024):
		return null
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

static func _prop(donor: Node, donor_rig: Skeleton3D, shared_rig: Skeleton3D, name: String,
		hand: StringName, donor_contact: Vector3) -> PackedScene:
	var source := donor.find_child(name, true, false) as MeshInstance3D
	if source == null or source.skin == null or source.mesh == null or donor_rig == null or shared_rig == null:
		return null
	var donor_bone := donor_rig.find_bone(hand)
	var shared_bone := shared_rig.find_bone(hand)
	if donor_bone < 0 or shared_bone < 0:
		return null
	for index in source.skin.get_bind_count():
		var bind_name := source.skin.get_bind_name(index)
		if bind_name != hand and (bind_name != &"" or source.skin.get_bind_bone(index) != donor_bone):
			continue
		var original_basis := donor_rig.get_bone_global_rest(donor_bone).basis.orthonormalized()
		var shared_basis := shared_rig.get_bone_global_rest(shared_bone).basis.orthonormalized()
		var rotation := shared_basis.inverse() * original_basis
		var units := Basis.from_scale(Vector3.ONE * CENTIMETRES_TO_METRES)
		var basis := units * rotation
		var align := Transform3D(basis, -(basis * donor_contact))
		var mount := Node3D.new()
		var prop := MeshInstance3D.new()
		prop.name = source.name
		prop.mesh = source.mesh
		mount.add_child(prop)
		prop.owner = mount
		prop.transform = align * source.skin.get_bind_pose(index)
		var result := PackedScene.new()
		var packed := result.pack(mount) == OK
		mount.free()
		return result if packed else null
	return null
