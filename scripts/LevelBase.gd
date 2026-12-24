extends Node2D
class_name LevelBase
## Khung màn chơi dùng chung: nền parallax, nền đất/bệ đứng, sinh người chơi,
## HUD, menu tạm dừng, vùng rơi chết, cổng hoàn thành màn.
## Mỗi màn cụ thể kế thừa và gọi các hàm build_* trong _ready().

const PlayerScene := preload("res://scenes/Player.tscn")
const HUDScene := preload("res://scenes/HUD.tscn")

var player: Player
var _drift_layers: Array = []   # [[ParallaxLayer, px/s], ...] — mây/sương tự trôi
var _spawn_point := Vector2(120, 300)
var _next_scene := ""
var _world_root: Node2D
var _paused_menu: Control

func _ready() -> void:
	add_to_group("level")
	_world_root = Node2D.new()
	_world_root.name = "World"
	add_child(_world_root)
	# THIÊN ĐỊA DỊ TƯỢNG: tuyệt kĩ đổi sắc trời đất — CanvasModulate nhuộm thế giới
	# (không phải overlay toàn khung — là ánh sáng môi trường, HUD không bị ảnh hưởng)
	_canvas_mod = CanvasModulate.new()
	_canvas_mod.color = Color(1, 1, 1)
	add_child(_canvas_mod)

var _canvas_mod: CanvasModulate
var _weather_tw: Tween
var _wind_t := 0.0   # gió giật sau tuyệt kĩ — mây/sương trôi cuồn cuộn

## DỊ TƯỢNG theo thần thú của tuyệt kĩ: nhuộm sáng thế giới + gió giật + hạt trời
## ho=Bạch Hổ / vu=Huyền Vũ (mưa) / long=Thanh Long (cuồng phong) / tuoc=Chu Tước (tàn lửa)
## / lan=Kỳ Lân (kim quang) / gust=kiếm khí thường (chỉ gió)
func weather_surge(kind := "gust") -> void:
	var tint := Color(0.97, 0.98, 1.03)
	match kind:
		"ho": tint = Color(0.9, 0.9, 1.08)
		"vu": tint = Color(0.8, 0.88, 1.06)
		"long": tint = Color(0.86, 1.02, 1.08)
		"tuoc": tint = Color(1.1, 0.88, 0.8)
		"lan": tint = Color(1.1, 1.02, 0.84)
	if _weather_tw and _weather_tw.is_valid():
		_weather_tw.kill()
	_weather_tw = create_tween()
	_weather_tw.tween_property(_canvas_mod, "color", tint, 0.3)
	_weather_tw.tween_interval(1.5)
	_weather_tw.tween_property(_canvas_mod, "color", Color(1, 1, 1), 1.5)
	_wind_t = 2.2
	if kind != "gust":
		_sky_burst(kind)

## Hạt trời tràn khung hình theo loại dị tượng — tắt sau ~1.6s rồi tự dọn
func _sky_burst(kind: String) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 8
	add_child(cl)
	var p := CPUParticles2D.new()
	p.position = Vector2(640, -30)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(760, 20)
	p.amount = 70
	p.lifetime = 1.1
	match kind:
		"vu":   # MƯA bất chợt — Huyền Vũ gọi nước
			p.direction = Vector2(-0.15, 1.0)
			p.initial_velocity_min = 700.0
			p.initial_velocity_max = 950.0
			p.scale_amount_min = 0.8
			p.scale_amount_max = 1.6
			p.color = Color(0.6, 0.8, 1.0, 0.65)
		"tuoc": # TÀN LỬA đỏ rực — Chu Tước thiêu trời
			p.position = Vector2(640, 750)
			p.direction = Vector2(0.1, -1.0)
			p.initial_velocity_min = 140.0
			p.initial_velocity_max = 320.0
			p.scale_amount_min = 1.5
			p.scale_amount_max = 3.0
			p.color = Color(1.0, 0.5, 0.25, 0.85)
		"lan":  # KIM QUANG bay lên — Kỳ Lân giáng phúc
			p.position = Vector2(640, 750)
			p.direction = Vector2(0, -1.0)
			p.initial_velocity_min = 90.0
			p.initial_velocity_max = 220.0
			p.scale_amount_min = 1.2
			p.scale_amount_max = 2.4
			p.color = Color(1.0, 0.88, 0.5, 0.8)
		"long": # CUỒNG PHONG xanh cuốn ngang trời — Thanh Long quẫy mình
			p.position = Vector2(-30, 360)
			p.emission_rect_extents = Vector2(20, 380)
			p.direction = Vector2(1.0, -0.1)
			p.initial_velocity_min = 800.0
			p.initial_velocity_max = 1100.0
			p.scale_amount_min = 0.8
			p.scale_amount_max = 1.8
			p.color = Color(0.6, 0.95, 1.0, 0.5)
		_:      # "ho" — BỤI TRẮNG cuộn — Bạch Hổ gầm
			p.position = Vector2(640, 600)
			p.direction = Vector2(-1.0, -0.25)
			p.initial_velocity_min = 300.0
			p.initial_velocity_max = 600.0
			p.scale_amount_min = 1.6
			p.scale_amount_max = 3.2
			p.color = Color(0.95, 0.95, 1.0, 0.5)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 1))
	ramp.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = ramp
	p.material = Vfx.add_material()
	cl.add_child(p)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func () -> void: p.emitting = false)
	tw.tween_interval(1.3)
	tw.tween_callback(cl.queue_free)

# ── Nền trời + núi parallax ──
func build_sky(top: Color, bottom: Color) -> void:
	var cl := CanvasLayer.new()
	cl.layer = -100
	add_child(cl)
	var grad := Gradient.new()
	grad.set_color(0, top)
	grad.set_color(1, bottom)
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0, 0)
	gtex.fill_to = Vector2(0, 1)
	gtex.width = 1280
	gtex.height = 720
	var tr := TextureRect.new()
	tr.texture = gtex
	tr.size = Vector2(1280, 720)
	cl.add_child(tr)

const BG := "res://assets/xianxia/backgrounds/"

