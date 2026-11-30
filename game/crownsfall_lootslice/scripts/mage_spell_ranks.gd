extends RefCounted
## Mage pilot. Optional rank mechanic for future classes, not a global requirement.
## Candidate coefficients validated in numerical simulations, not yet live.
const GATES := [1,8,15,22,29,36,43,50,60,70]
const DAMAGE := [1.0,1.12,1.25,1.39,1.54,1.70,1.87,2.05,2.24,2.44]
const COST_REFERENCE := [24,36,84,120,170,225,300,390,480,600]
const BASE := {"cinder_thread":{"mana":0.0,"dmg":1.05,"cd":0.7,"recovery":0.28,"kind":"builder"},"glacial_stitch":{"mana":14.0,"dmg":1.3,"cd":5.0,"recovery":0.38,"kind":"damage"},"arcane_fold":{"mana":16.0,"dmg":0.0,"cd":8.0,"recovery":0.12,"kind":"utility"},"ashen_ward":{"mana":20.0,"dmg":0.0,"cd":12.0,"recovery":0.15,"kind":"utility"},"starfall_script":{"mana":24.0,"dmg":2.4,"cd":7.0,"recovery":0.45,"kind":"damage"}}
static func maximum_rank(level: int) -> int:
	var rank := 0
	for gate in GATES:
		if level>=gate: rank+=1
	return rank
static func quote(id: String, level: int, rank: int) -> Dictionary:
	if not BASE.has(id) or rank<1 or rank>maximum_rank(level) or level>70: return {}
	var def: Dictionary = BASE[id]
	var i := rank-1
	var mana := roundf(float(def.mana)*(float(COST_REFERENCE[i])/24.0 if def.kind=="damage" else 1.0+0.12*i))
	return {"id":id,"rank":rank,"mode":"free" if mana==0.0 else "flat","flat":mana,"damage":float(def.dmg)*float(DAMAGE[i]),"gain":3.0+2.0*i if def.kind=="builder" else 0.0,"cd":def.cd,"recovery":def.recovery}
## Shared spell identity/cooldown; no separate slots per rank.
## Adaptive threshold is a simulation policy, not automatic runtime behavior.
static func selected_rank(id: String, level: int, current: float, maximum: float, mixed: bool) -> int:
	var rank := maximum_rank(level)
	if mixed and maximum>0.0 and current<maximum*0.45 and BASE.has(id) and BASE[id].kind=="damage":
		return maxi(1,rank-2)
	return rank

## Apply only to supported base abilities, after existing mastery transformations.
## Aura replacement remains legacy until its upkeep economy is calibrated.
static func apply(skill: Dictionary, level: int, rank: int) -> Dictionary:
	var id := String(skill.get("id",""))
	var q := quote(id,level,rank)
	if q.is_empty() or skill.get("type","")=="aura": return skill.duplicate(true)
	var result := skill.duplicate(true)
	var index := rank-1
	var factor := float(DAMAGE[index])
	var cost_factor := float(COST_REFERENCE[index])/24.0 if BASE[id].kind=="damage" else 1.0+0.12*index
	result["mana"]=roundf(float(skill.get("mana",0.0))*cost_factor)
	for key in ["dmg","burn"]:
		if result.has(key): result[key]=float(result[key])*factor
	if BASE[id].kind=="builder":
		result["gain_on_hit"]=float(skill.get("gain_on_hit",3.0))+2.0*index
	result["spell_rank"]=rank
	return result

static func valid_preferences(raw: Variant, class_id: String, level: int) -> bool:
	if not raw is Dictionary or raw.size()>BASE.size(): return false
	if class_id!="mage": return raw.is_empty()
	for id in raw:
		if not BASE.has(id): return false
		var value: Variant = raw[id]
		if not value is int and not value is float: return false
		if not is_finite(float(value)) or float(value)!=floor(float(value)) or value<1 or value>maximum_rank(level): return false
	return true
