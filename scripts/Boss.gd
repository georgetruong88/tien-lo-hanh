extends CharacterBody2D
class_name Boss
## BOSS tổng quát (12/2026): cấu hình được frames/chỉ số/tuyệt kĩ — mỗi màn một boss riêng.
## AI: nhập cuộc → đuổi → chém cận chiến → tuyệt kĩ định kì → PHASE 2 cuồng nộ dưới 50% máu.
## Tuyệt kĩ: seal_rain (mưa kiếm ấn đỏ) / summon (triệu hồi) / orb_volley (loạt cầu khí)
## / shockwave (dậm đất sóng chấn 2 phía) / dive (bổ nhào — boss bay).

signal defeated

const GRAVITY := 1900.0
const ATTACK_WINDUP := 0.35        # telegraph trước khi hitbox bật — giữ nguyên luật cũ
const ATTACK_CONTACT_FRAME := 1.0

@export var frames_path := "res://assets/frames/boss_fallenimmortal.tres"
@export var boss_name := "Ma Kiếm Tiên — Tiên Sa Ngã"
@export var sprite_scale := 0.95
@export var col_size := Vector2(70, 140)
@export var max_hp := 800.0
@export var attack_damage := 22.0
@export var touch_damage := 16.0
@export var move_speed := 110.0
@export var atk_range := 150.0
@export var special := "seal_rain"      # seal_rain / summon / orb_volley / shockwave / dive
@export var hover := false              # boss bay: không trọng lực, lượn quanh đầu MC
@export var tint := Color(1, 1, 1)
@export var mechanical := false         # boss cơ quan: tia lửa + nổ bánh răng
@export var drop_artifact := ""
@export var summon_cfg: Array = []      # cấu hình quái triệu hồi (special "summon")
@export var bar_color := Color(0.8, 0.18, 0.25)
@export var arc_color := Color(0.8, 0.4, 1.0)

var hp := 800.0
var _state := "intro"
var _dir := -1
var _player: Node2D
var _atk_cd := 0.0
var _special_cd := 6.0
var _gap_cd := 0.0
var _hurt := 0.0
var _dead := false
var _busy := false
var _dashing := false
var _enraged := false      # PHASE 2: dưới 50% máu — nhanh hơn, dồn dập hơn
var _cds := 1.0            # hệ số hồi chiêu (cuồng nộ giảm còn 0.7)
var _hover_t := 0.0

var _spr: AnimatedSprite2D
var _atk_area: Area2D
var _atk_shape: CollisionShape2D
var _bar_fill: ColorRect
var _bar_cl: CanvasLayer

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("boss")
	hp = max_hp
	_build()
	_build_bar()
	_spr.animation_finished.connect(_on_anim_done)
	await get_tree().create_timer(0.2).timeout
	_intro()

func _build() -> void:
	z_index = 10
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = col_size
	col.shape = rect
	add_child(col)

	_spr = AnimatedSprite2D.new()
	_spr.sprite_frames = load(frames_path)
	_spr.scale = Vector2(sprite_scale, sprite_scale)
	_spr.offset = Vector2(0, -8)
	if _spr.sprite_frames.has_animation("idle"):
		_spr.play("idle")
	_spr.material = Vfx.flash_material()
	_spr.modulate = tint
	add_child(_spr)

	var shadow := Vfx.blob_shadow(col_size.x / 32.0)
	shadow.position = Vector2(0, col_size.y / 2.0)
	add_child(shadow)

	if mechanical:
		var leak := Mech.steam_leak(8, Vector2(0.4, -1.0))
		leak.position = Vector2(-col_size.x * 0.2, -col_size.y * 0.3)
		add_child(leak)

	_atk_area = Area2D.new()
	_atk_area.monitoring = false
	_atk_shape = CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(120, col_size.y)
	_atk_shape.shape = ar
	_atk_shape.position = Vector2(col_size.x * 0.5 + 45, 0)
	_atk_shape.disabled = true
	_atk_area.add_child(_atk_shape)
	add_child(_atk_area)

	var touch := Area2D.new()
	var ts := CollisionShape2D.new()
	var tr := RectangleShape2D.new()
	tr.size = col_size + Vector2(10, 0)
	ts.shape = tr
	touch.add_child(ts)
	add_child(touch)
	touch.body_entered.connect(_on_touch)