## Parallax nhiều lớp theo chiều sâu (depth of field): mây xa → núi → đồi → cây gần.
## Mỗi lớp cuộn với tốc độ khác nhau tạo cảm giác 3 chiều.
func build_depth_background(scene := "01") -> void:
	var pbg := ParallaxBackground.new()
	pbg.layer = -50
	add_child(pbg)
	# Bộ "01"/"02" dùng prefix bg_, bộ "03"/"04" trong pack tên bg_xianxia_
	var pfx := "bg_" if scene in ["01", "02"] else "bg_xianxia_"
	# Lớp mây xa nhất — gần như đứng yên theo camera nhưng TỰ TRÔI theo gió
	var clouds := _depth_layer(pbg, 0.08, 230.0, "sky", 1.0, 120.0,
		[pfx + "far_%s_02" % scene, pfx + "far_%s_03" % scene])
	_drift_layers.append([clouds, 4.0])
	# BIỂN MÂY dưới chân đường (mô hình Hercules + chất tiên hiệp):
	# vực sâu không trống rỗng — mây cuộn chậm phía dưới mặt đường
	var sea := _depth_layer(pbg, 0.12, 735.0, "sky", 1.0, 60.0,
		[pfx + "far_%s_02" % scene, pfx + "far_%s_03" % scene, pfx + "far_%s_02" % scene])
	_drift_layers.append([sea, 7.0])
	# Núi xa
	_depth_layer(pbg, 0.16, 600.0, "ground", 1.0, 80.0,
		[pfx + "far_%s_00" % scene, pfx + "far_%s_01" % scene])
	# Đồi giữa
	_depth_layer(pbg, 0.32, 620.0, "ground", 1.0, 40.0,
		[pfx + "mid_%s_00" % scene, pfx + "mid_%s_01" % scene, pfx + "mid_%s_04" % scene, pfx + "mid_%s_05" % scene])
	# Rank cây CAO vượt khung hình (diorama: cảnh bao quanh theo chiều dọc, không chỉ ở chân trời)
	_depth_layer(pbg, 0.42, 760.0, "ground", 1.5, 430.0,
		[pfx + "near_%s_00" % scene, pfx + "near_%s_05" % scene])
	# Cây gần (tiền cảnh mờ phía sau nhân vật) — dày hơn
	_depth_layer(pbg, 0.58, 680.0, "ground", 1.15, 90.0,
		[pfx + "near_%s_00" % scene, pfx + "near_%s_02" % scene, pfx + "near_%s_04" % scene, pfx + "near_%s_05" % scene])

	# TIỀN CẢNH (forefront DoF) — lướt NHANH hơn camera, vẽ TRƯỚC gameplay.
	# Silhouette tối mờ, thưa và chỉ lấn mép dưới khung hình để không che hành động.
	var fg := ParallaxBackground.new()
	fg.layer = 4   # trên world (0), dưới HUD (10)
	add_child(fg)
	var fl := ParallaxLayer.new()
	fl.motion_scale = Vector2(1.45, 1.0)
	fg.add_child(fl)
	var fx := 0.0
	for r in 4:
		for name in [pfx + "near_%s_01" % scene, pfx + "near_%s_04" % scene]:
			var tex: Texture2D = load(BG + name + ".png")
			if tex == null:
				continue
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			# CHỈ bụi thấp lấn mép dưới — cột cao quét cả khung đã BỎ
			# (playtest chủ game: che mất hành động)
			s.scale = Vector2.ONE * 1.25
			s.position = Vector2(fx, 575.0)
			s.modulate = Color(0.22, 0.2, 0.3, 0.85)   # silhouette SẪM — khung tối ôm sân khấu sáng
			fl.add_child(s)
			fx += tex.get_width() * s.scale.x + 650.0
	fl.motion_mirroring = Vector2(fx, 0)

	# SƯƠNG trôi — 3 dải mềm, mỗi dải tốc độ/độ cao riêng, ôm mặt đường và đáy khung
	var mist_pl := ParallaxLayer.new()
	mist_pl.motion_scale = Vector2(0.7, 0.7)
	pbg.add_child(mist_pl)
	var mist_w := 0.0
	for mi in 3:
		var m := Sprite2D.new()
		m.texture = Vfx._ensure_light_tex()
		m.scale = Vector2(randf_range(5.0, 7.5), randf_range(0.55, 0.8))
		m.position = Vector2(mist_w + randf_range(0, 300), 560.0 + mi * 60.0)
		m.modulate = Color(1, 1, 1, 0.07 + 0.02 * mi)
		m.material = Vfx.breath_material(randf() * 5.0)   # sương phập phồng
		mist_pl.add_child(m)
		mist_w += 1500.0
	mist_pl.motion_mirroring = Vector2(mist_w, 0)
	_drift_layers.append([mist_pl, 11.0])

	# Che sáng đỉnh khung (tán lá/sơn ám) — khép khung hình từ phía trên
	var top_cl := CanvasLayer.new()
	top_cl.layer = -4
	add_child(top_cl)
	var tt := GradientTexture2D.new()
	var tg := Gradient.new()
	tg.set_color(0, Color(0.05, 0.04, 0.1, 0.30))
	tg.set_color(1, Color(0, 0, 0, 0))
	tt.gradient = tg
	tt.fill_from = Vector2(0.5, 0)
	tt.fill_to = Vector2(0.5, 1)
	var shade_top := TextureRect.new()
	shade_top.texture = tt
	shade_top.size = Vector2(1280, 150)
	top_cl.add_child(shade_top)


	# GOD RAYS thở — dải sáng MỀM (texture radial kéo dài, cộng màu), nghiêng nhẹ,
	# mỗi dải chu kỳ thở riêng
	for j in 4:
		var ray := Sprite2D.new()
		ray.texture = Vfx._ensure_light_tex()
		ray.scale = Vector2(0.85, 4.8)
		ray.rotation = 0.42
		ray.position = Vector2(170 + j * 330, 240)
		ray.modulate = Color(1.0, 0.95, 0.75, 0.16)
		ray.material = Vfx.breath_material(float(j))
		top_cl.add_child(ray)

## Không khí môi trường — cánh hoa / đom đóm bay trong khung hình (phủ màn hình).
func build_ambient(color := Color(1.0, 0.75, 0.85, 0.9)) -> void:
	var cl := CanvasLayer.new()
	cl.layer = -5
	add_child(cl)
	var p := CPUParticles2D.new()
	p.amount = 40
	p.lifetime = 7.0
	p.preprocess = 5.0
	p.position = Vector2(640, -40)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(760, 20)
	p.direction = Vector2(-0.3, 1.0)
	p.spread = 25.0
	p.gravity = Vector2(-8, 26)
	p.initial_velocity_min = 24.0
	p.initial_velocity_max = 60.0
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = color
	cl.add_child(p)

	# Đom đóm linh khí — chấm sáng cộng màu trôi lững lờ, thưa (dày quá thành nhiễu)
	var ff := CPUParticles2D.new()
	ff.amount = 14
	ff.lifetime = 7.0
	ff.preprocess = 7.0
	ff.position = Vector2(640, 420)
	ff.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ff.emission_rect_extents = Vector2(700, 260)
	ff.direction = Vector2(0, -1)
	ff.spread = 60.0
	ff.gravity = Vector2(4, -7)
	ff.initial_velocity_min = 3.0
	ff.initial_velocity_max = 11.0
	ff.orbit_velocity_min = -0.1    # lượn vòng chứ không bay thẳng
	ff.orbit_velocity_max = 0.12
	ff.scale_amount_min = 1.2
	ff.scale_amount_max = 2.4
	ff.color = Color(0.7, 1.0, 0.9, 0.8)
	var ramp := Gradient.new()      # hiện dần — lịm dần, không bật/tắt đột ngột
	ramp.set_color(0, Color(1, 1, 1, 0.0))
	ramp.add_point(0.3, Color(1, 1, 1, 1.0))
	ramp.add_point(0.7, Color(1, 1, 1, 0.9))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	ff.color_ramp = ramp
	ff.material = Vfx.add_material()
	cl.add_child(ff)

