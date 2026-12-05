extends Node
## Shows the character's equipment on the 3D hero (owner 11-27): composition, not a hero subclass. Reads the
## ClassData's ItemVisual resources (by item rarity) and applies them to the hero's own meshes:
##   weapon  -> restyles the weapon meshes (tint + emissive glow by rarity)
##   offhand -> shows / restyles the shield (Knight) or tome (Mage); hidden when no off-hand is equipped
##   armor   -> recolours the body's cloth and metal (shaders/hero_armor.gdshader) by armour tier; rare and
##              legendary armour swap in the T2 Veteran / T3 Relic outfit body (ItemVisual.outfit, step 3)
const ARMOR_SHADER := preload("res://shaders/hero_armor.gdshader")
const HERO_TOON := preload("res://scripts/three_d/hero_toon.gd")
const SYSTEMS := preload("res://scripts/systems.gd")
const ITEM_VISUAL := preload("res://scripts/game/data/item_visual.gd")
var body: Node3D
var class_data: Resource
var originals := {}              # mesh instance id -> [original material per surface]
var applied := {}                # slot -> visual id (for tests)
var base_body := {}              # the class's own body: {"mesh", "skin"} (outfit tier 1)
var outfit_id := ""              # outfit currently worn ("" = the base body)

func setup(hero_body: Node3D, cd: Resource) -> void:
	body = hero_body
	class_data = cd
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var mats := []
		for i in m.mesh.get_surface_count(): mats.append(m.mesh.surface_get_material(i))
		originals[m.get_instance_id()] = mats
	var b := _body_mesh()
	if b != null: base_body = {"mesh": b.mesh, "skin": b.skin}

func _body_mesh() -> MeshInstance3D:
	for mi in body.find_children("char*", "MeshInstance3D", true, false):
		return mi as MeshInstance3D
	return null

## Wear an outfit tier: put the outfit's fitted body mesh (same skeleton, same bone order) on the hero's own body
## node, so the skeleton, clips, weapons and sockets are untouched. null = the class's base outfit.
func _outfit(v: Resource) -> void:
	var want: PackedScene = v.get("outfit") if v != null else null
	var id := want.resource_path if want != null else ""
	if id == outfit_id: return
	var b := _body_mesh()
	if b == null or base_body.is_empty(): return
	var mesh: Mesh = base_body["mesh"]
	var skin: Skin = base_body["skin"]
	if want != null:
		var inst := want.instantiate()
		var src := inst.find_children("char*", "MeshInstance3D", true, false)
		if not src.is_empty():
			mesh = (src[0] as MeshInstance3D).mesh
			skin = (src[0] as MeshInstance3D).skin
		inst.free()
	for i in b.get_surface_override_material_count():
		b.set_surface_override_material(i, null)
	b.material_override = null
	b.mesh = mesh
	b.skin = skin
	var mats := []
	for i in mesh.get_surface_count(): mats.append(mesh.surface_get_material(i))
	originals[b.get_instance_id()] = mats
	if HERO_TOON.enabled:          # (HERO_TOON.apply walks children only, so the body's own surfaces here)
		for i in mats.size():
			var tm = HERO_TOON.make(mats[i])
			if tm != null: b.set_surface_override_material(i, tm)
	outfit_id = id
	applied["outfit"] = id.get_file().get_basename() if id != "" else ""

func _meshes(prefix: String) -> Array:
	var out := []
	if prefix == "": return out
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name).begins_with(prefix): out.append(mi)
	return out

func _visual(list: Array, item) -> Resource:
	if item == null or list.is_empty(): return null
	return list[clampi(int(item.get("rarity", 0)), 0, list.size() - 1)]

## The named base selects its fitted model independently of rarity.
func _held_visual(list: Array, item, slot: String) -> Resource:
	var fallback := _visual(list, item)
	if not item is Dictionary:
		return fallback
	var base := SYSTEMS.item_base(item)
	var path := String(base.get("held_model", ""))
	if path.is_empty():
		return fallback
	var sockets := _sockets()
	if sockets == null or not sockets.has_authored_grip(slot) or not ResourceLoader.exists(path, "PackedScene"):
		return fallback
	var scene := load(path) as PackedScene
	if scene == null:
		return fallback
	var visual := ITEM_VISUAL.new()
	visual.id = "catalog_" + String(item["base_id"])
	visual.slot = slot
	visual.model = scene
	return visual

