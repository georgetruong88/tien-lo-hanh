extends Node
class_name Mech
## Kit cơ quan thuật (arc steampunk Cơ Quan Môn): bánh răng / ống đồng / đồng hồ áp suất
## vẽ per-pixel bằng Image (khớp pixel art), hơi nước, ống xả hơi (hazard), VFX máy hỏng,
## silhouette ống khói + máy hút linh mạch cho hậu cảnh.
## Thuần procedural — pack ngoài (vendor/steampunk) chỉ tham khảo, không nhúng.

# ── Palette quantize 4 tông (sáng → bóng tối) — chất pixel art ──
const BRASS := [Color8(232, 197, 112), Color8(176, 141, 63), Color8(122, 92, 47), Color8(74, 56, 32)]
const IRON := [Color8(126, 126, 140), Color8(82, 82, 94), Color8(52, 52, 62), Color8(30, 30, 38)]
const COPPER := [Color8(214, 140, 96), Color8(160, 90, 56), Color8(112, 60, 38), Color8(70, 36, 24)]

static var _tex_cache := {}

static func _pal(variant: String) -> Array:
	match variant:
		"iron": return IRON
		"copper": return COPPER
		_: return BRASS

# ════════ BÁNH RĂNG ════════
## Texture bánh răng per-pixel: răng quanh vành, thân + nan hoa (bánh to), lỗ trục.
## Hướng sáng trên-trái, 4 tông quantize. Cache theo (r, teeth, variant).
static func gear_tex(r: int, teeth: int, variant := "brass") -> Texture2D:
	var key := "gear_%d_%d_%s" % [r, teeth, variant]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var pal := _pal(variant)
	var tooth := maxi(3, r / 5)
	var size := r * 2 + 2
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var c := size / 2.0
	var hub := maxf(2.0, r * 0.17)
	var r_body := float(r - tooth)
	var spokes := r >= 16
	for y in size:
		for x in size:
			var dx := x - c + 0.5
			var dy := y - c + 0.5
			var d := sqrt(dx * dx + dy * dy)
			if d < hub or d > r:
				continue
			var ang := atan2(dy, dx)
			# răng: duty 52% quanh vành ngoài
			if d > r_body and fposmod(ang / TAU * teeth, 1.0) >= 0.52:
				continue
			# nan hoa: bánh to khoét thân, giữ vành + 4 nan + moay-ơ
			if spokes and d < r_body * 0.8 and d > hub + 2.5:
				if fposmod(ang / TAU * 4.0 + 0.125, 1.0) > 0.25:
					continue
			var lt := (-dx - dy) / (r * 1.6)   # sáng trên-trái
			var i := 1
			if lt > 0.22:
				i = 0
			elif lt < -0.3:
				i = 2
			if d > r_body:
				i = mini(i + 1, 3)             # vành răng sậm hơn thân
			if d < hub + 1.5 or d > r - 1.2:
				i = 3                          # viền lỗ trục + mép ngoài
			img.set_pixel(x, y, pal[i])
	var t := ImageTexture.create_from_image(img)
	_tex_cache[key] = t
	return t

