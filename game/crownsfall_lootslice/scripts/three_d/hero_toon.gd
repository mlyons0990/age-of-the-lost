extends RefCounted
## Painterly anime look for heroes and held gear (12-05 roadmap step 1): converts each imported BaseMaterial3D into
## hero_toon (banded light, cool shade, metal highlight, rim) with a hero_outline ink pass. Gear styling (tint / glow /
## armour-tier recolour) is passed straight into the same material, so styling never drops the toon look.
## F6 in game toggles it for comparison.
const TOON := preload("res://shaders/hero_toon.gdshader")
const OUTLINE := preload("res://shaders/hero_outline.gdshader")
static var enabled := true
static var _outlines := {}       # albedo texture id -> shared outline material

static func make(src: Material, params: Dictionary = {}) -> Material:
	var b := src as BaseMaterial3D
	if b == null:
		return null
	var m := ShaderMaterial.new()
	m.shader = TOON
	m.set_shader_parameter("albedo_tex", b.albedo_texture)
	m.set_shader_parameter("has_albedo", b.albedo_texture != null)
	m.set_shader_parameter("base_color", b.albedo_color)
	var orm: Texture2D = b.metallic_texture if b.metallic_texture != null else b.roughness_texture
	m.set_shader_parameter("orm_tex", orm)
	m.set_shader_parameter("has_orm", orm != null)
	m.set_shader_parameter("metallic_v", b.metallic)
	m.set_shader_parameter("normal_tex", b.normal_texture)
	m.set_shader_parameter("has_normal", b.normal_enabled and b.normal_texture != null)
	for k in params:
		m.set_shader_parameter(k, params[k])
	m.next_pass = outline_for(b)
	return m

static func outline_for(b: BaseMaterial3D) -> ShaderMaterial:
	var key := b.albedo_texture.get_instance_id() if b.albedo_texture != null else -1
	if key == -1 or not _outlines.has(key):
		var o := ShaderMaterial.new()
		o.shader = OUTLINE
		o.set_shader_parameter("albedo_tex", b.albedo_texture)
		o.set_shader_parameter("has_albedo", b.albedo_texture != null)
		o.set_shader_parameter("base_color", b.albedo_color)
		if key == -1:
			return o
		_outlines[key] = o
	return _outlines[key]

## Give every mesh under `root` the toon look (surfaces that already carry a toon override are left alone).
static func apply(root: Node) -> void:
	if not enabled or root == null:
		return
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null: continue
		for i in m.mesh.get_surface_count():
			var cur := m.get_surface_override_material(i)
			if cur is ShaderMaterial and (cur as ShaderMaterial).shader == TOON: continue
			var t := make(m.mesh.surface_get_material(i))
			if t != null: m.set_surface_override_material(i, t)

## Comparison toggle: off stores the toon overrides and shows the imported materials; on puts them back.
static func set_enabled(root: Node, on: bool) -> void:
	enabled = on
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null: continue
		if not on:
			var saved := []
			for i in m.mesh.get_surface_count(): saved.append(m.get_surface_override_material(i))
			m.set_meta("toon_saved", [saved, m.material_override])
			for i in m.mesh.get_surface_count(): m.set_surface_override_material(i, null)
			m.material_override = null
		elif m.has_meta("toon_saved"):
			var s: Array = m.get_meta("toon_saved")
			for i in (s[0] as Array).size(): m.set_surface_override_material(i, s[0][i])
			m.material_override = s[1]
			m.remove_meta("toon_saved")
	if on: apply(root)
