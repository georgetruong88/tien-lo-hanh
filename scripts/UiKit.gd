extends Object
class_name UiKit
## Tiện ích UI dùng chung: nút ngọc tiên hiệp (9-slice), nhãn tiêu đề.

const UI := "res://assets/xianxia/ui/"

static func jade_style(tex_name: String) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(UI + tex_name)
	sb.set_texture_margin_all(18)
	sb.set_content_margin_all(10)
	return sb

static func button(text: String, cb: Callable, width := 320.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 58)
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	b.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.85))
	b.add_theme_color_override("font_pressed_color", Color(0.9, 0.8, 0.6))
	b.add_theme_stylebox_override("normal", jade_style("ui_xianxia_button_01_jade_normal.png"))
	b.add_theme_stylebox_override("hover", jade_style("ui_xianxia_button_01_jade_hover.png"))
	b.add_theme_stylebox_override("pressed", jade_style("ui_xianxia_button_01_jade_pressed.png"))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if cb.is_valid():
		b.pressed.connect(cb)
	return b

static func title(text: String, size := 44, color := Color(1.0, 0.86, 0.45)) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.2))
	return l
