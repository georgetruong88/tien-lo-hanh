extends SceneTree
## BOT TỰ CHƠI xuyên màn: đi/nhảy/đánh/kiếm khí như người thật, ghi lại chỗ KẸT,
## chỗ SUÝT CHẾT, thời gian hạ boss. LEVEL=01 REALM=6 godot --headless -s _bot_play.gd
## Kẹt >8s mà KHÔNG có địch gần → dịch tới 220px (ghi finding — có thể là lỗi địa hình).

var lv := "01"
var frames := 0
var t := 0.0
var _p: Node = null
var _g: Node = null
var _max_x := 0.0
var _stuck_t := 0.0
var _stuck_n := 0
var _neardeath := 0
var _atk_cd := 0.0
var _qi_cd := 0.0
var _jump_cd := 0.0
var _boss_seen := false
var _boss_t0 := 0.0
var _boss_kill_t := -1.0
var _scene0 := ""
var _stucks: Array = []
var _demo_cd := 4.0     # SHOW=1: trình diễn lần lượt TOÀN BỘ chiêu thức đã làm trong đêm
var _demo_i := 0
var _demo_lock := 0.0   # đang diễn chiêu — bot đứng lại thi triển
var _beat := 0.0        # nhịp tim log mỗi 30s (run dữ liệu không câm lặng)

func _initialize() -> void:
	var e := OS.get_environment("LEVEL")
	if e != "":
		lv = e
	change_scene_to_file("res://scenes/levels/Level%s.tscn" % lv)

