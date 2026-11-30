extends SceneTree
## The real hero appearance and socket code must work on the same body and
## skeleton when an outfit, gear family or inventory item changes.

const SOCKETS := preload("res://scripts/three_d/equipment_sockets3d.gd")
const APPEARANCE := preload("res://scripts/game/gear_visuals.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
const SYS := preload("res://scripts/systems.gd")
const STATE := preload("res://scripts/game/game_state.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func _node(sockets: Node, slot: String) -> Node3D:
	return sockets.inventory_models.get(slot, {}).get("node") as Node3D

func _run() -> void:
	var warrior: ClassData = SKILLS.class_data("warrior").duplicate()
	var mage: ClassData = SKILLS.class_data("mage").duplicate()
	var shared: Node3D = warrior.hero_model.instantiate()
	root.add_child(shared)
	var sockets := SOCKETS.new()
	shared.add_child(sockets)
	_check(sockets.configure(shared), "One model exposes equipment mounts")
	_check(sockets.sockets.size() == 4, "Exactly four equipment slots resolve on the shared body")
	for slot in SOCKETS.VISIBLE_SLOTS:
		_check(sockets.has_slot(slot), "Shared body resolves " + slot)
	var appearance := APPEARANCE.new()
	shared.add_child(appearance)
	appearance.setup(shared, warrior, sockets)
	var torso := shared.find_child("char1") as MeshInstance3D
	var shared_mesh := torso.mesh
	var shared_skeleton: Skeleton3D = sockets.skeleton

	var outfit := ItemVisual.new()
	outfit.slot = "armor"
	# A QA-only atlas on the existing UVs. Production class atlases are content.
	var palette := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	palette.fill(Color("#797c91"))
	outfit.albedo = ImageTexture.create_from_image(palette)
	warrior.outfit = outfit
	appearance.apply({})
	var first_skin := torso.get_surface_override_material(0) as BaseMaterial3D
	_check(first_skin != null and first_skin.albedo_texture == outfit.albedo, "Class outfit binds an atlas on the existing body")
	var chest := SYS.make_item(1, 0.0, "armor", "warrior")
	chest.rarity = 2
	appearance.apply({"armor": chest})
	var plate := torso.get_surface_override_material(0) as ShaderMaterial
	_check(plate != null and plate.get_shader_parameter("albedo_tex") == outfit.albedo, "Chest tier styles the class atlas")
	appearance.apply({})
	_check(torso.get_surface_override_material(0) is BaseMaterial3D, "Removing chest restores the class outfit")

	var state := STATE.new_character("warrior")
	var helm := SYS.make_item(1, 0.0, "helm", "warrior")
	_check(state.add_item(helm) and state.equip(helm.uid) == "", "The actual inventory equips the Sallet")
	appearance.apply(state.gear)
	await process_frame
	var attached := _node(sockets, "helm")
	_check(attached != null and attached.name == "CrownsfallSallet", "The Sallet appears at the helmet mount")
	if attached != null:
		_check(attached.global_basis.get_scale().is_equal_approx(Vector3.ONE), "Headgear stays metre-scaled")
		_check(attached.get_parent() == sockets.get_socket("helm"), "Headgear follows the existing Head joint")
	state.save()
	var reloaded := STATE.load_saved()
	appearance.apply(reloaded.gear)
	_check(attached == _node(sockets, "helm"), "Reload and repeated stats application preserve the same helmet instance")

	for family in ["legs", "boots", "gloves", "ring", "amulet", "belt", "wraps", "slippers"]:
		var slot := SYS.default_slot({"slot": family})
		state.gear[slot] = {"slot": family, "rarity": 3}
	appearance.apply(state.gear)
	_check(attached == _node(sockets, "helm")
		and not sockets.inventory_models.has("armor")
		and not sockets.inventory_models.has("gloves")
		and sockets.inventory_models.size() == 1,
		"Legs, boots, gloves, rings, amulets and belts have no visual attachments")
	_check((torso.get_surface_override_material(0) as BaseMaterial3D).albedo_texture == outfit.albedo,
		"Stats-only gear has no effect on the outfit material")

	_check(state.unequip("helm") == "", "The actual inventory removes the Sallet")
	appearance.apply(state.gear)
	_check(_node(sockets, "helm") == null and (not is_instance_valid(attached) or not attached.visible),
		"Unequipping hides the old helmet immediately")

	appearance.class_data = mage
	var hood := SYS.make_item(1, 0.0, "hood", "mage")
	var wand := SYS.make_item(1, 0.0, "wand", "mage")
	appearance.apply({"helm": hood, "weapon": wand, "offhand": {"slot": "focus", "rarity": 0}})
	_check(torso.mesh == shared_mesh and sockets.skeleton == shared_skeleton, "Another class appearance uses the same mesh and skeleton")
	_check(_node(sockets, "helm") != null and _node(sockets, "helm").name == "ScholarHood", "Class switch can mount a different helmet on that skeleton")
	var focus_variant := ItemVisual.new()
	focus_variant.slot = "offhand"
	focus_variant.model = load("res://models/higgsfield_mage/mage_tome.glb") as PackedScene
	mage.gear_appearances["apprentice_focus"] = focus_variant
	appearance.apply({"helm": hood, "weapon": wand, "offhand": {"slot": "focus", "base_id": "apprentice_focus", "rarity": 0}})
	_check(_node(sockets, "offhand") != null and _node(sockets, "offhand").is_visible(),
		"An offhand base ID selects its own compatible scene")
	var wand_instance := _node(sockets, "weapon")
	_check(wand_instance != null and wand_instance.name == "AurelianWand", "Wand selects its item-family mesh")
	if is_instance_valid(wand_instance):
		var wand_mesh := wand_instance.find_child("MAGE_Staff", true, false) as MeshInstance3D
		_check(is_instance_valid(wand_mesh) and wand_mesh.is_visible_in_tree(), "Replacement geometry stays visible even when names match stock props")
	var temporary := Node3D.new()
	sockets.equip_node("weapon", temporary)
	appearance.apply({"helm": hood, "weapon": wand})
	_check(is_instance_valid(wand_instance) and not wand_instance.visible and temporary.visible, "A temporary attachment covers an inventory model during stat refresh")
	sockets.unequip("weapon")
	_check(is_instance_valid(wand_instance) and wand_instance.visible and not temporary.visible, "Removing the temporary attachment reveals the equipped wand")
	appearance.apply({"weapon": {"slot": "staff", "rarity": 0}})
	_check(_node(sockets, "weapon") == null and is_instance_valid(wand_instance) and not wand_instance.visible, "Changing weapon family retires the old piece")

	for class_id in ["rogue", "cleric"]:
		appearance.class_data = SKILLS.class_data(class_id)
		appearance.apply({"helm": {"slot": "helm", "rarity": 0}})
		_check(_node(sockets, "helm") != null and torso.mesh == shared_mesh and sockets.skeleton == shared_skeleton,
			class_id + ": item profile uses the same rig and body")

	shared.queue_free()
	await process_frame
	print("SHARED HERO APPEARANCE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
