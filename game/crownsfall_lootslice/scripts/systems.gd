extends RefCounted
## Pure inventory and stat operations. Coordinates use whole cells; no UI state.
const WIDTH := 10
const HEIGHT := 6
const MAX_ITEM_LEVEL := 70
const AFFIXES := preload("res://scripts/game/item_affixes.gd")
const SLOTS := ["weapon", "offhand", "helm", "armor", "gloves", "belt", "boots", "amulet", "ring1", "ring2"]
const ATTRS := ["strength", "dexterity", "vitality", "intelligence", "wisdom", "charisma"]
const FOOTPRINTS := {"weapon": Vector2i(1, 3), "offhand": Vector2i(2, 2), "helm": Vector2i(2, 2), "armor": Vector2i(2, 3), "gloves": Vector2i(2, 2), "belt": Vector2i(2, 1), "boots": Vector2i(2, 2), "amulet": Vector2i(1, 1), "ring": Vector2i(1, 1), "staff": Vector2i(2, 4), "wand": Vector2i(1, 2), "focus": Vector2i(1, 2), "robe": Vector2i(2, 3), "hood": Vector2i(2, 2), "wraps": Vector2i(2, 2), "slippers": Vector2i(2, 2)}
const NAMES := {"weapon": "Longsword", "offhand": "Kite Shield", "helm": "Sallet", "armor": "Plate Cuirass", "gloves": "Gauntlets", "belt": "War Belt", "boots": "Sabatons", "amulet": "Memory Sigil", "ring": "Signet Ring", "staff": "Aurelian Staff", "wand": "Ember Wand", "focus": "Prismatic Focus", "robe": "Wayfarer Robe", "hood": "Scholar Hood", "wraps": "Silk Wraps", "slippers": "Spellweave Slippers"}
const MULT := [1.0, 1.25, 1.55, 2.0]
const UNIQUE_ID := "emberwake_circlet"
const EQUIPMENT_BASE_PATH := "res://data/catalog_equipment.json"
static var _equipment_bases := {}

static func make_unique() -> Dictionary:
	var item := make_item(40, 0.0, "hood", "mage", 40, 3)
	item.erase("affixes")
	for key in ATTRS: item.erase(key)
	item.merge({"name":"Emberwake Circlet", "unique_id":UNIQUE_ID, "armor":60.0, "intelligence":12.0, "value":125},true)
	return item

static func unique_valid(item: Dictionary) -> bool:
	if not item.has("unique_id"): return true
	var required: Variant = item.get("level",0)
	if not required is float and not required is int: return false
	return is_finite(float(required)) and item.unique_id is String and item.unique_id == UNIQUE_ID and item.get("slot") == "hood" and float(required) >= 40

static func footprint(item: Dictionary) -> Vector2i:
	var base := item_base(item)
	if not base.is_empty():
		var cells: Array = base["footprint"]
		return Vector2i(cells[0], cells[1])
	return FOOTPRINTS.get(String(item.get("slot", "ring")), Vector2i.ONE)

static func fits(bag: Array, item: Dictionary, at: Vector2i, ignore := "") -> bool:
	var r := Rect2i(at, footprint(item))
	if at.x < 0 or at.y < 0 or r.end.x > WIDTH or r.end.y > HEIGHT:
		return false
	for other in bag:
		if String(other.get("uid", "")) == ignore and ignore != "":
			continue
		if r.intersects(Rect2i(Vector2i(int(other.get("x", 0)), int(other.get("y", 0))), footprint(other))):
			return false
	return true

static func insert(bag: Array, item: Dictionary) -> bool:
	for y in HEIGHT:
		for x in WIDTH:
			if fits(bag, item, Vector2i(x, y)):
				item["x"] = x
				item["y"] = y
				bag.append(item)
				return true
	return false

static func sort_bag(bag: Array) -> bool:
	var ordered := bag.duplicate(true)
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var aa := footprint(a); var bb := footprint(b)
		return aa.x * aa.y > bb.x * bb.y)
	var result: Array = []
	for item in ordered:
		if not insert(result, item):
			return false # preserve original placement when packing fails
	bag.assign(result)
	return true

static func uid() -> String:
	return "%x-%x-%x" % [Time.get_ticks_usec(), randi(), randi()]

static func equipment_bases() -> Dictionary:
	if _equipment_bases.is_empty() and FileAccess.file_exists(EQUIPMENT_BASE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(EQUIPMENT_BASE_PATH))
		if parsed is Dictionary:
			_equipment_bases = parsed
	return _equipment_bases

static func item_base(item: Dictionary) -> Dictionary:
	var base: Dictionary = equipment_bases().get(String(item.get("base_id", "")), {})
	if base.get("slot", "") != item.get("slot"):
		return {}
	return base

static func base_name(item: Dictionary) -> String:
	return String(item_base(item).get("name", NAMES.get(item.get("slot"), "")))

static func portrait_id(item: Dictionary) -> String:
	var base := item_base(item)
	return String(item.get("unique_id", base.get("portrait_id", item.get("slot", "weapon"))))

