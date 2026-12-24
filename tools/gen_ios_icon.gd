extends SceneTree
## Sinh icon 1024×1024 cho iOS App Store slot (Godot bắt buộc khi export iOS).
func _initialize() -> void:
	var tex: Texture2D = load("res://icon.svg")
	var im := tex.get_image()
	im.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
	im.save_png("res://ios_icon_1024.png")
	print("[ios_icon] saved 1024x1024")
	quit()
