extends Control
## Màn hình chính — phong cách Disney: tên game lớn, nền núi mây, nút bấm nổi bật.
## Dựng bằng code để dễ thay nền/asset sau.

const TITLE := "TIÊN LỘ HÀNH"
const SUBTITLE := "— Con Đường Tiên —"
const UI := "res://assets/xianxia/ui/"

func _jade_style(tex_name: String) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(UI + tex_name)
	sb.set_texture_margin_all(18)
	sb.set_content_margin_all(10)
	return sb

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Audio.play_music("menu")
	_build_background()
	_build_title()
	_build_menu()

func _build_background() -> void:
	# Nền gradient trời chiều linh khí
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.08, 0.10, 0.22)
	add_child(bg)

	var grad := Gradient.new()
	grad.set_color(0, Color(0.16, 0.22, 0.45))
	grad.set_color(1, Color(0.65, 0.45, 0.62))
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0, 0)
	gtex.fill_to = Vector2(0, 1)
	var sky := TextureRect.new()
	sky.texture = gtex
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sky)

	# Dãy núi xa (silhouette) cho chiều sâu
	var mountains := Polygon2D.new()
	mountains.polygon = PackedVector2Array([
		Vector2(0, 720), Vector2(0, 520), Vector2(180, 380), Vector2(360, 500),
		Vector2(560, 320), Vector2(780, 480), Vector2(1000, 360),
		Vector2(1180, 470), Vector2(1280, 400), Vector2(1280, 720)
	])
	mountains.color = Color(0.20, 0.18, 0.34, 0.9)
	add_child(mountains)

	# cánh hoa đào bay (polish)
	var petals := CPUParticles2D.new()
	petals.amount = 44
	petals.lifetime = 8.0
	petals.preprocess = 6.0
	petals.position = Vector2(640, -30)
	petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	petals.emission_rect_extents = Vector2(680, 15)
	petals.direction = Vector2(-0.3, 1.0)
	petals.spread = 25.0
	petals.gravity = Vector2(-10, 24)
	petals.initial_velocity_min = 22.0
	petals.initial_velocity_max = 56.0
	petals.angular_velocity_min = -90.0
	petals.angular_velocity_max = 90.0
	petals.scale_amount_min = 2.0
	petals.scale_amount_max = 4.0
	petals.color = Color(1.0, 0.75, 0.85, 0.85)
	add_child(petals)

func _build_title() -> void:
	var title := Label.new()
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 80
	title.offset_bottom = 190
	title.text = TITLE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 92)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.30))
	title.add_theme_constant_override("outline_size", 10)
	add_child(title)

	var sub := Label.new()
	sub.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sub.offset_top = 188
	sub.offset_bottom = 230
	sub.text = SUBTITLE
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 30)
	sub.add_theme_color_override("font_color", Color(0.8, 0.92, 1.0))
	add_child(sub)

func _build_menu() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER)
	vb.offset_left = -170
	vb.offset_right = 170
	vb.offset_top = 10
	vb.offset_bottom = 230
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 18)
	add_child(vb)

	_add_button(vb, "Bắt đầu tu luyện", _on_start)
	_add_button(vb, "Hướng dẫn", _on_howto)
	_add_button(vb, "Thoát", _on_quit)

	var hint := Label.new()
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -56
	hint.offset_bottom = -24
	hint.text = "Di chuyển: A/D  •  Nhảy: Space  •  Đánh: J  •  Kiếm khí: K  •  Lướt: L  •  Đạo Pháp: T"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(0.75, 0.80, 0.9))
	add_child(hint)

	var credit := Label.new()
	credit.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	credit.offset_top = -22
	credit.offset_bottom = -4
	credit.text = "Art: Xianxia Pixel Pack (CC0) • Font: LanaPixel (eishiya, CC BY 4.0) • Made with Godot 4.7"
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	credit.add_theme_font_size_override("font_size", 12)
	credit.add_theme_color_override("font_color", Color(0.55, 0.58, 0.68))
	add_child(credit)

func _add_button(parent: Node, text: String, cb: Callable) -> void:
	parent.add_child(UiKit.button(text, cb))

func _on_start() -> void:
	Game.reset_run()
	Game.intro_seen = false   # ván mới từ menu: xem lại cốt truyện mở đầu
	Game.change_scene("res://scenes/levels/Level01.tscn")

func _on_howto() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Hướng dẫn"
	dlg.dialog_text = "A/D hoặc ←/→ : di chuyển\nSpace/W : nhảy (nhảy đôi)\nJ hoặc X : vung kiếm\nK hoặc C : bắn kiếm khí (tốn Linh lực)\nL/Shift : lướt (né đòn)\nT/Tab : mở cây Đạo Pháp (kĩ năng)\nE : tương tác  •  Esc : tạm dừng\n\nMục tiêu: tu luyện từ Luyện Khí lên Độ Kiếp,\nmỗi lần đột phá được Đạo điểm để mở kĩ năng,\nvượt thử thách để phi thăng."
	add_child(dlg)
	dlg.popup_centered()

func _on_quit() -> void:
	get_tree().quit()