static func _base_for_drop(slot: String, class_id: String, item_lvl: int, rarity: int) -> String:
	var choices: Array[String] = []
	for id in equipment_bases():
		var entry: Dictionary = equipment_bases()[id]
		if entry["slot"] == slot and class_id in entry["classes"] and item_lvl >= int(entry["minimum_item_level"]) \
				and int(entry.get("drop_rarity", rarity)) == rarity:
			choices.append(String(id))
	if choices.is_empty():
		return ""
	return choices.pick_random() if randf() < 0.60 else ""

## Encounter elites already receive +1 combat level. Add just one more to their drop level.
static func drop_item_level(monster_level: int, elite: bool, boss: bool) -> int:
	return clampi(monster_level + (2 if boss else (1 if elite else 0)), 1, MAX_ITEM_LEVEL)

## Items from saves predating item_level take their old level as the drop level.
static func item_level(item: Dictionary) -> int:
	var value: Variant = item.get("item_level", item.get("level", 1))
	if (value is int or value is float) and is_finite(float(value)):
		return int(clampf(float(value), 1.0, MAX_ITEM_LEVEL))
	return clampi(int(item.get("level", 1)), 1, MAX_ITEM_LEVEL)

static func make_item(required_level: int, boost := 0.0, forced := "", class_id := "warrior",
		source_item_level := 0, forced_rarity := -1) -> Dictionary:
	required_level = clampi(required_level, 1, MAX_ITEM_LEVEL)
	var item_lvl := clampi(source_item_level if source_item_level > 0 else required_level, 1, MAX_ITEM_LEVEL)
	var keys := drop_pool(class_id)
	var slot: String = forced if NAMES.has(forced) else keys[randi() % keys.size()]
	var roll := randf() + boost
	var rarity := clampi(forced_rarity, 0, 3) if forced_rarity >= 0 else (3 if roll > 0.965 else (2 if roll > 0.83 else (1 if roll > 0.55 else 0)))
	var base_id := _base_for_drop(slot, class_id, item_lvl, rarity) if forced.is_empty() else ""
	var v: float = MULT[rarity] * randf_range(0.85, 1.15)
	var it := {"uid": uid(), "slot": slot, "rarity": rarity, "level": required_level, "item_level": item_lvl, "name": NAMES[slot], "dmg": 0.0, "armor": 0.0, "hp": 0.0, "crit": 0.0, "spell_power": 0.0}
	match slot:
		"weapon": it["dmg"] = round((3 + item_lvl * 1.6) * v)
		"staff": it["spell_power"] = round((4 + item_lvl * 1.9) * v)
		"wand": it["spell_power"] = round((2 + item_lvl * 1.1) * v)
		"focus": it["spell_power"] = round((1 + item_lvl * 0.6) * v)
		"robe":
			it["armor"] = round((4 + item_lvl * 1.4) * v)
			it["intelligence"] = maxi(1, roundi((1 + item_lvl * 0.2) * v))
		"hood", "wraps", "slippers": it["armor"] = round((2 + item_lvl * 0.7) * v)
		"armor":
			it["armor"] = round((8 + item_lvl * 3) * v)
			it["hp"] = round(item_lvl * 2 * v)
		"offhand", "helm", "gloves", "boots": it["armor"] = round((4 + item_lvl * 1.5) * v)
		"belt": it["hp"] = round((4 + item_lvl * 3) * v)
		"ring", "amulet":
			it["crit"] = snappedf(0.012 * v, 0.001)
			it["hp"] = round(item_lvl * 2 * v)
	if not base_id.is_empty():
		it["base_id"] = base_id
		var base := item_base(it)
		if base.has("stat"):
			var stat: String = base["stat"]
			it[stat] = round(float(it[stat]) * float(base["multiplier"]))
		if base.has("critical_chance"):
			it["crit"] = float(base["critical_chance"])
		it["name"] = base["name"]
	if rarity >= 1:
		var affixes := AFFIXES.roll(it)
		if not affixes.is_empty():
			it["affixes"] = affixes
		it["name"] = ["", "Etched ", "Dawnforged ", "Epochbound "][rarity] + base_name(it)
	it["value"] = roundi((5 + item_lvl * 2) * MULT[rarity] * (1 + rarity))
	return it

static func drop_pool(class_id: String) -> Array:
	if class_id == "mage": return ["staff", "wand", "focus", "robe", "hood", "wraps", "slippers", "belt", "amulet", "ring"]
	if class_id == "rogue": return ["weapon", "armor", "helm", "gloves", "boots", "belt", "amulet", "ring"]   # twin daggers: no shield
	return ["weapon", "offhand", "armor", "helm", "gloves", "boots", "belt", "amulet", "ring"]

static func default_slot(item: Dictionary) -> String:
	return {"ring": "ring1", "staff": "weapon", "wand": "weapon", "focus": "offhand", "robe": "armor", "hood": "helm", "wraps": "gloves", "slippers": "boots"}.get(String(item.get("slot", "")), String(item.get("slot", "")))

