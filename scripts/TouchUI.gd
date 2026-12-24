extends CanvasLayer
class_name TouchUI
## ĐIỀU KHIỂN CẢM ỨNG cho APK/IPA — chỉ hiện khi máy có màn hình cảm ứng.
## TRÁI: joystick ảo TRÔI NỔI (chạm đâu hiện đó, kéo để đi/lên/xuống — deadzone 25%).
## PHẢI: cụm nút nhảy/chém/kiếm khí/lướt + E/T. Phát thẳng action — mọi combo dùng được.

const JOY_R := 70.0        # bán kính kéo tối đa
const DEAD := 0.25         # deadzone
const H_ON := 0.3          # ngưỡng đi ngang
const V_ON := 0.45         # ngưỡng lên/xuống (cao hơn — khỏi cúi nhầm khi chạy)

static var _tex: ImageTexture
static var _knob_tex: ImageTexture

var _joy_idx := -1
var _joy_base := Vector2.ZERO
var _base_spr: Sprite2D
var _knob_spr: Sprite2D
var _held := {}   # action đang giữ bởi joystick

static func _circle(r: int, edge_a: float, fill_a: float) -> ImageTexture:
	var s := r * 2 + 2
	var img := Image.create_empty(s, s, false, Image.FORMAT_RGBA8)
	var c := s / 2.0
	for y in s:
		for x in s:
			var d := Vector2(x - c + 0.5, y - c + 0.5).length()
			if d <= r:
				img.set_pixel(x, y, Color(0.75, 0.9, 1.0, edge_a if d > r - 3.0 else fill_a))
	return ImageTexture.create_from_image(img)

static func _btn_tex() -> ImageTexture:
	if _tex == null:
		_tex = _circle(46, 0.55, 0.26)
	return _tex

static func _ktex() -> ImageTexture:
	if _knob_tex == null:
		_knob_tex = _circle(30, 0.7, 0.45)
	return _knob_tex

func _ready() -> void:
	layer = 40
	if not DisplayServer.is_touchscreen_available():
		visible = false
		set_process_input(false)
		return
	# joystick ảo (ẩn tới khi chạm)
	_base_spr = Sprite2D.new()
	_base_spr.texture = _circle(72, 0.5, 0.14)
	_base_spr.visible = false
	add_child(_base_spr)
	_knob_spr = Sprite2D.new()
	_knob_spr.texture = _ktex()
	_knob_spr.visible = false
	add_child(_knob_spr)
	# cụm nút phải
	_btn("jump", Vector2(1188, 628), "NHẢY")
	_btn("attack", Vector2(1078, 562), "CHÉM")
	_btn("qi_blast", Vector2(1188, 496), "KHÍ")
	_btn("dash", Vector2(1078, 430), "LƯỚT")
	_btn("interact", Vector2(1210, 330), "E", 0.62)
	_btn("skills", Vector2(1210, 240), "T", 0.62)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _joy_idx == -1 and event.position.x < 580.0:
			_joy_idx = event.index
			_joy_base = event.position
			_base_spr.position = _joy_base
			_knob_spr.position = _joy_base
			_base_spr.visible = true
			_knob_spr.visible = true
		elif not event.pressed and event.index == _joy_idx:
			_joy_idx = -1
			_base_spr.visible = false
			_knob_spr.visible = false
			_set_axis(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == _joy_idx:
		var v: Vector2 = event.position - _joy_base
		if v.length() > JOY_R:
			v = v.normalized() * JOY_R
		_knob_spr.position = _joy_base + v
		_set_axis(v / JOY_R)

## Đổi vector joystick thành action đè/nhả (deadzone + ngưỡng riêng từng trục)
func _set_axis(v: Vector2) -> void:
	if v.length() < DEAD:
		v = Vector2.ZERO
	_apply("move_left", v.x < -H_ON)
	_apply("move_right", v.x > H_ON)
	_apply("up", v.y < -V_ON)
	_apply("down", v.y > V_ON)

func _apply(action: String, want: bool) -> void:
	var has: bool = _held.get(action, false)
	if want and not has:
		Input.action_press(action)
		_held[action] = true
	elif not want and has:
		Input.action_release(action)
		_held[action] = false

func _btn(action: String, pos: Vector2, text: String, scl := 1.0) -> void:
	var b := TouchScreenButton.new()
	b.texture_normal = _btn_tex()
	b.texture_pressed = _btn_tex()
	b.action = action
	b.passby_press = true
	b.scale = Vector2(scl, scl)
	b.position = pos - Vector2(47, 47) * scl
	add_child(b)
	var l := Label.new()
	l.text = text
	l.position = pos - Vector2(47, 13)
	l.size = Vector2(94, 26)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 15 if text.length() > 2 else 24)
	l.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.15, 0.25, 0.8))
	add_child(l)
