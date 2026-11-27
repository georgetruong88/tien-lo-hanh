extends SceneTree
var frames := 0
func _initialize() -> void:
	change_scene_to_file("res://scenes/MainMenu.tscn")
func _process(_delta: float) -> bool:
	frames += 1
	if frames == 30:
		_grab("res://_shot_menu.png")
	if frames > 36:
		return true
	return false
func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