static func legal_slot(item: Dictionary, slot: String) -> bool:
	return default_slot(item) == slot or (item.get("slot") == "ring" and slot == "ring2")

static func class_allows(item: Dictionary, class_id: String) -> bool:
	var base := item_base(item)
	return drop_pool(class_id).has(String(item.get("slot", ""))) and (base.is_empty() or class_id in base["classes"])

static func gear_valid(gear: Dictionary, class_id: String, level: int) -> bool:
	var unique_ids := {}
	for slot in gear:
		var item = gear[slot]
		if item == null: continue
		if not item is Dictionary or not legal_slot(item, slot) or not class_allows(item, class_id) or int(item.get("level", 1)) > level: return false
		if not unique_valid(item): return false
		if item.has("affixes") and AFFIXES.clean(item, item["affixes"]) != item["affixes"]: return false
		if item.has("unique_id"):
			if unique_ids.has(item.unique_id): return false
			unique_ids[item.unique_id] = true
	if gear.get("weapon") is Dictionary and gear.weapon.slot == "staff" and gear.get("offhand") != null: return false
	return true

static func derive(level: int, gear: Dictionary, modifiers: Dictionary, class_id := "warrior") -> Dictionary:
	var a := {"strength": 10.0 + 2 * (level - 1), "dexterity": 8.0 + level - 1, "vitality": 10.0 + 2 * (level - 1), "intelligence": 6.0 + level - 1, "wisdom": 7.0 + level - 1, "charisma": 5.0 + floor((level - 1) / 2.0)}
	if class_id == "mage":
		a = {"strength": 4.0, "dexterity": 8.0 + 0.5 * (level - 1), "vitality": 8.0 + level - 1, "intelligence": 12.0 + 3 * (level - 1), "wisdom": 10.0 + 2 * (level - 1), "charisma": 5.0 + floor((level - 1) / 2.0)}
	var g := {"dmg": 0.0, "armor": 0.0, "hp": 0.0, "crit": 0.0, "spell_power": 0.0}
	for it in gear.values():
		if it is Dictionary:
			for k in a: a[k] += float(it.get(k, 0.0))
			for k in g: g[k] += float(it.get(k, 0.0))
			var modifiers_on_item := AFFIXES.bonuses(it)
			for key in modifiers_on_item:
				if a.has(key): a[key] += float(modifiers_on_item[key])
				elif g.has(key): g[key] += float(modifiers_on_item[key])
	var power: float = (10 + 3 * (level - 1) + g.dmg) * (1 + 0.008 * a.strength + float(modifiers.get("dmg", 0)))
	var spell: float = power * (1 + 0.006 * a.intelligence) + g.spell_power
	if class_id == "mage": spell = (10 + 2.5 * (level - 1) + g.spell_power) * (1 + 0.018 * a.intelligence + float(modifiers.get("spell_dmg", 0)))
	return {"max_hp": round((60 + (8 if class_id == "mage" else 12) * (level - 1) + 4 * a.vitality + g.hp) * (1 + float(modifiers.get("hp", 0)))),
		"max_mp": round(30 + 3 * (level - 1) + 2 * a.intelligence + a.wisdom),
		"dmg": power, "spell_power": spell,
		"armor": (5 + 2 * level + g.armor) * (1 + float(modifiers.get("armor", 0))),
		"crit": clampf(0.03 + 0.0015 * a.dexterity + g.crit + float(modifiers.get("crit", 0)), 0, 0.6),
		"mana_regen": 2 + 0.12 * a.wisdom, "attributes": a, "m": modifiers}

static func clean_item(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not NAMES.has(String(raw.get("slot", ""))): return {}
	var out := {"uid": (String(raw.uid) if raw.has("uid") else uid()), "slot": String(raw.slot), "name": String(raw.get("name", "Recovered gear")).left(64), "rarity": clampi(int(raw.get("rarity", 0)), 0, 3), "level": clampi(int(raw.get("level", 1)), 1, MAX_ITEM_LEVEL)}
	out["item_level"] = item_level(raw)
	if not item_base(raw).is_empty():
		out["base_id"] = String(raw["base_id"])
	for k in ATTRS + ["dmg", "armor", "hp", "crit", "spell_power"]:
		var value: float = float(raw.get(k, 0))
		out[k] = clampf(value, 0, 0.2 if k == "crit" else 10000) if is_finite(value) else 0.0
	out["x"] = clampi(int(raw.get("x", 0)), 0, WIDTH - 1)
	out["y"] = clampi(int(raw.get("y", 0)), 0, HEIGHT - 1)
	out["value"] = clampi(int(raw.get("value", 5)), 1, 100000)
	if raw.has("unique_id") and unique_valid(raw): out.unique_id = raw.unique_id
	var affixes := AFFIXES.clean(out, raw.get("affixes", []))
	if not affixes.is_empty():
		out["affixes"] = affixes
	return out
