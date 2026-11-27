extends SceneTree
var frames := 0
func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level02.tscn")
func _process(_delta: float) -> bool:
	frames += 1
	if frames == 90:
		var a := get_nodes_in_group("player")
		if a.size() > 0:
			a[0].global_position.x = 980.0
	if frames == 170:
		_grab("res://_shot_bossfight.png")
	if frames > 176:
		return true
	return false
func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
