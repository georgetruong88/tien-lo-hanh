extends Node
class_name Vfx
## Hệ thống kĩ xảo: cắt sheet hiệu ứng (256px/cell, trắng→xám tint được) thành
## animation một-lần, phát tại vị trí rồi tự huỷ. Dùng cho chém, kiếm khí, va chạm,
## đột phá cảnh giới, nhặt đồ...

const FX := "res://assets/xianxia/fx/"
static var _cache := {}   # sheet -> SpriteFrames (dựng 1 lần, tái dùng)

# ── Khối "flashy" dùng chung ──
static var _add_mat: CanvasItemMaterial
static var _flash_shader: Shader
static var _light_tex: GradientTexture2D

## Material cộng màu (additive) — VFX năng lượng phát sáng kiểu modern platformer
static func add_material() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat

## ShaderMaterial flash trắng (mỗi node một instance, shader dùng chung)
static func flash_material() -> ShaderMaterial:
	if _flash_shader == null:
		_flash_shader = Shader.new()
		_flash_shader.code = """
shader_type canvas_item;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
"""
	var m := ShaderMaterial.new()
	m.shader = _flash_shader
	return m

## PointLight2D với texture gradient tròn (sinh 1 lần) — quầng sáng cho pickup/cổng/đạn
static func point_light(color: Color, tex_scale := 1.0, energy := 0.8) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = _ensure_light_tex()
	l.color = color
	l.energy = energy
	l.texture_scale = tex_scale
	return l

static var _sway_shader: Shader
static var _breath_shader: Shader

## Vật phát sáng "thở" — alpha phập phồng theo chu kỳ riêng (j), blend cộng màu
static func breath_material(j: float) -> ShaderMaterial:
	if _breath_shader == null:
		_breath_shader = Shader.new()
		_breath_shader.code = """
shader_type canvas_item;
render_mode blend_add;
uniform float j = 0.0;
void fragment() {
	COLOR = texture(TEXTURE, UV) * COLOR;
	COLOR.a *= 0.35 + 0.65 * pow(0.5 + 0.5 * sin(TIME * (0.35 + 0.09 * j) + 1.9 * j), 2.0);
}
"""
	var m := ShaderMaterial.new()
	m.shader = _breath_shader
	m.set_shader_parameter("j", j)
	return m

## Cỏ cây lắc gió: dịch HÀNG pixel theo chiều cao (gốc neo, ngọn đưa) — không xoay sprite.
## Gió là tín hiệu chung (TIME) + 2 sine chu kỳ lệch nhau → không bao giờ thấy lặp.
static func sway_material(amp := 3.0, speed := 1.0, phase := 0.0) -> ShaderMaterial:
	if _sway_shader == null:
		_sway_shader = Shader.new()
		_sway_shader.code = """
shader_type canvas_item;
uniform float amp = 3.0;
uniform float speed = 1.0;
uniform float phase = 0.0;
void fragment() {
	float u = 1.0 - UV.y;                      // 0 goc duoi, 1 ngon tren
	float gust = sin(TIME * 0.31) * 0.6 + sin(TIME * 0.83 + 1.0) * 0.4;  // gio chung
	float t = TIME * speed + phase;
	float sway = (sin(t) + 0.35 * sin(t * 2.3 + phase * 2.0))
		* amp * pow(u, 1.3) * (1.0 + 0.5 * gust);
	vec2 uv = UV - vec2(sway * TEXTURE_PIXEL_SIZE.x, 0.0);
	if (uv.x < 0.0 || uv.x > 1.0) {
		COLOR.a = 0.0;
	} else {
		COLOR = texture(TEXTURE, uv) * COLOR;
	}
}
"""
	var m := ShaderMaterial.new()
	m.shader = _sway_shader
	m.set_shader_parameter("amp", amp)
	m.set_shader_parameter("speed", speed)
	m.set_shader_parameter("phase", phase)
	return m

