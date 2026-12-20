extends CanvasLayer
## HUD — khung ngọc tiên hiệp: Khí huyết (HP), Linh lực (Qi), Tu vi (cultivation),
## cảnh giới + linh thạch. Dùng asset ui_xianxia (bar frame + fill), clip theo %.

const UI := "res://assets/xianxia/ui/"
const BAR_W := 320.0
const BAR_H := 30.0

var _hp_clip: Control
var _qi_clip: Control
var _cult_clip: Control
var _realm_label: Label
var _stone_label: Label
var _skill_label: Label
var _left: Control
var _right: Control

func _ready() -> void:
	layer = 10
	_build()
	Game.stats_changed.connect(_refresh)
	Game.realm_changed.connect(_on_realm_up)
	Game.skills_changed.connect(_refresh)
	Game.hud_scale_changed.connect(_apply_scale)
	_apply_scale()
	_refresh()

func _apply_scale() -> void:
	# cụm trái phóng từ góc trái, cụm phải từ góc phải — không tràn mép màn hình
	_left.scale = Vector2.ONE * Game.hud_scale
	_right.scale = Vector2.ONE * Game.hud_scale

func _bar(parent: Node, pos: Vector2, fill_name: String, label: String) -> Control:
	var frame := TextureRect.new()
	frame.texture = load(UI + "ui_xianxia_bar_01_frame.png")
	frame.position = pos
	# texture gốc 399x37 — ép về 320x30, không thì bar tràn mép và "đầy" chỉ hiện 80%.
	# size phải đặt SAU add_child: vào tree xong Godot mới chốt minimum size.
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	parent.add_child(frame)
	frame.size = Vector2(BAR_W, BAR_H)

	var clip := Control.new()
	clip.position = pos
	clip.size = Vector2(BAR_W, BAR_H)
	clip.clip_contents = true
	parent.add_child(clip)
	var fill := TextureRect.new()
	fill.texture = load(UI + fill_name)
	fill.position = Vector2.ZERO
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	clip.add_child(fill)
	fill.size = Vector2(BAR_W, BAR_H)

	var l := Label.new()
	l.text = label
	l.position = pos + Vector2(14, 4)
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	parent.add_child(l)
	return clip

func _build() -> void:
	_left = Control.new()
	_left.position = Vector2(22, 20)
	add_child(_left)
	_hp_clip = _bar(_left, Vector2.ZERO, "ui_xianxia_bar_01_hp.png", "Khí huyết")
	_qi_clip = _bar(_left, Vector2(0, 34), "ui_xianxia_bar_01_mp.png", "Linh lực")

	# Cảnh giới + tu vi (góc phải) — pivot mép phải để scale không tràn
	var rx := 1280.0 - BAR_W - 22.0
	_right = Control.new()
	_right.position = Vector2(rx, 18)
	_right.pivot_offset = Vector2(BAR_W, 0)
	add_child(_right)
	_realm_label = Label.new()
	_realm_label.position = Vector2.ZERO
	_realm_label.add_theme_font_size_override("font_size", 22)
	_realm_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	_realm_label.add_theme_constant_override("outline_size", 5)
	_realm_label.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.2))
	_right.add_child(_realm_label)
	_cult_clip = _bar(_right, Vector2(0, 32), "ui_xianxia_bar_01_spirit.png", "Tu vi")

	_stone_label = Label.new()
	_stone_label.position = Vector2(2, 68)
	_stone_label.add_theme_font_size_override("font_size", 17)
	_stone_label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.8))
	_stone_label.add_theme_constant_override("outline_size", 4)
	_stone_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_right.add_child(_stone_label)

	_skill_label = Label.new()
	_skill_label.position = Vector2(2, 90)
	_skill_label.add_theme_font_size_override("font_size", 17)
	_skill_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	_skill_label.add_theme_constant_override("outline_size", 4)
	_skill_label.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.1))
	_right.add_child(_skill_label)

func _refresh() -> void:
	if not _hp_clip:
		return
	_hp_clip.size.x = BAR_W * clampf(Game.hp / Game.max_hp, 0.0, 1.0)
	_qi_clip.size.x = BAR_W * clampf(Game.qi / Game.max_qi, 0.0, 1.0)
	_cult_clip.size.x = BAR_W * clampf(Game.cultivation / Game.cultivation_needed, 0.0, 1.0)
	_realm_label.text = "Cảnh giới: %s" % Game.current_realm_name()
	_stone_label.text = "Linh thạch: %d" % Game.spirit_stones
	if Game.skill_points > 0:
		_skill_label.text = "Đạo điểm: %d  (T: Đạo Pháp)" % Game.skill_points
		_skill_label.visible = true
	else:
		_skill_label.visible = false

func _on_realm_up() -> void:
	var l := Label.new()
	l.text = "ĐỘT PHÁ → %s!\n+%d Đạo điểm" % [Game.current_realm_name(), Game.POINTS_PER_BREAKTHROUGH]
	l.position = Vector2(640 - 220, 200)
	l.custom_minimum_size = Vector2(440, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 46)
	l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0.3, 0.1, 0.3))
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", 140.0, 1.2)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.2).set_delay(0.6)
	tw.tween_callback(l.queue_free)
