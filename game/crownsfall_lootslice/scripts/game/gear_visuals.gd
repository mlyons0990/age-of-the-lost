extends Node
## Composes a class outfit and the four visible gear slots on a hero body.
## Existing imported props and rarity materials remain valid fallbacks.
const ARMOR_SHADER := preload("res://shaders/hero_armor.gdshader")
var body: Node3D
var class_data: Resource
var equipment_sockets: Node
var original_visibility := {}
var stock_meshes: Array[MeshInstance3D] = []
var originals := {}              # mesh instance id -> [original material per surface]
var applied := {}                # slot -> visual id (for tests)

func setup(hero_body: Node3D, cd: Resource, sockets: Node = null) -> void:
	body = hero_body
	class_data = cd
	equipment_sockets = sockets
	stock_meshes.clear()
	originals.clear()
	original_visibility.clear()
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null: continue
		stock_meshes.append(m)
		var mats := []
		for i in m.mesh.get_surface_count(): mats.append(m.mesh.surface_get_material(i))
		originals[m.get_instance_id()] = mats
		original_visibility[m.get_instance_id()] = m.visible

func _meshes(prefix: String) -> Array:
	var out := []
	if prefix == "": return out
	for mi in stock_meshes:
		if is_instance_valid(mi) and String(mi.name).begins_with(prefix): out.append(mi)
	return out

func _visual(list: Array, item) -> Resource:
	if item == null or list.is_empty(): return null
	return list[clampi(int(item.get("rarity", 0)), 0, list.size() - 1)]

## Apply an equipment snapshot. Stats-only slots never enter this pipeline.
func apply(gear: Dictionary) -> void:
	if body == null or class_data == null:
		return
	var weapon := _apply_slot("weapon", gear.get("weapon"), class_data.weapon_visuals)
	var offhand: Variant = gear.get("offhand")
	_apply_slot("offhand", offhand, class_data.offhand_visuals, weapon if offhand == null else null)
	_apply_slot("helm", gear.get("helm"), [])
	_apply_slot("armor", gear.get("armor"), class_data.armor_visuals)

func _resolve(slot: String, item: Variant, rarity_visuals: Array) -> ItemVisual:
	if not item is Dictionary:
		return null
	for key in [String(item.get("unique_id", "")), String(item.get("base_id", "")), String(item.get("slot", slot))]:
		if key.is_empty():
			continue
		var selected := class_data.gear_appearances.get(key) as ItemVisual
		if selected != null and selected.slot == slot:
			return selected
	return _visual(rarity_visuals, item)

func _apply_slot(slot: String, item: Variant, rarity_visuals: Array, pair: ItemVisual = null) -> ItemVisual:
	var visual := _resolve(slot, item, rarity_visuals)
	var model: PackedScene = visual.model if visual != null else null
	var offset: Transform3D = visual.offset if visual != null else Transform3D.IDENTITY
	var socket_meshes: Array = []
	var model_mounted := false
	if is_instance_valid(equipment_sockets):
		if pair != null and pair.paired_model != null:
			equipment_sockets.apply_inventory(slot, true, pair.paired_model, pair.paired_offset)
		else:
			equipment_sockets.apply_inventory(slot, item is Dictionary, model, offset)
		socket_meshes = equipment_sockets.built_in.get(slot, [])
		model_mounted = equipment_sockets.inventory_models.has(slot)
	if slot == "armor":
		_armor(visual)
		return visual
	var prefix: String = visual.mesh_prefix if visual != null else ""
	if prefix.is_empty() and not rarity_visuals.is_empty():
		prefix = rarity_visuals[0].mesh_prefix
	for mesh in _meshes(prefix):
		if mesh not in socket_meshes:
			mesh.visible = item is Dictionary and not model_mounted and bool(original_visibility.get(mesh.get_instance_id(), true))
	_style(visual, slot, prefix)
	return visual

func _style(v: Resource, slot: String, prefix: String) -> void:
	applied[slot] = v.id if v != null else ""
	for mi in _meshes(prefix):
		var m := mi as MeshInstance3D
		var mats: Array = originals.get(m.get_instance_id(), [])
		for i in mats.size():
			var src = mats[i]
			if v == null or (v.tint == Color.WHITE and v.glow.a <= 0.0) or not src is BaseMaterial3D:
				m.set_surface_override_material(i, null)
				continue
			var mat: BaseMaterial3D = src.duplicate()
			mat.albedo_color = mat.albedo_color * v.tint
			if v.glow.a > 0.0:
				mat.emission_enabled = true
				mat.emission = Color(v.glow.r, v.glow.g, v.glow.b)
				mat.emission_energy_multiplier = 0.04 + v.glow.a * 0.16     # a faint inner light; detail stays painted
				mat.rim_enabled = true
				mat.rim = 0.35 + v.glow.a * 0.4
				mat.rim_tint = 0.9
			m.set_surface_override_material(i, mat)

func _armor(v: Resource) -> void:
	applied["armor"] = v.id if v != null else ""
	var outfit := class_data.outfit as ItemVisual
	var cloth: Color = v.cloth if v != null and v.cloth.a > 0.0 else outfit.cloth if outfit != null else Color.TRANSPARENT
	var metal: Color = v.metal if v != null and v.metal.a > 0.0 else outfit.metal if outfit != null else Color.TRANSPARENT
	var finish: Texture2D
	if outfit != null:
		finish = outfit.metallic_roughness
	if v != null and (v.albedo != null or v.metallic_roughness != null):
		finish = v.metallic_roughness
	for mi in _meshes("char"):
		var m := mi as MeshInstance3D
		var mats: Array = originals.get(m.get_instance_id(), [])
		for surface in mats.size():
			var src := mats[surface] as BaseMaterial3D
			if src == null:
				continue
			var atlas: Texture2D = src.albedo_texture
			if outfit != null and outfit.albedo != null:
				atlas = outfit.albedo
			if v != null and v.albedo != null:
				atlas = v.albedo
			var material: Material
			if atlas != null and (cloth.a > 0.0 or metal.a > 0.0):
				var painted := ShaderMaterial.new()
				painted.shader = ARMOR_SHADER
				painted.set_shader_parameter("albedo_tex", atlas)
				painted.set_shader_parameter("cloth", cloth)
				painted.set_shader_parameter("metal", metal)
				painted.set_shader_parameter("roughness_v", src.roughness)
				if finish != null:
					painted.set_shader_parameter("metallic_roughness", finish)
					painted.set_shader_parameter("use_metallic_roughness", true)
				material = painted
			elif atlas != src.albedo_texture or finish != null:
				var reskin := src.duplicate() as BaseMaterial3D
				reskin.albedo_texture = atlas
				if finish != null:
					reskin.roughness_texture = finish
					reskin.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
					reskin.roughness = 1.0
					reskin.metallic_texture = finish
					reskin.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
					reskin.metallic = 1.0
				material = reskin
			m.set_surface_override_material(surface, material)
