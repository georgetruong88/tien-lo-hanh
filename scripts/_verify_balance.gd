extends SceneTree
## Kiểm thử cân bằng (tạm): sói cắn có nặng tay không?
## Kịch bản A: bot đánh trả (áp sát, chém khi sẵn sàng) đến khi sói chết.
## Kịch bản B: đứng yên chịu trận 5s cạnh sói.
var frames := 0
var _t := -1
var _phase := "A"
var _p: Node = null
var _e: Node = null
var _hp_prev := -1.0
var _hits := 0
var _dmg := 0.0
var _t0 := 0
var _atk_held := false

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
		var es := get_nodes_in_group("enemy")
		if a.size() == 0 or es.size() == 0:
			print("!! thieu player/quai"); return true
		_p = a[0]
		_e = es[0]
		_p.global_position = _e.global_position + Vector2(-130, -10)
		_p.velocity = Vector2.ZERO
		_hp_prev = _game().hp
		_t0 = _t
	if _t <= 10:
		return false

	# đếm cú trúng (mỗi lần HP tụt)
	var hp: float = _game().hp
	if hp < _hp_prev:
		_hits += 1
		_dmg += _hp_prev - hp
	_hp_prev = hp

	if _phase == "A":
		return _bot_fight()
	return _tank_hits()

func _bot_fight() -> bool:
	if _e == null or not is_instance_valid(_e) or _e.get("_dead"):
		var secs := (_t - _t0) / 107.0
		print("A — danh tra: giet soi sau %.1fs | bi trung %d cu, mat %.0f mau (HP con %.0f/%.0f)"
			% [secs, _hits, _dmg, _game().hp, _game().max_hp])
		_stop_input()
		# sang kịch bản B với con sói thứ hai
		var es := get_nodes_in_group("enemy")
		var alive := es.filter(func (x): return is_instance_valid(x) and not x.get("_dead"))
		if alive.size() == 0:
			print("!! khong con quai cho kich ban B"); return true
		_e = alive[0]
		_p.global_position = _e.global_position + Vector2(-60, -10)
		_p.velocity = Vector2.ZERO
		_phase = "B"
		_hits = 0; _dmg = 0.0; _t0 = _t; _hp_prev = _game().hp
		return false
	# bot: áp sát rồi chém
	var dx: float = _e.global_position.x - _p.global_position.x
	if absf(dx) > 70.0:
		Input.action_press("move_right" if dx > 0 else "move_left")
		Input.action_release("move_left" if dx > 0 else "move_right")
	else:
		_stop_input()
		if _p.get("attack_time_left") <= 0.0 and not _atk_held:
			Input.action_press("attack")
			_atk_held = true
		else:
			Input.action_release("attack")
			_atk_held = false
	if _game().hp <= 0.0:
		print("A — bot CHET khi danh soi: trung %d cu, mat %.0f mau" % [_hits, _dmg])
		return true
	if _t - _t0 > 2000:
		print("!! A het gio"); return true
	return false

func _tank_hits() -> bool:
	# đứng yên chịu trận 5s (~535 frame render)
	if _t - _t0 >= 535 or _game().hp <= 0.0:
		print("B — dung yen 5s canh soi: trung %d cu, mat %.0f mau (HP con %.0f) %s"
			% [_hits, _dmg, _game().hp, "— CHET" if _game().hp <= 0.0 else ""])
		return true
	return false

func _stop_input() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("attack")

func _game() -> Node:
	return get_root().get_node("Game")
