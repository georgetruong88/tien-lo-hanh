extends CanvasLayer
## Dialogue — autoload. Hộp thoại tiên hiệp: tên người nói + lời thoại, bấm E/J/Enter
## để sang dòng. Tạm dừng game khi thoại. Dùng cho cốt truyện mở đầu và NPC.

signal finished

var _panel: Control
var _name_label: Label
var _text_label: Label
var _hint: Label
var _lines: Array = []
var _idx := 0
var _active := false
var _typing := false
var _full := ""
var _char := 0.0
var _voice := "voice_hero"
var _last_blip := 0

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_panel.visible = false

func _build() -> void:
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var box := Panel.new()
	box.position = Vector2(120, 500)
	box.size = Vector2(1040, 180)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.12, 0.92)
	sb.border_color = Color(1.0, 0.82, 0.4)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(18)
	box.add_theme_stylebox_override("panel", sb)
	_panel.add_child(box)

	_name_label = Label.new()
	_name_label.position = Vector2(24, 14)
	_name_label.add_theme_font_size_override("font_size", 26)
	_name_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	_name_label.add_theme_constant_override("outline_size", 4)
	_name_label.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.2))
	box.add_child(_name_label)

	_text_label = Label.new()
	_text_label.position = Vector2(26, 58)
	_text_label.size = Vector2(988, 96)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_size_override("font_size", 22)
	_text_label.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
	box.add_child(_text_label)

	_hint = Label.new()
	_hint.text = "E / J ▶"
	_hint.position = Vector2(930, 138)
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", Color(0.7, 0.75, 0.85))
	box.add_child(_hint)

var _closed_at := -1000

func is_busy() -> bool:
	return _active

## Vừa đóng xong (vài frame) — chặn phím đóng thoại lọt thành phím mở thoại mới
func just_closed() -> bool:
	return Engine.get_process_frames() - _closed_at < 3

## lines: mảng {speaker, text}
func show_lines(lines: Array) -> void:
	_lines = lines
	_idx = 0
	_active = true
	get_tree().paused = true
	_panel.visible = true
	_show_current()

func _show_current() -> void:
	var line: Dictionary = _lines[_idx]
	_name_label.text = line.get("speaker", "")
	_full = line.get("text", "")
	_voice = line.get("voice", "voice_hero")
	_char = 0.0
	_last_blip = 0
	_typing = true
	_text_label.text = ""

func _process(delta: float) -> void:
	if not _active or not _typing:
		return
	_char += delta * 42.0   # tốc độ đánh chữ
	var n := int(_char)
	if n >= _full.length():
		_text_label.text = _full
		_typing = false
	else:
		_text_label.text = _full.substr(0, n)
		# voice-over blip mỗi 2 ký tự (bỏ qua khoảng trắng)
		if n >= _last_blip + 2 and n > 0 and n <= _full.length():
			_last_blip = n
			var ch := _full.substr(n - 1, 1)
			if ch != " " and ch != "\n":
				Audio.sfx(_voice, randf_range(0.92, 1.12))

func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		if _typing:
			_text_label.text = _full
			_typing = false
		else:
			_advance()

func _advance() -> void:
	_idx += 1
	if _idx >= _lines.size():
		_active = false
		_panel.visible = false
		# nhả input sang frame sau — phím đóng thoại (J/Space/E) không biến thành
		# đòn chém/nhảy, và không mở lại thoại NPC ngay lập tức
		await get_tree().process_frame
		get_tree().paused = false
		_closed_at = Engine.get_process_frames()
		finished.emit()
	else:
		_show_current()
