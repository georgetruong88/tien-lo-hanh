extends SceneTree
## Kiểm thử vertical slice: phím đóng hội thoại không "rò" thành hành động,
## thoại NPC không tự mở lại, retry không chiếu lại intro.
var frames := 0
var _phase := "intro"
var _p: Node = null
var _pressed := false
var _wait := 0
var _fail := 0

func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")

func _send(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	Input.parse_input_event(ev)

func _dialogue() -> Node:
	return get_root().get_node("Dialogue")

func _game() -> Node:
	return get_root().get_node("Game")

func _process(_delta: float) -> bool:
	frames += 1
	if frames < 30:
		return false
	if _p == null:
		var a := get_nodes_in_group("player")
		if a.size() > 0:
			_p = a[0]
		return false

	match _phase:
		"intro":
			# đóng hết intro bằng phím CHÉM — rồi soát xem có vung kiếm lậu không
			if _dialogue().is_busy():
				if frames % 6 == 0 and not _pressed:
					_send("attack", true); _pressed = true
				elif _pressed:
					_send("attack", false); _pressed = false
				return false
			if _pressed:
				_send("attack", false); _pressed = false
			_wait += 1
			if _wait == 4:
				var atk: float = _p.get("attack_time_left")
				var anim: String = _p.get("_spr").animation
				if atk > 0.0 or anim == "attack":
					_fail += 1
					print("FAIL A: dong thoai bang J lam vung kiem (attack_time_left=", atk, " anim=", anim, ")")
				else:
					print("PASS A: dong thoai bang J khong vung kiem")
				_phase = "npc"; _wait = 0
		"npc":
			if _wait == 0:
				_p.global_position = Vector2(360, 480)
				_p.velocity = Vector2.ZERO
			_wait += 1
			if _wait < 8:
				return false
			if _dialogue().is_busy() or _wait < 10:
				# mở (lần đầu) rồi spam E cho tới khi đóng
				if frames % 6 == 0 and not _pressed:
					_send("interact", true); _pressed = true
				elif _pressed:
					_send("interact", false); _pressed = false
				_wait = maxi(_wait, 10)
				return false
			if _pressed:
				_send("interact", false); _pressed = false
			_wait += 1
			if _wait > 16:
				if _dialogue().is_busy():
					_fail += 1
					print("FAIL B: thoai NPC tu mo lai sau khi dong bang E")
				else:
					print("PASS B: dong thoai NPC bang E khong mo lai")
				_phase = "reload"; _wait = 0
				_game().change_scene("res://scenes/levels/Level01.tscn")
		"reload":
			_wait += 1
			if _wait <= 6:
				print("  reload f", _wait, " busy=", _dialogue().is_busy(),
					" interact_held=", Input.is_action_pressed("interact"),
					" text=", _dialogue().get("_full"))
			if _dialogue().is_busy() and _wait > 6:
				_fail += 1
				print("FAIL C: retry van chieu lai intro (wait=", _wait,
					" intro_seen=", _game().intro_seen, " text=", _dialogue().get("_full"), ")")
				return true
			if _wait > 220:
				print("PASS C: nap lai man (retry) khong chieu lai intro")
				print("KET QUA: ", "DAT" if _fail == 0 else "%d loi" % _fail)
				return true
	if frames > 4000:
		print("!! het gio o phase ", _phase)
		return true
	return false
