extends CharacterBody2D
class_name Enemy
## Yêu thú / tà tu — pixel-art animation (idle/run/attack/hurt/death).
## Tuần tra qua lại, chạm gây sát thương; trúng đòn mất máu; chết rơi linh khí + linh thạch.

@export var frames_path: String = "res://assets/frames/mob_wolf.tres"
@export var sprite_scale: float = 0.8
@export var col_size: Vector2 = Vector2(56, 46)
@export var sprite_offset: Vector2 = Vector2(0, 0)

@export var max_health := 50.0
@export var patrol_range := 160.0
@export var move_speed := 90.0
@export var touch_damage := 12.0
@export var cult_reward := 25.0
@export var stone_reward := 3
@export var detect_range := 300.0
@export var attack_range := 76.0
@export var attack_damage := 12.0
@export var chase_mult := 1.3
@export var flies := false          # yêu điểu: không trọng lực, bay lượn sóng sin
@export var tint := Color(1, 1, 1)  # elite nhuộm màu
@export var mechanical := false     # quái CƠ QUAN (arc steampunk): tia lửa + clank khi trúng,
                                    # chết nổ bánh răng (máy không có hồn), thân xì hơi
@export var face_right := false    # CẢ pack mob/boss vẽ gốc quay TRÁI (soi từng frame 12/2026)
                                    # — chỉ bật cờ này nếu sau này có sprite ngoài pack quay phải
@export var drop_artifact := ""     # chết rơi pháp bảo (id trong Game.ARTIFACTS) — mini-boss

const GRAVITY := 1900.0
const ATTACK_WINDUP := 0.3       # telegraph trước khi hitbox bật — giữ nguyên luật cũ
const ATTACK_CONTACT_FRAME := 1.0  # frame vồ/cắn trong clip attack 3 frame

var health := 50.0
var _seen := false   # đã phát hiện MC lần đầu chưa — giật mình "!" một lần
var _dir := 1
var _origin_x := 0.0
var _origin_y := 0.0
var _hurt := 0.0
var _dead := false
var _busy := false
var _atk_cd := 0.0
var _spr: AnimatedSprite2D
var _atk_area: Area2D
var _atk_shape: CollisionShape2D

func _ready() -> void:
	add_to_group("enemy")
	health = max_health
	_origin_x = global_position.x
	_origin_y = global_position.y
	_build()

func _build() -> void:
	z_index = 10  # nhân vật trên dấu nguy hiểm (seal z5), dưới VFX đòn (z20)
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = col_size
	col.shape = rect
	add_child(col)

	_spr = AnimatedSprite2D.new()
	_spr.sprite_frames = load(frames_path)
	_spr.scale = Vector2(sprite_scale, sprite_scale)
	_spr.offset = sprite_offset
	if _spr.sprite_frames.has_animation("run"):
		_spr.play("run")
	else:
		_spr.play("idle")
	_spr.animation_finished.connect(_on_anim_finished)
	_spr.material = Vfx.flash_material()   # flash trắng khi trúng đòn
	_spr.modulate = tint
	add_child(_spr)

	if not flies:
		var shadow := Vfx.blob_shadow(col_size.x / 34.0)
		shadow.position = Vector2(0, col_size.y / 2.0)
		add_child(shadow)

	if mechanical:
		# rò hơi từ khớp thân — dấu hiệu "máy đang chạy" (rõ, để nhận ra quái cơ quan từ xa)
		var leak := Mech.steam_leak(7, Vector2(0.5, -1.0))
		leak.initial_velocity_min = 40.0
		leak.initial_velocity_max = 70.0
		leak.scale_amount_max = 4.0
		leak.position = Vector2(-col_size.x * 0.2, -col_size.y * 0.3)
		add_child(leak)

	# Vùng chạm gây damage cho người chơi
	var hit := Area2D.new()
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = col_size + Vector2(8, 8)
	hs.shape = hr
	hit.add_child(hs)
	add_child(hit)
	hit.body_entered.connect(_on_touch)

	# vùng đòn đánh (bật trong lúc tấn công)
	_atk_area = Area2D.new()
	_atk_area.monitoring = false
	_atk_shape = CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(70, col_size.y)
	_atk_shape.shape = ar
	_atk_shape.position = Vector2(50, 0)
	_atk_shape.disabled = true
	_atk_area.add_child(_atk_shape)
	add_child(_atk_area)

