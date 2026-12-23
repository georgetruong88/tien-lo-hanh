extends CharacterBody2D
class_name Boss
## Boss: Tiên-sa-ngã (Fallen Sword Immortal).
## AI: nhập cuộc → đuổi theo → chém cận chiến → tuyệt kĩ "Kiếm Vũ" (mưa kiếm) định kì.
## Có thanh máu boss trên đỉnh màn; chết → cue chiến thắng + gọi on_defeated.

signal defeated

const FRAMES := preload("res://assets/frames/boss_fallenimmortal.tres")
const GRAVITY := 1900.0
const SPRITE_SCALE := 0.95
const MAX_HP := 600.0
const ATTACK_WINDUP := 0.35        # telegraph trước khi hitbox bật — giữ nguyên luật cũ
const ATTACK_CONTACT_FRAME := 1.0  # frame chém vòng cung trong clip attack 3 frame

@export var move_speed := 110.0
@export var touch_damage := 16.0

var hp := MAX_HP
var _state := "intro"
var _dir := -1
var _player: Node2D
var _atk_cd := 0.0
var _special_cd := 6.0
var _gap_cd := 0.0          # hồi chiêu lướt áp sát
var _hurt := 0.0
var _dead := false
var _busy := false          # đang trong đòn (không di chuyển)
var _dashing := false       # đang lướt — giữ vận tốc trong lúc _busy

var _spr: AnimatedSprite2D
var _atk_area: Area2D
var _atk_shape: CollisionShape2D
var _bar_fill: ColorRect
var _bar_cl: CanvasLayer

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("boss")
	_build()
	_build_bar()
	_spr.animation_finished.connect(_on_anim_done)
	await get_tree().create_timer(0.2).timeout
	_intro()

func _build() -> void:
	z_index = 10  # nhân vật trên dấu nguy hiểm (seal z5), dưới VFX đòn (z20)
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(70, 140)
	col.shape = rect
	add_child(col)

	_spr = AnimatedSprite2D.new()
	_spr.sprite_frames = FRAMES
	_spr.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_spr.offset = Vector2(0, -8)
	_spr.play("idle")
	_spr.material = Vfx.flash_material()   # flash trắng khi trúng đòn
	add_child(_spr)

	var shadow := Vfx.blob_shadow(2.2)
	shadow.position = Vector2(0, 70)
	add_child(shadow)

	_atk_area = Area2D.new()
	_atk_area.monitoring = false
	_atk_shape = CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(120, 130)
	_atk_shape.shape = ar
	_atk_shape.position = Vector2(80, 0)
	_atk_shape.disabled = true
	_atk_area.add_child(_atk_shape)
	add_child(_atk_area)

	# vùng chạm gây damage
	var touch := Area2D.new()
	var ts := CollisionShape2D.new()
	var tr := RectangleShape2D.new()
	tr.size = Vector2(80, 140)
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
	name_l.text = "Ma Kiếm Tiên — Tiên Sa Ngã"
	name_l.position = Vector2(x, 24)
	name_l.size = Vector2(w, 0)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.add_theme_font_size_override("font_size", 22)
	name_l.add_theme_color_override("font_color", Color(1.0, 0.7, 0.75))
	name_l.add_theme_constant_override("outline_size", 5)
	name_l.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.1))
	_bar_cl.add_child(name_l)
	var back := ColorRect.new()
	back.position = Vector2(x, 54); back.size = Vector2(w, 18)
	back.color = Color(0.1, 0.03, 0.05, 0.9)
	_bar_cl.add_child(back)
	_bar_fill = ColorRect.new()
	_bar_fill.position = Vector2(x, 54); _bar_fill.size = Vector2(w, 18)
	_bar_fill.color = Color(0.8, 0.18, 0.25)
	_bar_cl.add_child(_bar_fill)
	var frame := ColorRect.new()
	frame.position = Vector2(x - 2, 52); frame.size = Vector2(w + 4, 22)
	frame.color = Color(0, 0, 0, 0)
	_bar_cl.add_child(frame)
	_bar_cl.visible = false

func _intro() -> void:
	Audio.cue("cue_boss_intro")
	Audio.play_music("boss")
	Game.flash(Color(0.85, 0.2, 0.3), 0.22, 0.7)   # chớp đỏ thẫm — ma khí trào dâng
	_bar_cl.visible = true
	get_tree().call_group("player", "shake", 0.6)
	await get_tree().create_timer(1.2).timeout
	_state = "chase"

func _physics_process(delta: float) -> void:
	if not is_on_floor():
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
		_spr.flip_h = _dir > 0   # sprite boss gốc quay TRÁI (cả pack vậy — soi frame 12/2026)
		_atk_shape.position.x = 80 * _dir
		var dist := absf(_player.global_position.x - global_position.x)
		if _special_cd <= 0.0:
			_do_special()
		elif dist < 150.0 and _atk_cd <= 0.0:
			_do_attack()
		elif dist > 420.0 and _gap_cd <= 0.0:
			_do_gap_close(dist)
		elif dist > 120.0:
			velocity.x = move_speed * _dir
			if _spr.animation != "run": _spr.play("run")
		else:
			velocity.x = move_toward(velocity.x, 0, 600 * delta)
			if _spr.animation != "idle": _spr.play("idle")
	move_and_slide()

