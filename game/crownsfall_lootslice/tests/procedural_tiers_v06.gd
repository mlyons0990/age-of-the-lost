extends SceneTree
const T := preload("res://scripts/procedural_tiers.gd")

func _initialize() -> void:
	var failures: Array[String] = []
	var previous := 10.0
	for level in range(1,71):
		var p := T.probabilities(level)
		var sum := 0.0
		var mean := 0.0
		for i in range(10):
			sum += p[i]
			mean += p[i]*(i+1)
			if level < T.GATES[i] and p[i] != 0.0:
				failures.append("locked tier at %d" % level)
		if absf(sum-1.0)>0.000001 or mean>previous+0.000001:
			failures.append("distribution at %d" % level)
		previous=mean
	if absf(T.probabilities(70)[0]-0.2)>0.000001:
		failures.append("T1 target")
	var rng := RandomNumberGenerator.new()
	rng.seed=892006
	var count := 0
	for i in range(100000):
		if T.roll_tier(70,rng)==1:
			count+=1
	if absf(float(count)/100000.0-0.2)>0.006:
		failures.append("sample frequency")
	for level in range(1,71):
		for rank in ["normal","magic","rare","boss"]:
			var band := T.drop_band(level,level,rank)
			if band.x<1 or band.y>70 or band.x>band.y:
				failures.append("drop band")
	for rarity in range(4):
		for occupied in range(5):
			var cap := 3 if rarity==2 else (1 if rarity==1 else 0)
			if T.side_capacity(rarity,false,"prefix",occupied)!=(occupied<cap):
				failures.append("capacity")
			if T.side_capacity(rarity,true,"suffix",occupied):
				failures.append("fixed capacity")
	print("Tier kernel failures: ",failures,"; T1 sample: ",count)
	quit(0 if failures.is_empty() else 1)