## Sprite bánh răng tự quay (rps vòng/giây, âm = ngược chiều; 0 = đứng yên)
static func gear(parent: Node, pos: Vector2, r: int, teeth: int, rps := 0.2, variant := "brass", z := 2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = gear_tex(r, teeth, variant)
	s.position = pos
	s.z_index = z
	parent.add_child(s)
	if rps != 0.0:
		var tw := s.create_tween().set_loops()
		tw.tween_property(s, "rotation", TAU * signf(rps), 1.0 / absf(rps)).as_relative()
	return s

# ════════ ỐNG ĐỒNG ════════
## Tile ống: dải highlight lệch về nguồn sáng + bóng dưới/phải, mép tối.
static func pipe_tex(vertical := false, variant := "brass") -> Texture2D:
	var key := "pipe_%s_%s" % [vertical, variant]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var pal := _pal(variant)
	var th := 12   # bề dày ống
	var img := Image.create_empty(th if vertical else 32, 32 if vertical else th, false, Image.FORMAT_RGBA8)
	for a in 32:
		for b in th:
			# b = toạ độ ngang thớ ống (0 mép sáng → th-1 mép bóng)
			var i := 1
			if b == 0 or b == th - 1:
				i = 3
			elif b <= 2:
				i = 0
			elif b >= th - 4:
				i = 2
			img.set_pixel(b if vertical else a, a if vertical else b, pal[i])
	var t := ImageTexture.create_from_image(img)
	_tex_cache[key] = t
	return t

## Khoen nối ống (đai + đinh tán) — chặn mỗi ~110px cho ống dài
static func pipe_joint_tex(vertical := false, variant := "brass") -> Texture2D:
	var key := "pjoint_%s_%s" % [vertical, variant]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var pal := _pal(variant)
	var w := 16 if vertical else 7
	var h := 7 if vertical else 16
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var along := y if vertical else x          # dọc thân đai
			var across := x if vertical else y         # ngang thớ ống
			var i := 1
			if across == 0 or across == (16 - 1):
				i = 3
			elif across <= 2:
				i = 0
			elif across >= 12:
				i = 2
			if along == 0 or along == (7 - 1):
				i = 3
			img.set_pixel(x, y, pal[i])
	# đinh tán: 2 chấm tối + điểm sáng lệch trên-trái
	var rivets := [[3, 3], [3, 12]] if not vertical else [[3, 3], [12, 3]]
	for rv in rivets:
		img.set_pixel(rv[0], rv[1], pal[3])
		img.set_pixel(rv[0] - 1, rv[1] - 1, pal[0])
	var t := ImageTexture.create_from_image(img)
	_tex_cache[key] = t
	return t

## Ống ngang chạy dọc nền/vách — tile + khoen nối, trả về node gốc (đã add vào parent)
static func pipe_h(parent: Node, x: float, y: float, w: float, variant := "brass", z := 2) -> Node2D:
	return _pipe(parent, Vector2(x, y), w, false, variant, z)

static func pipe_v(parent: Node, x: float, y: float, h: float, variant := "brass", z := 2) -> Node2D:
	return _pipe(parent, Vector2(x, y), h, true, variant, z)

static func _pipe(parent: Node, pos: Vector2, length: float, vertical: bool, variant: String, z: int) -> Node2D:
	var root := Node2D.new()
	root.position = pos
	root.z_index = z
	var body := TextureRect.new()
	body.texture = pipe_tex(vertical, variant)
	body.stretch_mode = TextureRect.STRETCH_TILE
	body.size = Vector2(12, length) if vertical else Vector2(length, 12)
	root.add_child(body)
	var jt := pipe_joint_tex(vertical, variant)
	var step := 110.0
	var at := step * 0.5
	while at < length - 8.0:
		var j := TextureRect.new()
		j.texture = jt
		j.position = Vector2(-2, at) if vertical else Vector2(at, -2)
		root.add_child(j)
		at += step
	parent.add_child(root)
	return root

# ════════ ĐỒNG HỒ ÁP SUẤT ════════
static func gauge_tex() -> Texture2D:
	if _tex_cache.has("gauge"):
		return _tex_cache["gauge"]
	var pal := BRASS
	var face := Color8(236, 226, 196)
	var size := 20
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var c := size / 2.0
	for y in size:
		for x in size:
			var dx := x - c + 0.5
			var dy := y - c + 0.5
			var d := sqrt(dx * dx + dy * dy)
			if d > c - 0.5:
				continue
			if d > c - 2.5:
				# vành đồng: sáng trên-trái
				img.set_pixel(x, y, pal[0] if (-dx - dy) > 0.0 else pal[2])
			else:
				img.set_pixel(x, y, face)
	# vạch chia + VÙNG ĐỎ (nguy hiểm — đúng luật "đỏ = nguy")
	for k in 7:
		var ang := lerpf(-PI * 1.2, PI * 0.2, k / 6.0)
		var px := int(c + cos(ang) * (c - 3.5))
		var py := int(c + sin(ang) * (c - 3.5))
		img.set_pixel(px, py, Color8(60, 50, 40) if k < 5 else Color8(190, 40, 30))
	# trục kim
	img.set_pixel(int(c), int(c), pal[3])
	var t := ImageTexture.create_from_image(img)
	_tex_cache["gauge"] = t
	return t

## Đồng hồ áp suất gắn tường/nồi hơi — kim dao động chậm (máy đang "sống")
static func gauge(parent: Node, pos: Vector2, gscale := 1.0, z := 2) -> Node2D:
	var root := Node2D.new()
	root.position = pos
	root.scale = Vector2(gscale, gscale)
	root.z_index = z
	var dial := Sprite2D.new()
	dial.texture = gauge_tex()
	root.add_child(dial)
	var needle := Sprite2D.new()
	var nimg := Image.create_empty(2, 7, false, Image.FORMAT_RGBA8)
	for yy in 7:
		nimg.set_pixel(0, yy, Color8(140, 30, 24))
		nimg.set_pixel(1, yy, Color8(190, 40, 30))
	needle.texture = ImageTexture.create_from_image(nimg)
	needle.offset = Vector2(0, -3.0)   # quay quanh gốc kim
	needle.rotation = -1.6
	root.add_child(needle)
	var tw := needle.create_tween().set_loops()
	tw.tween_property(needle, "rotation", -0.6, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(needle, "rotation", -2.1, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(needle, "rotation", -1.1, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	parent.add_child(root)
	return root

# ════════ HƠI NƯỚC ════════
## Phụt hơi one-shot (máy trúng đòn / chết / kích hoạt)
static func steam_puff(parent: Node, pos: Vector2, dir := Vector2.UP, n := 10, speed := 80.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.explosiveness = 0.9
	p.amount = n
	p.lifetime = 0.8
	p.direction = dir
	p.spread = 26.0
	p.gravity = Vector2(6, -70)        # hơi nóng bốc lên
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.scale_amount_min = 2.5
	p.scale_amount_max = 5.0
	p.color = Color(0.93, 0.95, 0.97, 0.75)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.9))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	p.z_index = 19
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)

## Rò hơi liên tục (gắn lên thân máy / khớp ống) — caller add_child + đặt position
static func steam_leak(n := 5, dir := Vector2(0.4, -1.0)) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = n
	p.lifetime = 0.7
	p.preprocess = 0.7
	p.direction = dir
	p.spread = 14.0
	p.gravity = Vector2(4, -60)
	p.initial_velocity_min = 26.0
	p.initial_velocity_max = 46.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = Color(0.92, 0.94, 0.97, 0.5)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.8))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	return p