## Bóng đổ dưới chân nhân vật (mô hình Hercules — neo nhân vật xuống đất)
static func blob_shadow(size_mult := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _ensure_light_tex()
	s.modulate = Color(0, 0, 0, 0.28)
	s.scale = Vector2(0.30 * size_mult, 0.085 * size_mult)
	s.z_index = -1
	return s

static func _ensure_light_tex() -> Texture2D:
	if _light_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		_light_tex = GradientTexture2D.new()
		_light_tex.gradient = g
		_light_tex.fill = GradientTexture2D.FILL_RADIAL
		_light_tex.fill_from = Vector2(0.5, 0.5)
		_light_tex.fill_to = Vector2(0.5, 0.0)
		_light_tex.width = 256
		_light_tex.height = 256
	return _light_tex

## Tia lửa va chạm — burst particle cộng màu, tự huỷ
static func sparks(parent: Node, pos: Vector2, color: Color, n := 10, speed := 240.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.explosiveness = 1.0
	p.amount = n
	p.lifetime = 0.38
	p.direction = Vector2(0, -0.4)
	p.spread = 180.0
	p.gravity = Vector2(0, 700)
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = color
	p.material = add_material()
	p.z_index = 22
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)

# ════════ LINH ẢNH (hologram) hộ pháp tuyệt kĩ ════════
## 12 CON GIÁP: chữ địa chi xếp vòng trận + 2 vành sáng, xoay chậm, bừng lên rồi tan.
## Font LanaPixel có đủ chữ Hán — ấn trận nhìn như trận đồ thật.
const ZODIAC := ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]