func _physics_process(delta: float) -> void:
	if _dead:
		if not is_on_floor():
			velocity.y += GRAVITY * delta   # chết thì rơi, kể cả yêu điểu
		velocity.x = move_toward(velocity.x, 0, 400 * delta)
		move_and_slide()
		return

	if flies:
		# bay lượn quanh cao độ gốc — 2 sine lệch chu kỳ cho mềm
		var t := Time.get_ticks_msec() / 1000.0
		var hover := _origin_y + sin(t * 1.3 + _origin_x) * 26.0 + sin(t * 2.9 + _origin_x * 2.0) * 8.0
		velocity.y = (hover - global_position.y) * 4.0
	elif not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	_atk_cd = maxf(0.0, _atk_cd - delta)
	if _hurt > 0.0:
		_hurt = maxf(0.0, _hurt - delta)
		_spr.material.set_shader_parameter("flash", clampf(_hurt / 0.15, 0.0, 1.0) * 0.85)

	if _busy:
		velocity.x = move_toward(velocity.x, 0, 800 * delta)
		move_and_slide()
		return

	var player := _nearest_player()
	var aggro := false
	if player and is_instance_valid(player):
		var dx: float = player.global_position.x - global_position.x
		var dy: float = absf(player.global_position.y - global_position.y)
		if absf(dx) < detect_range and dy < 120.0:
			aggro = true
			_dir = -1 if dx < 0 else 1
			if not _seen:
				# GIẬT MÌNH phát hiện MC: nhảy dựng + "!" + nhún — phản ứng thấy ngay
				_seen = true
				if not flies and is_on_floor():
					velocity.y = -240.0
				_exclaim()
				_spr.scale = Vector2(sprite_scale * 0.85, sprite_scale * 1.18)
				var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(_spr, "scale", Vector2(sprite_scale, sprite_scale), 0.25)
			if absf(dx) < attack_range and _atk_cd <= 0.0:
				_attack()
			elif absf(dx) < attack_range * 0.8:
				# giữ thế trong tầm đánh chờ cooldown — đứng nhìn MC thay vì ủi tiếp
				velocity.x = move_toward(velocity.x, 0.0, 1400 * delta)
			else:
				velocity.x = move_speed * chase_mult * _dir

	if not aggro:
		# tuần tra quanh điểm gốc
		if global_position.x > _origin_x + patrol_range:
			_dir = -1
		elif global_position.x < _origin_x - patrol_range:
			_dir = 1
		velocity.x = move_speed * _dir

	_spr.flip_h = (_dir > 0) != face_right
	_atk_shape.position.x = 50 * _dir
	if not _busy:
		# đứng yên (giữ thế) → idle; di chuyển → run với nhịp chân theo tốc độ thật
		var moving := absf(velocity.x) > 10.0
		var want := "run" if moving else "idle"
		if not _spr.sprite_frames.has_animation(want):
			want = "run" if _spr.sprite_frames.has_animation("run") else _spr.animation
		if _spr.animation != want:
			_spr.play(want)
		_spr.speed_scale = clampf(absf(velocity.x) / move_speed, 0.6, 1.6) if moving else 1.0
	move_and_slide()

func _attack() -> void:
	if not _spr.sprite_frames.has_animation("attack"):
		return
	_busy = true
	_atk_cd = 1.4
	velocity.x = 0
	# lấy đà (anticipation): ngả người ra sau trong telegraph rồi CHỒM tới đúng lúc ra đòn
	var lw := create_tween()
	lw.tween_property(_spr, "offset:x", sprite_offset.x - 7.0 * _dir, ATTACK_WINDUP * 0.8).set_trans(Tween.TRANS_SINE)
	lw.tween_property(_spr, "offset:x", sprite_offset.x + 5.0 * _dir, 0.08)
	lw.tween_property(_spr, "offset:x", sprite_offset.x, 0.25)
	_spr.play("attack")
	# kéo clip chậm lại để frame vồ trúng rơi đúng lúc hitbox bật (telegraph không đổi)
	_spr.speed_scale = (ATTACK_CONTACT_FRAME / _spr.sprite_frames.get_animation_speed("attack")) \
		/ ATTACK_WINDUP
	await get_tree().create_timer(ATTACK_WINDUP).timeout
	if _dead or not is_inside_tree():
		return
	_atk_shape.disabled = false
	_atk_area.monitoring = true
	# cần 2 physics frame: bật shape từ timer (idle) thì frame đầu overlap chưa sync
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not _dead:
		for b in _atk_area.get_overlapping_bodies():
			if b.is_in_group("player") and b.has_method("take_damage"):
				b.take_damage(attack_damage, _dir)
	_atk_shape.disabled = true
	_atk_area.monitoring = false
	await get_tree().create_timer(0.3).timeout
	if is_inside_tree():
		_busy = false

