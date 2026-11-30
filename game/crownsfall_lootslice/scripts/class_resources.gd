extends RefCounted
## Pure native-resource economy. Base capacity and regeneration are explicit
## calibration inputs, not inferred from the owner-approved target pools.
const CLASSES := {
	"warrior":{"id":"rage","conversion":0.15,"events":["attack","damage_taken"],"decay":true},
	"mage":{"id":"mana","conversion":1.0,"events":[],"decay":false},
	"rogue":{"id":"energy","conversion":0.1,"events":[],"decay":false},
	"druid":{"id":"essence","conversion":0.5,"events":["nature_ability"],"decay":false},
	"ranger":{"id":"focus","conversion":0.15,"events":["basic_attack"],"decay":false},
	"oathkeeper":{"id":"conviction","conversion":0.2,"events":["divine_strike","protection"],"decay":false},
	"occultist":{"id":"soul_essence","conversion":0.5,"events":["soul_extraction","spell_effect"],"decay":false},
	"artificer":{"id":"charge","conversion":0.2,"events":["attack","construct","recharge"],"decay":false}
}
static func derive(class_id: String, base_capacity: float, base_regeneration: float, attributes: Dictionary, gear: Dictionary) -> Dictionary:
	if not CLASSES.has(class_id) or not is_finite(base_capacity) or not is_finite(base_regeneration) or base_capacity<=0 or base_regeneration<0: return {}
	var rule: Dictionary = CLASSES[class_id]
	var rate := float(rule.conversion)
	var capacity := base_capacity+rate*maxf(0.0,float(attributes.get("max_resource",0.0)))+maxf(0.0,float(gear.get("resource_capacity",0.0)))
	var regeneration := base_regeneration+rate*maxf(0.0,float(attributes.get("resource_regen_per_second",0.0)))+maxf(0.0,float(gear.get("resource_regeneration",0.0)))
	if not is_finite(capacity) or not is_finite(regeneration): return {}
	return {"resource_id":rule.id,"maximum":maxf(1.0,round(capacity)),"regeneration":regeneration,"generation_bonus":maxf(0.0,float(gear.get("resource_generation",0.0))),"cost_reduction":clampf(float(gear.get("resource_cost_reduction",0.0)),0.0,0.5)}

## Called only after aim, cooldown, state and other activation checks pass.
## Pure quote: caller commits exactly once using the same state/version.
static func quote_cost(definition: Dictionary, current: float, maximum: float, reduction: float) -> Dictionary:
	if not is_finite(current) or not is_finite(maximum) or not is_finite(reduction) or current<0.0 or maximum<=0.0 or current>maximum: return {}
	var factor := 1.0-clampf(reduction,0.0,0.5)
	var mode := String(definition.get("mode",""))
	var flat := float(definition.get("flat",0.0))
	var percent := float(definition.get("percent",0.0))
	if not is_finite(flat) or not is_finite(percent) or flat<0.0 or percent<0.0 or percent>1.0: return {}
	var cost := 0.0
	match mode:
		"free": pass
		"flat": cost=flat*factor
		"percent": cost=maximum*percent*factor
		"hybrid": cost=(flat+maximum*percent)*factor
		"variable":
			var lower := float(definition.get("minimum",-1.0))
			var upper := float(definition.get("maximum",-1.0))
			if not is_finite(lower) or not is_finite(upper) or lower<=0.0 or upper<lower: return {}
			if current<lower*factor: return {}
			cost=minf(current,upper*factor)
		_: return {}
	if not is_finite(cost) or cost>current or (mode!="free" and cost<=0.0): return {}
	return {"cost":cost,"remaining":current-cost,"maximum_snapshot":maximum,"mode":mode}

## Authored events only; caller must deduplicate by cast/event ID before crediting.
static func event_gain(class_id: String, event: String, authored_amount: float, bonus: float, current: float, maximum: float, proc_depth: int = 0) -> float:
	if not CLASSES.has(class_id) or proc_depth!=0 or not event in CLASSES[class_id].events: return 0.0
	if not is_finite(authored_amount) or not is_finite(bonus) or not is_finite(current) or not is_finite(maximum): return 0.0
	return minf(maxf(0.0,maximum-current),maxf(0.0,authored_amount)*(1.0+clampf(bonus,0.0,1.0)))

static func tick(class_id: String, current: float, maximum: float, regeneration: float, decay: float, delta: float, in_combat: bool) -> float:
	if not CLASSES.has(class_id) or delta<=0.0: return current
	var loss := maxf(0.0,decay) if CLASSES[class_id].decay and not in_combat else 0.0
	return clampf(current+(maxf(0.0,regeneration)-loss)*delta,0.0,maximum)