## Cột khói ống xưởng (hậu cảnh) — chậm, to, trôi theo gió
static func smoke_column(parent: Node, pos: Vector2, tint := Color(0.3, 0.28, 0.36, 0.5)) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = 12
	p.lifetime = 4.5
	p.preprocess = 4.5
	p.position = pos
	p.direction = Vector2(0.25, -1.0)
	p.spread = 10.0
	p.gravity = Vector2(14, -22)
	p.initial_velocity_min = 16.0
	p.initial_velocity_max = 30.0
	p.scale_amount_min = 4.0
	p.scale_amount_max = 9.0
	p.color = tint
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.0))
	ramp.add_point(0.15, Color(1, 1, 1, 1.0))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	parent.add_child(p)
	return p

# ════════ VFX MÁY HỎNG (chết của quái cơ quan) ════════
## Máy không có hồn: nổ bánh răng văng + hơi xì + tia lửa — thay cho soul wisp
static func gear_burst(parent: Node, pos: Vector2, variant := "brass") -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.explosiveness = 1.0
	p.amount = 7
	p.lifetime = 0.95
	p.texture = gear_tex(5, 7, variant)
	p.direction = Vector2(0, -1)
	p.spread = 70.0
	p.gravity = Vector2(0, 980)
	p.initial_velocity_min = 170.0
	p.initial_velocity_max = 330.0
	p.angular_velocity_min = -540.0
	p.angular_velocity_max = 540.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 1.0))
	ramp.add_point(0.75, Color(1, 1, 1, 1.0))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	p.z_index = 21
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	steam_puff(parent, pos, Vector2.UP, 16, 120.0)
	Vfx.sparks(parent, pos, Color(1.0, 0.82, 0.35), 14, 300.0)