## Dấu "!" vàng bật lên trên đầu khi phát hiện MC
func _exclaim() -> void:
	var l := Label.new()
	l.text = "!"
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.05))
	l.position = Vector2(-6, -col_size.y - 36)
	l.z_index = 40
	add_child(l)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 18.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.45).set_delay(0.15)
	tw.chain().tween_callback(l.queue_free)

func _nearest_player() -> Node2D:
	var a := get_tree().get_nodes_in_group("player")
	return a[0] if a.size() > 0 else null

func _on_anim_finished() -> void:
	if _dead and _spr.animation == "death":
		_dissolve()

func _on_touch(b: Node) -> void:
	if _dead:
		return
	if b.is_in_group("player") and b.has_method("take_damage"):
		b.take_damage(touch_damage, _dir)

func take_damage(amount: float, from_dir: int = 0) -> void:
	if _dead:
		return
	health -= amount
	_hurt = 0.15
	# nhún bẹp theo đòn (squash) — trúng đòn có "thịt"
	_spr.scale = Vector2(sprite_scale * 1.16, sprite_scale * 0.84)
	var tp := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tp.tween_property(_spr, "scale", Vector2(sprite_scale, sprite_scale), 0.2)
	velocity.x = 160.0 * (from_dir if from_dir != 0 else -_dir)
	Audio.sfx("clank" if mechanical else "hit")
	_popup_damage(amount)
	# tia sáng va chạm + tia lửa bắn toé (máy: tia lửa rèn đậm hơn + xì hơi, không mực)
	if mechanical:
		Vfx.sparks(get_parent(), global_position + Vector2(0, -16), Color(1.0, 0.8, 0.3), 14, 300.0)
		Mech.steam_puff(get_parent(), global_position + Vector2(0, -20), Vector2.UP, 4, 50.0)
	else:
		Vfx.spawn(get_parent(), "xf_ink_splash", global_position + Vector2(0, -16),
			{"color": Color(1.0, 0.95, 0.8), "scale": 0.4, "fps": 32})
		Vfx.sparks(get_parent(), global_position + Vector2(0, -16), Color(1.0, 0.95, 0.7))
	if health <= 0.0:
		_die()
	elif _spr.sprite_frames.has_animation("hurt"):
		_spr.speed_scale = 1.0
		_spr.play("hurt")

func _die() -> void:
	_dead = true
	Game.absorb_cultivation(cult_reward)
	Game.add_spirit_stones(stone_reward)
	Game.hitstop(0.06)
	# Địa Sát 72 phép (quyển Ngộ Không): hạ địch có cơ duyên kích phép
	get_tree().call_group("player", "_phep_kill_proc", global_position)
	if mechanical:
		# máy không có hồn — nổ bánh răng + hơi xì thay cho hồn phách
		Mech.gear_burst(get_parent(), global_position + Vector2(0, -16))
		Audio.sfx("gear_break")
	else:
		# hồn phách tan biến
		Vfx.spawn(get_parent(), "xf_soul_wisp", global_position + Vector2(0, -20),
			{"color": Color(0.7, 0.95, 1.0), "scale": 0.6, "fps": 24})
	if drop_artifact != "" and not Game.has_artifact(drop_artifact):
		var p := Pickup.new()
		p.kind = Pickup.Kind.PHAP_BAO
		p.artifact_id = drop_artifact
		p.position = global_position + Vector2(0, -30)
		get_parent().add_child.call_deferred(p)
	if _spr.sprite_frames.has_animation("death"):
		_spr.speed_scale = 1.0
		_spr.play("death")
	else:
		_dissolve()

func _dissolve() -> void:
	var tw := create_tween()
	tw.tween_property(_spr, "modulate:a", 0.0, 0.4)
	tw.tween_callback(queue_free)

func _popup_damage(amount: float) -> void:
	var l := Label.new()
	l.text = "-%d" % int(round(amount))
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", Color(1.0, 0.95, 0.5))
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.1))
	l.global_position = global_position + Vector2(randf_range(-16, 16), -40)
	l.z_index = 40
	get_parent().add_child(l)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "global_position:y", l.global_position.y - 42.0, 0.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.25)
	tw.chain().tween_callback(l.queue_free)