func _depth_layer(pbg: ParallaxBackground, scale_f: float, baseline_y: float, y_mode: String, piece_scale: float, gap: float, pieces: Array) -> ParallaxLayer:
	var pl := ParallaxLayer.new()
	pl.motion_scale = Vector2(scale_f, scale_f)
	# phối cảnh không khí: tầng càng xa càng LÙI — nhạt bão hoà + tối nhẹ + lạnh dần
	# (trước đây chỉ nhạt sáng → mọi tầng cùng giá trị sáng = flat)
	var atm := clampf(1.0 - scale_f, 0.0, 1.0)
	pl.modulate = Color(1, 1, 1).lerp(Color(0.58, 0.64, 0.82), atm * 0.5)
	pbg.add_child(pl)
	var x := 0.0
	# lặp đủ dài để phủ màn hình rồi mirror
	var reps := 3
	for r in range(reps):
		for name in pieces:
			var tex: Texture2D = load(BG + name + ".png")
			if tex == null:
				continue
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			s.scale = Vector2(piece_scale, piece_scale)
			var h := tex.get_height() * piece_scale
			var w := tex.get_width() * piece_scale
			if y_mode == "sky":
				s.position = Vector2(x, baseline_y)
			else:
				s.position = Vector2(x, baseline_y - h)
			pl.add_child(s)
			x += w + gap
	pl.motion_mirroring = Vector2(x, 0)
	return pl

# ── Địa hình (tile texture) ──
const TILE := "res://assets/xianxia/terrain/"
var terrain_set := "bamboo"   # bamboo / bluestone / cloud / redclay

## Đăng ký mặt đất cong: [x0, x1, y_top, dys(PackedFloat32Array theo bước 32)]
var _ground_tops: Array = []

## Độ lệch mặt đất (dy, âm = nhô lên) tại hoành độ thế giới px
func ground_dy_at(px: float) -> float:
	for g in _ground_tops:
		if px >= g[0] and px <= g[1]:
			var fi: float = (px - g[0]) / 32.0
			var i := clampi(int(fi), 0, g[3].size() - 2)
			return lerpf(g[3][i], g[3][i + 1], fi - i)
	return 0.0

func add_ground(x: float, y: float, w: float, h: float, _color := Color(0.30, 0.22, 0.16)) -> void:
	var sb := StaticBody2D.new()
	sb.position = Vector2(x + w / 2.0, y + h / 2.0)
	sb.add_to_group("world")
	var tl := Vector2(-w / 2.0, -h / 2.0)

	# ── Mặt đất UỐN LƯỢN: heightfield 2 sine lệch chu kỳ, phẳng dần về 2 mép khối
	# (mép hố/điểm nối giữ nguyên — gameplay nhảy hố không đổi). Lượng tử 2px.
	var undul := h > 150.0 and w >= 320.0
	var cols := int(ceil(w / 32.0))
	var dys := PackedFloat32Array()
	var ph := x * 0.017
	for i in cols + 1:
		var px := minf(i * 32.0, w)
		if undul:
			var edge := pow(clampf(minf(px, w - px) / 200.0, 0.0, 1.0), 1.3)
			var dy := (sin(px * 0.009 + ph) * 11.0 + sin(px * 0.021 + ph * 2.3) * 6.0) * edge
			dys.append(roundf(dy / 2.0) * 2.0)
		else:
			dys.append(0.0)
	if undul:
		_ground_tops.append([x, x + w, y, dys])

	# collision: phẳng → hộp; uốn → polygon theo mặt cong
	if undul:
		var cp := CollisionPolygon2D.new()
		var pts := PackedVector2Array()
		for i in cols + 1:
			pts.append(Vector2(tl.x + minf(i * 32.0, w), tl.y + dys[i]))
		pts.append(Vector2(w / 2.0, h / 2.0))
		pts.append(Vector2(-w / 2.0, h / 2.0))
		cp.polygon = pts
		sb.add_child(cp)
	else:
		var col := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(w, h)
		col.shape = rect
		sb.add_child(col)

	# Mô hình Hercules: đất là DẢI ĐƯỜNG trước vực — khối cao chỉ vẽ ~80px rồi phai,
	# để lộ parallax phía dưới (vista).
	var vis_h := h if h <= 150.0 else 80.0
	var body_tex: Texture2D = load(TILE + "tr_xianxia_set_%s_ground_body_M.png" % terrain_set)
	var ft := GradientTexture2D.new()
	var fg_grad := Gradient.new()
	var earth: Color = {"bamboo": Color(0.23, 0.15, 0.09), "bluestone": Color(0.13, 0.16, 0.23)}.get(terrain_set, Color(0.2, 0.14, 0.1))
	fg_grad.set_color(0, earth)
	fg_grad.set_color(1, Color(earth.r, earth.g, earth.b, 0.0))
	ft.gradient = fg_grad
	ft.fill_from = Vector2(0.5, 0)
	ft.fill_to = Vector2(0.5, 1)

	# render theo CỘT — mặt trên, thân, vách phai đều đi theo đường cong
	for c in cols:
		var cx := minf(c * 32.0, w - 32.0)
		var dyc := dys[c]
		var piece := "top_M"
		if c == 0 and w > 64.0:
			piece = "top_L"
		elif c == cols - 1 and w > 64.0:
			piece = "top_R"
		else:
			piece = ["top_M", "top_M2", "top_M3"][absi(int(x / 32.0) + c) % 3]
		var t := TextureRect.new()
		t.texture = load(TILE + "tr_xianxia_set_%s_ground_%s.png" % [terrain_set, piece])
		t.size = Vector2(32, minf(32.0, h))
		t.position = tl + Vector2(cx, dyc)
		sb.add_child(t)
		if vis_h > 36.0:
			var bcol := TextureRect.new()
			bcol.texture = body_tex
			bcol.stretch_mode = TextureRect.STRETCH_TILE
			bcol.size = Vector2(32, vis_h - 30.0)
			bcol.position = tl + Vector2(cx, dyc + 30.0)
			sb.add_child(bcol)
		if vis_h < h:
			var fade := TextureRect.new()
			fade.texture = ft
			fade.size = Vector2(32, 48)
			fade.position = tl + Vector2(cx, dyc + vis_h)
			sb.add_child(fade)
	# viền trái/phải — cột cap cho khối đất có cạnh hoàn chỉnh (mép luôn phẳng)
	if vis_h > 40.0 and w > 96.0:
		for side in [["body_L", 0.0], ["body_R", w - 32.0]]:
			var cap := TextureRect.new()
			cap.texture = load(TILE + "tr_xianxia_set_%s_ground_%s.png" % [terrain_set, side[0]])
			cap.stretch_mode = TextureRect.STRETCH_TILE
			cap.size = Vector2(32, vis_h - 32.0)
			cap.position = tl + Vector2(side[1], 32.0)
			sb.add_child(cap)
	# CỎ RÌA nhô lên phá đường chân trời — cắm theo mặt đất CONG
	var tuft_tex: Texture2D = load(BG + "bg_xianxia_deco_01_05.png")
	if tuft_tex and w >= 96.0:
		var gx := 18.0
		while gx < w - 50.0:
			if randf() < 0.6:
				var tuft := Sprite2D.new()
				tuft.texture = tuft_tex
				tuft.centered = false
				var ts := randf_range(0.16, 0.26)
				tuft.scale = Vector2(ts, ts)
				tuft.flip_h = randf() < 0.5
				var fi := gx / 32.0
				var ti := clampi(int(fi), 0, dys.size() - 2)
				var tdy := lerpf(dys[ti], dys[ti + 1], fi - ti)
				# chân cỏ cắm xuống mặt đường 5px, ngọn nhô lên trên đường chân trời
				tuft.position = tl + Vector2(gx, tdy + 5.0 - tuft_tex.get_height() * ts)
				tuft.z_index = 3
				tuft.material = Vfx.sway_material(tuft_tex.get_width() * randf_range(0.025, 0.04), randf_range(0.55, 0.9), randf() * TAU)
				sb.add_child(tuft)
			gx += randf_range(85.0, 160.0)
	# MÉP ĐÁ chìa ra khỏi góc — phá góc vuông 90°
	if w > 96.0:
		for lip in [["top_L", -9.0], ["top_R", w - 23.0]]:
			var lp := TextureRect.new()
			lp.texture = load(TILE + "tr_xianxia_set_%s_ground_%s.png" % [terrain_set, lip[0]])
			lp.size = Vector2(32, minf(32.0, h))
			lp.position = tl + Vector2(lip[1], 0)
			sb.add_child(lp)
	# VỤN ĐẤT lởm chởm dọc cạnh đứng — cạnh hết phẳng lì
	if vis_h > 64.0 and w > 96.0:
		for side_x in [-7.0, w - 9.0]:
			var cy := 38.0
			while cy < vis_h - 10.0:
				var chip := TextureRect.new()
				chip.texture = load(TILE + "tr_xianxia_set_%s_ground_body_M.png" % terrain_set)
				var cs := randf_range(10.0, 18.0)
				chip.size = Vector2(cs, cs)
				chip.position = tl + Vector2(side_x + randf_range(-3, 3), cy)
				sb.add_child(chip)
				cy += randf_range(26.0, 48.0)
	# dải bóng mềm ngay dưới mép đường (ref Hercules) — mép hết "cắt dán"
	var bt := GradientTexture2D.new()
	var bg_grad := Gradient.new()
	bg_grad.set_color(0, Color(0, 0, 0, 0.22))
	bg_grad.set_color(1, Color(0, 0, 0, 0))
	bt.gradient = bg_grad
	bt.fill_from = Vector2(0.5, 0)
	bt.fill_to = Vector2(0.5, 1)
	for c in cols:
		var band := TextureRect.new()
		band.texture = bt
		band.size = Vector2(32, 18)
		band.position = tl + Vector2(minf(c * 32.0, w - 32.0), dys[c] + 30.0)
		sb.add_child(band)
	# đất sâu tối dần — khối đất có chiều sâu thay vì phẳng lặp
	if vis_h > 80.0:
		var gt := GradientTexture2D.new()
		var g := Gradient.new()
		g.set_color(0, Color(0, 0, 0, 0))
		g.set_color(1, Color(0.05, 0.02, 0.08, 0.45))
		gt.gradient = g
		gt.fill_from = Vector2(0.5, 0)
		gt.fill_to = Vector2(0.5, 1)
		var shade := TextureRect.new()
		shade.texture = gt
		shade.size = Vector2(w, vis_h - 32.0)
		shade.position = tl + Vector2(0, 32.0)
		sb.add_child(shade)
	_world_root.add_child(sb)

