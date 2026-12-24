extends CanvasLayer
class_name TouchUI
## ĐIỀU KHIỂN CẢM ỨNG cho APK/IPA — chỉ hiện khi máy có màn hình cảm ứng.
## D-pad trái (đi/lên/xuống) + cụm nút phải (nhảy/chém/kiếm khí/lướt).
## TouchScreenButton phát thẳng action — toàn bộ combo (XUỐNG+chém, LÊN+lướt...) dùng được.

static var _tex: ImageTexture

static func _circle_tex() -> ImageTexture:
	if _tex:
		return _tex
	var r := 46
	var s := r * 2 + 2
	var img := Image.create_empty(s, s, false, Image.FORMAT_RGBA8)
	var c := s / 2.0
	for y in s:
		for x in s:
			var d := Vector2(x - c + 0.5, y - c + 0.5).length()
			if d <= r:
				var a := 0.55 if d > r - 3.0 else 0.26   # viền đậm, lòng mờ
				img.set_pixel(x, y, Color(0.75, 0.9, 1.0, a))
	_tex = ImageTexture.create_from_image(img)
	return _tex

func _ready() -> void:
	layer = 40
	follow_viewport_enabled = false
	if not DisplayServer.is_touchscreen_available():
		visible = false
		return
	# D-pad trái
	_btn("move_left", Vector2(85, 598), "◀")
	_btn("move_right", Vector2(228, 598), "▶")
	_btn("up", Vector2(156, 518), "▲")
	_btn("down", Vector2(156, 668), "▼")
	# Cụm phải
	_btn("jump", Vector2(1188, 628), "NHẢY")
	_btn("attack", Vector2(1078, 562), "CHÉM")
	_btn("qi_blast", Vector2(1188, 496), "KHÍ")
	_btn("dash", Vector2(1078, 430), "LƯỚT")
	# Tương tác + Đạo pháp (nhỏ, góc trên phải)
	_btn("interact", Vector2(1210, 330), "E", 0.62)
	_btn("skills", Vector2(1210, 240), "T", 0.62)

func _btn(action: String, pos: Vector2, text: String, scl := 1.0) -> void:
	var b := TouchScreenButton.new()
	b.texture_normal = _circle_tex()
	b.texture_pressed = _circle_tex()
	b.action = action
	b.passby_press = true   # miết ngón giữa các nút d-pad vẫn nhận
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
