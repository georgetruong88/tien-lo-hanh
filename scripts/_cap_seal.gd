extends SceneTree
## Chụp (tạm) frame bận của Kiếm Vũ: trận ấn telegraph + mưa kiếm + người chơi đứng trong ấn.
var frames := 0
var _p: Node = null
var _b: Node = null
var _busy_ms := -1
var _px := 0.0
var _shot1 := false
var _shot2 := false

func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level02.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames < 30:
		return false
	if _p == null:
		var a := get_nodes_in_group("player")
		var bs := get_nodes_in_group("boss")
		if a.size() == 0 or bs.size() == 0:
			return false
		_p = a[0]
		_b = bs[0]
		_p.set("invuln", 30.0)
	if _b == null or not is_instance_valid(_b):
		return true
	if _b.get("_state") == "chase" and _busy_ms < 0 and not _b.get("_busy"):
		_b.set("_special_cd", 0.0)   # ép tung tuyệt kĩ ngay
	if _b.get("_busy") and _busy_ms < 0:
		_busy_ms = Time.get_ticks_msec()
		_px = _p.global_position.x
		_p.velocity = Vector2.ZERO
	if _busy_ms > 0:
		var el := Time.get_ticks_msec() - _busy_ms
		if el >= 700 and not _shot1:
			_shot1 = true
			# đứng lên đúng chỗ ấn thứ 3 (px+75) khi nó vừa hiện
			_p.global_position.x = _px + 75.0
			_grab("res://_shot_seal_telegraph.png")
		if el >= 1350 and not _shot2:
			_shot2 = true
			_grab("res://_shot_seal_busy.png")
		if el >= 2600:
			return true
	if frames > 3000:
		return true
	return false

func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
