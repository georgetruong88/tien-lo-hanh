extends SceneTree
## Chụp một màn bất kỳ: LEVEL=04 godot -s res://scripts/_cap_level.gd
var frames := 0
var _lv := "02"

func _initialize() -> void:
	var e := OS.get_environment("LEVEL")
	if e != "":
		_lv = e
	change_scene_to_file("res://scenes/levels/Level%s.tscn" % _lv)

func _process(_delta: float) -> bool:
	frames += 1
	var d = get_root().get_node_or_null("Dialogue")
	if d and d.is_busy():
		d.call("_advance")
		return false
	if frames == 100:
		get_root().get_texture().get_image().save_png("res://_shot_level%s.png" % _lv)
		print("saved level ", _lv)
		return true
	return false