# ════════ SILHOUETTE HẬU CẢNH ════════
## Ống khói xưởng (parallax layer) — thân vuốt thon + đai + miệng loe, khói trôi
static func smokestack(parent: Node, pos: Vector2, h: float, w := 44.0, color := Color(0.16, 0.15, 0.22), smoke := true) -> void:
	var root := Node2D.new()
	root.position = pos
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-w * 0.5, 0), Vector2(-w * 0.34, -h), Vector2(w * 0.34, -h), Vector2(w * 0.5, 0)
	])
	body.color = color
	root.add_child(body)
	var cap := Polygon2D.new()   # miệng loe
	cap.polygon = PackedVector2Array([
		Vector2(-w * 0.46, -h), Vector2(-w * 0.46, -h - 9), Vector2(w * 0.46, -h - 9), Vector2(w * 0.46, -h)
	])
	cap.color = color
	root.add_child(cap)
	for k in 3:   # đai tăng cứng
		var band := Polygon2D.new()
		var by := -h * (0.25 + 0.25 * k)
		var bw := lerpf(w * 0.5, w * 0.34, 0.25 + 0.25 * k) + 2.0
		band.polygon = PackedVector2Array([
			Vector2(-bw, by), Vector2(-bw, by - 4), Vector2(bw, by - 4), Vector2(bw, by)
		])
		band.color = color
		root.add_child(band)
	if smoke:
		smoke_column(root, Vector2(0, -h - 10), Color(color.r + 0.1, color.g + 0.1, color.b + 0.12, 0.4))
	parent.add_child(root)

