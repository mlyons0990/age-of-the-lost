extends RefCounted
## Isolated v0.6 tier kernel. No inventory mutations or live drop activation.
const GATES := [70,63,56,49,42,35,28,18,10,1]
const ENDGAME := [20,2,3,4,12,17,13,12,10,7]
const DECAY := 0.045

static func probabilities(ilvl: int) -> Array[float]:
	var level := clampi(ilvl, 1, 70)
	var out: Array[float] = []
	var total := 0.0
	for i in range(10):
		var weight := 0.0
		if level >= GATES[i]:
			weight = float(ENDGAME[i]) * exp(-DECAY * (70-level) * (9-i))
		out.append(weight)
		total += weight
	for i in range(10):
		out[i] /= total
	return out

static func roll_tier(ilvl: int, rng: RandomNumberGenerator) -> int:
	var chance := rng.randf()
	var p := probabilities(ilvl)
	for i in range(10):
		chance -= p[i]
		if chance < 0.0:
			return i+1
	return 10

static func drop_band(zone_level: int, monster_level: int, rank: String) -> Vector2i:
	var source := clampi(clampi(monster_level, zone_level-4, zone_level+4), 1, 70)
	var upper := int({"normal":1,"magic":2,"rare":3,"boss":4}.get(rank,1))
	return Vector2i(maxi(1,source-3),mini(70,source+upper))

static func roll_item_level(zone_level: int, monster_level: int, rank: String, rng: RandomNumberGenerator) -> int:
	var band := drop_band(zone_level,monster_level,rank)
	# Proposed uniform band, pending measured drop distribution.
	return rng.randi_range(band.x,band.y)

static func required_level(ilvl: int, base_requirement: int) -> int:
	return clampi(maxi(base_requirement,ilvl-2),1,70)

static func side_capacity(rarity: int, fixed: bool, side: String, occupied: int) -> bool:
	if fixed or not side in ["prefix","suffix"] or occupied < 0:
		return false
	var cap := 3 if rarity == 2 else (1 if rarity == 1 else 0)
	return occupied < cap
