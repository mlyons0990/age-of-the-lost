extends SceneTree
const Save = preload("res://scripts/three_d/aotl_save.gd")
var results: Array = []
func check(ok: bool, label: String, category := "regression") -> void:
	results.append({"passed": ok, "requirement": label, "category": category})
	print("PASS " if ok else "FAIL ", label)
func clean() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.PATH + suffix))
	for p in Save.LEGACY.values():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p + ".migrated"))
func sample(marker: String) -> ConfigFile:
	var cf := ConfigFile.new()
	cf.set_value("game", "marker", marker)
	cf.set_value("keybinds", "attack", 65)
	cf.set_value("waypoints", "unlocked", ["crownsfall"])
	return cf
func _initialize() -> void:
	clean()
	check(Save.commit(sample("first")), "First save succeeds")
	check(Save.open().get_value("game", "marker") == "first", "First save reloads its data")
	var bytes := FileAccess.get_file_as_string(Save.PATH)
	check(Save.commit(sample("second")), "Second save succeeds")
	check(FileAccess.get_file_as_string(Save.PATH + ".bak") == bytes, "Second save preserves previous primary bytes")
	check(not FileAccess.file_exists(Save.PATH + ".tmp"), "Successful publication removes staging file")
	var cf := Save.open()
	check(cf.get_value("keybinds", "attack") == 65 and cf.get_value("waypoints", "unlocked") == ["crownsfall"], "Game, keybind and waypoint sections round trip together")
	# Missing primary is recoverable from the real backup without a fake disk adapter.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.PATH))
	check(Save.open().get_value("game", "marker") == "first", "Missing primary loads backup")
	check(Save.commit(Save.open()), "Recovered state can be saved")
	check(Save.open().get_value("game", "marker") == "first", "Recovered state reloads after publication")
	# Future-version data must not be downgraded by an older build.
	cf = sample("future")
	cf.set_value("meta", "version", Save.VERSION + 1)
	cf.set_value("future_system", "unknown_payload", {"a": [1,2,3]})
	cf.save(Save.PATH)
	bytes = FileAccess.get_file_as_string(Save.PATH)
	var future := Save.open()
	check(future.get_value("future_system", "unknown_payload") == {"a": [1,2,3]}, "Reading future version retains unknown section")
	var accepted := Save.commit(future)
	check(not accepted, "Older build rejects commit of newer-version save", "safety")
	check(FileAccess.get_file_as_string(Save.PATH) == bytes, "Rejected newer-version save retains exact primary bytes", "safety")
	cf.save(Save.PATH)
	bytes = FileAccess.get_file_as_string(Save.PATH)
	check(not Save.commit(sample("stale session")), "Stale session cannot overwrite newer on-disk version", "safety")
	check(FileAccess.get_file_as_string(Save.PATH) == bytes, "Stale-session rejection preserves primary bytes", "safety")
	# An empty but syntactically valid primary must not silently hide a useful backup.
	clean()
	Save.commit(sample("recoverable"))
	Save.commit(sample("later"))
	var f := FileAccess.open(Save.PATH, FileAccess.WRITE)
	f.store_string(""); f.close()
	var recovered := Save.open()
	check(recovered.get_value("game", "marker", "") == "recoverable", "Empty primary recovers valid backup", "safety")
	# Future backup protection applies when the primary is absent or empty.
	for empty_primary in [false, true]:
		clean()
		var newer := sample("future backup")
		newer.set_value("meta", "version", Save.VERSION + 1)
		newer.save(Save.PATH + ".bak")
		var backup_bytes := FileAccess.get_file_as_string(Save.PATH + ".bak")
		if empty_primary:
			var empty := FileAccess.open(Save.PATH, FileAccess.WRITE)
			empty.close()
		var stale := sample("old session")
		check(not Save.commit(stale), "Future backup rejects stale commit (empty primary=%s)" % empty_primary, "safety")
		check(FileAccess.get_file_as_string(Save.PATH + ".bak") == backup_bytes, "Future backup bytes survive refusal (empty primary=%s)" % empty_primary, "safety")
		check(not stale.has_section("meta") and not FileAccess.file_exists(Save.PATH + ".tmp"), "Refusal leaves caller and staging untouched (empty primary=%s)" % empty_primary, "safety")
	# Existing per-feature settings migration is tested separately from damaged-primary behavior.
	clean()
	var legacy := ConfigFile.new()
	legacy.set_value("binds", "attack", 90)
	legacy.set_value("options", "combine_move_attack", false)
	legacy.save(Save.LEGACY.keybinds)
	var migrated := Save.open()
	check(migrated.get_value("keybinds", "attack", 0) == 90, "Legacy keybinds migrate")
	check(migrated.get_value("keybind_options", "combine_move_attack", true) == false, "Legacy input preference migrates")
	check(FileAccess.file_exists(Save.LEGACY.keybinds + ".migrated"), "Successful migration preserves legacy file as migrated archive")
	var failed := results.filter(func(r): return not r.passed).size()
	var report := {"source_commit": "376547bc84be5a0a17fae4df4598f65a9e2534f7", "engine": Engine.get_version_info().string, "checks": results.size(), "failed": failed, "results": results}
	var out := FileAccess.open("res://results.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(report, "  ") + "\n"); out.close()
	print("RESULT: ", results.size()-failed, "/", results.size(), " passed")
	clean()
	quit(1 if failed else 0)
