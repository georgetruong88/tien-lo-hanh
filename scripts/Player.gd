extends CharacterBody2D
class_name Player
## Nhân vật chính: Lý Huyền — kiếm tu. Pixel-art animation + juice kiểu game 2D hiện đại:
## screen shake, hit-stop, particle bụi, squash & stretch, camera lookahead, VFX kĩ xảo.

const FRAMES := preload("res://assets/frames/swordsman.tres")
const SPRITE_SCALE := 1.15
const SPRITE_OFFSET := Vector2(0, -6)

const SPEED := 340.0
const ACCEL := 2600.0
const FRICTION := 2800.0
const JUMP_VELOCITY := -760.0
const GRAVITY := 1900.0
const MAX_FALL := 1300.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.10

const QI_BLAST_COST := 15.0
const DASH_SPEED := 820.0
const DASH_TIME := 0.18
const DASH_COOLDOWN := 0.45
const ATTACK_TIME := 0.40
const ATTACK_CONTACT := 0.09  # thời điểm chém trúng — khớp frame 2 clip attack (kiếm vươn hết)
const ATTACK_DAMAGE := 28.0
const RUN_CONTACT_FRAMES := [0, 6]  # frame chân chạm đất trong vòng chạy 12 frame

const QI := Color(0.45, 0.85, 1.0)   # màu linh khí (tint VFX)

var facing := 1
var jumps_left := 0
var coyote := 0.0
var jump_buffer := 0.0
var is_dashing := false
var dash_time_left := 0.0
var dash_cd := 0.0
var invuln := 0.0
var attack_time_left := 0.0
var _anim_lock := ""
var _dealt_hit := false
var _dead := false
var _trauma := 0.0
var _was_on_floor := true
var _after_t := 0.0
var _look := 0.0

var _spr: AnimatedSprite2D
var _shadow: Sprite2D
var _cam: Camera2D
var _dust: CPUParticles2D
var _attack_area: Area2D
var _attack_shape: CollisionShape2D

func _ready() -> void:
	add_to_group("player")
	_build_body()
	Game.realm_changed.connect(_on_realm_up)

func _build_body() -> void:
	z_index = 10  # nhân vật trên dấu nguy hiểm (seal z5), dưới VFX đòn (z20)
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(34, 72)
	col.shape = rect
	add_child(col)

	_spr = AnimatedSprite2D.new()
	_spr.sprite_frames = FRAMES
	_spr.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_spr.offset = SPRITE_OFFSET
	_spr.play("idle")
	_spr.animation_finished.connect(_on_anim_finished)
	_spr.frame_changed.connect(_on_frame_changed)
	add_child(_spr)

	_shadow = Vfx.blob_shadow(1.0)
	_shadow.position = Vector2(0, 36)
	add_child(_shadow)

	_dust = _make_dust()
	add_child(_dust)

	_attack_area = Area2D.new()
	_attack_area.monitoring = false
	_attack_shape = CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(80, 76)
	_attack_shape.shape = ar
	_attack_shape.position = Vector2(54, 0)
	_attack_shape.disabled = true
	_attack_area.add_child(_attack_shape)
	add_child(_attack_area)

	_cam = Camera2D.new()
	_cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS  # khớp physics interpolation, khỏi warning
	_cam.position_smoothing_enabled = true
	_cam.position_smoothing_speed = 7.0
	_cam.zoom = Vector2(1.5, 1.5)
	add_child(_cam)

func _make_dust() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 10
	p.lifetime = 0.45
	p.position = Vector2(0, 36)
	p.direction = Vector2(0, -1)
	p.spread = 70.0
	p.gravity = Vector2(0, 500)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 140.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = Color(0.85, 0.8, 0.7, 0.9)
	return p

# ── Juice: shake + lookahead ──
# Chạy ở physics tick: bật physics interpolation thì Camera2D bị ép sang physics mode,
# offset đổi ở đây mới được nội suy cùng camera.
func _update_camera(delta: float) -> void:
	_trauma = maxf(0.0, _trauma - delta * 1.8)
	if _cam:
		var shake := _trauma * _trauma
		var ox := randf_range(-1.0, 1.0) * 14.0 * shake
		var oy := randf_range(-1.0, 1.0) * 14.0 * shake
		# lookahead làm mượt — không giật ngang khi velocity nhảy đột ngột (knockback)
		var look_target := clampf(velocity.x / SPEED, -1.0, 1.0) * 48.0
		_look = lerpf(_look, look_target, 1.0 - exp(-6.0 * delta))
		# -55: nâng khung hình — bớt tường đất, thêm trời và cảnh
		_cam.offset = Vector2(_look + ox, oy - 55.0)

