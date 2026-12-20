extends SceneTree
## Chụp (tạm) màn hình menu chính.
var frames := 0
func _initialize() -> void:
	change_scene_to_file("res://scenes/MainMenu.tscn")
func _process(_delta: float) -> bool:
	frames += 1
	if frames == 80:
		get_root().get_texture().get_image().save_png("res://_shot_menu_audit.png")
		print("saved menu")
		return true
	return false
