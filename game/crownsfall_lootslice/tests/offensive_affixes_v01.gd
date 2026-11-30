extends SceneTree
const O := preload("res://scripts/offensive_affixes.gd")
const R := preload("res://scripts/effect_resolver.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	if O.families().size()!=12: failures.append("family count")
	var mods := O.collect({"weapon":{"slot":"weapon","fire_damage_additive":0.2},"helm":{"slot":"helm","fire_damage_additive":0.2},"ring":{"slot":"ring","spell_damage_additive":0.1}})
	if not is_equal_approx(mods.fire_damage_additive,0.2): failures.append("slot restrictions")
	var p := R.snapshot({"school":"fire","scaling":"spell","dmg":1.0},{"spell_power":100.0,"offensive":mods})
	if not is_equal_approx(p.direct,130.0): failures.append("additive spell and school")
	var q := R.snapshot({"school":"physical","scaling":"weapon","dmg":1.0},{"dmg":100.0,"offensive":mods,"added_damage":{"fire":20.0}})
	if not is_equal_approx(q.direct,100.0) or not is_equal_approx(q.added_damage.fire,24.0): failures.append("mixed school scaling")
	print("Offensive affix checks: ",failures)
	quit(0 if failures.is_empty() else 1)
