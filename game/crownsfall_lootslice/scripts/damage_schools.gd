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
