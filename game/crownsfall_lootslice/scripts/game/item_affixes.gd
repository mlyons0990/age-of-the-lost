extends RefCounted
## Item affixes run only when a registry effect has a matching runtime stat.
const DATA_PATH := "res://data/item_affixes.json"
static var _data: Dictionary

static func _registry() -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary and parsed.get("schema_version") == 1:
			_data = parsed
	return _data

static func _caps(item: Dictionary) -> Dictionary:
	var caps: Array = _registry().get("rarity_caps", [])
	var rarity := int(item.get("rarity", 0))
	return caps[rarity] if rarity >= 0 and rarity < caps.size() else {}

static func _profile(item: Dictionary) -> String:
	return _registry().get("profiles_by_base", {}).get(item.get("slot", ""), "")

static func _tiers(definition: Dictionary, item_level: int) -> Array:
	return definition.get("tiers", []).filter(func(tier): return int(tier["minimum_item_level"]) <= item_level)

static func roll(item: Dictionary) -> Array:
	var caps := _caps(item).duplicate()
	if item.has("unique_id") or caps.is_empty() or int(item.get("rarity", 0)) == 0:
		return []
	var profile := _profile(item)
	var item_level := int(item.get("item_level", 1))
	var definitions: Dictionary = _registry().get("affixes", {})
	var available: Array[String] = []
	for id in definitions:
		var definition: Dictionary = definitions[id]
		if definition.has("runtime") and profile in definition["allowed_profiles"] and not _tiers(definition, item_level).is_empty():
			available.append(id)
	var result := []
	while not available.is_empty():
		var total := 0
		for id in available:
			total += int(definitions[id]["weight"]) if int(caps.get(definitions[id]["position"], 0)) > 0 else 0
		if total == 0:
			break
		var pick := randi_range(1, total)
		for id in available:
			var definition: Dictionary = definitions[id]
			var position: String = definition["position"]
			if int(caps.get(position, 0)) <= 0:
				continue
			pick -= int(definition["weight"])
			if pick > 0:
				continue
			var tiers := _tiers(definition, item_level)
			var tier: Dictionary = tiers.pick_random()
			var bounds: Array = tier["range"]
			result.append({"id": id, "tier": int(tier["tier"]), "amount": randi_range(int(bounds[0]), int(bounds[1]))})
			caps[position] -= 1
			var group: String = definition["exclusive_group"]
			available = available.filter(func(other): return definitions[other]["exclusive_group"] != group)
			break
	return result

## Validate persisted modifiers without recomputing or deleting any legacy base stats.
static func clean(item: Dictionary, raw: Variant) -> Array:
	if not raw is Array or item.has("unique_id"):
		return []
	var caps := _caps(item).duplicate()
	var profile := _profile(item)
	var item_level := int(item.get("item_level", item.get("level", 1)))
	var definitions: Dictionary = _registry().get("affixes", {})
	var used := {}
	var result := []
	for entry in raw:
		if not entry is Dictionary or not entry.get("id") is String:
			continue
		var id: String = entry["id"]
		var def: Dictionary = definitions.get(id, {})
		if not def.has("runtime") or profile not in def["allowed_profiles"]:
			continue
		var position: String = def["position"]
		var group: String = def["exclusive_group"]
		if int(caps.get(position, 0)) <= 0 or used.has(group):
			continue
		var number: Variant = entry.get("tier")
		var amount: Variant = entry.get("amount")
		if not _whole(number) or not _whole(amount):
			continue
		for tier in _tiers(def, item_level):
			if int(tier["tier"]) != int(number):
				continue
			var bounds: Array = tier["range"]
			if amount >= bounds[0] and amount <= bounds[1]:
				result.append({"id": id, "tier": int(number), "amount": int(amount)})
				caps[position] -= 1
				used[group] = true
			break
	return result

static func _whole(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and absf(float(value)) <= 10000.0 \
		and float(value) == floorf(float(value))

static func bonuses(item: Dictionary) -> Dictionary:
	var totals := {}
	var definitions: Dictionary = _registry().get("affixes", {})
	for affix in clean(item, item.get("affixes", [])):
		var effect: Dictionary = definitions[affix["id"]]["runtime"]
		var stat: String = effect["stat"]
		totals[stat] = float(totals.get(stat, 0)) + float(affix["amount"]) * float(effect["multiplier"])
	return totals

static func lines(item: Dictionary) -> PackedStringArray:
	var result: PackedStringArray = []
	var definitions: Dictionary = _registry().get("affixes", {})
	for affix in clean(item, item.get("affixes", [])):
		var effect: Dictionary = definitions[affix["id"]]["runtime"]
		var suffix := "%" if effect["stat"] == "crit" else ""
		result.append("+%d%s %s  ·  Tier %d" % [affix["amount"], suffix, effect["label"], affix["tier"]])
	return result
