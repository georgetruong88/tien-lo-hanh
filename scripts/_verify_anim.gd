extends SceneTree
## Kiểm thử animation (tạm): đếm bước chân (frame chạm đất vs SFX thật phát)
## + đo số frame từ lúc bấm chém đến lúc quái mất máu.
var frames := 0
var _t := -1  # đồng hồ pha đo, bắt đầu khi hội thoại đóng
var _p: Node = null
var _audio: Node = null
var _foot_stream: AudioStream = null
var _was := {}
var _step_frames := 0
var _step_sfx := 0
var _last_frame := -1
var _enemy: Node = null
var _hp0 := 0.0
var _atk_start := 0
var _atk_ms := 0
var _hit_frame := -1
var _hit_ms := -1

func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames < 20:
		return false

	# Bấm qua hết hội thoại mở đầu rồi mới bắt đầu đo
	if _t < 0:
		var d = get_root().get_node_or_null("Dialogue")
		if d and d.is_busy():
			d.call("_advance")
			return false
		if frames < 60:
			return false
		_t = 0
		var a := get_nodes_in_group("player")
		if a.size() > 0:
			_p = a[0]
		_audio = get_root().get_node_or_null("Audio")
		if _audio:
			_foot_stream = _audio._sfx.get("footstep")
		Input.action_press("move_right")
		return false
	_t += 1

	# ── Pha 1: chạy 2,5s — đếm frame chạm đất + SFX bước chân ──
	if _t <= 150 and _p:
		var spr = _p.get("_spr")
		if spr and spr.animation == "run" and _p.is_on_floor():
			if spr.frame != _last_frame and (spr.frame == 0 or spr.frame == 6):
				_step_frames += 1
			_last_frame = spr.frame
		_count_footstep_sfx()
	if _t == 75:
		_grab("res://_shot_verify_run.png")
	if _t == 150:
		Input.action_release("move_right")

	# ── Pha 2: dịch tới cạnh quái, chém, đo frame tới lúc trúng ──
	if _t == 175 and _p:
		var es := get_nodes_in_group("enemy")
		if es.size() > 0:
			_enemy = es[0]
			_enemy.set_physics_process(false)  # đứng yên — đo sạch, không bị nó cắn gây hitstop
			_p.global_position = _enemy.global_position + Vector2(-70, -10)
			_p.set("facing", 1)
			_p.velocity = Vector2.ZERO
		else:
			print("!! khong tim thay quai trong level")
	if _t == 185 and _p and _enemy:
		_hp0 = _enemy.get("health")
		_atk_start = _t
		_atk_ms = Time.get_ticks_msec()
		_p.call("_start_attack")
	if _atk_start > 0 and _hit_frame < 0 and _enemy and is_instance_valid(_enemy):
		if _enemy.get("health") < _hp0:
			_hit_frame = _t - _atk_start
			_hit_ms = Time.get_ticks_msec() - _atk_ms
			_grab("res://_shot_verify_hit.png")

	if _t >= 245:
		print("== KET QUA ==")
		print("buoc chan: frame cham dat = ", _step_frames, " | SFX footstep phat = ", _step_sfx)
		print("don chem: trung sau ", _hit_frame, " frame = ", _hit_ms, " ms thuc — ky vong ~100-130 ms (cu ~200)")
		return true
	return false

func _count_footstep_sfx() -> void:
	if _audio == null or _foot_stream == null:
		return
	for i in _audio._players.size():
		var p: AudioStreamPlayer = _audio._players[i]
		var now: bool = p.playing and p.stream == _foot_stream
		if now and not _was.get(i, false):
			_step_sfx += 1
		_was[i] = now

func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