func shake(amount: float) -> void:
	_trauma = minf(1.0, _trauma + amount)

## Dư ảnh: bản sao mờ của frame hiện tại, phai dần — kéo theo khi lướt/chém.
func _spawn_afterimage(color := Color(0.6, 0.9, 1.0, 0.6)) -> void:
	if _spr == null or _spr.sprite_frames == null:
		return
	var tex := _spr.sprite_frames.get_frame_texture(_spr.animation, _spr.frame)
	if tex == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = tex
	ghost.global_position = _spr.global_position
	ghost.scale = _spr.scale
	ghost.flip_h = _spr.flip_h
	ghost.offset = _spr.offset
	ghost.modulate = color
	ghost.material = Vfx.add_material()   # dư ảnh phát sáng kiểu năng lượng
	ghost.z_index = -1
	get_parent().add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.32)
	tw.tween_callback(ghost.queue_free)

func _pop(sx: float, sy: float) -> void:
	if not _spr:
		return
	_spr.scale = Vector2(SPRITE_SCALE * sx, SPRITE_SCALE * sy)
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_spr, "scale", Vector2(SPRITE_SCALE, SPRITE_SCALE), 0.22)

func _physics_process(delta: float) -> void:
	_update_camera(delta)
	if _dead:
		move_and_slide()
		return
	_tick_timers(delta)

	if is_dashing:
		_process_dash(delta)
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		coyote -= delta
	else:
		jumps_left = Game.max_jumps()
		coyote = COYOTE_TIME

	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * delta)
		facing = signi(int(dir))
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	if Input.is_action_just_pressed("jump"):
		jump_buffer = JUMP_BUFFER
	if jump_buffer > 0.0:
		if coyote > 0.0:
			_do_jump(JUMP_VELOCITY)
		elif jumps_left > 0:
			_do_jump(JUMP_VELOCITY * 0.92)
			# nhảy đôi: vòng khí dưới chân — nhảy thứ 3+ (Lăng Không Độ) vòng VÀNG
			var ring := QI if jumps_left > Game.max_jumps() - 3 else Color(1.0, 0.85, 0.45)
			Vfx.spawn(get_parent(), "xf_lotus", global_position + Vector2(0, 30),
				{"color": ring, "scale": 0.35, "fps": 28, "anchor": "bottom"})
	if Input.is_action_just_released("jump") and velocity.y < JUMP_VELOCITY * 0.45:
		velocity.y = JUMP_VELOCITY * 0.45

	if Input.is_action_just_pressed("attack") and attack_time_left <= 0.0:
		_start_attack()
	if Input.is_action_just_pressed("qi_blast") and Game.can_qi_blast and _anim_lock == "":
		_fire_qi_blast()
	if Input.is_action_just_pressed("dash") and Game.can_dash and dash_cd <= 0.0:
		_start_dash()

	if is_on_floor() and absf(velocity.x) < 10.0:
		Game.restore_qi(8.0 * delta * Game.qi_regen_mult())

	move_and_slide()
	_check_landing()
	_update_anim()

func _do_jump(v: float) -> void:
	velocity.y = v
	jumps_left -= 1
	jump_buffer = 0.0
	coyote = 0.0
	_pop(0.82, 1.22)
	_dust.restart()
	_dust.emitting = true
	Audio.sfx("jump")

func _check_landing() -> void:
	if is_on_floor() and not _was_on_floor:
		_pop(1.25, 0.78)
		_dust.restart()
		_dust.emitting = true
		Audio.sfx("land")
		if velocity.y >= 0.0:
			shake(0.18)
	_was_on_floor = is_on_floor()

func _tick_timers(delta: float) -> void:
	jump_buffer = maxf(0.0, jump_buffer - delta)
	dash_cd = maxf(0.0, dash_cd - delta)
	invuln = maxf(0.0, invuln - delta)
	if attack_time_left > 0.0:
		attack_time_left -= delta
		if not _dealt_hit and attack_time_left <= ATTACK_TIME - ATTACK_CONTACT:
			_apply_attack_hit()
		if attack_time_left <= 0.0:
			_end_attack()