# ════════ KHUNG MÀN DÀI (~15 phút/màn): ghép màn từ các ĐOẠN nối bằng con trỏ ════════
var cursor_x := 0.0
const GY := 560.0   # cao độ mặt đường chuẩn

## Đoạn đường bằng — trả về x GIỮA đoạn (chỗ đặt quái/bia/vật phẩm)
func seg_run(w: float, h := 220.0) -> float:
	add_ground(cursor_x, GY, w, h)
	var mid := cursor_x + w / 2.0
	cursor_x += w
	return mid

## Hố (vực) — người chơi phải nhảy qua
func seg_gap(w := 150.0) -> void:
	cursor_x += w

## Chuỗi đảo nhỏ cách hố — bài platforming nhịp cầu gãy
func seg_isles(n: int, isle_w := 300.0, gap := 150.0, h := 220.0) -> void:
	for i in n:
		add_ground(cursor_x, GY, isle_w, h)
		cursor_x += isle_w
		if i < n - 1:
			cursor_x += gap

## Bậc thang lên/xuống — mỗi bậc một khối, mặt trên cao dần
func seg_steps(n: int, rise := 70.0, step_w := 260.0, up := true) -> void:
	for i in n:
		var k := (i + 1) if up else (n - i - 1)
		var y := GY - rise * k
		add_ground(cursor_x, y, step_w, 780.0 - y)
		cursor_x += step_w

## Chuỗi bệ nổi so le trên vực — kết thúc bằng hố nhỏ (caller tiếp bằng seg_run)
func seg_plats(n: int, plat_w := 110.0, gap := 125.0, base_y := 420.0, rise := 75.0) -> void:
	for i in n:
		var y := base_y - (i % 2) * rise
		add_ground(cursor_x, y, plat_w, 28.0, Color(0.3, 0.34, 0.46))
		cursor_x += plat_w + gap

## Rải trang trí dọc một DẢI ĐƯỜNG LIỀN (không gọi qua hố — prop sẽ lơ lửng).
## decos: [[tên_deco, scale], ...] — nhịp giả ngẫu nhiên nhưng deterministic.
func decorate(x0: float, x1: float, decos: Array, step := 430.0) -> void:
	var x := x0 + 80.0
	var i := 0
	while x < x1 - 80.0:
		var d: Array = decos[i % decos.size()]
		add_prop(d[0], Vector2(x, GY), d[1], i % 2 == 1)
		x += step + fmod(x * 7.3, 110.0)
		i += 1

## Quái đứng TRÊN mặt đường tại x (tự bám mặt cong); trả về instance (arena dùng)
func mob_at(x: float, cfg := {}) -> Enemy:
	var fly: bool = cfg.get("flies", false)
	var y := GY - (140.0 if fly else 60.0) + ground_dy_at(x)
	return spawn_enemy(Vector2(x, y), cfg)

# ── BIA TRẬN (checkpoint): chạm → hồi sinh giữa màn + hồi 35% máu, đầy linh lực ──
func add_checkpoint(x: float) -> void:
	var a := Area2D.new()
	a.position = Vector2(x, GY + ground_dy_at(x))
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44, 130)
	cs.shape = rect
	cs.position = Vector2(0, -60)
	a.add_child(cs)
	# bia đá khắc trận văn
	var slab := Polygon2D.new()
	slab.polygon = PackedVector2Array([
		Vector2(-11, 0), Vector2(-13, -64), Vector2(0, -78), Vector2(13, -64), Vector2(11, 0)
	])
	slab.color = Color(0.32, 0.34, 0.44)
	a.add_child(slab)
	var base_p := Polygon2D.new()
	base_p.polygon = PackedVector2Array([Vector2(-17, 0), Vector2(-15, -8), Vector2(15, -8), Vector2(17, 0)])
	base_p.color = Color(0.22, 0.24, 0.32)
	a.add_child(base_p)
	var rune := Sprite2D.new()
	rune.texture = Vfx._ensure_light_tex()
	rune.scale = Vector2(0.075, 0.075)
	rune.position = Vector2(0, -44)
	rune.modulate = Color(0.4, 0.7, 0.8, 0.5)   # mờ — chưa kích hoạt
	rune.material = Vfx.add_material()
	a.add_child(rune)
	var st := {"done": false}
	a.body_entered.connect(func (b: Node) -> void:
		if st.done or not b.is_in_group("player"):
			return
		st.done = true
		Game.set_checkpoint(scene_file_path, a.global_position + Vector2(0, -40))
		Game.heal(Game.max_hp * 0.35)
		Game.restore_qi(Game.max_qi)
		rune.modulate = Color(1.0, 0.9, 0.55, 1.0)   # bia sáng vàng — đã khắc
		Vfx.glints(_world_root, a.global_position + Vector2(0, -44), Color(1.0, 0.9, 0.55), 12, 170.0)
		Vfx.light_pulse(_world_root, a.global_position + Vector2(0, -44), Color(1.0, 0.88, 0.5), 1.5, 0.4, 0.8)
		Audio.cue("cue_discovery"))
	_world_root.add_child(a)

