extends SceneTree
## Chụp ảnh kiểm tra. godot --path <proj> --script res://scripts/_capture.gd
var frames := 0
func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")
func _process(_delta: float) -> bool:
	frames += 1
	if frames == 20:
		_grab("res://_shot_hud.png")
	if frames == 90:
		_grab("res://_shot_dialogue.png")
	if frames > 95:
		return true
	return false
func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
