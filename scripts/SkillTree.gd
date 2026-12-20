extends CanvasLayer
class_name SkillTree
## Panel Đạo Pháp — cây kĩ năng mở theo cảnh giới.
## Mở bằng phím T/Tab hoặc nút trong menu tạm dừng. Tự tạm dừng game khi mở.
## Tiêu dùng Đạo điểm (kiếm khi đột phá cảnh giới) để mở/nâng các nút kĩ năng.

const BRANCHES := ["Kiếm Đạo", "Thân Pháp", "Luyện Thể"]
const COL_X := [70.0, 460.0, 850.0]
const COL_W := 360.0
const ROW_Y0 := 232.0
const ROW_DY := 136.0

var _did_pause := false
var _content: Control
var _points_label: Label

static func open(host: Node) -> void:
	# Tránh mở nhiều panel chồng nhau
	if host.get_tree().get_nodes_in_group("skilltree").size() > 0:
		return
	host.get_tree().current_scene.add_child(SkillTree.new())

func _ready() -> void:
	add_to_group("skilltree")
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_did_pause = not get_tree().paused
	if _did_pause:
		get_tree().paused = true
	Audio.sfx("pickup", 0.9)
	_build()
	Game.skills_changed.connect(_refresh)

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.03, 0.09, 0.94)
	root.add_child(dim)

	var title := UiKit.title("ĐẠO PHÁP", 52)
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 36
	title.offset_bottom = 100
	root.add_child(title)

	_points_label = Label.new()
	_points_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_points_label.offset_top = 104
	_points_label.offset_bottom = 136
	_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_points_label.add_theme_font_size_override("font_size", 24)
	_points_label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.8))
	_points_label.add_theme_constant_override("outline_size", 4)
	_points_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	root.add_child(_points_label)

	# Tiêu đề 3 nhánh
	for i in BRANCHES.size():
		var h := Label.new()
		h.text = BRANCHES[i]
		h.position = Vector2(COL_X[i], 184)
		h.custom_minimum_size = Vector2(COL_W, 0)
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_theme_font_size_override("font_size", 26)
		h.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
		h.add_theme_constant_override("outline_size", 5)
		h.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.2))
		root.add_child(h)

	# Vùng chứa các nút nút (dựng lại khi refresh)
	_content = Control.new()
	_content.set_anchors_preset(Control.PRESET_FULL_RECT)
	_content.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(_content)

	var hint := Label.new()
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -92
	hint.offset_bottom = -64
	hint.text = "Bấm nút kĩ năng để mở/nâng  •  T hoặc Esc: đóng"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(0.75, 0.80, 0.9))
	root.add_child(hint)

	var close := UiKit.button("Đóng", _close, 240.0)
	close.process_mode = Node.PROCESS_MODE_ALWAYS
	close.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	close.offset_left = -120
	close.offset_right = 120
	close.offset_top = -58
	close.offset_bottom = 0
	root.add_child(close)

	_refresh()

func _refresh() -> void:
	if not is_instance_valid(_content):
		return
	for c in _content.get_children():
		c.queue_free()
	_points_label.text = "Đạo điểm: %d" % Game.skill_points
	for s in Game.SKILLS:
		_make_node(s)

func _make_node(s: Dictionary) -> void:
	var id: String = s.id
	var r := Game.rank(id)
	var reason := Game.lock_reason(id)
	var maxed: bool = r >= s.max_rank
	var can: bool = reason == ""

	var b := Button.new()
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	b.position = Vector2(COL_X[s.branch], ROW_Y0 + s.row * ROW_DY)
	b.custom_minimum_size = Vector2(COL_W, 118)
	b.size = Vector2(COL_W, 118)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 16)
	b.clip_text = true

	var desc: String = s.desc
	if desc.contains("%d"):
		desc = desc % Game.skill_value(id)
	var footer := ""
	if maxed:
		footer = "★ Đã tối đa"
	elif can:
		footer = "Mở (%d Đạo điểm)" % s.cost
	else:
		footer = reason
	b.text = "%s   [%d/%d]\n%s\n%s" % [s.name, r, s.max_rank, desc, footer]

	# Màu theo trạng thái
	var fg := Color(0.9, 0.92, 1.0)
	if maxed:
		fg = Color(1.0, 0.86, 0.45)
	elif not can:
		fg = Color(0.55, 0.55, 0.62)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.85))
	b.add_theme_color_override("font_disabled_color", fg)
	b.add_theme_stylebox_override("normal", UiKit.jade_style("ui_xianxia_button_01_jade_normal.png"))
	b.add_theme_stylebox_override("hover", UiKit.jade_style("ui_xianxia_button_01_jade_hover.png"))
	b.add_theme_stylebox_override("pressed", UiKit.jade_style("ui_xianxia_button_01_jade_pressed.png"))
	b.add_theme_stylebox_override("disabled", UiKit.jade_style("ui_xianxia_button_01_jade_normal.png"))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.disabled = not can
	if r > 0 and not maxed:
		b.modulate = Color(1.05, 1.05, 1.0)   # đã đầu tư → hơi sáng
	if can:
		b.pressed.connect(func (): Game.unlock_skill(id))
	_content.add_child(b)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("skills") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()

func _close() -> void:
	if _did_pause and is_inside_tree():
		get_tree().paused = false
	queue_free()