# ── LINH TUYỀN: suối linh khí hồi ĐẦY máu + linh lực, một lần mỗi màn ──
func add_spring(x: float) -> void:
	var a := Area2D.new()
	a.position = Vector2(x, GY + ground_dy_at(x))
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(70, 80)
	cs.shape = rect
	cs.position = Vector2(0, -36)
	a.add_child(cs)
	# bồn ngọc + màn nước sáng
	var basin := Polygon2D.new()
	basin.polygon = PackedVector2Array([
		Vector2(-26, 0), Vector2(-20, -14), Vector2(20, -14), Vector2(26, 0)
	])
	basin.color = Color(0.25, 0.5, 0.46)
	a.add_child(basin)
	var mist := Mech.steam_leak(6, Vector2(0, -1))
	mist.position = Vector2(0, -16)
	mist.color = Color(0.6, 1.0, 0.9, 0.5)
	a.add_child(mist)
	var gl := Vfx.point_light(Color(0.5, 1.0, 0.85), 0.5, 0.9)
	gl.position = Vector2(0, -20)
	a.add_child(gl)
	var st := {"used": false}
	a.body_entered.connect(func (b: Node) -> void:
		if st.used or not b.is_in_group("player"):
			return
		st.used = true
		Game.refresh_caps(true)   # hồi đầy máu + linh lực
		Vfx.spawn(_world_root, "xf_ascend", a.global_position,
			{"color": Color(0.6, 1.0, 0.9), "scale": 0.5, "fps": 24, "anchor": "bottom"})
		Audio.sfx("pickup", 0.8)
		gl.energy = 0.15
		mist.emitting = false)
	_world_root.add_child(a)

# ── TRẬN PHÁP VÂY ĐÁNH (arena): vào vùng → tường chắn 2 đầu, diệt hết các ĐỢT mới mở ──
func add_arena(x0: float, x1: float, waves: Array) -> void:
	var ar := ArenaZone.new()
	ar.lv = self
	ar.x0 = x0
	ar.x1 = x1
	ar.waves = waves
	ar.position = Vector2((x0 + x1) / 2.0, GY - 140.0)
	_world_root.add_child(ar)

class ArenaZone extends Area2D:
	var lv: LevelBase
	var x0 := 0.0
	var x1 := 0.0
	var waves: Array = []
	var _started := false
	var _wave := -1
	var _alive: Array = []
	var _walls: Array = []
	var _cd := 0.0

	func _ready() -> void:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(maxf(120.0, (x1 - x0) * 0.35), 280.0)
		cs.shape = rect
		add_child(cs)
		body_entered.connect(_on_enter)

	func _on_enter(b: Node) -> void:
		if _started or not b.is_in_group("player"):
			return
		_started = true
		_walls.append(_make_wall(x0))
		_walls.append(_make_wall(x1))
		Audio.sfx("qi_blast", 0.7)
		lv.title_card("TRẬN PHÁP VÂY ĐÁNH!", Color(0.95, 0.75, 0.55), Color(0.2, 0.08, 0.05))
		_next_wave()

	## Tường trận: cột sáng ngọc chắn đường (StaticBody + cột phát sáng thở)
	func _make_wall(wx: float) -> StaticBody2D:
		var sb := StaticBody2D.new()
		sb.position = Vector2(wx, LevelBase.GY - 110.0)
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(18, 260)
		cs.shape = rect
		sb.add_child(cs)
		var vis := Polygon2D.new()
		vis.polygon = PackedVector2Array([
			Vector2(-9, 130), Vector2(-9, -130), Vector2(9, -130), Vector2(9, 130)
		])
		vis.color = Color(0.5, 0.9, 1.0, 0.4)
		sb.add_child(vis)
		var lamp := Sprite2D.new()
		lamp.texture = Vfx._ensure_light_tex()
		lamp.scale = Vector2(0.2, 1.1)
		lamp.modulate = Color(0.5, 0.9, 1.0, 0.3)
		lamp.material = Vfx.breath_material(wx * 0.01)
		sb.add_child(lamp)
		lv._world_root.add_child(sb)
		return sb

	func _next_wave() -> void:
		_wave += 1
		if _wave >= waves.size():
			_clear_arena()
			return
		var wave: Array = waves[_wave]
		for i in wave.size():
			var cfg: Dictionary = wave[i]
			var px := lerpf(x0 + 150.0, x1 - 150.0, (i + 0.5) / wave.size())
			var e := lv.mob_at(px, cfg)
			_alive.append(e)
			Vfx.spawn(lv._world_root, "xf_soul_wisp", e.position,
				{"color": Color(0.8, 0.95, 1.0), "scale": 0.5, "fps": 30})
		_cd = 0.8

	func _physics_process(delta: float) -> void:
		if not _started or _wave < 0 or _wave >= waves.size():
			return
		_cd = maxf(0.0, _cd - delta)
		if _cd > 0.0:
			return
		_alive = _alive.filter(func (e): return is_instance_valid(e) and not e._dead)
		if _alive.is_empty():
			_cd = 0.8
			_next_wave()

	func _clear_arena() -> void:
		for w in _walls:
			if is_instance_valid(w):
				Vfx.sparks(lv._world_root, w.global_position, Color(0.6, 0.95, 1.0), 12, 240.0)
				w.queue_free()
		Audio.cue("cue_discovery")
		# thưởng phá trận
		var cx := (x0 + x1) / 2.0
		lv.spawn_pickup(Vector2(cx - 30, LevelBase.GY - 60), Pickup.Kind.LINH_THACH, 15)
		lv.spawn_pickup(Vector2(cx + 30, LevelBase.GY - 60), Pickup.Kind.DAN_DUOC, 50)
		set_physics_process(false)

# ── ĐẤU TRƯỜNG BOSS cuối màn: vào → trận môn ĐỎ đóng 2 đầu + boss xuất hiện;
# hạ boss → trận vỡ + thưởng + nhạc vùng trở lại ──
func add_boss_arena(x0: float, x1: float, cfg := {}) -> void:
	var ba := BossArena.new()
	ba.lv = self
	ba.x0 = x0
	ba.x1 = x1
	ba.cfg = cfg
	ba.position = Vector2(x0 + 190.0, GY - 140.0)
	_world_root.add_child(ba)

