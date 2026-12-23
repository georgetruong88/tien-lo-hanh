extends SceneTree
## Kiểm thử rơi hố: respawn tại chỗ đứng vững gần nhất (không về đầu màn), trừ 15 máu.
var frames := 0
var _t := -1
var _p: Node = null
var _hp0 := 0.0
var _fell := false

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
			print("!! khong co player"); return true
		_p = a[0]
		_p.global_position = Vector2(2460, 500)  # mép hố thứ 2 của L1 chương dài (hố 2570-2730)
		_p.velocity = Vector2.ZERO
	if _t == 40:
		_hp0 = get_root().get_node("Game").hp
		Input.action_press("move_right")   # đi bộ rớt mép hố như người chơi thật
	if _t > 40 and _p and _p.global_position.x > 2610.0:
		Input.action_release("move_right")
	if _t > 40 and _p and _p.global_position.y > 800.0:
		_fell = true
	if _fell and _p and _p.global_position.y < 600.0:
		var x: float = _p.global_position.x
		var hp: float = get_root().get_node("Game").hp
		if absf(x - 2520.0) < 120.0 and absf((_hp0 - hp) - 15.0) < 0.1:
			print("PASS: roi ho ve mep ho (x=", "%.0f" % x, "), mat 15 mau")
		else:
			print("FAIL: respawn x=", "%.0f" % x, " (mong ~2400), mat ", _hp0 - hp, " mau (mong 15)")
		return true
	if _t > 40 and _t % 30 == 0 and _p:
		print("  t", _t, " pos=", _p.global_position.round(), " on_floor=", _p.is_on_floor())
	if _t > 400:
		print("!! het gio — chua thay respawn")
		return true
	return false
