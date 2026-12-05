extends SceneTree

const SYSTEMS := preload("res://scripts/systems.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	var limits := SYSTEMS.equipment_bases()
	var starter_count := limits.values().filter(func(entry): return int(entry["minimum_item_level"]) <= 12).size()
	check(starter_count == 30, "All thirty early equipment bases are available")
	var found := {}
	for cls in ["warrior", "mage", "rogue", "cleric"]:
		seed(1189)
		for n in 1200:
			var item := SYSTEMS.make_item(1, 0.0, "", cls, 12)
			if not item.has("base_id"): continue
			var group: Dictionary = limits[item.base_id]
			assert(SYSTEMS.class_allows(item, cls))
			assert(group.slot == item.slot)
			assert(SYSTEMS.clean_item(item).base_id == item.base_id)
			assert(SYSTEMS.footprint(item) == Vector2i(group.footprint[0], group.footprint[1]))
			found[item.base_id] = item
	check(found.size() == starter_count, "Each eligible class can roll every assigned base at its item level")
	for entry in found.values():
		check(SYSTEMS.gear_valid({SYSTEMS.default_slot(entry): entry}, limits[entry.base_id].classes[0], 1),
			"The rolled item equips and validates: " + String(entry.base_id))
		var image_path := "res://assets/item_portraits/%s.png" % SYSTEMS.portrait_id(entry)
		var texture: Texture2D = load(image_path)
		var footprint := SYSTEMS.footprint(entry)
		check(texture != null and texture.get_width() * footprint.y == texture.get_height() * footprint.x,
			"The imported painted portrait matches its footprint: " + String(entry.base_id))
	var knife: Dictionary = found.get("veilrunner_dagger", {})
	check(SYSTEMS.footprint(knife) == Vector2i(1, 2) and not SYSTEMS.class_allows(knife, "warrior"),
		"The Rogue dagger has the canonical 1×2 geometry and class lock")
	var bag: Array = []
	check(SYSTEMS.insert(bag, knife) and not SYSTEMS.fits(bag, {"slot": "ring"}, Vector2i(0, 1)),
		"The dagger occupies its entire 1×2 bag rectangle")
	check(SYSTEMS.fits(bag, {"slot": "ring"}, Vector2i(0, 2)), "The cell immediately beneath the dagger stays open")
	var old_item := SYSTEMS.make_item(1, 0.0, "weapon", "warrior")
	check(not old_item.has("base_id") and SYSTEMS.footprint(old_item) == Vector2i(1, 3),
		"Existing explicit starter items keep their base type and size")
	check(not SYSTEMS.clean_item({"slot": "ring", "base_id": "crownguard_sword"}).has("base_id"),
		"Save normalization drops a mismatched base without deleting the item")
	var sash: Dictionary = found.get("aurelian_sash", {})
	check(SYSTEMS.footprint(sash) == Vector2i(2, 1) and SYSTEMS.class_allows(sash, "mage")
		and not SYSTEMS.class_allows(sash, "warrior"), "The cloth belt keeps its 2×1 footprint and class lock")
	var boots: Dictionary = found.get("citadel_sabatons", {})
	check(SYSTEMS.footprint(boots) == Vector2i(2, 2) and SYSTEMS.default_slot(boots) == "boots",
		"The new plate boots equip in the boots slot")
	var gloves: Dictionary = found.get("greenmarch_gloves", {})
	check(float(gloves.get("crit", 0.0)) > 0.0, "The Rogue gloves carry an offensive critical chance implicit")
	print("AOTL EQUIPMENT RESULT %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func check(passed: bool, message: String) -> void:
	checks += 1
	if not passed: failures += 1
	print(("PASS " if passed else "FAIL ") + message)