class BossArena extends Area2D:
	var lv: LevelBase
	var x0 := 0.0
	var x1 := 0.0
	var cfg := {}
	var _started := false
	var _walls: Array = []
	var _prev_music := ""

	func _ready() -> void:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(90, 280)
		cs.shape = rect
		add_child(cs)
		body_entered.connect(_on_enter)

	func _on_enter(b: Node) -> void:
		if _started or not b.is_in_group("player"):
			return
		_started = true
		_prev_music = Audio._cur
		for wx in [x0, x1]:
			var sb := StaticBody2D.new()
			sb.position = Vector2(wx, LevelBase.GY - 130.0)
			var cs2 := CollisionShape2D.new()
			var r2 := RectangleShape2D.new()
			r2.size = Vector2(20, 300)
			cs2.shape = r2
			sb.add_child(cs2)
			var vis := Polygon2D.new()
			vis.polygon = PackedVector2Array([
				Vector2(-10, 150), Vector2(-10, -150), Vector2(10, -150), Vector2(10, 150)
			])
			vis.color = Color(0.9, 0.3, 0.35, 0.38)   # trận môn ĐỎ — tử chiến
			sb.add_child(vis)
			lv._world_root.add_child(sb)
			_walls.append(sb)
		var boss := Boss.new()
		for k in cfg.keys():
			boss.set(k, cfg[k])
		var hov: bool = cfg.get("hover", false)
		boss.position = Vector2(lerpf(x0, x1, 0.72), LevelBase.GY - (210.0 if hov else 90.0))
		lv.add_child(boss)
		boss.defeated.connect(func () -> void:
			for w in _walls:
				if is_instance_valid(w):
					Vfx.sparks(lv._world_root, w.global_position, Color(1.0, 0.85, 0.5), 14, 260.0)
					w.queue_free()
			if _prev_music != "":
				Audio.play_music(_prev_music)
			var cx := (x0 + x1) / 2.0
			lv.spawn_pickup(Vector2(cx, LevelBase.GY - 60), Pickup.Kind.LINH_THACH, 25)
			lv.spawn_pickup(Vector2(cx + 70, LevelBase.GY - 60), Pickup.Kind.DAN_DUOC, 60))

# ── Người chơi + HUD ──
func set_spawn(p: Vector2) -> void:
	_spawn_point = p

func spawn_player() -> void:
	player = PlayerScene.instantiate()
	# hồi sinh tại BIA TRẬN đã khắc (nếu có, cùng màn) thay vì đầu màn
	var cp := Game.take_checkpoint(scene_file_path)
	player.global_position = cp if cp != Vector2.ZERO else _spawn_point
	add_child(player)

func add_hud() -> void:
	add_child(HUDScene.instantiate())
	add_child(TouchUI.new())   # tự ẩn nếu máy không có cảm ứng

func set_next_scene(path: String) -> void:
	_next_scene = path

# ── Sinh thực thể ──
func spawn_enemy(pos: Vector2, cfg := {}) -> Enemy:
	var e := Enemy.new()
	e.position = pos
	for k in cfg.keys():
		e.set(k, cfg[k])
	_world_root.add_child(e)
	return e

## Pháp bảo đặt trong màn — KHÔNG spawn lại nếu đã thu (chơi lại màn không nhặt đúp)
func spawn_artifact(pos: Vector2, id: String) -> void:
	if Game.has_artifact(id):
		return
	var p := Pickup.new()
	p.position = pos + Vector2(0, ground_dy_at(pos.x))
	p.kind = Pickup.Kind.PHAP_BAO
	p.artifact_id = id
	_world_root.add_child(p)

func spawn_pickup(pos: Vector2, kind: Pickup.Kind, amount: float) -> void:
	var p := Pickup.new()
	p.position = pos
	p.kind = kind
	p.amount = amount
	_world_root.add_child(p)

func add_barrier(x: float, y: float, w: float, h: float) -> void:
	var sb := StaticBody2D.new()
	sb.position = Vector2(x + w / 2.0, y + h / 2.0)
	sb.add_to_group("world")
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	col.shape = rect
	sb.add_child(col)
	_world_root.add_child(sb)

## Prop trang trí mặt đất (không va chạm) — pos = điểm chân prop trên mặt đất.
## deco: bg_xianxia_deco_01_00..05 (nấm/lan/thạch/măng/sen/cỏ đá)
## Thực vật lắc gió (shader sway, gốc neo ngọn đưa); đá (deco_02) đứng yên.
func add_prop(deco: String, pos: Vector2, prop_scale := 1.0, flip := false) -> void:
	var s := Sprite2D.new()
	s.texture = load(BG + deco + ".png")
	if s.texture == null:
		return
	s.centered = false
	s.position = pos - Vector2(s.texture.get_width() * prop_scale / 2.0, s.texture.get_height() * prop_scale)
	s.scale = Vector2(prop_scale, prop_scale)
	s.flip_h = flip
	s.position.y += ground_dy_at(pos.x)   # cắm theo mặt đất cong
	s.z_index = 2   # sau nhân vật (z10), trước nền đất
	if not deco.ends_with("_02"):   # thạch anh hồ không lắc
		# biên độ theo BỀ RỘNG texture (~3-4.5%) — prop thu nhỏ vẫn thấy ngọn đưa rõ
		var amp := s.texture.get_width() * randf_range(0.03, 0.045)
		s.material = Vfx.sway_material(amp, randf_range(0.5, 0.9), randf() * TAU)
	_world_root.add_child(s)

func spawn_npc(pos: Vector2, cfg := {}) -> Npc:
	var n := Npc.new()
	n.position = pos + Vector2(0, ground_dy_at(pos.x))   # đứng đúng mặt đất cong
	for k in cfg.keys():
		n.set(k, cfg[k])
	_world_root.add_child(n)
	return n

