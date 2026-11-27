extends CanvasLayer
## HUD — thanh HP (Khí huyết), Linh lực, cảnh giới tu luyện, linh thạch.
## Bám theo tín hiệu của Game singleton để tự cập nhật.

var _hp_fill: ColorRect
var _qi_fill: ColorRect
var _cult_fill: ColorRect
var _realm_label: Label
var _stone_label: Label
var _hp_w := 320.0
var _qi_w := 260.0
var _cult_w := 360.0

func _ready() -> void:
	layer = 10
	_build()
	Game.stats_changed.connect(_refresh)
	Game.realm_changed.connect(_on_realm_up)
	_refresh()

func _panel(pos: Vector2, size: Vector2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = size
	r.color = color
	add_child(r)
	return r

func _bar(pos: Vector2, w: float, h: float, back: Color, fill: Color, label: String) -> ColorRect:
	_panel(pos - Vector2(3, 3), Vector2(w + 6, h + 6), Color(0.05, 0.05, 0.1, 0.85))
	_panel(pos, Vector2(w, h), back)
	var f := _panel(pos, Vector2(w, h), fill)
	var l := Label.new()
	l.text = label
	l.position = pos + Vector2(10, -2)
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	add_child(l)
	return f

func _build() -> void:
	# Khí huyết (HP) — đỏ
	_hp_fill = _bar(Vector2(24, 24), _hp_w, 26, Color(0.3, 0.1, 0.12), Color(0.85, 0.25, 0.3), "Khí huyết")
	# Linh lực (Qi) — lam
	_qi_fill = _bar(Vector2(24, 60), _qi_w, 20, Color(0.1, 0.18, 0.3), Color(0.35, 0.7, 1.0), "Linh lực")

	# Cảnh giới + tiến độ tu luyện (góc phải trên)
	_realm_label = Label.new()
	_realm_label.position = Vector2(1280 - 384, 24)
	_realm_label.add_theme_font_size_override("font_size", 24)
	_realm_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	_realm_label.add_theme_constant_override("outline_size", 5)
	_realm_label.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.2))
	add_child(_realm_label)
	_cult_fill = _bar(Vector2(1280 - 384, 58), _cult_w, 14, Color(0.2, 0.18, 0.1), Color(1.0, 0.8, 0.35), "")

	# Linh thạch
	_stone_label = Label.new()
	_stone_label.position = Vector2(1280 - 384, 80)
	_stone_label.add_theme_font_size_override("font_size", 18)
	_stone_label.add_theme_color_override("font_color", Color(0.8, 0.95, 0.8))
	_stone_label.add_theme_constant_override("outline_size", 4)
	_stone_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	add_child(_stone_label)

func _refresh() -> void:
	if not _hp_fill:
		return
	_hp_fill.size.x = _hp_w * (Game.hp / Game.max_hp)
	_qi_fill.size.x = _qi_w * (Game.qi / Game.max_qi)
	_cult_fill.size.x = _cult_w * clampf(Game.cultivation / Game.cultivation_needed, 0.0, 1.0)
	_realm_label.text = "Cảnh giới: %s" % Game.current_realm_name()
	_stone_label.text = "Linh thạch: %d" % Game.spirit_stones

func _on_realm_up() -> void:
	# Hiệu ứng thông báo thăng cấp
	var l := Label.new()
	l.text = "ĐỘT PHÁ → %s!" % Game.current_realm_name()
	l.position = Vector2(640 - 200, 200)
	l.custom_minimum_size = Vector2(400, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0.3, 0.1, 0.3))
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", 140.0, 1.2)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.2).set_delay(0.6)
	tw.tween_callback(l.queue_free)
