extends RefCounted
## Candidate offensive affixes, additive within each category.
const SLOTS := ["weapon","staff","wand","gloves","wraps","ring","amulet"]
const SCHOOLS := ["fire","frost","lightning","nature","arcane","shadow","radiant"]
static func families() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for key in ["attack_speed_additive","cast_speed_additive","critical_damage_additive","physical_damage_additive","spell_damage_additive"]:
		out.append({"id":key,"side":"suffix" if key.ends_with("speed_additive") or key=="critical_damage_additive" else "prefix","stat":key,"slots":SLOTS,"low":0.01,"high":0.20,"weight":100})
	for school in SCHOOLS:
		var key := school+"_damage_additive"
		out.append({"id":key,"side":"prefix","stat":key,"slots":SLOTS,"low":0.01,"high":0.20,"weight":100})
	return out
static func collect(gear: Dictionary) -> Dictionary:
	var out := {}
	for f in families():
		var total := 0.0
		for item in gear.values():
			if not item is Dictionary or not item.get("slot","") in f.slots: continue
			var raw: Variant = item.get(f.stat,0.0)
			if (raw is float or raw is int) and is_finite(float(raw)): total+=clampf(float(raw),0.0,float(f.high))
		out[f.stat]=total
	return out