## Thẻ tên màn hiện giữa màn hình rồi phai — dùng chung cho mọi level
func title_card(text: String, color := Color(1.0, 0.92, 0.7), outline := Color(0.2, 0.1, 0.25)) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 20
	add_child(cl)
	var l := Label.new()
	l.text = text
	l.position = Vector2(640 - 250, 120)
	l.custom_minimum_size = Vector2(500, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", outline)
	cl.add_child(l)
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(cl.queue_free)

## Vòng bích ngọc (bi disc) khắc 4 khấc — tâm của Linh Môn, vẽ per-pixel 3 tông quantize
static var _bi_tex: Texture2D
static func _bi_ring_tex() -> Texture2D:
	if _bi_tex:
		return _bi_tex
	var r := 19
	var size := r * 2 + 2
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var c := size / 2.0
	for y in size:
		for x in size:
			var dx := x - c + 0.5
			var dy := y - c + 0.5
			var d := sqrt(dx * dx + dy * dy)
			if d > r or d < r * 0.58:
				continue
			# 4 khấc chạm khắc — quay chậm mới thấy vòng "sống"
			if fposmod(atan2(dy, dx) / TAU * 4.0, 1.0) < 0.05:
				continue
			var lt := (-dx - dy) / (r * 1.5)
			var col := Color8(111, 196, 176)
			if lt > 0.2:
				col = Color8(168, 232, 216)
			elif lt < -0.28:
				col = Color8(63, 138, 120)
			if d > r - 1.3 or d < r * 0.58 + 1.3:
				col = Color8(42, 94, 82)
			img.set_pixel(x, y, col)
	_bi_tex = ImageTexture.create_from_image(img)
	return _bi_tex

func add_goal(pos: Vector2) -> void:
	var area := Area2D.new()
	area.position = pos
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(60, 160)
	col.shape = rect
	area.add_child(col)

	# ── LINH MÔN — cổng phường (牌坊) ngọc bích thanh nhã:
	# trụ mảnh + đầu trụ vàng kim, xà ngang hếch 2 đầu, biển treo, rèm sáng,
	# vòng bích ngọc khắc xoay chậm giữa cổng, quầng thở.
	var JADE_D := Color(0.11, 0.3, 0.27)
	var JADE := Color(0.33, 0.62, 0.55)
	var GOLD := Color(0.93, 0.86, 0.6)
	var GOLD_D := Color(0.62, 0.52, 0.3)
	var mk := func (pts: Array, c: Color) -> Polygon2D:
		var p := Polygon2D.new()
		p.polygon = PackedVector2Array(pts)
		p.color = c
		area.add_child(p)
		return p

	# quầng mềm phía sau
	var halo := Sprite2D.new()
	halo.texture = Vfx._ensure_light_tex()
	halo.scale = Vector2(0.95, 1.15)
	halo.position = Vector2(0, -12)
	halo.modulate = Color(0.5, 0.9, 1.0, 0.13)
	halo.material = Vfx.add_material()
	area.add_child(halo)

	# CHIỀU SÂU cổng: tấm ngọc sẫm mờ sau rèm — nhìn "vào cõi khác", đọc được cả trên nền mây
	# sáng (additive chết trên mây trắng — bài học cũ của game)
	var dt := GradientTexture2D.new()
	var dg := Gradient.new()
	dg.set_color(0, Color(0.03, 0.12, 0.14, 0.0))
	dg.add_point(0.2, Color(0.03, 0.12, 0.14, 0.55))
	dg.add_point(0.8, Color(0.02, 0.1, 0.12, 0.5))
	dg.set_color(1, Color(0.03, 0.12, 0.14, 0.0))
	dt.gradient = dg
	dt.fill_from = Vector2(0.5, 0)
	dt.fill_to = Vector2(0.5, 1)
	dt.width = 52
	dt.height = 148
	var depth := Sprite2D.new()
	depth.texture = dt
	depth.position = Vector2(0, 2)
	area.add_child(depth)

	# rèm sáng giữa 2 trụ — blend THƯỜNG (giữ hình trên nền sáng), gradient trong suốt 2 đầu
	var vt := GradientTexture2D.new()
	var vg := Gradient.new()
	vg.set_color(0, Color(0.55, 0.93, 1.0, 0.0))
	vg.add_point(0.22, Color(0.55, 0.93, 1.0, 0.55))
	vg.add_point(0.78, Color(0.45, 0.85, 0.95, 0.45))
	vg.set_color(1, Color(0.55, 0.93, 1.0, 0.0))
	vt.gradient = vg
	vt.fill_from = Vector2(0.5, 0)
	vt.fill_to = Vector2(0.5, 1)
	vt.width = 50
	vt.height = 146
	var veil := Sprite2D.new()
	veil.texture = vt
	veil.position = Vector2(0, 2)
	veil.modulate = Color(1, 1, 1, 0.42)
	area.add_child(veil)
	var veil_core := Sprite2D.new()   # lõi hẹp sáng hơn — rèm có chiều sâu
	veil_core.texture = vt
	veil_core.scale = Vector2(0.32, 1.0)
	veil_core.position = Vector2(0, 2)
	veil_core.modulate = Color(1, 1, 1, 0.28)
	veil_core.material = Vfx.add_material()
	area.add_child(veil_core)

	# 2 trụ mảnh: đế đá + thân ngọc sẫm + chỉ sáng mặt trong + đầu trụ vàng
	for side: float in [-1.0, 1.0]:
		var sx := 32.0 * side
		mk.call([Vector2(sx - 8, 80), Vector2(sx - 7, 68), Vector2(sx + 7, 68), Vector2(sx + 8, 80)], JADE_D)              # đế
		mk.call([Vector2(sx - 8, 70), Vector2(sx + 8, 70), Vector2(sx + 8, 68), Vector2(sx - 8, 68)], GOLD_D)              # chỉ vàng đế
		mk.call([Vector2(sx - 5, 68), Vector2(sx - 5, -64), Vector2(sx + 5, -64), Vector2(sx + 5, 68)], JADE_D)            # thân
		mk.call([Vector2(sx - side * 4 - 0.6, 64), Vector2(sx - side * 4 - 0.6, -60),
			Vector2(sx - side * 4 + 0.6, -60), Vector2(sx - side * 4 + 0.6, 64)], JADE)                                    # chỉ sáng mặt trong
		mk.call([Vector2(sx - 8, -64), Vector2(sx - 7, -71), Vector2(sx + 7, -71), Vector2(sx + 8, -64)], GOLD_D)          # đầu trụ
		mk.call([Vector2(sx - 7, -71), Vector2(sx + 7, -71), Vector2(sx + 6, -73), Vector2(sx - 6, -73)], GOLD)

	# xà chính hếch 2 đầu + chỉ vàng; xà thượng nhỏ + châu đỉnh
	mk.call([Vector2(-46, -82), Vector2(46, -82), Vector2(46, -73), Vector2(-46, -73)], JADE_D)
	mk.call([Vector2(-46, -82), Vector2(-56, -92), Vector2(-52, -92), Vector2(-44, -76)], JADE_D)   # mép hếch trái
	mk.call([Vector2(46, -82), Vector2(56, -92), Vector2(52, -92), Vector2(44, -76)], JADE_D)       # mép hếch phải
	mk.call([Vector2(-46, -82), Vector2(46, -82), Vector2(46, -80.6), Vector2(-46, -80.6)], GOLD)   # chỉ vàng nóc xà
	mk.call([Vector2(-28, -96), Vector2(28, -96), Vector2(28, -89), Vector2(-28, -89)], JADE_D)
	mk.call([Vector2(-28, -96), Vector2(28, -96), Vector2(28, -94.6), Vector2(-28, -94.6)], GOLD)
	mk.call([Vector2(0, -108), Vector2(5, -102), Vector2(0, -96), Vector2(-5, -102)], GOLD)         # châu đỉnh
	var pearl := Vfx.point_light(Color(1.0, 0.92, 0.6), 0.32, 0.7)
	pearl.position = Vector2(0, -102)
	area.add_child(pearl)

	# biển treo dưới xà chính (dây + khung vàng + nền ngọc sẫm + ấn sáng)
	mk.call([Vector2(-7, -73), Vector2(-6.2, -73), Vector2(-6.2, -66), Vector2(-7, -66)], GOLD_D)
	mk.call([Vector2(7, -73), Vector2(6.2, -73), Vector2(6.2, -66), Vector2(7, -66)], GOLD_D)
	mk.call([Vector2(-11, -66), Vector2(11, -66), Vector2(11, -50), Vector2(-11, -50)], GOLD_D)
	mk.call([Vector2(-9.6, -64.6), Vector2(9.6, -64.6), Vector2(9.6, -51.4), Vector2(-9.6, -51.4)], JADE_D)
	var seal := Sprite2D.new()   # ấn linh khí phát sáng giữa biển
	seal.texture = Vfx._ensure_light_tex()
	seal.scale = Vector2(0.045, 0.045)
	seal.position = Vector2(0, -58)
	seal.modulate = Color(0.65, 1.0, 0.9, 0.9)
	seal.material = Vfx.add_material()
	area.add_child(seal)

	# vòng bích ngọc khắc — xoay chậm + bồng bềnh, tâm của cổng
	var ring := Sprite2D.new()
	ring.texture = LevelBase._bi_ring_tex()
	ring.position = Vector2(0, -4)
	area.add_child(ring)
	var rtw := ring.create_tween().set_loops()
	rtw.tween_property(ring, "rotation", TAU, 9.0).as_relative()
	var btw := ring.create_tween().set_loops()
	btw.tween_property(ring, "position:y", 2.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	btw.tween_property(ring, "position:y", -10.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# hạt linh khí bay lên trong rèm — thưa, chậm (thanh nhã, không ồn)
	var motes := CPUParticles2D.new()
	motes.amount = 10
	motes.lifetime = 3.4
	motes.preprocess = 3.4
	motes.position = Vector2(0, 70)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(20, 5)
	motes.direction = Vector2(0, -1)
	motes.spread = 8.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 24.0
	motes.initial_velocity_max = 42.0
	motes.scale_amount_min = 1.0
	motes.scale_amount_max = 2.2
	motes.color = Color(0.7, 0.95, 1.0, 0.85)
	motes.material = Vfx.add_material()
	area.add_child(motes)

	var glow := Vfx.point_light(Color(0.5, 0.9, 1.0), 1.1, 1.0)
	glow.position = Vector2(0, -8)
	area.add_child(glow)
	# nhịp thở chung: rèm + quầng + ánh sáng
	var tw := area.create_tween().set_loops()
	tw.tween_property(veil, "modulate:a", 0.58, 1.3).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(glow, "energy", 1.35, 1.3).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(halo, "modulate:a", 0.19, 1.3).set_trans(Tween.TRANS_SINE)
	tw.tween_property(veil, "modulate:a", 0.38, 1.3).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(glow, "energy", 0.85, 1.3).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(halo, "modulate:a", 0.12, 1.3).set_trans(Tween.TRANS_SINE)
	area.body_entered.connect(_on_goal_reached)
	add_child(area)

func _on_goal_reached(b: Node) -> void:
	if not b.is_in_group("player"):
		return
	if _next_scene != "":
		Game.change_scene(_next_scene)
	else:
		_show_victory()

# ── Vùng rơi chết ──
var _last_safe := Vector2.ZERO   # chỗ đứng vững gần nhất — rơi hố về đây, không về đầu màn
var _prev_pos := Vector2.ZERO

func _physics_process(delta: float) -> void:
	# mây/biển mây/sương tự trôi — thế giới sống cả khi đứng yên;
	# GIÓ GIẬT sau tuyệt kĩ: trôi cuồn cuộn gấp bội rồi lặng dần
	_wind_t = maxf(0.0, _wind_t - delta)
	var wind := 1.0 + 5.0 * (_wind_t / 2.2)
	for d in _drift_layers:
		d[0].motion_offset.x -= d[1] * wind * delta
	if player == null or not is_instance_valid(player):
		return
	# is_on_floor() là cache của move_and_slide trước — bỏ qua frame vừa bị dịch xa (teleport)
	var moved := player.global_position.distance_to(_prev_pos)
	if player.is_on_floor() and player.velocity.y >= 0.0 and moved < 40.0:
		_last_safe = player.global_position
	_prev_pos = player.global_position
	if player.global_position.y > 1400.0:
		player.global_position = _last_safe if _last_safe != Vector2.ZERO else _spawn_point
		player.velocity = Vector2.ZERO
		player.invuln = maxf(player.invuln, 1.0)   # i-frame ngắn nếu respawn cạnh quái
		player.reset_physics_interpolation()       # teleport không vẽ vệt interpolation
		Game.take_damage(15.0)

# ── Tạm dừng ──
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
	elif event.is_action_pressed("skills") and not get_tree().paused:
		SkillTree.open(self)

func _toggle_pause() -> void:
	if get_tree().paused:
		if _paused_menu:
			_paused_menu.queue_free()
			_paused_menu = null
		get_tree().paused = false
	else:
		get_tree().paused = true
		_build_pause_menu()

func _build_pause_menu() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 50
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(cl)
	_paused_menu = Control.new()
	_paused_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	_paused_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(_paused_menu)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.6)
	_paused_menu.add_child(dim)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER)
	vb.offset_left = -180; vb.offset_right = 180; vb.offset_top = -180; vb.offset_bottom = 200
	vb.add_theme_constant_override("separation", 16)
	_paused_menu.add_child(vb)

	var t := UiKit.title("TẠM DỪNG", 48)
	vb.add_child(t)

	# Chỉnh âm lượng
	var vol_l := Label.new()
	vol_l.text = "Âm lượng"
	vol_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vol_l.add_theme_font_size_override("font_size", 18)
	vol_l.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	vb.add_child(vol_l)
	var slider := HSlider.new()
	slider.min_value = 0.0; slider.max_value = 1.0; slider.step = 0.05
	slider.value = Game.master_volume
	slider.custom_minimum_size = Vector2(300, 24)
	slider.process_mode = Node.PROCESS_MODE_ALWAYS
	slider.value_changed.connect(func (v): Game.set_master_volume(v))
	vb.add_child(slider)

	# Cỡ HUD (70%–130%)
	var hud_l := Label.new()
	hud_l.text = "Cỡ HUD"
	hud_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_l.add_theme_font_size_override("font_size", 18)
	hud_l.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	vb.add_child(hud_l)
	var hud_s := HSlider.new()
	hud_s.min_value = 0.7; hud_s.max_value = 1.3; hud_s.step = 0.05
	hud_s.value = Game.hud_scale
	hud_s.custom_minimum_size = Vector2(300, 24)
	hud_s.process_mode = Node.PROCESS_MODE_ALWAYS
	hud_s.value_changed.connect(func (v): Game.set_hud_scale(v))
	vb.add_child(hud_s)

	_pause_btn(vb, "Tiếp tục", _toggle_pause)
	_pause_btn(vb, "Đạo Pháp (T)", func (): SkillTree.open(self))
	_pause_btn(vb, "Về menu chính", func ():
		get_tree().paused = false
		Game.change_scene("res://scenes/MainMenu.tscn"))

func _pause_btn(parent: Node, text: String, cb: Callable) -> void:
	var b := UiKit.button(text, cb, 300.0)
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(b)

func _show_victory() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 50
	add_child(cl)
	var c := ColorRect.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.color = Color(0.05, 0.05, 0.12, 0.85)
	cl.add_child(c)
	var l := Label.new()
	l.text = "HOÀN THÀNH THỬ THÁCH!\nCảnh giới: %s" % Game.current_realm_name()
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 48)
	l.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	cl.add_child(l)
	await get_tree().create_timer(3.0).timeout
	Game.change_scene("res://scenes/MainMenu.tscn")