func _process(delta: float) -> bool:
	frames += 1
	if frames < 30:
		return false
	var d = get_root().get_node_or_null("Dialogue")
	if d and d.is_busy():
		d.call("_advance")
		return false
	if _g == null:
		_g = get_root().get_node("Game")
		var target := 6
		if OS.get_environment("REALM") != "":
			target = int(OS.get_environment("REALM"))
		while _g.realm_index < target:
			_g.absorb_cultivation(_g.cultivation_needed - _g.cultivation)
		_g.artifacts = {"tran_nhac_an": true, "kiem_tran_do": true, "ngu_kiem_quyet": true,
			"phong_loi_chau": true, "luu_tinh_phien": true, "kiem_vu_quyet": true,
			"dia_sat_72": true, "thien_cang_36": true, "sa_mon_18": true}
		_g.hp = _g.max_hp
		_g.qi = _g.max_qi
		_scene0 = get_root().get_tree().current_scene.scene_file_path
		return false
	# hoàn thành màn? (qua cổng → đổi scene)
	var cs = get_root().get_tree().current_scene
	if cs and cs.scene_file_path != _scene0:
		_report("DONE")
		# SHOW=1: chơi tiếp xuyên chiến dịch — trình diễn cả game trên màn hình
		if OS.get_environment("SHOW") == "1" and cs.scene_file_path.contains("/levels/"):
			_scene0 = cs.scene_file_path
			lv = _scene0.get_file().trim_suffix(".tscn").trim_prefix("Level")
			t = 0.0
			_max_x = 0.0
			_stuck_t = 0.0
			_stuck_n = 0
			_stucks = []
			_neardeath = 0
			_boss_seen = false
			_boss_kill_t = -1.0
			_p = null
			return false
		return true
	t += delta
	_beat += delta
	if _beat >= 30.0:
		_beat = 0.0
		print("BOT L%s ... t=%.0fs x=%.0f" % [lv, t, _p.global_position.x if _p else -1.0])
	if t > 270.0:
		_report("TIMEOUT x=%.0f" % (_p.global_position.x if _p else -1.0))
		return true
	var ps := get_nodes_in_group("player")
	if ps.is_empty():
		# chết thật (không kịp cứu) — bấm nút Tu luyện lại không được từ bot → báo
		_report("PLAYER_GONE")
		return true
	_p = ps[0]
	_atk_cd = maxf(0.0, _atk_cd - delta)
	_qi_cd = maxf(0.0, _qi_cd - delta)
	_jump_cd = maxf(0.0, _jump_cd - delta)

	# cứu mạng: suýt chết → hồi đầy + ghi nhận điểm khó
	if _g.hp < _g.max_hp * 0.25:
		_neardeath += 1
		_g.refresh_caps(true)

	# tìm địch sống gần nhất — KHÔNG ngoảnh lại đuổi địch đã bỏ xa sau lưng (>200px)
	var foe: Node2D = null
	var best := 620.0
	for e in get_nodes_in_group("enemy"):
		if e is Node2D and is_instance_valid(e) and not e.get("_dead"):
			var rel: float = e.global_position.x - _p.global_position.x
			if rel < -200.0:
				continue
			var dx: float = absf(rel)
			if dx < best:
				best = dx
				foe = e
	if foe and not _boss_seen and foe.is_in_group("boss"):
		_boss_seen = true
		_boss_t0 = t
	if _boss_seen and _boss_kill_t < 0.0:
		var bosses_alive := false
		for b in get_nodes_in_group("boss"):
			if is_instance_valid(b) and not b.get("_dead"):
				bosses_alive = true
		if not bosses_alive:
			_boss_kill_t = t - _boss_t0

	# ── SHOW: trình diễn kho chiêu thức theo vòng — đứng tấn thi triển rồi đi tiếp ──
	_demo_lock = maxf(0.0, _demo_lock - delta)
	if OS.get_environment("SHOW") == "1":
		_demo_cd -= delta
		if _demo_cd <= 0.0 and _p.is_on_floor() and _demo_lock <= 0.0:
			_demo_cd = 5.0
			_run_demo()
	if _demo_lock > 0.0:
		Input.action_release("move_left")
		Input.action_release("move_right")
		return false

	# di chuyển: về phía địch gần, không thì tiến phải
	var dir := 1
	if foe:
		dir = -1 if foe.global_position.x < _p.global_position.x - 40.0 else 1
	if dir > 0:
		Input.action_release("move_left")
		Input.action_press("move_right")
	else:
		Input.action_release("move_right")
		Input.action_press("move_left")

	# địch bay trên đầu → ngẩng chém / bắn kiếm khí chéo lên
	var aim_up: bool = foe != null and foe.global_position.y < _p.global_position.y - 55.0 and best < 320.0
	if aim_up:
		Input.action_press("up")
	else:
		Input.action_release("up")

	# đánh khi địch trong tầm
	if foe and best < 130.0 and _atk_cd <= 0.0:
		_atk_cd = 0.45
		Input.action_press("attack")
		await_release("attack")
	# kiếm khí: địch xa HOẶC địch bay (bắn chéo lên nhờ aim_up)
	if foe and ((best > 150.0 and best < 550.0) or aim_up) and _qi_cd <= 0.0:
		_qi_cd = 1.8
		Input.action_press("qi_blast")
		await_release("qi_blast")

	# nhảy: bị cản, hoặc nhịp đều khi đang tiến (vượt hố cả lúc giao chiến)
	var stalled: bool = absf(_p.velocity.x) < 25.0 and _p.is_on_floor()
	if _jump_cd <= 0.0 and (stalled or (frames % 60 == 0 and _p.is_on_floor())):
		_jump_cd = 0.55
		Input.action_press("jump")
		await_release("jump")

	# KẸT: không tiến được 8s — nếu không địch gần thì dịch tới (ghi finding)
	if _p.global_position.x > _max_x + 8.0:
		_max_x = _p.global_position.x
		_stuck_t = 0.0
	else:
		_stuck_t += delta
	if _stuck_t > 8.0 and (foe == null or best > 600.0 or _stuck_t > 20.0):
		# kẹt 8s không địch — hoặc 20s kể cả CÓ địch (đánh mãi không xong thì đi tiếp)
		_stuck_n += 1
		_stucks.append(int(_max_x))
		_p.global_position.x += 220.0
		_p.global_position.y -= 60.0
		if _p.has_method("reset_physics_interpolation"):
			_p.reset_physics_interpolation()
		_stuck_t = 0.0
	return false

