extends RefCounted
## Attribute contract v0.9; pure calculation, no live combat activation.
const ENHANCED := {
	"warrior":["strength","vitality"], "mage":["intelligence","wisdom"],
	"rogue":["dexterity","strength"], "druid":["wisdom","charisma"],
	"ranger":["dexterity","charisma"], "oathkeeper":["strength","wisdom"],
	"occultist":["charisma","intelligence"], "artificer":["intelligence","dexterity"]
}
const CLASS_RESOURCES := {"warrior":"rage","mage":"mana","rogue":"energy","druid":"essence","ranger":"focus","oathkeeper":"conviction","occultist":"soul_essence","artificer":"charge"}

static func resource_id(class_id: String) -> String:
	return String(CLASS_RESOURCES.get(class_id,""))

static func coefficient(class_id: String, attribute: String) -> float:
	var pair: Array = ENHANCED.get(class_id,[])
	var priority := pair.find(attribute)
	return 1.5 if priority == 0 else (1.25 if priority == 1 else 1.0)

static func bonuses(raw: Dictionary, class_id: String) -> Dictionary:
	var s := float(raw.get("strength",0.0))*coefficient(class_id,"strength")
	var d := float(raw.get("dexterity",0.0))*coefficient(class_id,"dexterity")
	var v := float(raw.get("vitality",0.0))*coefficient(class_id,"vitality")
	var i := float(raw.get("intelligence",0.0))*coefficient(class_id,"intelligence")
	var w := float(raw.get("wisdom",0.0))*coefficient(class_id,"wisdom")
	var c := float(raw.get("charisma",0.0))*coefficient(class_id,"charisma")
	var int_coefficient := coefficient(class_id,"intelligence")
	var resource_per_int := 5.0 if int_coefficient == 1.5 else 3.0 * int_coefficient
	return {
		"physical_attack_power_additive":s*0.008,
		"crit_chance_fraction":d*0.0015,
		"attack_speed_additive":d*0.0025,
		"max_hp":v*4.0,
		"max_stamina":v*0.5,
		"spell_power_additive":i*0.006,
		"max_resource":float(raw.get("intelligence",0.0))*resource_per_int+w,
		"resource_regen_per_second":w*0.12,
		"healing_power_additive":w*0.005,
		"summon_power_additive":c*0.005,
		"reputation_gain_additive":c*0.0025,
		"outgoing_buff_strength_additive":c*0.0025
	}

## Owner-approved base critical damage; primary DEX only.
static func base_critical_damage(class_id: String) -> float:
	return 1.75 if class_id in ["rogue","ranger"] else 1.5
