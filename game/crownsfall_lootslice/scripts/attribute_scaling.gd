extends RefCounted
## Attribute contract v0.4; pure calculation, no live combat activation.
const ENHANCED := {
	"warrior":["strength","vitality"], "mage":["intelligence","wisdom"],
	"rogue":["dexterity","strength"], "druid":["wisdom","intelligence"],
	"ranger":["dexterity","charisma"], "oathkeeper":["strength","vitality"],
	"occultist":["intelligence","charisma"], "artificer":["intelligence","dexterity"]
}
static func coefficient(class_id: String, attribute: String) -> float:
	return 1.5 if attribute in ENHANCED.get(class_id,[]) else 1.0

static func bonuses(raw: Dictionary, class_id: String) -> Dictionary:
	var s := float(raw.get("strength",0.0))*coefficient(class_id,"strength")
	var d := float(raw.get("dexterity",0.0))*coefficient(class_id,"dexterity")
	var v := float(raw.get("vitality",0.0))*coefficient(class_id,"vitality")
	var i := float(raw.get("intelligence",0.0))*coefficient(class_id,"intelligence")
	var w := float(raw.get("wisdom",0.0))*coefficient(class_id,"wisdom")
	var c := float(raw.get("charisma",0.0))*coefficient(class_id,"charisma")
	var mana_per_int := 5.0 if coefficient(class_id,"intelligence")>1.0 else 3.0
	return {
		"physical_attack_power_additive":s*0.008,
		"crit_chance_fraction":d*0.0015,
		"attack_speed_additive":d*0.0025,
		"max_hp":v*4.0,
		"max_stamina":v*0.5,
		"spell_power_additive":i*0.006,
		"max_mana":float(raw.get("intelligence",0.0))*mana_per_int+w,
		"mana_regen_per_second":w*0.12,
		"healing_power_additive":w*0.005,
		"summon_power_additive":c*0.005,
		"reputation_gain_additive":c*0.0025,
		"outgoing_buff_strength_additive":c*0.0025
	}

## Owner-approved base critical damage; primary DEX only.
static func base_critical_damage(class_id: String) -> float:
	return 1.75 if class_id in ["rogue","ranger"] else 1.5
