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

const BG := "res://assets/xianxia/backgrounds/"
var _pbg: ParallaxBackground

func _build_background() -> void:
	# Trời gradient trên CanvasLayer sâu nhất
	var cl_sky := CanvasLayer.new()
	cl_sky.layer = -100
	add_child(cl_sky)
	var grad := Gradient.new()
	grad.set_color(0, Color(0.16, 0.22, 0.45))
	grad.set_color(1, Color(0.65, 0.45, 0.62))
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0, 0)
	gtex.fill_to = Vector2(0, 1)
	var sky := TextureRect.new()
	sky.texture = gtex
	sky.size = Vector2(1280, 720)
	cl_sky.add_child(sky)

	# Núi mây tranh vẽ — cùng thế giới với trong game, trôi chậm cho sống động
	_pbg = ParallaxBackground.new()
	_pbg.layer = -50
	add_child(_pbg)
	_menu_layer(0.0, 230.0, "sky", 120.0, ["bg_far_01_02", "bg_far_01_03"])
	_menu_layer(0.35, 620.0, "ground", 80.0, ["bg_far_01_00", "bg_far_01_01"])
	_menu_layer(0.7, 680.0, "ground", 40.0, ["bg_mid_01_00", "bg_mid_01_01", "bg_mid_01_04", "bg_mid_01_05"])
	_menu_layer(1.0, 740.0, "ground", 200.0, ["bg_near_01_00", "bg_near_01_02", "bg_near_01_04"])

func _menu_layer(speed: float, baseline_y: float, y_mode: String, gap: float, pieces: Array) -> void:
	var pl := ParallaxLayer.new()
	pl.motion_scale = Vector2(speed, 0.0)
	pl.set_meta("drift", 4.0 + speed * 14.0)   # lớp gần trôi nhanh hơn
	_pbg.add_child(pl)
	var x := 0.0
	for r in 3:
		for name in pieces:
			var tex: Texture2D = load(BG + name + ".png")
			if tex == null:
				continue
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			var h := tex.get_height()
			s.position = Vector2(x, baseline_y if y_mode == "sky" else baseline_y - h)
			pl.add_child(s)
			x += tex.get_width() + gap
	pl.motion_mirroring = Vector2(x, 0)

func _process(delta: float) -> void:
	# trôi mây/núi chậm — mỗi lớp một tốc độ (depth drift)
	if _pbg:
		for pl in _pbg.get_children():
			if pl is ParallaxLayer:
				pl.motion_offset.x -= pl.get_meta("drift", 5.0) * delta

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

	if Game.has_save():
		_add_button(vb, "Tiếp tục", _on_continue)
	_add_button(vb, "Bắt đầu tu luyện", _on_start)
	_add_button(vb, "Cửu Cửu · 81 Nạn", _on_tribulation)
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

func _on_continue() -> void:
	if Game.load_run():
		Game.intro_seen = true   # vào thẳng gameplay
		Game.change_scene(Game.current_level)

func _on_start() -> void:
	if Game.has_save():
		# đang có tiến trình — hỏi trước khi ghi đè
		var dlg := ConfirmationDialog.new()
		dlg.dialog_text = "Ván mới sẽ ghi đè tiến trình đang có.\nTu lại từ đầu?"
		dlg.ok_button_text = "Tu lại từ đầu"
		dlg.cancel_button_text = "Thôi"
		add_child(dlg)
		dlg.confirmed.connect(_start_new)
		dlg.popup_centered()
	else:
		_start_new()

func _start_new() -> void:
	Game.reset_run()
	Game.intro_seen = false   # ván mới từ menu: xem lại cốt truyện mở đầu
	Game.change_scene("res://scenes/levels/Level01.tscn")

## 81 Nạn: mang theo tu vi từ save (nếu có) — tiếp tục từ nạn đã lưu
func _on_tribulation() -> void:
	if Game.has_save():
		Game.load_run()
	Game.intro_seen = true
	Game.change_scene("res://scenes/levels/Tribulation.tscn")

func _on_howto() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Hướng dẫn"
	dlg.dialog_text = "A/D hoặc ←/→ : di chuyển\nSpace/W : nhảy (nhảy đôi)\nJ hoặc X : vung kiếm\nK hoặc C : bắn kiếm khí (tốn Linh lực)\nL/Shift : lướt (né đòn)\nT/Tab : mở cây Đạo Pháp (kĩ năng)\nE : tương tác  •  Esc : tạm dừng\n\nMục tiêu: tu luyện từ Luyện Khí lên Độ Kiếp,\nmỗi lần đột phá được Đạo điểm để mở kĩ năng,\nvượt thử thách để phi thăng."
	add_child(dlg)
	dlg.popup_centered()

func _on_quit() -> void:
	get_tree().quit()