## Máy hút linh mạch (hậu cảnh L8): nồi hơi + bánh răng quay + piston gật gù + khí thải TÍM
static func vein_drill(parent: Node, pos: Vector2, dscale := 1.0) -> void:
	var root := Node2D.new()
	root.position = pos
	root.scale = Vector2(dscale, dscale)
	var sil := Color(0.14, 0.11, 0.2)
	var boiler := Polygon2D.new()   # nồi hơi nằm ngang
	boiler.polygon = PackedVector2Array([
		Vector2(-70, 0), Vector2(-70, -64), Vector2(-56, -78), Vector2(56, -78), Vector2(70, -64), Vector2(70, 0)
	])
	boiler.color = sil
	root.add_child(boiler)
	var tower := Polygon2D.new()    # tháp khoan giữa
	tower.polygon = PackedVector2Array([
		Vector2(-16, -78), Vector2(-10, -150), Vector2(10, -150), Vector2(16, -78)
	])
	tower.color = sil
	root.add_child(tower)
	# bánh răng quay chậm 2 bên (tối màu — silhouette có chi tiết sống)
	var g1 := gear(root, Vector2(-70, -40), 22, 10, 0.06, "iron", 0)
	g1.modulate = Color(0.22, 0.19, 0.3)
	var g2 := gear(root, Vector2(70, -40), 16, 8, -0.09, "iron", 0)
	g2.modulate = Color(0.22, 0.19, 0.3)
	# piston gật gù trên nóc
	var arm := Polygon2D.new()
	arm.polygon = PackedVector2Array([Vector2(-5, 0), Vector2(-5, -34), Vector2(5, -34), Vector2(5, 0)])
	arm.color = sil
	arm.position = Vector2(34, -78)
	root.add_child(arm)
	var tw := arm.create_tween().set_loops()
	tw.tween_property(arm, "position:y", -64.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(arm, "position:y", -78.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# khí thải linh lực TÍM từ đỉnh tháp — "ma khí" chính là thứ này
	smoke_column(root, Vector2(0, -152), Color(0.5, 0.3, 0.62, 0.45))
	parent.add_child(root)

# ════════ HAZARD: ỐNG XẢ HƠI ════════
## Chu kỳ: rò nhẹ → TELEGRAPH 0.7s (đèn đỏ + hiss) → PHỤT 0.9s (sát thương + hất lên).
## phase lệch pha từng ống tạo nhịp platforming.
static func vent(parent: Node, pos: Vector2, phase := 0.0, dmg := 12.0) -> SteamVent:
	var v := SteamVent.new()
	v.position = pos
	v.phase = phase
	v.damage = dmg
	parent.add_child(v)
	return v

class SteamVent extends Node2D:
	const IDLE_T := 2.6
	const TELE_T := 0.7
	const BLAST_T := 0.9
	const PERIOD := IDLE_T + TELE_T + BLAST_T
	const JET_H := 140.0

	var phase := 0.0
	var damage := 12.0
	var _t := 0.0
	var _state := 0   # 0 rò, 1 telegraph, 2 phụt
	var _jet: CPUParticles2D
	var _lamp: Sprite2D
	var _zone: Area2D

	func _ready() -> void:
		z_index = 5   # tầng dấu nguy hiểm (trên nền, dưới nhân vật z10)
		_t = fposmod(phase, PERIOD)
		# họng ống: stub đứng + khoen
		var stub := TextureRect.new()
		stub.texture = Mech.pipe_tex(true)
		stub.size = Vector2(12, 22)
		stub.position = Vector2(-6, -22)
		add_child(stub)
		var jm := TextureRect.new()
		jm.texture = Mech.pipe_joint_tex(true)
		jm.position = Vector2(-8, -24)
		add_child(jm)
		# đèn báo ĐỎ (đỏ = nguy hiểm — luật màu của game)
		_lamp = Sprite2D.new()
		_lamp.texture = Vfx._ensure_light_tex()
		_lamp.scale = Vector2(0.055, 0.055)
		_lamp.position = Vector2(0, -28)
		_lamp.modulate = Color(0.45, 0.08, 0.06, 0.65)
		_lamp.material = Vfx.add_material()
		add_child(_lamp)
		# rò hơi thường trực (dấu hiệu "ống sống")
		var leak := Mech.steam_leak(4)
		leak.position = Vector2(2, -22)
		add_child(leak)
		# cột hơi phụt
		_jet = CPUParticles2D.new()
		_jet.emitting = false
		_jet.amount = 42
		_jet.lifetime = 0.5
		_jet.position = Vector2(0, -22)
		_jet.direction = Vector2(0, -1)
		_jet.spread = 7.0
		_jet.gravity = Vector2(0, -40)
		_jet.initial_velocity_min = 260.0
		_jet.initial_velocity_max = 360.0
		_jet.scale_amount_min = 2.5
		_jet.scale_amount_max = 5.5
		_jet.color = Color(0.95, 0.97, 1.0, 0.85)
		var ramp := Gradient.new()
		ramp.set_color(0, Color(1, 1, 1, 1.0))
		ramp.set_color(1, Color(1, 1, 1, 0.0))
		_jet.color_ramp = ramp
		_jet.z_index = 19
		add_child(_jet)
		# vùng sát thương cột hơi
		_zone = Area2D.new()
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(34, JET_H)
		cs.shape = rect
		cs.position = Vector2(0, -22 - JET_H * 0.5)
		_zone.add_child(cs)
		_zone.monitoring = false
		add_child(_zone)

	func _physics_process(delta: float) -> void:
		_t = fposmod(_t + delta, PERIOD)
		var want := 0
		if _t >= IDLE_T + TELE_T:
			want = 2
		elif _t >= IDLE_T:
			want = 1
		if want != _state:
			_state = want
			match _state:
				1:
					# telegraph: đèn đỏ bừng + xì nhẹ báo trước
					var tw := _lamp.create_tween()
					tw.tween_property(_lamp, "modulate", Color(1.0, 0.22, 0.14, 1.0), TELE_T * 0.5)
					Mech.steam_puff(get_parent(), global_position + Vector2(0, -24), Vector2.UP, 5, 40.0)
					Audio.sfx("steam_hiss", 1.25)
				2:
					_jet.emitting = true
					_zone.monitoring = true
					Audio.sfx("steam_hiss", 0.8)
				0:
					_jet.emitting = false
					_zone.monitoring = false
					_lamp.modulate = Color(0.45, 0.08, 0.06, 0.65)
		if _state == 2:
			for b in _zone.get_overlapping_bodies():
				if b.is_in_group("player") and b.has_method("take_damage"):
					b.velocity.y = -380.0   # hất lên — bị thổi khỏi cột hơi
					b.take_damage(damage, 0)