## A named chest base keeps its fitted outfit independent of other equipped gear.
func _armor_visual(item) -> Resource:
	var fallback := _visual(class_data.armor_visuals, item)
	if not item is Dictionary:
		return fallback
	var path := String(SYSTEMS.item_base(item).get("outfit_model", ""))
	if path.is_empty() or not ResourceLoader.exists(path, "PackedScene"):
		return fallback
	var outfit := load(path) as PackedScene
	if outfit == null:
		return fallback
	var visual := ITEM_VISUAL.new()
	visual.id = "catalog_" + String(item["base_id"])
	visual.slot = "armor"
	visual.outfit = outfit
	return visual

## Apply the whole gear set (slot -> item dictionary, as in game_state.gd).
func apply(gear: Dictionary) -> void:
	if body == null or class_data == null: return
	_style(_held_visual(class_data.weapon_visuals, gear.get("weapon"), "weapon"), "weapon", class_data.weapon_visuals[0].mesh_prefix if not class_data.weapon_visuals.is_empty() else "")
	var off = gear.get("offhand")
	var off_prefix: String = class_data.offhand_visuals[0].mesh_prefix if not class_data.offhand_visuals.is_empty() else ""
	var ov := _held_visual(class_data.offhand_visuals, off, "offhand")
	_style(ov, "offhand", off_prefix)
	var socketed: bool = ov != null and ov.model != null and _sockets() != null
	for m in _meshes(off_prefix): m.visible = off != null and not socketed
	var av := _armor_visual(gear.get("armor"))
	_outfit(av)
	_armor(av)

## Items with their own model (ItemVisual.model, e.g. models/weapons/held/*_held.glb) go into the hero's grip socket
## (equipment_sockets3d) and replace the fitted weapon; items without one restyle the hero's own meshes.
func _sockets() -> Node:
	var p := get_parent()
	return p.get("equipment_sockets") if p != null and p.get("equipment_sockets_available") else null

func _style(v: Resource, slot: String, prefix: String) -> void:
	applied[slot] = v.id if v != null else ""
	var sockets := _sockets()
	var targets := _meshes(prefix)
	if sockets != null and sockets.has_slot(slot):
		var cur: Node3D = sockets.get_equipped(slot)
		if v != null and v.model != null:
			if cur == null or cur.get_meta("visual_id", "") != v.id:
				sockets.equip_scene(slot, v.model, v.offset)
				cur = sockets.get_equipped(slot)
				if cur != null: cur.set_meta("visual_id", v.id)
			targets = cur.find_children("*", "MeshInstance3D", true, false) if cur != null else []
			for t in targets:
				if not originals.has(t.get_instance_id()):
					var mats := []
					for i in t.mesh.get_surface_count(): mats.append(t.mesh.surface_get_material(i))
					originals[t.get_instance_id()] = mats
		elif cur != null:
			sockets.unequip(slot)
	for mi in targets:
		var m := mi as MeshInstance3D
		var mats: Array = originals.get(m.get_instance_id(), [])
		for i in mats.size():
			var src = mats[i]
			if HERO_TOON.enabled and src is BaseMaterial3D:
				var p := {} if v == null else {"tint": v.tint, "glow": v.glow}
				m.set_surface_override_material(i, HERO_TOON.make(src, p))
				continue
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
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if not String(m.name).begins_with("char"): continue
		var src = originals.get(m.get_instance_id(), [null])[0]
		if v == null or v.outfit != null or (v.cloth.a <= 0.0 and v.metal.a <= 0.0) or not src is BaseMaterial3D or src.albedo_texture == null:
			m.material_override = null
			continue
		if HERO_TOON.enabled:
			m.material_override = HERO_TOON.make(src, {"cloth": v.cloth, "metal": v.metal})
			continue
		var sm := ShaderMaterial.new()
		sm.shader = ARMOR_SHADER
		sm.set_shader_parameter("albedo_tex", src.albedo_texture)
		sm.set_shader_parameter("cloth", v.cloth)
		sm.set_shader_parameter("metal", v.metal)
		sm.set_shader_parameter("roughness_v", src.roughness)
		m.material_override = sm