func _build_bar() -> void:
	_bar_cl = CanvasLayer.new()
	_bar_cl.layer = 15
	add_child(_bar_cl)
	var w := 720.0
	var x := (1280.0 - w) / 2.0
	var name_l := Label.new()
	name_l.text = boss_name
	name_l.position = Vector2(x, 24)
	name_l.size = Vector2(w, 0)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.add_theme_font_size_override("font_size", 22)
	name_l.add_theme_color_override("font_color", Color(1.0, 0.7, 0.75))
	name_l.add_theme_constant_override("outline_size", 5)
	name_l.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.1))
	_bar_cl.add_child(name_l)
	var back := ColorRect.new()
	back.position = Vector2(x, 54)
	back.size = Vector2(w, 18)
	back.color = Color(0.1, 0.03, 0.05, 0.9)
	_bar_cl.add_child(back)
	_bar_fill = ColorRect.new()
	_bar_fill.position = Vector2(x, 54)
	_bar_fill.size = Vector2(w, 18)
	_bar_fill.color = bar_color
	_bar_cl.add_child(_bar_fill)
	_bar_cl.visible = false

func _intro() -> void:
	Audio.cue("cue_boss_intro")
	Audio.play_music("boss")
	Game.flash(Color(0.85, 0.2, 0.3), 0.22, 0.7)
	_bar_cl.visible = true
	get_tree().call_group("player", "shake", 0.6)
	await get_tree().create_timer(1.2).timeout
	_state = "chase"

func _physics_process(delta: float) -> void:
	if hover and not _dead:
		# boss bay: lượn quanh tầm đầu MC, 2 sine lệch chu kỳ
		_hover_t += delta
		var ty := global_position.y
		if _player and is_instance_valid(_player):
			ty = _player.global_position.y - 120.0 + sin(_hover_t * 1.7) * 30.0
		if not _busy:
			velocity.y = (ty - global_position.y) * 3.0
	elif not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	_atk_cd = maxf(0.0, _atk_cd - delta)
	_special_cd = maxf(0.0, _special_cd - delta)
	_gap_cd = maxf(0.0, _gap_cd - delta)
	if _hurt > 0.0:
		_hurt = maxf(0.0, _hurt - delta)
		_spr.material.set_shader_parameter("flash", clampf(_hurt / 0.1, 0.0, 1.0) * 0.8)

	if _dead or _state == "intro" or _busy:
		if not _dashing:
			velocity.x = move_toward(velocity.x, 0, 600 * delta)
		move_and_slide()
		return

	_player = _nearest_player()
	if _player:
		_dir = -1 if _player.global_position.x < global_position.x else 1
		_spr.flip_h = _dir > 0   # sprite boss gốc quay TRÁI (cả pack — soi frame 12/2026)
		_atk_shape.position.x = (col_size.x * 0.5 + 45) * _dir
		var dist := absf(_player.global_position.x - global_position.x)
		if _special_cd <= 0.0:
			_do_special()
		elif dist < atk_range and _atk_cd <= 0.0:
			_do_attack()
		elif dist > 420.0 and _gap_cd <= 0.0 and not hover:
			_do_gap_close(dist)
		elif dist > atk_range * 0.8:
			velocity.x = move_speed * _dir
			if _spr.sprite_frames.has_animation("run") and _spr.animation != "run":
				_spr.play("run")
		else:
			velocity.x = move_toward(velocity.x, 0, 600 * delta)
			if _spr.sprite_frames.has_animation("idle") and _spr.animation != "idle":
				_spr.play("idle")
	move_and_slide()

func _do_attack() -> void:
	_busy = true
	_atk_cd = 1.6 * _cds
	if _spr.sprite_frames.has_animation("attack"):
		_spr.play("attack")
		_spr.speed_scale = (ATTACK_CONTACT_FRAME / _spr.sprite_frames.get_animation_speed("attack")) \
			/ ATTACK_WINDUP
	await get_tree().create_timer(ATTACK_WINDUP).timeout
	if _dead:
		return
	_atk_shape.disabled = false
	_atk_area.monitoring = true
	get_tree().call_group("player", "shake", 0.25)
	Vfx.spawn(get_parent(), "xf_moon_arc", global_position + Vector2((col_size.x * 0.5 + 45) * _dir, -10),
		{"color": arc_color, "scale": 0.8, "fps": 28, "anchor": "forward", "flip": _dir < 0, "add": false})
	await get_tree().create_timer(0.08).timeout
	if not _dead:
		for b in _atk_area.get_overlapping_bodies():
			if b.is_in_group("player") and b.has_method("take_damage"):
				b.take_damage(attack_damage, _dir)
	_atk_shape.disabled = true
	_atk_area.monitoring = false
	await get_tree().create_timer(0.25 * _cds).timeout
	_spr.speed_scale = 1.0
	_busy = false

