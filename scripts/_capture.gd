extends SceneTree
var frames := 0
var _p: Node = null
func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")
func _process(_delta: float) -> bool:
	frames += 1
	var d = get_root().get_node_or_null("Dialogue")
	if frames == 40 and d and d.is_busy():
		var guard := 0
		while d.is_busy() and guard < 10:
			d.call("_advance"); guard += 1
	if frames == 55:
		var a := get_nodes_in_group("player")
		if a.size() > 0:
			_p = a[0]
			_p.global_position = Vector2(1640, 420)
	if frames == 95 and _p:
		_p.set("facing", 1)
		_p.call("_start_attack")
	if frames == 99:
		_grab("res://_shot_combat.png")
	if frames > 104:
		return true
	return false
func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
