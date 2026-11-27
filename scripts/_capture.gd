extends SceneTree
## Script tạm chụp ảnh kiểm tra (không thuộc game). Kích hoạt chém/kiếm khí để thấy VFX.
##   godot --path <proj> --script res://scripts/_capture.gd

var frames := 0
var _pl: Node = null

func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 30:
		_pl = _player()
	if frames == 40 and _pl:
		_pl.call("_start_attack")
	if frames == 44:
		_grab("res://_shot_slash.png")
	if frames == 70 and _pl:
		_pl.call("_fire_qi_blast")
	if frames == 76:
		_grab("res://_shot_qi.png")
	if frames == 95 and _pl:
		_pl.set("facing", 1)
		_pl.call("_start_dash")
	if frames == 99:
		_grab("res://_shot_dash.png")
	if frames == 115:
		_grab("res://_shot_level.png")
	if frames > 120:
		return true
	return false

func _player() -> Node:
	var a := get_nodes_in_group("player")
	return a[0] if a.size() > 0 else null

func _grab(path: String) -> void:
	var img := get_root().get_texture().get_image()
	img.save_png(path)
	print("saved ", path)
