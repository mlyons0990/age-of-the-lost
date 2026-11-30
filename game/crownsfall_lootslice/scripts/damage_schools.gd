extends RefCounted
## Pure candidate mitigation. Fractions, not percentage integers.
## Provisional balance: resistance cap 75%, vulnerability floor -50%.
const SCHOOLS := ["physical","fire","frost","lightning","nature","arcane","shadow","radiant"]
const COLORS := {"physical":"#E4E1DA","fire":"#FF7628","frost":"#68D8FF","lightning":"#F5F542","nature":"#269D55","arcane":"#DA8BFF","shadow":"#7842B8","radiant":"#FFE4B5"}
static func color_for(school: String) -> Color:
	return Color(String(COLORS.get(school,COLORS.physical)))
static func mitigate(amount: float, school: String, defenses: Dictionary, penetration: Dictionary, source_level: int) -> float:
	if not is_finite(amount) or amount<=0.0 or not school in SCHOOLS:
		return 0.0
	if school=="physical":
		var armor := maxf(0.0,float(defenses.get("armor",0.0)))
		return amount*(1.0-armor/(armor+40.0+12.0*maxi(1,source_level)))
	var resist := float(defenses.get(school,0.0))
	var pen := maxf(0.0,float(penetration.get(school,0.0)))
	if not is_finite(resist) or not is_finite(pen): return 0.0
	var effective := clampf(clampf(resist,-0.5,0.75)-pen,-0.5,0.75)
	return amount*(1.0-effective)

static func resolve_components(components: Dictionary, defenses: Dictionary, penetration: Dictionary, source_level: int) -> Dictionary:
	# Keep components separate for combat text. Do not roll crit or variance here.
	var dealt := {}
	var total := 0.0
	for school in SCHOOLS:
		if not components.has(school): continue
		var value := mitigate(float(components[school]),school,defenses,penetration,source_level)
		dealt[school]=value
		total+=value
	return {"components":dealt,"total":total}

## One hit, one variance/crit roll, one integer total. Round by largest remainder.
static func hit_components(packet: Dictionary, variance: float, critical: bool, defenses: Dictionary, source_level: int) -> Dictionary:
	var components := {}
	var school := String(packet.get("school","physical"))
	var multiplier := clampf(variance,0.9,1.1)
	if critical: multiplier *= float(packet.get("crit_multiplier",1.75))
	components[school] = maxf(0.0,float(packet.get("direct",0.0)))*multiplier
	var extra: Dictionary = packet.get("added_damage",{})
	for key in SCHOOLS:
		var amount := float(extra.get(key,0.0))
		if is_finite(amount) and amount>0.0:
			components[key] = float(components.get(key,0.0))+amount*multiplier
	var resolved := resolve_components(components,defenses,packet.get("penetration",{}),source_level)
	var integers := {}
	var fractions := {}
	var used := 0
	for key in SCHOOLS:
		if not resolved.components.has(key): continue
		var value := float(resolved.components[key])
		integers[key] = floori(value)
		fractions[key] = value-floorf(value)
		used += int(integers[key])
	var total := roundi(float(resolved.total))
	while used<total and not fractions.is_empty():
		var best := ""
		var largest := -1.0
		for key in SCHOOLS:
			if fractions.has(key) and float(fractions[key])>largest:
				best=key
				largest=float(fractions[key])
		integers[best]+=1
		fractions.erase(best)
		used+=1
	return {"damage":total,"components":integers}