static func zodiac_ring(parent: Node, pos: Vector2, radius := 80.0, color := Color(1.0, 0.88, 0.5), life := 1.1) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := Node2D.new()
	root.z_index = 19
	parent.add_child(root)
	root.global_position = pos
	var ring := Line2D.new()
	ring.width = 2.0
	ring.default_color = Color(color.r, color.g, color.b, 0.8)
	ring.material = add_material()
	var ring2 := Line2D.new()
	ring2.width = 1.0
	ring2.default_color = Color(color.r, color.g, color.b, 0.45)
	ring2.material = add_material()
	for i in 49:
		var a := TAU * i / 48.0
		ring.add_point(Vector2(cos(a), sin(a)) * radius)
		ring2.add_point(Vector2(cos(a), sin(a)) * (radius - 15.0))
	root.add_child(ring)
	root.add_child(ring2)
	for i in 12:
		var l := Label.new()
		l.text = ZODIAC[i]
		l.add_theme_font_size_override("font_size", 16)
		l.add_theme_color_override("font_color", color)
		l.material = add_material()
		var a := TAU * i / 12.0 - PI / 2.0
		l.position = Vector2(cos(a), sin(a)) * (radius - 7.0) - Vector2(8, 10)
		l.rotation = a + PI / 2.0
		root.add_child(l)
	root.scale = Vector2(0.4, 0.4)
	root.modulate.a = 0.0
	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "modulate:a", 0.95, 0.15)
	tw.tween_property(root, "rotation", 0.9, life)
	tw.chain().tween_property(root, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(root.queue_free)

## 5 LINH THẦN THÚ: bóng linh thú trong suốt cộng màu hiện ra hộ pháp rồi tan.
## thanh_long (Giao Long) / bach_ho (hổ trắng) / chu_tuoc (chim lửa) /
## huyen_vu (quy xà) / ky_lan — mỗi tuyệt kĩ một thần thú.
const BEASTS := {
	"thanh_long": {"tres": "res://assets/frames/boss_jiaolong.tres", "anim": "run", "color": Color(0.45, 0.95, 1.0), "scale": 1.0},
	"bach_ho": {"tres": "res://assets/frames/mob_wolf.tres", "anim": "attack", "color": Color(1.05, 1.05, 1.1), "scale": 1.5},
	"chu_tuoc": {"tres": "res://assets/frames/mob_thunderbird.tres", "anim": "attack", "color": Color(1.1, 0.5, 0.3), "scale": 1.6},
	"huyen_vu": {"tres": "res://assets/frames/mob_toad.tres", "anim": "idle", "color": Color(0.4, 0.6, 1.1), "scale": 1.7},
	"ky_lan": {"tres": "res://assets/frames/mob_foxdemon.tres", "anim": "run", "color": Color(1.1, 0.85, 0.35), "scale": 1.4},
}

static func beast(parent: Node, pos: Vector2, kind: String, flip := false, drift := Vector2(0, -40)) -> void:
	if parent == null or not parent.is_inside_tree() or not BEASTS.has(kind):
		return
	var meta: Dictionary = BEASTS[kind]
	var frames: SpriteFrames = load(meta.tres)
	if frames == null:
		return
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = frames
	var anim: String = meta.anim if frames.has_animation(meta.anim) else "idle"
	spr.z_index = 7   # sau nhân vật (z10) — linh ảnh hộ pháp sau lưng
	spr.scale = Vector2.ONE * (meta.scale * 0.5)
	spr.flip_h = not flip   # pack vẽ gốc quay TRÁI — flip=true nghĩa là nhìn sang trái
	spr.modulate = Color(meta.color.r, meta.color.g, meta.color.b, 0.0)
	spr.material = add_material()
	parent.add_child(spr)
	spr.global_position = pos
	spr.play(anim)
	var tw := spr.create_tween()
	tw.set_parallel(true)
	tw.tween_property(spr, "scale", Vector2.ONE * meta.scale, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(spr, "modulate:a", 0.62, 0.18)
	tw.tween_property(spr, "global_position", pos + drift, 0.95)
	tw.chain().tween_property(spr, "modulate:a", 0.0, 0.3)
	tw.chain().tween_callback(spr.queue_free)
	glints(parent, pos, meta.color, 10, 160.0)

## 12 CON GIÁP — mỗi con một LINH ẢNH THÚ riêng (sprite đại diện + tint + chữ địa chi),
## LAO TỚI theo đòn đánh xa (kiếm khí), xoay vòng 12 con theo thứ tự chi.
const ZODIAC_BEASTS := [
	{"glyph": "子", "tres": "res://assets/frames/mob_bat.tres", "anim": "run", "color": Color(0.75, 0.75, 0.85), "scale": 0.8},     # Tý — chuột
	{"glyph": "丑", "tres": "res://assets/frames/mob_golem.tres", "anim": "run", "color": Color(0.8, 0.62, 0.45), "scale": 0.9},    # Sửu — trâu
	{"glyph": "寅", "tres": "res://assets/frames/mob_wolf.tres", "anim": "attack", "color": Color(1.1, 0.65, 0.3), "scale": 1.0},   # Dần — hổ
	{"glyph": "卯", "tres": "res://assets/frames/mob_foxdemon.tres", "anim": "run", "color": Color(0.75, 0.8, 1.0), "scale": 0.85}, # Mão — mèo
	{"glyph": "辰", "tres": "res://assets/frames/boss_jiaolong.tres", "anim": "run", "color": Color(0.45, 0.95, 1.0), "scale": 0.7},# Thìn — rồng
	{"glyph": "巳", "tres": "res://assets/frames/mob_snake.tres", "anim": "run", "color": Color(0.55, 1.0, 0.6), "scale": 0.95},    # Tỵ — rắn
	{"glyph": "午", "tres": "res://assets/frames/mob_foxdemon.tres", "anim": "run", "color": Color(1.05, 0.75, 0.45), "scale": 1.05},# Ngọ — ngựa
	{"glyph": "未", "tres": "res://assets/frames/mob_peachspirit.tres", "anim": "run", "color": Color(1.0, 0.97, 0.85), "scale": 0.9},# Mùi — dê
	{"glyph": "申", "tres": "res://assets/frames/mob_paperdoll.tres", "anim": "run", "color": Color(0.85, 0.7, 0.5), "scale": 0.85},# Thân — khỉ
	{"glyph": "酉", "tres": "res://assets/frames/mob_thunderbird.tres", "anim": "attack", "color": Color(1.1, 0.55, 0.3), "scale": 0.8},# Dậu — gà
	{"glyph": "戌", "tres": "res://assets/frames/mob_wolf.tres", "anim": "run", "color": Color(0.95, 0.85, 0.65), "scale": 0.9},    # Tuất — chó
	{"glyph": "亥", "tres": "res://assets/frames/mob_toad.tres", "anim": "run", "color": Color(1.05, 0.72, 0.78), "scale": 0.9},    # Hợi — lợn
]
static var _zodiac_i := 0
static var _beast_i := 0

## Linh ảnh con giáp LAO theo đòn đánh xa: thú + chữ chi trên đầu, phóng tới rồi tan
static func zodiac_charge(parent: Node, pos: Vector2, facing: int) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var meta: Dictionary = ZODIAC_BEASTS[_zodiac_i]
	_zodiac_i = (_zodiac_i + 1) % 12
	var frames: SpriteFrames = load(meta.tres)
	if frames == null:
		return
	var root := Node2D.new()
	root.z_index = 7
	parent.add_child(root)
	root.global_position = pos
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = frames
	var anim: String = meta.anim if frames.has_animation(meta.anim) else "idle"
	spr.flip_h = facing > 0   # pack vẽ gốc quay TRÁI
	spr.modulate = Color(meta.color.r, meta.color.g, meta.color.b, 0.6)
	spr.material = add_material()
	spr.scale = Vector2.ONE * meta.scale
	root.add_child(spr)
	spr.play(anim)
	var g := Label.new()
	g.text = meta.glyph
	g.add_theme_font_size_override("font_size", 15)
	g.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	g.material = add_material()
	g.position = Vector2(-8, -58)
	root.add_child(g)
	root.scale = Vector2(0.5, 0.5)
	root.modulate.a = 0.0
	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "modulate:a", 1.0, 0.12)
	tw.tween_property(root, "global_position", pos + Vector2(260.0 * facing, 0), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_property(root, "modulate:a", 0.0, 0.2)
	tw.chain().tween_callback(root.queue_free)

# ════════ PHẬT MÔN LINH ẢNH: Phật Đà / 18 La Hán / Kim Cang / Như Lai Thần Chưởng ════════
const GOLD_HOLO := Color(1.1, 0.95, 0.5)

## PHẬT ĐÀ hiện thân: tăng nhân toạ thiền phóng lớn + hào quang vòng — từ bi chiếu khắp
static func buddha(parent: Node, pos: Vector2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var frames: SpriteFrames = load("res://assets/frames/hero_monk.tres")
	if frames == null:
		return
	var root := Node2D.new()
	root.z_index = 6
	parent.add_child(root)
	root.global_position = pos
	var halo := Sprite2D.new()
	halo.texture = _ensure_light_tex()
	halo.scale = Vector2(0.9, 0.9)
	halo.modulate = Color(1.0, 0.9, 0.5, 0.35)
	halo.material = add_material()
	root.add_child(halo)
	var ring := Line2D.new()
	ring.width = 2.5
	ring.default_color = Color(1.0, 0.9, 0.5, 0.8)
	ring.material = add_material()
	for i in 49:
		var a := TAU * i / 48.0
		ring.add_point(Vector2(cos(a), sin(a)) * 86.0)
	root.add_child(ring)
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = frames
	spr.modulate = Color(GOLD_HOLO.r, GOLD_HOLO.g, GOLD_HOLO.b, 0.6)
	spr.material = add_material()
	spr.scale = Vector2.ONE * 2.4
	root.add_child(spr)
	spr.play("idle")
	root.scale = Vector2(0.4, 0.4)
	root.modulate.a = 0.0
	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "modulate:a", 1.0, 0.2)
	tw.tween_property(root, "global_position", pos + Vector2(0, -34), 1.4)
	tw.chain().tween_property(root, "modulate:a", 0.0, 0.5)
	tw.chain().tween_callback(root.queue_free)
	glints(parent, pos, GOLD_HOLO, 14, 160.0)

## 18 LA HÁN kết trận: vòng 18 tăng ảnh vàng toạ quanh thân — trận phòng hộ Phật môn
static func arhat_ring(parent: Node, pos: Vector2, radius := 118.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var frames: SpriteFrames = load("res://assets/frames/hero_monk.tres")
	if frames == null:
		return
	var root := Node2D.new()
	root.z_index = 6
	parent.add_child(root)
	root.global_position = pos
	for i in 18:
		var a := TAU * i / 18.0 - PI / 2.0
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = frames
		spr.position = Vector2(cos(a), sin(a)) * radius
		spr.scale = Vector2.ONE * 0.62
		spr.flip_h = cos(a) < 0.0
		spr.modulate = Color(GOLD_HOLO.r, GOLD_HOLO.g, GOLD_HOLO.b, 0.0)
		spr.material = add_material()
		root.add_child(spr)
		spr.play("idle")
		var ti := spr.create_tween()
		ti.tween_interval(i * 0.035)
		ti.tween_property(spr, "modulate:a", 0.55, 0.12)
	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "rotation", 0.5, 1.5)
	tw.chain().tween_property(root, "modulate:a", 0.0, 0.4)
	tw.chain().tween_callback(root.queue_free)

## KIM CANG hộ pháp: đôi lực sĩ vàng giáp trụ hiện hai bên — trấn giữ
static func vajra_pair(parent: Node, pos: Vector2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var frames: SpriteFrames = load("res://assets/frames/mob_golem.tres")
	if frames == null:
		return
	for side in [-1, 1]:
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = frames
		spr.z_index = 6
		spr.scale = Vector2.ONE * 0.9
		spr.flip_h = side > 0   # pack quay trái — hai bên cùng nhìn vào giữa
		spr.modulate = Color(GOLD_HOLO.r, GOLD_HOLO.g, GOLD_HOLO.b, 0.0)
		spr.material = add_material()
		parent.add_child(spr)
		spr.global_position = pos + Vector2(78.0 * side, -8)
		spr.play("attack")
		var tw := spr.create_tween()
		tw.set_parallel(true)
		tw.tween_property(spr, "modulate:a", 0.6, 0.15)
		tw.tween_property(spr, "global_position", spr.global_position + Vector2(0, -22), 0.9)
		tw.chain().tween_property(spr, "modulate:a", 0.0, 0.3)
		tw.chain().tween_callback(spr.queue_free)

## NHƯ LAI THẦN CHƯỞNG: bàn tay Phật khổng lồ — giáng xuống (down=true) hoặc dội lên
static var _palm_tex: Texture2D
static func _ensure_palm() -> Texture2D:
	if _palm_tex:
		return _palm_tex
	# bàn tay cách điệu per-pixel: lòng bàn + 5 ngón — vàng kim 3 tông
	var img := Image.create_empty(96, 120, false, Image.FORMAT_RGBA8)
	var hi := Color8(255, 230, 140)
	var mid := Color8(230, 185, 85)
	var lo := Color8(170, 125, 50)
	# lòng bàn tay (bo tròn dưới)
	for y in range(58, 118):
		for x in range(14, 82):
			var dx := absf(x - 48.0) / 34.0
			var dy := (y - 88.0) / 30.0
			if dx * dx + dy * dy <= 1.0 or (y < 88 and absf(x - 48.0) < 34.0):
				img.set_pixel(x, y, mid if x > 30 else hi)
	# 5 ngón: 4 thẳng + ngón cái chéo
	var fingers := [[22, 20, 10], [37, 8, 11], [52, 4, 11], [67, 14, 10]]
	for f in fingers:
		for y in range(f[1], 62):
			for x in range(f[0], f[0] + f[2]):
				img.set_pixel(x, y, hi if x < f[0] + 3 else mid)
	for i in 26:   # ngón cái
		for w in 9:
			var px := 80 + i / 3 + w / 2
			var py := 92 - i
			if px < 95:
				img.set_pixel(px, py, lo)
	# viền tối nhẹ quanh mép (quét lại)
	for y in 120:
		for x in 96:
			if img.get_pixel(x, y).a > 0.0:
				var edge := x == 0 or y == 0 or x == 95 or y == 119 \
					or img.get_pixel(maxi(x - 1, 0), y).a == 0.0 or img.get_pixel(mini(x + 1, 95), y).a == 0.0 \
					or img.get_pixel(x, maxi(y - 1, 0)).a == 0.0 or img.get_pixel(x, mini(y + 1, 119)).a == 0.0
				if edge:
					img.set_pixel(x, y, lo)
	_palm_tex = ImageTexture.create_from_image(img)
	return _palm_tex

static func buddha_palm(parent: Node, pos: Vector2, descend := true) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var s := Sprite2D.new()
	s.texture = _ensure_palm()
	s.z_index = 21
	s.scale = Vector2.ONE * 2.0
	s.modulate = Color(GOLD_HOLO.r, GOLD_HOLO.g, GOLD_HOLO.b, 0.0)
	s.material = add_material()
	if not descend:
		s.rotation = PI   # dội NGƯỢC lên trời
	parent.add_child(s)
	var from := pos + Vector2(0, -190.0 if descend else 150.0)
	var to := pos + Vector2(0, -30.0 if descend else -120.0)
	s.global_position = from
	light_pulse(parent, to, GOLD_HOLO, 2.0, 0.5, 1.4)
	var tw := s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "modulate:a", 0.85, 0.1)
	tw.tween_property(s, "global_position", to, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_interval(0.35)
	tw.chain().tween_property(s, "modulate:a", 0.0, 0.3)
	tw.chain().tween_callback(s.queue_free)

## 5 thần thú xoay vòng — hộ pháp đòn đánh xa NHẮM HƯỚNG (chéo/lên)
static func beast_cycle(parent: Node, pos: Vector2, facing: int) -> void:
	var kinds := ["thanh_long", "bach_ho", "chu_tuoc", "huyen_vu", "ky_lan"]
	beast(parent, pos, kinds[_beast_i], facing < 0, Vector2(150.0 * facing, -30.0))
	_beast_i = (_beast_i + 1) % 5

## Lấp lánh phép thuật — hạt sao toé ra LƠ LỬNG rồi lịm (không rơi như tia lửa rèn)
static func glints(parent: Node, pos: Vector2, color: Color, n := 8, speed := 130.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.explosiveness = 1.0
	p.amount = n
	p.lifetime = 0.45
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed
	p.damping_min = 170.0
	p.damping_max = 280.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.6
	p.color = color
	var ramp := Gradient.new()   # loé trắng → lịm dần
	ramp.set_color(0, Color(1, 1, 1, 1.0))
	ramp.add_point(0.35, Color(1, 1, 1, 0.9))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	p.material = add_material()
	p.z_index = 22
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)

## Loé sáng điểm — PointLight2D bùng lên rồi tắt, tự huỷ (đòn đánh/va chạm lớn)
static func light_pulse(parent: Node, pos: Vector2, color: Color, energy := 1.4, time := 0.22, size := 0.8) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var l := point_light(color, size, energy)
	parent.add_child(l)
	l.global_position = pos
	var tw := l.create_tween()
	tw.tween_property(l, "energy", 0.0, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(l.queue_free)

## opts: color, scale, fps, flip(bool), anchor("center"/"forward"/"bottom"), z
static func spawn(parent: Node, sheet: String, pos: Vector2, opts := {}) -> AnimatedSprite2D:
	if parent == null or not parent.is_inside_tree():
		return null
	var sf := _frames_for(sheet, float(opts.get("fps", 26.0)))
	if sf == null:
		return null
	var cell := sf.get_frame_texture("fx", 0).get_height()
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sf
	spr.modulate = opts.get("color", Color(1, 1, 1))
	spr.scale = Vector2.ONE * float(opts.get("scale", 1.0))
	spr.z_index = int(opts.get("z", 20))
	spr.flip_h = bool(opts.get("flip", false))
	# mặc định cộng màu cho cảm giác năng lượng; dấu nguy hiểm truyền "add": false để giữ đặc
	if bool(opts.get("add", true)):
		spr.material = add_material()

	var anchor: String = opts.get("anchor", "center")
	match anchor:
		"forward":
			spr.offset.x = (cell / 2.0) * (-1.0 if spr.flip_h else 1.0)
		"bottom":
			spr.offset.y = -cell / 2.0
		_:
			pass
	spr.position = pos
	parent.add_child(spr)
	spr.play("fx")
	spr.animation_finished.connect(spr.queue_free)
	return spr

static func _frames_for(sheet: String, fps: float) -> SpriteFrames:
	var key := "%s@%s" % [sheet, fps]
	if _cache.has(key):
		return _cache[key]
	var tex: Texture2D = load(FX + sheet + ".png")
	if tex == null:
		push_warning("[Vfx] missing " + sheet)
		return null
	var cell := tex.get_height()
	var n := int(tex.get_width() / cell)
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("fx")
	sf.set_animation_loop("fx", false)
	sf.set_animation_speed("fx", fps)
	for i in n:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cell, 0, cell, cell)
		sf.add_frame("fx", at)
	_cache[key] = sf
	return sf
