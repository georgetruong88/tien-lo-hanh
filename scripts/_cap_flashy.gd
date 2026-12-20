extends SceneTree
## Chụp (tạm) hiệu ứng flashy: chém additive + glow pickup + kiếm khí phát sáng.
var frames := 0
var _t := -1
var _p: Node = null

func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames < 20:
		return false
	var d = get_root().get_node_or_null("Dialogue")
	if _t < 0:
		if d and d.is_busy():
			d.call("_advance")
			return false
		if frames < 60:
			return false
		_t = 0
		return false
	_t += 1
	if _t == 10:
		var a := get_nodes_in_group("player")
		if a.size() == 0:
			return true
		_p = a[0]
		# đứng cạnh viên linh khí ở x=400 cho thấy glow
		_p.global_position = Vector2(340, 500)
		_p.velocity = Vector2.ZERO
		_p.set("facing", 1)
	if _t == 40:
		_p.call("_start_attack")
	if _t == 44:
		_grab("res://_shot_flashy_slash.png")
	if _t == 70:
		_p.call("_fire_qi_blast")
	if _t == 86:
		_grab("res://_shot_flashy_qi.png")
		return true
	if frames > 2000:
		return true
	return false

func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
