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

const GRAVITY := 1900.0

var health := 50.0
var _dir := 1
var _origin_x := 0.0
var _hurt := 0.0
var _dead := false
var _spr: AnimatedSprite2D

func _ready() -> void:
	add_to_group("enemy")
	health = max_health
	_origin_x = global_position.x
	_build()

func _build() -> void:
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
	add_child(_spr)

	# Vùng chạm gây damage cho người chơi
	var hit := Area2D.new()
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = col_size + Vector2(8, 8)
	hs.shape = hr
	hit.add_child(hs)
	add_child(hit)
	hit.body_entered.connect(_on_touch)

func _physics_process(delta: float) -> void:
	if _dead:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		velocity.x = move_toward(velocity.x, 0, 400 * delta)
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	if global_position.x > _origin_x + patrol_range:
		_dir = -1
	elif global_position.x < _origin_x - patrol_range:
		_dir = 1
	velocity.x = move_speed * _dir
	_spr.flip_h = _dir < 0

	if _hurt > 0.0:
		_hurt = maxf(0.0, _hurt - delta)
		_spr.modulate = Color(1.4, 1.4, 1.4) if _hurt > 0.0 else Color(1, 1, 1)

	move_and_slide()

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
	velocity.x = 160.0 * (from_dir if from_dir != 0 else -_dir)
	Audio.sfx("hit")
	_popup_damage(amount)
	# tia sáng va chạm
	Vfx.spawn(get_parent(), "xf_ink_splash", global_position + Vector2(0, -16),
		{"color": Color(1.0, 0.95, 0.8), "scale": 0.4, "fps": 32})
	if health <= 0.0:
		_die()
	elif _spr.sprite_frames.has_animation("hurt"):
		_spr.play("hurt")

func _die() -> void:
	_dead = true
	Game.absorb_cultivation(cult_reward)
	Game.add_spirit_stones(stone_reward)
	Game.hitstop(0.06)
	# hồn phách tan biến
	Vfx.spawn(get_parent(), "xf_soul_wisp", global_position + Vector2(0, -20),
		{"color": Color(0.7, 0.95, 1.0), "scale": 0.6, "fps": 24})
	if _spr.sprite_frames.has_animation("death"):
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