func _do_attack() -> void:
	_busy = true
	_atk_cd = 1.6
	_spr.play("attack")
	# kéo clip để frame chém vòng cung rơi đúng lúc hitbox bật + VFX (telegraph không đổi)
	_spr.speed_scale = (ATTACK_CONTACT_FRAME / _spr.sprite_frames.get_animation_speed("attack")) \
		/ ATTACK_WINDUP
	await get_tree().create_timer(ATTACK_WINDUP).timeout
	if _dead: return
	_atk_shape.disabled = false
	_atk_area.monitoring = true
	get_tree().call_group("player", "shake", 0.25)
	Vfx.spawn(get_parent(), "xf_moon_arc", global_position + Vector2(80 * _dir, -10),
		{"color": Color(0.8, 0.4, 1.0), "scale": 0.8, "fps": 28, "anchor": "forward", "flip": _dir < 0, "add": false})
	await get_tree().create_timer(0.08).timeout
	if not _dead:
		for b in _atk_area.get_overlapping_bodies():
			if b.is_in_group("player") and b.has_method("take_damage"):
				b.take_damage(22.0, _dir)
	_atk_shape.disabled = true
	_atk_area.monitoring = false
	await get_tree().create_timer(0.25).timeout
	_spr.speed_scale = 1.0
	_busy = false

## Lướt áp sát khi bị kite xa: thu mình báo trước 0.22s rồi phóng tới, dừng cách MC ~140px
func _do_gap_close(dist: float) -> void:
	_busy = true
	_gap_cd = 4.0
	velocity.x = 0.0
	# telegraph: thu mình
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_spr.scale = Vector2(SPRITE_SCALE * 1.15, SPRITE_SCALE * 0.85)
	tw.tween_property(_spr, "scale", Vector2(SPRITE_SCALE, SPRITE_SCALE), 0.2)
	await get_tree().create_timer(0.22).timeout
	if _dead or not is_inside_tree():
		return
	Audio.sfx("slash", 0.7)
	Vfx.spawn(get_parent(), "xf_gale_vortex", global_position, {"color": Color(0.8, 0.4, 1.0), "scale": 0.55, "fps": 30})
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

func _do_special() -> void:
	_busy = true
	_special_cd = 7.0
	_spr.speed_scale = 1.0
	_spr.play("special")
	get_tree().call_group("player", "shake", 0.4)
	await get_tree().create_timer(0.5).timeout
	if _dead: return
	# Kiếm Vũ: 4 đòn giáng xuống quanh người chơi
	var px := _player.global_position.x if _player else global_position.x
	for i in 4:
		var sx := px + (i - 1.5) * 150.0
		_ground_strike(sx)
		await get_tree().create_timer(0.25).timeout
		if _dead: return
	await get_tree().create_timer(0.4).timeout
	_busy = false

func _ground_strike(x: float) -> void:
	# ấn đặt trên mặt đất NGƯỜI CHƠI đứng — trước lấy y của boss nên khác tầng là ấn lơ lửng
	var gy := global_position.y + 60.0
	if _player and is_instance_valid(_player):
		gy = _player.global_position.y + 36.0
	# cảnh báo (trận ấn đỏ) — dưới nhân vật (z10), trên dư ảnh/bụi
	Vfx.spawn(get_parent(), "xf_array_seal", Vector2(x, gy), {"color": Color(1.0, 0.4, 0.4), "scale": 0.5, "fps": 18, "anchor": "bottom", "z": 5, "add": false})
	await get_tree().create_timer(0.55).timeout
	if _dead or not is_inside_tree():
		return
	Vfx.spawn(get_parent(), "xf_sword_rain", Vector2(x, gy), {"color": Color(0.9, 0.6, 1.0), "scale": 0.7, "fps": 26, "anchor": "bottom"})
	Audio.sfx("qi_blast")
	# trúng đòn chỉ khi đứng trong vùng ấn CẢ x lẫn y — hình vẽ ở đâu, luật tính ở đó
	if _player and is_instance_valid(_player) and absf(_player.global_position.x - x) < 70.0 \
			and absf(_player.global_position.y + 36.0 - gy) < 90.0 and _player.has_method("take_damage"):
		_player.take_damage(20.0)

func _on_touch(b: Node) -> void:
	if _dead or _dashing: return   # lướt là tái định vị, không phải đòn — không cấn thân
	if b.is_in_group("player") and b.has_method("take_damage"):
		b.take_damage(touch_damage, _dir)

func take_damage(amount: float, from_dir: int = 0) -> void:
	if _dead: return
	hp -= amount
	_hurt = 0.1
	_bar_fill.size.x = 720.0 * clampf(hp / MAX_HP, 0.0, 1.0)
	Audio.sfx("hit")
	Vfx.spawn(get_parent(), "xf_ink_splash", global_position + Vector2(randf_range(-20,20), -40),
		{"color": Color(0.9, 0.6, 1.0), "scale": 0.5, "fps": 30})
	Vfx.sparks(get_parent(), global_position + Vector2(0, -40), Color(0.92, 0.65, 1.0), 12)
	if hp <= 0.0:
		_die()

func _die() -> void:
	_dead = true
	_state = "dead"
	velocity = Vector2.ZERO
	Audio.cue("cue_victory")
	get_tree().call_group("player", "shake", 0.8)
	Game.hitstop(0.12)
	if _spr.sprite_frames.has_animation("death"):
		_spr.speed_scale = 1.0
		_spr.play("death")
	for i in 6:
		Vfx.spawn(get_parent(), "xf_soul_wisp", global_position + Vector2(randf_range(-40,40), randf_range(-60,0)),
			{"color": Color(0.8, 0.9, 1.0), "scale": 0.6, "fps": 20})
	var tw := create_tween()
	tw.tween_interval(1.4)
	tw.tween_property(_spr, "modulate:a", 0.0, 1.0)
	tw.tween_callback(func (): defeated.emit())

func _nearest_player() -> Node2D:
	var a := get_tree().get_nodes_in_group("player")
	return a[0] if a.size() > 0 else null

func _on_anim_done() -> void:
	pass