func _update_anim() -> void:
	_spr.flip_h = facing < 0
	if _anim_lock != "":
		return
	var next := "idle"
	if not is_on_floor():
		next = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 24.0:
		next = "run"
	# nhịp bước theo tốc độ thật — chậm lại khi tăng tốc/hãm để chân không trượt
	_spr.speed_scale = clampf(absf(velocity.x) / SPEED, 0.5, 1.2) if next == "run" else 1.0
	# bóng chân co nhỏ khi trên không
	if _shadow:
		var sk := 1.0 if is_on_floor() else 0.6
		_shadow.scale = Vector2(0.30 * sk, 0.085 * sk)
		_shadow.modulate.a = 0.28 if is_on_floor() else 0.16
	if _spr.animation != next:
		_spr.play(next)

func _play_once(anim: String) -> void:
	_anim_lock = anim
	_spr.speed_scale = 1.0
	_spr.play(anim)

func _on_frame_changed() -> void:
	# tiếng bước chân đúng frame chân chạm đất (chỉ khi đang chạy trên mặt đất)
	if _spr.animation == "run" and is_on_floor() and not _dead \
			and _spr.frame in RUN_CONTACT_FRAMES:
		Audio.sfx("footstep", randf_range(0.92, 1.08))

func _on_anim_finished() -> void:
	if _spr.animation == _anim_lock:
		_anim_lock = ""

# ── Chém ──
func _start_attack() -> void:
	attack_time_left = ATTACK_TIME
	_dealt_hit = false
	_play_once("attack")
	# ép clip (9 frame @ 20fps = 0.45s) kết thúc đúng lúc luật chém kết thúc (0.40s)
	var clip_len := _spr.sprite_frames.get_frame_count("attack") \
		/ _spr.sprite_frames.get_animation_speed("attack")
	_spr.speed_scale = clip_len / ATTACK_TIME
	Audio.sfx("slash")
	_spawn_afterimage(Color(1, 1, 1, 0.5))
	# ── vệt chém ĐA LỚP "phép thuật" (playtest chủ game: cần flashy hơn):
	# arc đặc (giữ hình trên nền sáng) + echo năng lượng to hơn + viền VÀNG lệch góc
	# + sao lấp lánh lơ lửng + loé sáng điểm — mỗi lớp lệch nhẹ góc/fps cho cảm giác sống
	var ap := global_position + Vector2(40 * facing, -8)
	Vfx.spawn(get_parent(), "xf_moon_arc", ap,
		{"color": QI, "scale": 0.52, "fps": 30, "anchor": "forward", "flip": facing < 0, "add": false})
	var echo := Vfx.spawn(get_parent(), "xf_moon_arc", ap,
		{"color": Color(0.72, 1.0, 0.95, 0.85), "scale": 0.64, "fps": 25, "anchor": "forward", "flip": facing < 0})
	if echo:
		echo.rotation = -0.07 * facing
	var rim := Vfx.spawn(get_parent(), "xf_moon_arc", ap + Vector2(6 * facing, 2),
		{"color": Color(1.0, 0.85, 0.48, 0.7), "scale": 0.56, "fps": 21, "anchor": "forward", "flip": facing < 0})
	if rim:
		rim.rotation = 0.1 * facing
	Vfx.glints(get_parent(), ap + Vector2(10 * facing, -2), Color(0.8, 1.0, 0.95), 9, 150.0)
	Vfx.light_pulse(get_parent(), ap, QI, 1.3, 0.2, 0.7)
	# Lợi Kiếm: lõi trắng cháy sáng chồng lên vệt chém, lớn theo rank
	var se := Game.rank("sharp_edge")
	if se > 0:
		Vfx.spawn(get_parent(), "xf_moon_arc", ap,
			{"color": Color(1, 1, 1, 0.85), "scale": 0.5 + 0.05 * se, "fps": 34, "anchor": "forward", "flip": facing < 0})

