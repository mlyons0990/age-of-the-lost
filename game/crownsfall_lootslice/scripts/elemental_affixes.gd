extends RefCounted
## Candidate elemental equipment bridge. Flat added damage is weapon-hit only.
const SCHOOLS := ["fire","frost","lightning","nature","arcane","shadow","radiant"]
const OFFENSE := ["weapon","staff","wand","gloves","wraps","ring","amulet"]
const DEFENSE := ["offhand","helm","hood","armor","robe","boots","slippers","belt","ring","amulet"]
static func families() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for school in SCHOOLS:
		out.append({"id":"added_"+school,"side":"prefix","stat":"added_"+school,"slots":OFFENSE,"low":1.0,"high":60.0,"weight":100})
		out.append({"id":"resist_"+school,"side":"suffix","stat":"resist_"+school,"slots":DEFENSE,"low":0.005,"high":0.25,"weight":100})
		out.append({"id":"penetrate_"+school,"side":"suffix","stat":"penetrate_"+school,"slots":OFFENSE,"low":0.002,"high":0.15,"weight":100})
	return out

static func collect(gear: Dictionary) -> Dictionary:
	var result := {"added_damage":{},"resistances":{},"penetration":{}}
	for item in gear.values():
		if not item is Dictionary: continue
		var slot := String(item.get("slot",""))
		for school in SCHOOLS:
			if slot in OFFENSE:
				_accumulate(result.added_damage,school,item.get("added_"+school,0.0),60.0)
				_accumulate(result.penetration,school,item.get("penetrate_"+school,0.0),0.15)
			if slot in DEFENSE:
				_accumulate(result.resistances,school,item.get("resist_"+school,0.0),0.25)
	return result

static func _accumulate(target: Dictionary, school: String, raw: Variant, maximum: float) -> void:
	if not (raw is float or raw is int): return
	var value := float(raw)
	if not is_finite(value) or value<=0.0: return
	target[school] = float(target.get(school,0.0))+minf(value,maximum)