## Lướt áp sát khi bị kite xa (boss đi đất)
func _do_gap_close(dist: float) -> void:
	_busy = true
	_gap_cd = 4.0 * _cds
	velocity.x = 0.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_spr.scale = Vector2(sprite_scale * 1.15, sprite_scale * 0.85)
	tw.tween_property(_spr, "scale", Vector2(sprite_scale, sprite_scale), 0.2)
	await get_tree().create_timer(0.22).timeout
	if _dead or not is_inside_tree():
		return
	Audio.sfx("slash", 0.7)
	Vfx.spawn(get_parent(), "xf_gale_vortex", global_position, {"color": arc_color, "scale": 0.55, "fps": 30})
	_dashing = true
	var travel := maxf(0.0, dist - 140.0)
	var dash_time := clampf(travel / 620.0, 0.15, 0.6)
	velocity.x = (travel / dash_time) * _dir
	await get_tree().create_timer(dash_time).timeout
	_dashing = false
	if _dead or not is_inside_tree():
		return
	velocity.x *= 0.2
	_busy = false

# ════════ TUYỆT KĨ ════════
func _do_special() -> void:
	_busy = true
	_special_cd = 7.0 * _cds
	if _spr.sprite_frames.has_animation("special"):
		_spr.speed_scale = 1.0
		_spr.play("special")
	get_tree().call_group("player", "shake", 0.4)
	match special:
		"summon":
			await _sp_summon()
		"orb_volley":
			await _sp_orb_volley()
		"shockwave":
			await _sp_shockwave()
		"dive":
			await _sp_dive()
		_:
			await _sp_seal_rain()
	if not _dead:
		_busy = false

## Mưa kiếm ấn đỏ (Ma Kiếm Tiên / Kiếm Linh Vương)
func _sp_seal_rain() -> void:
	await get_tree().create_timer(0.5).timeout
	if _dead:
		return
	var px := _player.global_position.x if _player else global_position.x
	for i in 4:
		_ground_strike(px + (i - 1.5) * 150.0)
		await get_tree().create_timer(0.25).timeout
		if _dead:
			return
	await get_tree().create_timer(0.4).timeout

## Triệu hồi thuộc hạ (Sói Vương / Thiết Vệ)
func _sp_summon() -> void:
	await get_tree().create_timer(0.45).timeout
	if _dead or summon_cfg.is_empty():
		return
	for i in mini(2, summon_cfg.size() if summon_cfg.size() >= 2 else 2):
		var cfg: Dictionary = summon_cfg[i % summon_cfg.size()]
		var e := Enemy.new()
		for k in cfg.keys():
			e.set(k, cfg[k])
		e.position = global_position + Vector2((i * 2 - 1) * 130.0, -20.0)
		get_parent().add_child(e)
		Vfx.spawn(get_parent(), "xf_soul_wisp", e.position, {"color": arc_color, "scale": 0.5, "fps": 28})
	Audio.sfx("qi_blast", 0.7)
	await get_tree().create_timer(0.4).timeout

## Loạt cầu khí toé về phía MC (Quỷ Ảnh / Hồ Tiên)
func _sp_orb_volley() -> void:
	await get_tree().create_timer(0.4).timeout
	if _dead:
		return
	var base := Vector2(_dir, 0)
	if _player and is_instance_valid(_player):
		base = (_player.global_position - global_position).normalized()
	for i in 6:
		if _dead:
			return
		var ang := (i - 2.5) * 0.17
		_shoot_orb(base.rotated(ang), 300.0)
		await get_tree().create_timer(0.08).timeout
	await get_tree().create_timer(0.4).timeout

