extends SceneTree

const SYS := preload("res://scripts/systems.gd")
const AFFIX := preload("res://scripts/game/item_affixes.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	var allowed := {
		"weapon": ["added_physical", "crit_chance_pct"], "staff": ["spell_power", "crit_chance_pct"],
		"offhand": ["armor", "defensive_attribute"], "armor": ["armor", "maximum_life"],
		"gloves": ["spell_power", "crit_chance_pct"], "boots": ["armor", "maximum_life"],
		"belt": ["maximum_life", "defensive_attribute"],
		"ring": ["spell_power", "crit_chance_pct", "maximum_life", "offensive_attribute", "defensive_attribute"],
	}
	for slot in allowed:
		var generated := SYS.make_item(1, 0.0, slot, "warrior", 70, 2)
		var ids: Array = generated.get("affixes", []).map(func(affix): return affix["id"])
		ids.sort()
		allowed[slot].sort()
		check(ids == allowed[slot], "Implemented affixes respect the slot allocation: " + slot)
	var saw_top := false
	seed(526)
	for n in 120:
		var low := SYS.make_item(1, 0.0, "weapon", "warrior", 9, 2)
		var high := SYS.make_item(1, 0.0, "weapon", "warrior", 70, 2)
		assert(low.affixes.all(func(a): return a.tier == 1))
		assert(high.affixes.all(func(a): return a.tier >= 1 and a.tier <= 8))
		saw_top = saw_top or high.affixes.any(func(a): return a.tier == 8)
	check(saw_top, "Higher item level unlocks top-tier rolls while level 9 stays in tier 1")
	var magic := SYS.make_item(1, 0.0, "ring", "warrior", 12, 1)
	check(magic.affixes.size() == 2, "Magic ring rolls at most one prefix and one suffix")
	check(not SYS.make_item(1, 0.0, "weapon", "warrior", 12, 0).has("affixes"), "Normal items keep their implicit stats")
	check(not SYS.make_unique().has("affixes"), "Fixed unique effects retain their authored stats")
	var sword := SYS.make_item(1, 0.0, "weapon", "warrior", 1, 2)
	sword.affixes = [{"id": "added_physical", "tier": 1, "amount": 3}]
	var accepted := SYS.clean_item(sword)
	check(accepted.affixes == sword.affixes and accepted.dmg == sword.dmg, "Save uses the same rolled numbers without baking them in twice")
	var clean_stats := SYS.derive(1, {"weapon": accepted}, {})
	accepted.erase("affixes")
	check(clean_stats["dmg"] > SYS.derive(1, {"weapon": accepted}, {})["dmg"], "Damage affix reaches the character's derived stats")
	check("+3 Physical Damage" in AFFIX.lines(sword)[0], "Gear tooltip uses the same validated tier and amount")
	var invalid := [
		{"id": "maximum_life", "tier": 1, "amount": 5},
		{"id": "resistance_pct", "tier": 1, "amount": 3},
		{"id": "added_physical", "tier": 2, "amount": 6},
		{"id": "added_physical", "tier": 1, "amount": 3.5},
		{"id": "added_physical", "tier": 1, "amount": 3},
		{"id": "added_physical", "tier": 1, "amount": 4},
	]
	sword.affixes = invalid
	check(not SYS.gear_valid({"weapon": sword}, "warrior", 1), "Equip validation rejects cross-slot or malformed saved rolls")
	check(SYS.clean_item(sword).affixes == [{"id": "added_physical", "tier": 1, "amount": 3}],
		"Save normalization preserves just the legal roll and leaves the item itself intact")
	sword.erase("affixes")
	sword["vitality"] = 7
	var legacy := SYS.clean_item(sword)
	check(legacy.vitality == 7 and legacy.uid == sword.uid, "Legacy equipment retains rolled stats and stable IDs")
	print("AOTL ITEM AFFIXES %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func check(passed: bool, detail: String) -> void:
	checks += 1
	if not passed: failures += 1
	print(("PASS " if passed else "FAIL ") + detail)