## Vòng trình diễn: mỗi lần một chiêu trong kho — bấm tổ hợp phím đúng nhịp người chơi
func _run_demo() -> void:
	var demo := _demo_i % 10
	_demo_i += 1
	match demo:
		0:   # chuỗi Thanh Long Xuất Thủy: chém—đâm—hất 3 nhịp
			_demo_lock = 1.6
			_tap("attack", 0.0)
			_tap("attack", 0.45)
			_tap("attack", 0.9)
		1:   # Thanh Long Thăng Thiên (LÊN + chém)
			_demo_lock = 1.2
			_hold("up", 0.0, 0.5)
			_tap("attack", 0.1)
		2:   # Vạn Kiếm Hộ Thân (XUỐNG + kiếm khí)
			_demo_lock = 1.3
			_hold("down", 0.0, 0.5)
			_tap("qi_blast", 0.12)
		3:   # Thu Phong Tảo Diệp (ngồi quét 360)
			_demo_lock = 1.1
			_hold("down", 0.0, 0.7)
			_tap("attack", 0.25)
		4:   # Yến Tử Xuyên Lâm (lướt + chém)
			_demo_lock = 1.0
			_tap("dash", 0.0)
			_tap("attack", 0.07)
		5:   # Lưu Tinh Cản Nguyệt (lướt + kiếm khí quạt 3)
			_demo_lock = 1.0
			_tap("dash", 0.0)
			_tap("qi_blast", 0.07)
		6:   # THỦ thế chặn đòn (xuống + lùi) — giữ 1 giây
			_demo_lock = 1.4
			_hold("down", 0.0, 1.1)
			_hold("move_left", 0.0, 1.1)
		7:   # Lạc Nhạn Trảm: nhảy rồi bổ xuống
			_demo_lock = 1.5
			_tap("jump", 0.0)
			_hold("down", 0.35, 0.5)
			_tap("attack", 0.4)
		8:   # Thiên Ngoại Kiếm Vũ: nhảy rồi mưa kiếm
			_demo_lock = 1.6
			_tap("jump", 0.0)
			_hold("down", 0.4, 0.4)
			_tap("qi_blast", 0.45)
		9:   # Ngự Kiếm Phi Hành: nhảy, cưỡi kiếm bay 2 giây, hạ xuống
			_demo_lock = 3.2
			_tap("jump", 0.0)
			_hold("up", 0.3, 0.6)
			_tap("dash", 0.4)
			_tap("dash", 2.6)

func _tap(act: String, delay: float) -> void:
	var tm := get_root().get_tree().create_timer(delay + 0.001)
	tm.timeout.connect(func () -> void:
		Input.action_press(act)
		var tm2 := get_root().get_tree().create_timer(0.06)
		tm2.timeout.connect(func () -> void: Input.action_release(act)))

func _hold(act: String, delay: float, dur: float) -> void:
	var tm := get_root().get_tree().create_timer(delay + 0.001)
	tm.timeout.connect(func () -> void:
		Input.action_press(act)
		var tm2 := get_root().get_tree().create_timer(dur)
		tm2.timeout.connect(func () -> void: Input.action_release(act)))

## nhả phím sau 2 frame — bắt chước bấm thật
func await_release(act: String) -> void:
	var timer := get_root().get_tree().create_timer(0.05)
	timer.timeout.connect(func () -> void: Input.action_release(act))

func _report(status: String) -> void:
	print("BOT L%s: %s | t=%.0fs kẹt=%d (%s) suýt-chết=%d boss=%s" % [
		lv, status, t, _stuck_n, str(_stucks), _neardeath,
		("%.0fs" % _boss_kill_t) if _boss_kill_t >= 0.0 else ("gặp nhưng chưa hạ" if _boss_seen else "KHÔNG GẶP")])