## Dậm đất — 2 sóng chấn chạy dọc mặt đất ra 2 phía (Cương Thi Vương / Thiết Cự Linh)
func _sp_shockwave() -> void:
	velocity.y = -420.0
	await get_tree().create_timer(0.42).timeout
	if _dead:
		return
	get_tree().call_group("player", "shake", 0.55)
	Game.hitstop(0.05)
	Audio.sfx("land", 0.7)
	Vfx.spawn(get_parent(), "xf_gale_vortex", global_position + Vector2(0, col_size.y * 0.4),
		{"color": arc_color, "scale": 0.8, "fps": 32})
	var gy := global_position.y + col_size.y * 0.5 - 16.0
	_shoot_orb_at(Vector2(1, 0), 420.0, Vector2(global_position.x + 40, gy), true)
	_shoot_orb_at(Vector2(-1, 0), 420.0, Vector2(global_position.x - 40, gy), true)
	await get_tree().create_timer(0.4).timeout

## Bổ nhào xuyên qua MC (boss bay: Yêu Điểu Vương / Giao Long)
func _sp_dive() -> void:
	if not _player or not is_instance_valid(_player):
		await get_tree().create_timer(0.3).timeout
		return
	# telegraph: vút lên + nhấp nháy
	var tw := create_tween()
	tw.tween_property(self, "global_position:y", global_position.y - 90.0, 0.35)
	_spr.modulate = tint * Color(1.4, 1.2, 1.2)
	await get_tree().create_timer(0.4).timeout
	_spr.modulate = tint
	if _dead or not is_inside_tree() or not _player or not is_instance_valid(_player):
		return
	Audio.sfx("slash", 0.6)
	var target := _player.global_position + Vector2(signf(_player.global_position.x - global_position.x) * 160.0, 20.0)
	var dirv := (target - global_position).normalized()
	velocity = dirv * 920.0
	_spr.rotation = 0.3 * signf(dirv.x)
	await get_tree().create_timer(0.5).timeout
	_spr.rotation = 0.0
	velocity = velocity * 0.15
	await get_tree().create_timer(0.3).timeout

## Cầu khí: đạn của boss — chạm MC là nổ
func _shoot_orb(dirv: Vector2, speed: float) -> void:
	_shoot_orb_at(dirv, speed, global_position + Vector2(0, -col_size.y * 0.25), false)

func _shoot_orb_at(dirv: Vector2, speed: float, from: Vector2, grounded: bool) -> void:
	var orb := BossOrb.new()
	orb.dirv = dirv
	orb.speed = speed
	orb.color = arc_color
	orb.grounded = grounded
	orb.global_position = from
	get_parent().add_child(orb)

class BossOrb extends Area2D:
	var dirv := Vector2.RIGHT
	var speed := 300.0
	var color := Color(0.8, 0.4, 1.0)
	var grounded := false   # sóng chấn bám mặt đất
	var _life := 2.2

	func _ready() -> void:
		var cs := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 14.0
		cs.shape = sh
		add_child(cs)
		var s := Sprite2D.new()
		s.texture = Vfx._ensure_light_tex()
		s.scale = Vector2(0.16, 0.16) if not grounded else Vector2(0.22, 0.1)
		s.modulate = Color(color.r, color.g, color.b, 0.9)
		s.material = Vfx.add_material()
		add_child(s)
		add_child(Vfx.point_light(color, 0.4, 1.0))
		body_entered.connect(func (b: Node) -> void:
			if b.is_in_group("player") and b.has_method("take_damage"):
				b.take_damage(16.0, signi(int(dirv.x)))
				queue_free())

	func _physics_process(delta: float) -> void:
		global_position += dirv * speed * delta
		_life -= delta
		if _life <= 0.0:
			queue_free()

func _ground_strike(x: float) -> void:
	var gy := global_position.y + 60.0
	if _player and is_instance_valid(_player):
		gy = _player.global_position.y + 36.0
	Vfx.spawn(get_parent(), "xf_array_seal", Vector2(x, gy), {"color": Color(1.0, 0.4, 0.4), "scale": 0.5, "fps": 18, "anchor": "bottom", "z": 5, "add": false})
	await get_tree().create_timer(0.55).timeout
	if _dead or not is_inside_tree():
		return
	Vfx.spawn(get_parent(), "xf_sword_rain", Vector2(x, gy), {"color": Color(0.9, 0.6, 1.0), "scale": 0.7, "fps": 26, "anchor": "bottom"})
	Audio.sfx("qi_blast")
	if _player and is_instance_valid(_player) and absf(_player.global_position.x - x) < 70.0 \
			and absf(_player.global_position.y + 36.0 - gy) < 90.0 and _player.has_method("take_damage"):
		_player.take_damage(20.0)

