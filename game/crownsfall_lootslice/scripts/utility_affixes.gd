extends RefCounted
## Candidate ranges, not final balance. Resource amounts use native class units.
const FAMILIES := [
	{"id":"block_chance","side":"suffix","stat":"block_chance","slots":["offhand"],"low":0.01,"high":0.20,"weight":100},
	{"id":"block_effectiveness","side":"suffix","stat":"block_effectiveness","slots":["offhand"],"low":0.02,"high":0.25,"weight":100},
	{"id":"physical_mitigation","side":"suffix","stat":"physical_mitigation","slots":["armor","robe","offhand"],"low":0.005,"high":0.10,"weight":100},
	{"id":"movement_speed","side":"suffix","stat":"movement_speed","slots":["boots","slippers"],"low":0.01,"high":0.20,"weight":100},
	{"id":"potion_effectiveness","side":"suffix","stat":"potion_effectiveness","slots":["belt"],"low":0.02,"high":0.30,"weight":100},
	{"id":"resource_capacity","side":"prefix","stat":"resource_capacity","slots":["helm","hood","ring","amulet","belt"],"low":2.0,"high":30.0,"weight":100},
	{"id":"resource_regeneration","side":"suffix","stat":"resource_regeneration","slots":["ring","amulet","belt"],"low":0.1,"high":3.0,"weight":100},
	{"id":"resource_generation","side":"suffix","stat":"resource_generation","slots":["weapon","staff","wand","gloves","wraps","ring","amulet"],"low":0.01,"high":0.20,"weight":100},
	{"id":"resource_cost_reduction","side":"suffix","stat":"resource_cost_reduction","slots":["ring","amulet","belt"],"low":0.01,"high":0.15,"weight":100}
]
static func collect(gear: Dictionary) -> Dictionary:
	var result := {}
	for family in FAMILIES:
		var total := 0.0
		for item in gear.values():
			if not item is Dictionary or not item.get("slot","") in family.slots: continue
			var raw: Variant = item.get(family.stat,0.0)
			if not (raw is int or raw is float): continue
			if is_finite(float(raw)): total+=clampf(float(raw),0.0,float(family.high))
		result[family.stat]=total
	return result

## Additional physical mitigation is multiplicative, never another armor roll.
static func physical_after_armor(amount: float, reduction: float) -> float:
	return maxf(0.0,amount)*(1.0-clampf(reduction,0.0,0.5))

## Only a shield-equipped defender may block; eligible hits defined by caller.
static func after_block(amount: float, chance: float, effectiveness: float, roll: float, shield_equipped: bool) -> float:
	if not shield_equipped or roll>=clampf(chance,0.0,0.75): return amount
	return maxf(0.0,amount)*(1.0-clampf(0.30+effectiveness,0.0,0.75))

static func reduced_cost(cost: float, reduction: float) -> float:
	return maxf(0.0,cost)*(1.0-clampf(reduction,0.0,0.5))
