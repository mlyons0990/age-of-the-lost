extends RefCounted
## Initial runtime-supported subset; do not activate until integration QA.
const T := preload("res://scripts/procedural_tiers.gd")
const E := preload("res://scripts/elemental_affixes.gd")
const U := preload("res://scripts/utility_affixes.gd")
const O := preload("res://scripts/offensive_affixes.gd")
const FAMILIES := [
	{"id":"flat_physical","side":"prefix","stat":"dmg","slots":["weapon","gloves","ring","amulet"],"low":1,"high":100,"weight":100},
	{"id":"flat_spell","side":"prefix","stat":"spell_power","slots":["staff","wand","focus","wraps","ring","amulet"],"low":1,"high":100,"weight":100},
	{"id":"flat_life","side":"prefix","stat":"hp","slots":["armor","robe","helm","hood","boots","slippers","belt","ring","amulet"],"low":5,"high":150,"weight":100},
	{"id":"flat_armor","side":"prefix","stat":"armor","slots":["offhand","helm","hood","armor","robe","boots","slippers","ring","amulet"],"low":2,"high":120,"weight":100},
	{"id":"critical_chance","side":"suffix","stat":"crit","slots":["weapon","staff","wand","gloves","wraps","ring","amulet"],"low":0.002,"high":0.08,"weight":100},
	{"id":"vitality","side":"suffix","stat":"vitality","slots":["offhand","helm","hood","belt","ring","amulet"],"low":1,"high":30,"weight":100},
	{"id":"strength","side":"suffix","stat":"strength","slots":["helm","hood","amulet"],"low":1,"high":30,"weight":100},
	{"id":"intelligence","side":"suffix","stat":"intelligence","slots":["helm","hood","amulet"],"low":1,"high":30,"weight":100},
	{"id":"wisdom","side":"suffix","stat":"wisdom","slots":["helm","hood","amulet"],"low":1,"high":30,"weight":100},
	{"id":"dexterity","side":"suffix","stat":"dexterity","slots":["helm","hood","amulet"],"low":1,"high":30,"weight":100},
	{"id":"charisma","side":"suffix","stat":"charisma","slots":["helm","hood","amulet"],"low":1,"high":30,"weight":100}
]

static func eligible(slot: String, side: String, existing: Array) -> Array[Dictionary]:
	var used := {}
	for mod in existing:
		if mod is Dictionary:
			used[String(mod.get("id",""))]=true
	var out: Array[Dictionary] = []
	for family in FAMILIES + E.families() + U.FAMILIES + O.families():
		if family.side==side and slot in family.slots and not used.has(family.id):
			out.append(family)
	return out

static func range_for(family: Dictionary, tier: int) -> Vector2:
	# Provisional linear scaling; exact life example from v0.5.
	if family.id=="flat_life":
		return [Vector2(126,150),Vector2(106,125),Vector2(86,105),Vector2(76,85),Vector2(61,75),Vector2(46,60),Vector2(31,45),Vector2(26,30),Vector2(11,25),Vector2(5,10)][tier-1]
	var span := float(family.high)-float(family.low)
	return Vector2(float(family.low)+span*(10-tier)/10.0,float(family.low)+span*(11-tier)/10.0)

static func roll_one(slot: String, side: String, ilvl: int, existing: Array, rng: RandomNumberGenerator) -> Dictionary:
	var pool := eligible(slot,side,existing)
	if pool.is_empty():
		return {}
	var total := 0
	for family in pool:
		total += int(family.weight)
	var ticket := rng.randi_range(1,total)
	var chosen: Dictionary = pool.back()
	for family in pool:
		ticket -= int(family.weight)
		if ticket<=0:
			chosen=family
			break
	var tier := T.roll_tier(ilvl,rng)
	var bounds := range_for(chosen,tier)
	var value := rng.randf_range(bounds.x,bounds.y)
	return {"id":chosen.id,"side":side,"tier":tier,"stat":chosen.stat,"value":value}

static func propose_add(item: Dictionary, side: String, rng: RandomNumberGenerator) -> Dictionary:
	# Pure candidate only: caller must validate ownership, charge and atomically save.
	if not item.has("item_level") or not item.get("mods") is Array:
		return {}
	var mods: Array = item.mods
	var count := 0
	for mod in mods:
		if mod is Dictionary and mod.get("side")==side:
			count+=1
	if not T.side_capacity(int(item.get("rarity",0)),item.has("unique_id") or item.has("set_id"),side,count):
		return {}
	var next := roll_one(String(item.get("slot","")),side,int(item.item_level),mods,rng)
	if next.is_empty():
		return {}
	var result := item.duplicate(true)
	result.mods.append(next)
	result[next.stat]=float(result.get(next.stat,0.0))+float(next.value)
	return result
