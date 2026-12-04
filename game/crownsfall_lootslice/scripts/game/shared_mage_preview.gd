extends RefCounted
## Optional local review of the shared Mage in the real campaign.
## Pass --shared-mage-review=/absolute/path after --. No save metadata is added.

const FLAG := "--shared-mage-review="
const STAFF := preload("res://models/higgsfield_mage/mage_staff.glb")
const TOME := preload("res://models/higgsfield_mage/mage_tome.glb")
const CASTS := ["Cast_Bolt", "Cast_Lunge", "Cast_Nova", "Cast_Sweep"]

static func campaign_profile(base: ClassData) -> ClassData:
	if base.id != "mage":
		return base
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(FLAG):
			var candidate := load_profile(base, arg.trim_prefix(FLAG))
			if candidate != null:
				return candidate
			push_warning("Shared Mage review assets were missing or incompatible. Using the current campaign Mage.")
			break
	return base

static func load_profile(base: ClassData, directory: String) -> ClassData:
	if base.id != "mage" or not directory.is_absolute_path():
		return null
	var atlas := _texture(directory.path_join("AOTL_Shared_Mage_Albedo.png"))
	var finish := _texture(directory.path_join("AOTL_Shared_Mage_Metallic_Roughness.png"))
	if atlas == null or finish == null:
		return null
	var model_path := directory.path_join("shared_mage_casts_v1.glb")
	if not FileAccess.file_exists(model_path):
		return null
	var document := GLTFDocument.new()
	var data := GLTFState.new()
	if document.append_from_file(model_path, data) != OK:
		return null
	var scene := document.generate_scene(data)
	if scene == null:
		return null
	var packed := PackedScene.new()
	var ok := _compatible(scene) and packed.pack(scene) == OK
	scene.free()
	if not ok:
		return null

	var profile := base.duplicate() as ClassData
	profile.hero_model = packed
	var outfit := ItemVisual.new()
	outfit.slot = "armor"
	outfit.id = "shared_mage_outfit"
	outfit.albedo = atlas
	outfit.metallic_roughness = finish
	profile.outfit = outfit
	var staff := ItemVisual.new()
	staff.slot = "weapon"
	staff.id = "shared_mage_staff"
	staff.model = STAFF
	var focus := ItemVisual.new()
	focus.slot = "offhand"
	focus.id = "shared_mage_focus"
	focus.model = TOME
	# Face the closed cover out from the shared left palm. Offsets are metres.
	focus.offset = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-0.042, 0.10, -0.018))
	var appearances: Dictionary[String, ItemVisual] = {}
	appearances.assign(base.gear_appearances)
	appearances["staff"] = staff
	appearances["focus"] = focus
	profile.gear_appearances = appearances
	return profile

static func _compatible(model: Node) -> bool:
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	var rigs := model.find_children("*", "Skeleton3D", true, false)
	if (model.name != &"SharedHero" and model.find_child("SharedHero", true, false) == null
			or meshes.size() != 1 or rigs.size() != 1):
		return false
	var rig := rigs[0] as Skeleton3D
	var grip := rig.find_bone("MAGE_Staff_Grip")
	if grip < 0 or rig.get_bone_parent(grip) < 0 or rig.get_bone_name(rig.get_bone_parent(grip)) != &"RightHand":
		return false
	for joint in ["Hips", "Spine", "Head", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot", "LeftHand", "RightHand"]:
		if rig.find_bone(joint) < 0:
			return false
	var player := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if player == null:
		return false
	for clip in ["Idle", "Walk", "Run", "Roll_Dodge", "Slash", "Cast"] + CASTS:
		if not player.has_animation(clip):
			return false
	return true

static func _texture(path: String) -> ImageTexture:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.load_from_file(path)
	if image == null or image.get_size() != Vector2i(1024, 1024):
		return null
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
