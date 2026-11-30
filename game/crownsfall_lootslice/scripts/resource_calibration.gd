extends RefCounted
## Calibration ONLY. Existing Warrior/Mage raw INT/WIS level formulas from Systems.
## Base curves exclude attribute and equipment contributions; endpoints are candidates.
const A := preload("res://scripts/attribute_scaling.gd")
const R := preload("res://scripts/class_resources.gd")
static func fixture(class_id: String, level: int, build: String) -> Dictionary:
	if not class_id in ["warrior","mage"] or level<1 or level>70 or not build in ["bare","typical","focused"]: return {}
	var n := float(level-1)
	var progress := n/69.0
	var mage := class_id=="mage"
	var raw := {"intelligence":12.0+3.0*n if mage else 6.0+n,"wisdom":10.0+2.0*n if mage else 7.0+n}
	# Synthetic loadout contributions, not claimed actual dropped gear.
	var gear := {}
	if build!="bare":
		var focused := build=="focused"
		raw.intelligence += progress*(480.0 if focused and mage else (120.0 if mage else (80.0 if focused else 10.0)))
		raw.wisdom += progress*(200.0 if focused and mage else (80.0 if mage else (35.0 if focused else 10.0)))
		gear.resource_capacity=progress*(50.0 if focused else 10.0)
		gear.resource_regeneration=progress*(6.0 if focused else 2.0)
	var base := lerpf(77.5,910.0,progress) if mage else lerpf(96.25,90.0,progress)
	# Mage L1 raw contribution is 72.5; Warrior 3.75.
	var derived := R.derive(class_id,base,8.0 if mage else 0.0,A.bonuses(raw,class_id),gear)
	return {"raw":raw,"gear":gear,"base_capacity":base,"derived":derived}

## Existing runtime IDs, candidate native economy costs. No migration or live activation.
const WARRIOR := {"slash":{"mode":"free","gain":4.0,"cd":0.55},"cleave":{"mode":"flat","flat":12.0,"cd":2.5},"charge":{"mode":"flat","flat":15.0,"cd":6.0},"rally":{"mode":"flat","flat":20.0,"cd":16.0}}
const MAGE := {"cinder_thread":{"mode":"free","gain":3.0,"cd":0.7},"glacial_stitch":{"mode":"flat","flat":14.0,"cd":5.0},"arcane_fold":{"mode":"flat","flat":16.0,"cd":8.0},"ashen_ward":{"mode":"flat","flat":20.0,"cd":12.0},"starfall_script":{"mode":"flat","flat":24.0,"cd":7.0}}
