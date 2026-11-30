extends SceneTree

const WaterLoop := preload("res://scripts/living_world/water_loop.gd")

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			var folder := arg.substr(6)
			var falls := WaterLoop.make(true)
			var fountain := WaterLoop.make(false)
			var first := falls.save_to_wav(folder.path_join("waterfall.wav"))
			var second := fountain.save_to_wav(folder.path_join("fountain.wav"))
			print("Waterfall and fountain WAV export: ", first, ", ", second)
			quit(0 if first == OK and second == OK else 1)
			return
	quit(2)