func _on_touch(b: Node) -> void:
	if _dead or _dashing:
		return
	if b.is_in_group("player") and b.has_method("take_damage"):
		b.take_damage(touch_damage, _dir)

func take_damage(amount: float, from_dir: int = 0) -> void:
	if _dead:
		return
	hp -= amount
	_hurt = 0.1
	_bar_fill.size.x = 720.0 * clampf(hp / max_hp, 0.0, 1.0)
	Audio.sfx("clank" if mechanical else "hit")
	if mechanical:
		Vfx.sparks(get_parent(), global_position + Vector2(0, -40), Color(1.0, 0.8, 0.3), 14, 300.0)
		Mech.steam_puff(get_parent(), global_position + Vector2(0, -44), Vector2.UP, 4, 50.0)
	else:
		Vfx.spawn(get_parent(), "xf_ink_splash", global_position + Vector2(randf_range(-20, 20), -40),
			{"color": Color(0.9, 0.6, 1.0), "scale": 0.5, "fps": 30})
		Vfx.sparks(get_parent(), global_position + Vector2(0, -40), Color(0.92, 0.65, 1.0), 12)
	# PHASE 2 — CUỒNG NỘ: dưới 50% máu, nhanh và dồn dập hơn (extreme)
	if not _enraged and hp <= max_hp * 0.5 and hp > 0.0:
		_enraged = true
		_cds = 0.7
		move_speed *= 1.35
		_spr.modulate = tint * Color(1.25, 0.85, 0.85)
		Game.flash(Color(0.9, 0.25, 0.3), 0.25, 0.6)
		Audio.cue("cue_boss_intro")
		get_tree().call_group("player", "shake", 0.5)
		Vfx.glints(get_parent(), global_position + Vector2(0, -50), Color(1.0, 0.4, 0.4), 18, 260.0)
	if hp <= 0.0:
		_die()

func _die() -> void:
	_dead = true
	_state = "dead"
	velocity = Vector2.ZERO
	# TẮT khối va chạm ngay — xác boss vô hình từng chặn MC kẹt trong đấu trường
	for c in get_children():
		if c is CollisionShape2D:
			c.set_deferred("disabled", true)
		elif c is Area2D:
			c.set_deferred("monitoring", false)
	Audio.cue("cue_victory")
	get_tree().call_group("player", "shake", 0.8)
	Game.hitstop(0.12)
	Game.grant_key_skill()   # hạ boss lĩnh ngộ thêm một bí kíp phím
	if drop_artifact != "" and not Game.has_artifact(drop_artifact):
		var p := Pickup.new()
		p.kind = Pickup.Kind.PHAP_BAO
		p.artifact_id = drop_artifact
		p.position = global_position + Vector2(0, -30)
		get_parent().add_child.call_deferred(p)
	if _spr.sprite_frames.has_animation("death"):
		_spr.speed_scale = 1.0
		_spr.play("death")
	if mechanical:
		Mech.gear_burst(get_parent(), global_position + Vector2(0, -30))
		Audio.sfx("gear_break")
	for i in 6:
		Vfx.spawn(get_parent(), "xf_soul_wisp", global_position + Vector2(randf_range(-40, 40), randf_range(-60, 0)),
			{"color": Color(0.8, 0.9, 1.0), "scale": 0.6, "fps": 20})
	var tw := create_tween()
	tw.tween_interval(1.4)
	tw.tween_property(_spr, "modulate:a", 0.0, 1.0)
	tw.tween_callback(func () -> void:
		_bar_cl.visible = false
		defeated.emit()
		queue_free())   # dọn xác — node boss không ở lại chắn đường

func _nearest_player() -> Node2D:
	var a := get_tree().get_nodes_in_group("player")
	return a[0] if a.size() > 0 else null

func _on_anim_done() -> void:
	pass
