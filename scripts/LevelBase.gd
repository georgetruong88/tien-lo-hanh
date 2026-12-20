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
	_world_root = Node2D.new()
	_world_root.name = "World"
	add_child(_world_root)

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
	var fi := 0
	for r in 4:
		for name in [pfx + "near_%s_01" % scene, pfx + "near_%s_04" % scene]:
			var tex: Texture2D = load(BG + name + ".png")
			if tex == null:
				continue
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			# xen kẽ: cột CAO quét qua cả khung hình / bụi thấp lấn mép dưới
			var tall := fi % 3 == 0
			s.scale = Vector2.ONE * (2.1 if tall else 1.25)
			# cột cao: chân dưới đáy khung, thân xuyên qua đỉnh; bụi thấp: lấn mép dưới
			var py := (760.0 - tex.get_height() * 2.1) if tall else 575.0
			s.position = Vector2(fx, py)
			s.modulate = Color(0.22, 0.2, 0.3, 0.92)   # silhouette SẪM — khung tối ôm lấy sân khấu sáng
			fl.add_child(s)
			fx += tex.get_width() * s.scale.x + (900.0 if tall else 650.0)
			fi += 1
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

# ── Người chơi + HUD ──
func set_spawn(p: Vector2) -> void:
	_spawn_point = p

func spawn_player() -> void:
	player = PlayerScene.instantiate()
	player.global_position = _spawn_point
	add_child(player)

func add_hud() -> void:
	add_child(HUDScene.instantiate())

func set_next_scene(path: String) -> void:
	_next_scene = path

# ── Sinh thực thể ──
func spawn_enemy(pos: Vector2, cfg := {}) -> void:
	var e := Enemy.new()
	e.position = pos
	for k in cfg.keys():
		e.set(k, cfg[k])
	_world_root.add_child(e)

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

func add_goal(pos: Vector2) -> void:
	var area := Area2D.new()
	area.position = pos
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(60, 160)
	col.shape = rect
	area.add_child(col)
	# cổng linh môn: quầng ngoài mờ + thân cổng + hạt linh khí bay lên + nhịp thở sáng
	var halo := Polygon2D.new()
	halo.polygon = PackedVector2Array([
		Vector2(-42, 84), Vector2(-42, -66), Vector2(0, -108), Vector2(42, -66), Vector2(42, 84)
	])
	halo.color = Color(0.5, 0.9, 1.0, 0.16)
	area.add_child(halo)
	var gate := Polygon2D.new()
	gate.polygon = PackedVector2Array([
		Vector2(-30, 80), Vector2(-30, -60), Vector2(0, -90), Vector2(30, -60), Vector2(30, 80)
	])
	gate.color = Color(0.5, 0.9, 1.0, 0.55)
	area.add_child(gate)
	var motes := CPUParticles2D.new()
	motes.amount = 14
	motes.lifetime = 2.6
	motes.preprocess = 2.6
	motes.position = Vector2(0, 70)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(26, 6)
	motes.direction = Vector2(0, -1)
	motes.spread = 12.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 28.0
	motes.initial_velocity_max = 58.0
	motes.scale_amount_min = 1.5
	motes.scale_amount_max = 3.0
	motes.color = Color(0.7, 0.95, 1.0, 0.9)
	area.add_child(motes)
	var glow := Vfx.point_light(Color(0.5, 0.9, 1.0), 1.1, 1.0)
	area.add_child(glow)
	var tw := area.create_tween().set_loops()
	tw.tween_property(gate, "color:a", 0.75, 1.1).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(glow, "energy", 1.4, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(gate, "color:a", 0.45, 1.1).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(glow, "energy", 0.8, 1.1).set_trans(Tween.TRANS_SINE)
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
	# mây/biển mây/sương tự trôi — thế giới sống cả khi đứng yên
	for d in _drift_layers:
		d[0].motion_offset.x -= d[1] * delta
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
