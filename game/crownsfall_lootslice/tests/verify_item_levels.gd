extends SceneTree

const SYSTEMS := preload("res://scripts/systems.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	check(SYSTEMS.drop_item_level(9, false, false) == 9, "Ordinary drops use enemy level")
	check(SYSTEMS.drop_item_level(10, true, false) == 11, "Elite bonus counts the combat level bonus once")
	check(SYSTEMS.drop_item_level(9, false, true) == 11, "Boss drops gain two item levels")
	check(SYSTEMS.drop_item_level(69, false, true) == 70, "Drop level caps at 70")

	seed(182)
	var baseline := SYSTEMS.make_item(10, 0.0, "weapon", "warrior", 10, 2)
	seed(182)
	var boosted := SYSTEMS.make_item(10, 0.0, "weapon", "warrior", 14, 2)
	check(baseline.level == boosted.level and baseline.item_level == 10 and boosted.item_level == 14,
		"Drop level and equip requirement are independent")
	check(boosted.dmg > baseline.dmg and boosted.value > baseline.value, "Item level scales damage and value")
	check(SYSTEMS.gear_valid({"weapon": boosted}, "warrior", 10), "Higher item level does not raise the equip requirement")
	check(not SYSTEMS.gear_valid({"weapon": boosted}, "warrior", 9), "A lower character level still cannot equip")

	seed(73)
	var basic := SYSTEMS.make_item(10, 0.0, "weapon", "warrior", 10, 0)
	seed(73)
	var rare := SYSTEMS.make_item(10, 0.0, "weapon", "warrior", 10, 2)
	check(rare.rarity == 2 and rare.name.begins_with("Dawnforged "), "Forced reward rarity is rolled once")
	check(rare.dmg > basic.dmg and rare.value > basic.value, "Forced rarity controls item stats and value")

	var legacy := rare.duplicate(true)
	legacy.erase("item_level")
	var saved := SYSTEMS.clean_item(legacy)
	check(saved.uid == legacy.uid and saved.level == legacy.level and saved.dmg == legacy.dmg,
		"Old saves retain their stable ID, equip level and rolled stats")
	check(saved.item_level == legacy.level, "Old saves infer item level")
	check(SYSTEMS.clean_item(boosted).item_level == 14, "New item levels survive normalization")
	check(SYSTEMS.clean_item({"slot": "ring", "level": 17, "item_level": {}}).item_level == 17,
		"Malformed optional item level falls back to the equip level")
	check(SYSTEMS.clean_item({"slot": "ring", "level": 70, "item_level": 80}).item_level == 70,
		"The save loader accepts the endgame cap and clamps above it")
	var unique := SYSTEMS.make_unique()
	check(SYSTEMS.unique_valid(unique) and unique.item_level == 40 and unique.armor == 60.0,
		"Emberwake keeps its fixed identity and armour")
	check(SYSTEMS.footprint(boosted) == Vector2i(1, 3) and SYSTEMS.footprint(saved) == Vector2i(1, 3),
		"Item level and migration leave footprints intact")
	print("AOTL ITEM LEVEL RESULT %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func check(passed: bool, message: String) -> void:
	checks += 1
	if not passed:
		failures += 1
	print(("PASS " if passed else "FAIL ") + message)