func _apply_attack_hit() -> void:
	_dealt_hit = true
	_attack_shape.position = Vector2(54 * facing, 0)
	_attack_shape.disabled = false
	_attack_area.monitoring = true
	await get_tree().physics_frame
	if not is_instance_valid(self):
		return
	var hit := false
	var dmg := ATTACK_DAMAGE * Game.sword_mult()
	for b in _attack_area.get_overlapping_bodies():
		if b.is_in_group("enemy") and b.has_method("take_damage"):
			b.take_damage(dmg, facing)
			hit = true
	if hit:
		shake(0.28)
		Game.hitstop(0.07)
		# Hấp Tinh Đại Pháp: hút máu khi chém trúng
		var ls := Game.lifesteal_frac()
		if ls > 0.0 and Game.hp < Game.max_hp:
			Game.heal(dmg * ls)
			Vfx.spawn(get_parent(), "xf_soul_wisp", global_position + Vector2(0, -8),
				{"color": Color(1.0, 0.4, 0.45), "scale": 0.35, "fps": 28})

func _end_attack() -> void:
	_attack_shape.disabled = true
	_attack_area.monitoring = false

# ── Kiếm khí ──
func _fire_qi_blast() -> void:
	if not Game.spend_qi(QI_BLAST_COST):
		return
	_play_once("cast")
	shake(0.12)
	Audio.sfx("qi_blast")
	var blast := preload("res://scripts/QiBlast.gd").new()
	blast.setup(facing)
	blast.global_position = global_position + Vector2(40 * facing, -10)
	get_parent().add_child(blast)

# ── Lướt ──
## Kim Phong Thân: dư ảnh chuyển kim quang khi có skill bất tử lâu
func _dash_ghost_color() -> Color:
	return Color(0.6, 0.9, 1.0, 0.6) if Game.rank("gale_body") == 0 else Color(1.0, 0.82, 0.5, 0.6)

func _start_dash() -> void:
	is_dashing = true
	dash_time_left = DASH_TIME
	dash_cd = DASH_COOLDOWN * Game.dash_cd_mult()
	invuln = DASH_TIME + 0.05 + Game.dash_iframe_bonus()
	velocity = Vector2(DASH_SPEED * facing, 0.0)
	_spr.flip_h = facing < 0
	_pop(1.3, 0.8)
	_after_t = 0.0
	_spawn_afterimage(_dash_ghost_color())
	Audio.sfx("slash", 1.35)
	Vfx.spawn(get_parent(), "xf_gale_vortex", global_position, {"color": QI, "scale": 0.4, "fps": 30})
	if _spr.sprite_frames.has_animation("dash"):
		_anim_lock = "dash"
		_spr.speed_scale = 1.0
		_spr.play("dash")

func _process_dash(delta: float) -> void:
	dash_time_left -= delta
	velocity.y = 0.0
	# rải dư ảnh dọc đường lướt
	_after_t += delta
	if _after_t >= 0.03:
		_after_t = 0.0
		_spawn_afterimage(_dash_ghost_color())
	if dash_time_left <= 0.0:
		is_dashing = false
		_anim_lock = ""
		velocity.x *= 0.4

# ── Nhận sát thương ──
func take_damage(amount: float, from_dir: int = 0) -> void:
	if invuln > 0.0 or _dead:
		return
	Game.take_damage(amount)
	invuln = 0.6
	shake(0.5)
	Vfx.sparks(get_parent(), global_position + Vector2(0, -12), Color(1.0, 0.45, 0.4), 8, 200.0)
	Audio.sfx("hurt")
	Game.hitstop(0.09)
	var kb := from_dir if from_dir != 0 else -facing
	velocity = Vector2(220.0 * kb, -360.0)
	if Game.hp <= 0.0:
		_die()
	else:
		_play_once("hurt")
		_spr.modulate = Color(1, 0.5, 0.5)
		var tw := create_tween()
		tw.tween_property(_spr, "modulate", Color(1, 1, 1), 0.3)

func _die() -> void:
	_dead = true
	shake(0.8)
	_play_once("death")
	Audio.play_music("menu")
	await get_tree().create_timer(1.3).timeout
	Game.game_over()

func _on_realm_up() -> void:
	# Đột phá cảnh giới — trụ sáng thăng thiên
	Vfx.spawn(get_parent(), "xf_ascend", global_position + Vector2(0, 36),
		{"color": Color(1.0, 0.86, 0.45), "scale": 0.7, "fps": 24, "anchor": "bottom"})
	shake(0.4)
