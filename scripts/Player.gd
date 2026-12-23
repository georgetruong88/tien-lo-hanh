extends CharacterBody2D
class_name Player
## Nhân vật chính: Lý Huyền — kiếm tu. Pixel-art animation + juice kiểu game 2D hiện đại:
## screen shake, hit-stop, particle bụi, squash & stretch, camera lookahead, VFX kĩ xảo.

const FRAMES := preload("res://assets/frames/swordsman.tres")
const SPRITE_SCALE := 1.15
const SPRITE_OFFSET := Vector2(0, -6)

# ── ĐẠO BÀO theo tiến trình: tu vi + pháp bảo + kĩ năng cộng điểm → thay y phục ──
const OUTFITS := [
	{"tres": "res://assets/frames/swordsman.tres", "name": ""},
	{"tres": "res://assets/frames/swordsman_green.tres", "name": "Lục Vân Đạo Bào"},
	{"tres": "res://assets/frames/swordsman_red.tres", "name": "Xích Diễm Chiến Bào"},
	{"tres": "res://assets/frames/swordsman_black.tres", "name": "Huyền Thiên Thánh Y"},
]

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

# ── Tuyệt kĩ (mở bằng PHÁP BẢO nhặt trong thế giới — Game.ARTIFACTS) ──
const PLUNGE_SPEED := 1250.0       # Lạc Nhạn Trảm (Trấn Nhạc Ấn)
const PLUNGE_DAMAGE := 34.0
const PLUNGE_RADIUS := 110.0
const NOVA_COST := 30.0            # Vạn Kiếm Hộ Thân (Kiếm Trận Đồ)
const NOVA_DAMAGE := 26.0
const NOVA_RADIUS := 120.0
const RISE_VELOCITY := -880.0      # Thanh Long Thăng Thiên (Phong Lôi Châu)
const GUARD_REDUCE := 0.25         # thủ chặn còn 25% sát thương từ phía trước

# ── Khinh công + tường + ngự kiếm (chiêu thức từ C:\dev\kungfu-manuscript) ──
const WALL_SLIDE := 130.0          # trượt tường khi ép người vào vách
const WALL_CLIMB := -120.0         # bám vách leo lên (giữ LÊN, tốn linh lực nhẹ)
const GLIDE_FALL := 165.0          # khinh công: giữ NHẢY khi rơi — nhẹ như lá
const GLIDE_DRAIN := 2.5
const FLY_SPEED := 430.0           # Ngự Kiếm Phi Hành (pháp bảo Ngự Kiếm Quyết)
const FLY_DRAIN := 14.0
const COMBO_WINDOW := 0.55         # chuỗi Thanh Long Xuất Thủy: chém→đâm→hất lên

var facing := 1
var crouching := false
var guarding := false
var plunging := false
var _atk_offset := Vector2(54, 0)  # vị trí hitbox đòn hiện tại (theo hướng nhắm)
var _atk_aim := Vector2.RIGHT
var _col: CollisionShape2D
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
var _fall_peak := 0.0   # tốc độ rơi lớn nhất — tiếp đất nặng/nhẹ phản ứng khác nhau
var flying := false     # đang ngự kiếm
var _fly_spr: Sprite2D  # thanh kiếm dưới chân khi bay
var _combo := 0         # bậc chuỗi chém (0 chém, 1 đâm, 2 hất lên)
var _combo_window := 0.0
var _dash_strike := false          # Yến Tử Xuyên Lâm: đâm xuyên trong lúc lướt
var _dash_hit: Array = []          # địch đã trúng trong một lần lướt-đâm
var _glide_t := 0.0
var _atk_mult := 1.0               # hệ số sát thương đòn hiện tại (chuỗi/quét)
var _atk_sweep := false            # Thu Phong Tảo Diệp: quét 360 hai bên khi ngồi
var _idle_t := 0.0                 # đứng yên bao lâu: >2.5s vào THẾ TẤN, >5s TỌA TỨC
var resting := false               # tọa tức điều tức — hồi máu/linh lực nhanh
var _rest_fx_t := 0.0
var _breath_t := 0.0

var _spr: AnimatedSprite2D
var _shadow: Sprite2D
var _cam: Camera2D
var _dust: CPUParticles2D
var _attack_area: Area2D
var _attack_shape: CollisionShape2D

var _outfit := 0

func _ready() -> void:
	add_to_group("player")
	_build_body()
	Game.realm_changed.connect(_on_realm_up)
	Game.skills_changed.connect(_refresh_outfit)
	_refresh_outfit()   # save đã có tiến trình → mặc đúng đạo bào ngay khi vào màn

## Điểm tiến trình = cảnh giới + pháp bảo + tổng bậc kĩ năng — đổi y phục theo mốc
func _outfit_tier() -> int:
	var score := Game.realm_index + Game.artifacts.size()
	for r in Game.skill_ranks.values():
		score += r
	if score >= 16:
		return 3
	if score >= 10:
		return 2
	if score >= 5:
		return 1
	return 0

func _refresh_outfit() -> void:
	var t := _outfit_tier()
	if t == _outfit or _spr == null:
		return
	_outfit = t
	var frames: SpriteFrames = load(OUTFITS[t].tres)
	if frames == null:
		return
	var cur := _spr.animation
	_spr.sprite_frames = frames
	_spr.play(cur if frames.has_animation(cur) else "idle")
	if OUTFITS[t].name != "":
		_tech_popup("Thay đạo bào — %s" % OUTFITS[t].name)
		Vfx.spawn(get_parent(), "xf_ascend", global_position + Vector2(0, 36),
			{"color": Color(1.0, 0.86, 0.45), "scale": 0.6, "fps": 24, "anchor": "bottom"})
		Vfx.glints(get_parent(), global_position + Vector2(0, -20), Color(1.0, 0.9, 0.6), 14, 180.0)

func _build_body() -> void:
	z_index = 10  # nhân vật trên dấu nguy hiểm (seal z5), dưới VFX đòn (z20)
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(34, 72)
	col.shape = rect
	add_child(col)
	_col = col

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

	# thanh phi kiếm dưới chân (Ngự Kiếm Phi Hành) — ẩn tới khi bay
	_fly_spr = Sprite2D.new()
	var ft: Texture2D = load("res://assets/xianxia/fx/xf_flying_sword.png")
	if ft:
		var at := AtlasTexture.new()
		at.atlas = ft
		at.region = Rect2(0, 0, ft.get_height(), ft.get_height())
		_fly_spr.texture = at
	_fly_spr.scale = Vector2(0.55, 0.55)
	_fly_spr.position = Vector2(0, 30)
	_fly_spr.modulate = Color(1.0, 0.9, 0.55)
	_fly_spr.visible = false
	_fly_spr.z_index = -1
	add_child(_fly_spr)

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

	# NGỰ KIẾM PHI HÀNH: cưỡi kiếm bay tự do — tốn linh lực, trúng đòn là rơi
	if flying:
		var fx := Input.get_axis("move_left", "move_right")
		var fy := (-1.0 if Input.is_action_pressed("up") else 0.0) \
			+ (1.0 if Input.is_action_pressed("down") else 0.0)
		var want := Vector2(fx, fy)
		want = want.normalized() * FLY_SPEED if want.length() > 0.1 else Vector2.ZERO
		velocity = velocity.lerp(want, 0.18)
		if fx != 0.0:
			facing = signi(int(fx))
		_spr.flip_h = facing < 0
		_fly_spr.flip_h = facing < 0
		_spr.rotation = lerpf(_spr.rotation, clampf(velocity.x / FLY_SPEED, -1, 1) * 0.12, 0.2)
		_after_t += delta
		if _after_t >= 0.06:
			_after_t = 0.0
			_spawn_afterimage(Color(1.0, 0.9, 0.6, 0.4))
		if not Game.spend_qi(FLY_DRAIN * delta) \
				or Input.is_action_just_pressed("dash") or Input.is_action_just_pressed("jump") \
				or is_on_floor():
			_dismount()
		move_and_slide()
		return

	# Lạc Nhạn Trảm: đang bổ xuống — khoá điều khiển tới khi chạm đất
	if plunging:
		velocity.y = PLUNGE_SPEED
		_after_t += delta
		if _after_t >= 0.04:
			_after_t = 0.0
			_spawn_afterimage(Color(0.75, 0.95, 1.0, 0.55))
		move_and_slide()
		if is_on_floor():
			_land_plunge()
		return

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		_fall_peak = maxf(_fall_peak, velocity.y)
		coyote -= delta
	else:
		jumps_left = Game.max_jumps()
		coyote = COYOTE_TIME

	var dir := Input.get_axis("move_left", "move_right")
	var down_held := Input.is_action_pressed("down")
	var up_held := Input.is_action_pressed("up")

	# ── Hạ bàn (trên mặt đất, giữ XUỐNG): ngồi; XUỐNG + LÙI = THỦ (chặn đòn trước mặt) ──
	var want_crouch := false
	var want_guard := false
	if is_on_floor() and down_held and attack_time_left <= 0.0:
		if dir != 0.0 and signi(int(dir)) == -facing:
			want_guard = true
		else:
			want_crouch = true
	_set_stance(want_crouch, want_guard)

	if crouching or guarding:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)   # hạ bàn đứng tấn, không trượt
	elif dir != 0.0:
		# BẺ LÁI ở tốc độ cao: trượt chân — bụi + nhún + dư ảnh (phản ứng thấy ngay)
		if is_on_floor() and signi(int(dir)) != facing and absf(velocity.x) > 220.0:
			_puff(6)
			_pop(1.18, 0.86)
			_spawn_afterimage(Color(0.9, 0.95, 1.0, 0.4))
		_cdv_t = maxf(0.0, _cdv_t - delta)
		var spd := SPEED * (1.4 if _cdv_t > 0.0 else 1.0)   # Cân Đẩu Vân
		velocity.x = move_toward(velocity.x, dir * spd, ACCEL * delta)
		facing = signi(int(dir))
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	# ── TƯỜNG: ép người vào vách khi rơi → trượt chậm; giữ LÊN leo; nhảy = đạp tường ──
	var wall := is_on_wall_only() and dir != 0.0 \
		and signi(int(dir)) == -signi(int(get_wall_normal().x))
	if wall and velocity.y > 0.0:
		velocity.y = minf(velocity.y, WALL_SLIDE)
		if up_held and Game.qi > 1.0:
			Game.spend_qi(6.0 * delta)
			velocity.y = WALL_CLIMB   # bám vách leo — khinh công tốn linh lực
		_glide_t += delta
		if _glide_t >= 0.12:
			_glide_t = 0.0
			_puff(2)
	# KHINH CÔNG: giữ NHẢY khi rơi — nhẹ như lá rụng (tốn linh lực nhẹ)
	elif not is_on_floor() and velocity.y > 0.0 and Input.is_action_pressed("jump") \
			and Game.qi > 1.0:
		velocity.y = minf(velocity.y, GLIDE_FALL)
		Game.spend_qi(GLIDE_DRAIN * delta)
		_glide_t += delta
		if _glide_t >= 0.14:
			_glide_t = 0.0
			Vfx.glints(get_parent(), global_position + Vector2(0, 28), Color(0.7, 1.0, 0.9, 0.7), 2, 40.0)

	if Input.is_action_just_pressed("jump"):
		jump_buffer = JUMP_BUFFER
	if jump_buffer > 0.0:
		if wall and not is_on_floor():
			# ĐẠP TƯỜNG bật ngược — không tốn lượt nhảy
			var wn := signi(int(get_wall_normal().x))
			velocity = Vector2(420.0 * wn, JUMP_VELOCITY * 0.95)
			facing = wn
			jump_buffer = 0.0
			_pop(0.82, 1.22)
			_puff(8)
			_spawn_afterimage(Color(0.8, 0.95, 1.0, 0.5))
			Audio.sfx("jump", 1.1)
		elif coyote > 0.0:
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
		if not is_on_floor() and down_held and Game.has_artifact("tran_nhac_an"):
			_start_plunge()           # Lạc Nhạn Trảm — trên không, XUỐNG + Chém
			move_and_slide()
			return
		elif is_on_floor() and up_held and dir == 0.0 and Game.has_artifact("phong_loi_chau"):
			_rising_dragon()          # Thanh Long Thăng Thiên — đứng đất, LÊN + Chém
		else:
			_start_attack(up_held, int(dir))
	if Input.is_action_just_pressed("qi_blast") and Game.can_qi_blast and _anim_lock == "":
		if is_on_floor() and down_held and Game.has_artifact("kiem_tran_do"):
			_qi_nova()                # Vạn Kiếm Hộ Thân — đứng đất, XUỐNG + Kiếm khí
		elif not is_on_floor() and down_held and Game.has_artifact("kiem_vu_quyet"):
			_sword_rain()             # Thiên Ngoại Kiếm Vũ — trên không, XUỐNG + Kiếm khí
		else:
			_fire_qi_blast(_aim_vector(up_held, int(dir)))
	_tick_bikip(delta)   # bí kíp phím đạo — cả bàn phím là kho chiêu
	if Input.is_action_just_pressed("dash") and Game.can_dash and dash_cd <= 0.0:
		if not is_on_floor() and up_held and Game.has_artifact("ngu_kiem_quyet") and Game.qi > 8.0:
			_mount_sword()            # Ngự Kiếm Phi Hành — trên không, LÊN + Lướt
			move_and_slide()
			return
		_start_dash()

	if is_on_floor() and absf(velocity.x) < 10.0:
		Game.restore_qi(8.0 * delta * Game.qi_regen_mult())

	# ── Nhịp tĩnh: đứng yên → THẾ TẤN (2.5s) → TỌA TỨC điều tức (5s, hồi nhanh) ──
	var acting := dir != 0.0 or not is_on_floor() or crouching or guarding \
		or attack_time_left > 0.0 or _anim_lock != ""
	if acting:
		if resting:
			resting = false
		_idle_t = 0.0
	else:
		_idle_t += delta
		if _idle_t >= 5.0 and not resting:
			resting = true
			_tech_popup("Tọa Tức Điều Tức")
			Vfx.spawn(get_parent(), "xf_lotus", global_position + Vector2(0, 34),
				{"color": Color(0.6, 0.95, 0.9), "scale": 0.45, "fps": 22, "anchor": "bottom"})
	if resting:
		Game.heal(2.5 * delta)                               # tọa tức: hồi cả máu
		Game.restore_qi(10.0 * delta * Game.qi_regen_mult()) # + linh lực nhanh gấp đôi
		_rest_fx_t += delta
		if _rest_fx_t >= 0.45:
			_rest_fx_t = 0.0
			Vfx.glints(get_parent(), global_position + Vector2(randf_range(-26, 26), randf_range(-30, 10)),
				Color(0.65, 1.0, 0.9, 0.8), 2, 30.0)

	move_and_slide()
	_check_landing()
	_update_anim()

func _puff(n: int) -> void:
	_dust.amount = n
	_dust.restart()
	_dust.emitting = true

func _do_jump(v: float) -> void:
	velocity.y = v
	jumps_left -= 1
	jump_buffer = 0.0
	coyote = 0.0
	_pop(0.82, 1.22)
	_puff(10)
	Audio.sfx("jump")

func _check_landing() -> void:
	if is_on_floor() and not _was_on_floor:
		# tiếp đất NẶNG/NHẸ khác nhau — rơi càng sâu nhún càng mạnh, bụi càng dày
		var t := clampf(_fall_peak / 1300.0, 0.0, 1.0)
		_pop(1.12 + 0.33 * t, 0.86 - 0.24 * t)
		_puff(int(5 + 11 * t))
		Audio.sfx("land")
		if velocity.y >= 0.0:
			shake(0.08 + 0.27 * t)
		_fall_peak = 0.0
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
	# cửa sổ chuỗi Thanh Long Xuất Thủy — quá nhịp thì về đòn mở
	_combo_window = maxf(0.0, _combo_window - delta)
	if _combo_window <= 0.0:
		_combo = 0

func _update_anim() -> void:
	_spr.flip_h = facing < 0
	# NGHIÊNG NGƯỜI theo đà chạy + NHOÀI theo vận tốc rơi — thân thể phản ứng theo chuyển động
	var lean := clampf(velocity.x / SPEED, -1.0, 1.0) * (0.055 if is_on_floor() else 0.03)
	_spr.rotation = lerpf(_spr.rotation, lean, 0.22)
	if not is_on_floor():
		var st := clampf(absf(velocity.y) / 2800.0, 0.0, 0.2)
		_spr.scale = _spr.scale.lerp(
			Vector2(SPRITE_SCALE * (1.0 - st), SPRITE_SCALE * (1.0 + st)), 0.25)
	if _anim_lock != "":
		return
	# hạ bàn: thủ = thế block; ngồi = frame đầu thế lướt (tư thế thấp) giữ đứng yên
	if guarding and is_on_floor():
		if _spr.animation != "block":
			_spr.speed_scale = 1.0
			_spr.play("block")
		return
	if crouching and is_on_floor():
		if _spr.animation != "dash":
			_spr.play("dash")
		_spr.pause()
		_spr.frame = 0
		return
	# TỌA TỨC: ngồi xếp bằng (thế thấp) bất động — linh khí xoay quanh người
	if resting and is_on_floor():
		if _spr.animation != "dash":
			_spr.play("dash")
		_spr.pause()
		_spr.frame = 0
		return
	# THẾ TẤN: đứng yên một nhịp → vào thế thủ kiếm (choreography nghỉ cũng có dáng)
	if _idle_t > 2.5 and is_on_floor() and _spr.sprite_frames.has_animation("block"):
		if _spr.animation != "block":
			_spr.speed_scale = 1.0
			_spr.play("block")
		return
	var next := "idle"
	if not is_on_floor():
		next = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 24.0:
		next = "run"
		_breath_t = 0.0
	if next == "idle":
		# thở: lồng ngực phập phồng rất nhẹ — đứng yên vẫn là người sống
		_breath_t += get_physics_process_delta_time()
		_spr.scale.y = SPRITE_SCALE * (1.0 + sin(_breath_t * 2.3) * 0.012)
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
		_puff(3)   # bụi nhỏ theo nhịp chân — mặt đất phản ứng theo bước chạy

func _on_anim_finished() -> void:
	if _spr.animation == _anim_lock:
		_anim_lock = ""

# ── Hạ bàn: ngồi / thủ (đổi hitbox thân thấp xuống) ──
func _set_stance(c: bool, g: bool) -> void:
	if c == crouching and g == guarding:
		return
	crouching = c
	guarding = g
	var rect: RectangleShape2D = _col.shape
	if c or g:
		rect.size = Vector2(34, 52)
		_col.position = Vector2(0, 10)
	else:
		rect.size = Vector2(34, 72)
		_col.position = Vector2.ZERO

## Hướng nhắm từ input: giữ LÊN = lên/chéo lên; mặc định ngang theo facing
func _aim_vector(up: bool, h: int) -> Vector2:
	if up:
		if h != 0:
			facing = h
			return Vector2(h, -1).normalized()
		return Vector2.UP
	return Vector2(facing, 0)

# ── Chém: chuỗi THANH LONG XUẤT THỦY (chém→đâm→hất lên, theo kungfu-manuscript)
# + có hướng (lên / chéo lên / quét 360 khi ngồi) ──
func _start_attack(up := false, h := 0) -> void:
	attack_time_left = ATTACK_TIME
	_dealt_hit = false
	_atk_aim = _aim_vector(up, h)
	_atk_mult = 1.0
	_atk_sweep = false
	var stage := 0
	if is_on_floor() and not up and not crouching:
		stage = _combo   # chỉ chuỗi với đòn ngang trên đất
	if crouching and not up:
		_atk_offset = Vector2(0, 16)                      # THU PHONG TẢO DIỆP — quét cả 2 bên
		_atk_aim = Vector2(facing, 0.3).normalized()
		_atk_sweep = true
		_atk_mult = 0.95
		_tech_popup("Thu Phong Tảo Diệp")
	elif _atk_aim == Vector2.UP:
		_atk_offset = Vector2(0, -66)                     # chém thốc lên — trị yêu điểu
	elif _atk_aim.y < 0.0:
		_atk_offset = Vector2(48 * facing, -48)           # chéo lên
	else:
		_atk_offset = Vector2(54 * facing, 0)
	# chồm tới theo nhát chém (đòn ngang, trên đất) — đòn đánh có trọng lượng cơ thể
	if is_on_floor() and _atk_aim.y == 0.0:
		velocity.x += facing * 130.0
	var anim := "attack"
	if stage == 1:
		# nhịp 2: ĐÂM lao tới (Yến bước) — đạo bào biến thể không có clip combo thì dùng thế lướt
		anim = "combo" if _spr.sprite_frames.has_animation("combo") else \
			("dash" if _spr.sprite_frames.has_animation("dash") else "attack")
		_atk_mult = 1.1
		velocity.x += facing * 260.0   # lao hẳn tới — nhịp đâm phải THẤY khác nhịp chém
	elif stage == 2:
		_atk_mult = 1.35                                  # nhịp 3: HẤT LÊN kết chuỗi
		_atk_aim = Vector2(facing, -0.7).normalized()
		_atk_offset = Vector2(44 * facing, -40)
		velocity.y = -200.0                               # nhún chân theo nhát hất
		_tech_popup("Thanh Long Xuất Thủy")
	_play_once(anim)
	# ép clip kết thúc đúng lúc luật chém kết thúc (0.40s)
	var clip_len := _spr.sprite_frames.get_frame_count(anim) \
		/ _spr.sprite_frames.get_animation_speed(anim)
	_spr.speed_scale = clip_len / ATTACK_TIME
	match stage:
		1: Audio.sfx("slash", 1.2)    # đâm — xé gió cao hơn
		2: Audio.sfx("slash", 0.82)   # hất — nặng tay hơn
		_: Audio.sfx("slash")
	_spawn_afterimage(Color(1, 1, 1, 0.5))
	if stage == 1:
		# vệt ĐÂM: tia xuyên kéo dài (kéo giãn arc thành mũi lao) thay vì vòng cung
		_spawn_afterimage(Color(0.8, 1.0, 0.95, 0.45))
		var thrust := Vfx.spawn(get_parent(), "xf_moon_arc",
			global_position + Vector2(52 * facing, -8),
			{"color": Color(0.85, 1.0, 0.95), "scale": 0.6, "fps": 32, "anchor": "forward", "flip": facing < 0})
		if thrust:
			thrust.scale = Vector2(thrust.scale.x * 1.6, thrust.scale.y * 0.45)
	elif stage == 2:
		# vệt HẤT: vòng cung VÀNG lớn vút lên + sao toé — nhát kết chuỗi rõ ràng là đòn khác
		var up_arc := Vfx.spawn(get_parent(), "xf_moon_arc",
			global_position + Vector2(36 * facing, -34),
			{"color": Color(1.0, 0.88, 0.5), "scale": 0.78, "fps": 24, "anchor": "forward", "flip": facing < 0})
		if up_arc:
			var ua := Vector2(facing, -0.9).normalized()
			up_arc.rotation = ua.angle() if facing > 0 else atan2(-ua.y, -ua.x)
		Vfx.glints(get_parent(), global_position + Vector2(40 * facing, -40), Color(1.0, 0.92, 0.6), 14, 220.0)
		Vfx.light_pulse(get_parent(), global_position + Vector2(30 * facing, -30), Color(1.0, 0.9, 0.5), 1.4, 0.25, 0.8)
	else:
		_strike_vfx(_atk_aim)
	_combo = (stage + 1) % 3
	_combo_window = ATTACK_TIME + COMBO_WINDOW

## Vệt chém ĐA LỚP "phép thuật" xoay theo hướng nhắm: arc đặc (giữ hình trên nền sáng)
## + echo năng lượng to hơn + viền VÀNG lệch góc + sao lấp lánh + loé sáng điểm
func _strike_vfx(aim: Vector2) -> void:
	var flip := aim.x < 0.0 or (aim.x == 0.0 and facing < 0)
	var rot := aim.angle() if not flip else atan2(-aim.y, -aim.x)
	var side := -1.0 if flip else 1.0
	var ap := global_position + Vector2(0, -8) + aim * 40.0
	var base := Vfx.spawn(get_parent(), "xf_moon_arc", ap,
		{"color": QI, "scale": 0.52, "fps": 30, "anchor": "forward", "flip": flip, "add": false})
	if base:
		base.rotation = rot
	var echo := Vfx.spawn(get_parent(), "xf_moon_arc", ap,
		{"color": Color(0.72, 1.0, 0.95, 0.85), "scale": 0.64, "fps": 25, "anchor": "forward", "flip": flip})
	if echo:
		echo.rotation = rot - 0.07 * side
	var rim := Vfx.spawn(get_parent(), "xf_moon_arc", ap + aim * 6.0,
		{"color": Color(1.0, 0.85, 0.48, 0.7), "scale": 0.56, "fps": 21, "anchor": "forward", "flip": flip})
	if rim:
		rim.rotation = rot + 0.1 * side
	Vfx.glints(get_parent(), ap + aim * 10.0, Color(0.8, 1.0, 0.95), 9, 150.0)
	Vfx.light_pulse(get_parent(), ap, QI, 1.3, 0.2, 0.7)
	# Lợi Kiếm: lõi trắng cháy sáng chồng lên vệt chém, lớn theo rank
	var se := Game.rank("sharp_edge")
	if se > 0:
		var core := Vfx.spawn(get_parent(), "xf_moon_arc", ap,
			{"color": Color(1, 1, 1, 0.85), "scale": 0.5 + 0.05 * se, "fps": 34, "anchor": "forward", "flip": flip})
		if core:
			core.rotation = rot

func _apply_attack_hit() -> void:
	_dealt_hit = true
	_attack_shape.position = _atk_offset
	if _atk_sweep:
		_attack_shape.shape.size = Vector2(170, 60)   # quét tròn — trúng cả sau lưng
	_attack_shape.disabled = false
	_attack_area.monitoring = true
	await get_tree().physics_frame
	if not is_instance_valid(self):
		return
	var hit := false
	var dmg := ATTACK_DAMAGE * _atk_mult * Game.sword_mult()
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
	_attack_shape.shape.size = Vector2(80, 76)   # trả lại cỡ hitbox chuẩn sau đòn quét

# ════════ TUYỆT KĨ (mở bằng pháp bảo) ════════
## Lạc Nhạn Trảm (Trấn Nhạc Ấn): bổ thẳng xuống, chấn động quanh điểm rơi
func _start_plunge() -> void:
	plunging = true
	_set_stance(false, false)
	attack_time_left = 0.0
	_anim_lock = "fall"
	_spr.speed_scale = 1.0
	_spr.play("fall")
	velocity = Vector2(velocity.x * 0.25, PLUNGE_SPEED * 0.6)
	Audio.sfx("slash", 0.75)
	var arc := Vfx.spawn(get_parent(), "xf_moon_arc", global_position + Vector2(0, 34),
		{"color": QI, "scale": 0.5, "fps": 28})
	if arc:
		arc.rotation = PI / 2.0

func _land_plunge() -> void:
	plunging = false
	_anim_lock = ""
	shake(0.55)
	Game.hitstop(0.08)
	Audio.sfx("land")
	Audio.sfx("hit", 0.7)
	_pop(1.45, 0.65)
	_dust.restart()
	_dust.emitting = true
	Vfx.spawn(get_parent(), "xf_gale_vortex", global_position + Vector2(0, 20),
		{"color": Color(1.0, 0.9, 0.6), "scale": 0.8, "fps": 34})
	Vfx.glints(get_parent(), global_position + Vector2(0, 10), Color(1.0, 0.9, 0.6), 14, 220.0)
	Vfx.light_pulse(get_parent(), global_position, Color(1.0, 0.88, 0.5), 1.6, 0.3, 1.0)
	# linh ảnh BẠCH HỔ vồ xuống + vòng trận 12 con giáp + NHƯ LAI THẦN CHƯỞNG giáng ấn
	Vfx.beast(get_parent(), global_position + Vector2(-30 * facing, -50), "bach_ho", facing < 0)
	Vfx.zodiac_ring(get_parent(), global_position + Vector2(0, 10), 65.0, Color(1.0, 0.9, 0.55), 0.8)
	Vfx.buddha_palm(get_parent(), global_position, true)
	get_tree().call_group("level", "weather_surge", "ho")
	var dmg := PLUNGE_DAMAGE * Game.sword_mult()
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Node2D and e.has_method("take_damage"):
			var d: Vector2 = e.global_position - global_position
			if absf(d.x) <= PLUNGE_RADIUS and absf(d.y) <= 90.0:
				e.take_damage(dmg, signi(int(d.x)) if d.x != 0.0 else facing)
	velocity = Vector2(0, -260.0)   # nảy nhẹ sau cú dậm

## Vạn Kiếm Hộ Thân (Kiếm Trận Đồ): kiếm trận nổ quanh thân — giải vây khi bị bu
func _qi_nova() -> void:
	if not Game.spend_qi(NOVA_COST):
		return
	_play_once("cast")
	shake(0.4)
	Game.hitstop(0.06)
	Audio.sfx("qi_blast", 0.8)
	Vfx.spawn(get_parent(), "xf_lotus", global_position + Vector2(0, 36),
		{"color": QI, "scale": 0.8, "fps": 26, "anchor": "bottom"})
	Vfx.spawn(get_parent(), "xf_gale_vortex", global_position,
		{"color": Color(0.7, 0.95, 1.0), "scale": 0.95, "fps": 30})
	Vfx.glints(get_parent(), global_position + Vector2(0, -10), Color(0.75, 0.95, 1.0), 22, 280.0)
	Vfx.light_pulse(get_parent(), global_position, QI, 1.9, 0.35, 1.2)
	# linh ảnh HUYỀN VŨ + VÒNG 12 CON GIÁP + TRẬN 18 LA HÁN — tam trùng hộ pháp
	Vfx.beast(get_parent(), global_position + Vector2(0, -56), "huyen_vu", facing < 0, Vector2(0, -24))
	Vfx.zodiac_ring(get_parent(), global_position + Vector2(0, -16), 95.0, Color(0.6, 0.95, 1.0), 1.2)
	Vfx.arhat_ring(get_parent(), global_position + Vector2(0, -10))
	get_tree().call_group("level", "weather_surge", "vu")
	var dmg := NOVA_DAMAGE * Game.qi_blast_mult()
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Node2D and e.has_method("take_damage"):
			var d: Vector2 = e.global_position - global_position
			if d.length() <= NOVA_RADIUS:
				e.take_damage(dmg, signi(int(d.x)) if d.x != 0.0 else facing)

## Thanh Long Thăng Thiên (Phong Lôi Châu): vọt lên chém xoáy — trúng mọi địch phía trên
func _rising_dragon() -> void:
	attack_time_left = 0.0
	_set_stance(false, false)
	velocity = Vector2(facing * 120.0, RISE_VELOCITY)
	invuln = maxf(invuln, 0.3)   # rồng lên trời — xuyên qua đòn trong tích tắc
	_play_once("jump")
	shake(0.3)
	Audio.sfx("slash", 1.2)
	Audio.sfx("qi_blast", 1.4)
	_spawn_afterimage(Color(1.0, 0.9, 0.6, 0.6))
	for i in 3:
		var arc := Vfx.spawn(get_parent(), "xf_moon_arc",
			global_position + Vector2(0, -18.0 - 30.0 * i),
			{"color": Color(0.75, 1.0, 0.95, 0.9 - 0.15 * i), "scale": 0.55, "fps": 26 + i * 3})
		if arc:
			arc.rotation = -PI / 2.0 + (i - 1) * 0.35   # quạt xoáy lên
	Vfx.glints(get_parent(), global_position + Vector2(0, -40), Color(1.0, 0.92, 0.6), 16, 240.0)
	Vfx.light_pulse(get_parent(), global_position + Vector2(0, -30), Color(0.8, 1.0, 0.9), 1.6, 0.3, 0.9)
	# linh ảnh THANH LONG quấn quanh người bay lên
	Vfx.beast(get_parent(), global_position + Vector2(0, -40), "thanh_long", facing < 0, Vector2(0, -110))
	get_tree().call_group("level", "weather_surge", "long")
	var dmg := ATTACK_DAMAGE * 1.2 * Game.sword_mult()
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Node2D and e.has_method("take_damage"):
			var d: Vector2 = e.global_position - global_position
			if absf(d.x) <= 70.0 and d.y <= 10.0 and d.y >= -160.0:
				e.take_damage(dmg, facing)

## Ngự Kiếm Phi Hành (Ngự Kiếm Quyết): cưỡi kiếm bay tự do — bị đánh là rơi
func _mount_sword() -> void:
	flying = true
	plunging = false
	_set_stance(false, false)
	velocity = Vector2(facing * 160.0, -140.0)
	_fly_spr.visible = true
	_anim_lock = "jump"
	_spr.speed_scale = 1.0
	_spr.play("jump")
	Audio.sfx("qi_blast", 1.3)
	Vfx.glints(get_parent(), global_position + Vector2(0, 20), Color(1.0, 0.9, 0.55), 12, 180.0)
	Vfx.light_pulse(get_parent(), global_position, Color(1.0, 0.9, 0.55), 1.4, 0.3, 0.8)
	Vfx.zodiac_ring(get_parent(), global_position + Vector2(0, 10), 70.0, Color(1.0, 0.9, 0.55), 0.9)
	get_tree().call_group("level", "weather_surge", "long")
	_tech_popup("Ngự Kiếm Phi Hành")

func _dismount() -> void:
	flying = false
	_fly_spr.visible = false
	_anim_lock = ""
	_spr.rotation = 0.0
	Vfx.glints(get_parent(), global_position + Vector2(0, 24), Color(1.0, 0.9, 0.6, 0.7), 6, 110.0)

## Thiên Ngoại Kiếm Vũ (Kiếm Vũ Quyết): mưa kiếm giáng xuống phía trước — bản của NGƯỜI CHƠI
func _sword_rain() -> void:
	if not Game.spend_qi(35.0):
		return
	_tech_popup("Thiên Ngoại Kiếm Vũ")
	Audio.sfx("qi_blast", 0.9)
	shake(0.3)
	# linh ảnh CHU TƯỚC xoè cánh trên đầu — mưa kiếm là lông vũ của nó
	Vfx.beast(get_parent(), global_position + Vector2(40 * facing, -70), "chu_tuoc", facing < 0, Vector2(30 * facing, -30))
	get_tree().call_group("level", "weather_surge", "tuoc")
	var gy := global_position.y + 70.0
	for i in 4:
		_rain_strike(Vector2(global_position.x + (90.0 + i * 110.0) * facing, gy), i * 0.12)

func _rain_strike(pos: Vector2, delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	if not is_inside_tree():
		return
	Vfx.spawn(get_parent(), "xf_sword_rain", pos,
		{"color": Color(0.6, 0.95, 1.0), "scale": 0.6, "fps": 26, "anchor": "bottom"})
	Audio.sfx("slash", randf_range(0.9, 1.15))
	var dmg := 22.0 * Game.qi_blast_mult()
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Node2D and e.has_method("take_damage"):
			var d: Vector2 = e.global_position - pos
			if absf(d.x) < 70.0 and absf(d.y) < 120.0:
				e.take_damage(dmg, signi(int(d.x)) if d.x != 0.0 else facing)

# ════════ BÍ KÍP PHÍM ĐẠO — mỗi phím trống một chiêu, mở dần theo tiến trình ════════
var _bk_cd := {}   # letter -> thời gian hồi còn lại

func _tick_bikip(delta: float) -> void:
	for k in _bk_cd.keys():
		_bk_cd[k] = maxf(0.0, _bk_cd[k] - delta)
	for k in Game.KEY_SKILLS:
		if Input.is_action_just_pressed("bk_" + k) and Game.key_skills.get(k, false) \
				and _bk_cd.get(k, 0.0) <= 0.0 and not _dead:
			_cast_bikip(k)
			break

func _cast_bikip(k: String) -> void:
	var meta: Dictionary = Game.KEY_SKILLS[k]
	var gp := global_position
	match k:
		"r":   # Liệt Diễm Phá — bùng lửa trước mặt
			if not Game.spend_qi(18.0): return
			_bk_cd[k] = 6.0
			Vfx.spawn(get_parent(), "xf_gale_vortex", gp + Vector2(90 * facing, -10), {"color": Color(1.2, 0.5, 0.3), "scale": 0.7, "fps": 32})
			Vfx.light_pulse(get_parent(), gp + Vector2(90 * facing, -10), Color(1.2, 0.5, 0.3), 1.6, 0.3, 0.9)
			get_tree().call_group("level", "weather_surge", "tuoc")
			_aoe_dmg(gp + Vector2(100 * facing, 0), 130.0, 30.0 * Game.sword_mult())
		"f":   # Phong Nhận Song Phi — kiếm khí HAI hướng
			if not Game.spend_qi(16.0): return
			_bk_cd[k] = 5.0
			for d in [1, -1]:
				var bl := preload("res://scripts/QiBlast.gd").new()
				bl.setup(d)
				bl.global_position = gp + Vector2(36 * d, -10)
				get_parent().add_child(bl)
		"g":   # Giáng Lôi — sét đánh địch gần nhất
			if not Game.spend_qi(20.0): return
			_bk_cd[k] = 7.0
			var tgt := _nearest_foe(520.0)
			if tgt:
				Game.flash(Color(0.9, 0.95, 1.0), 0.22, 0.3)
				Vfx.spawn(get_parent(), "xf_sword_rain", tgt.global_position + Vector2(0, 30), {"color": Color(0.8, 0.9, 1.0), "scale": 0.7, "fps": 30, "anchor": "bottom"})
				Vfx.light_pulse(get_parent(), tgt.global_position, Color(0.85, 0.92, 1.0), 2.0, 0.3, 1.0)
				tgt.take_damage(36.0 * Game.qi_blast_mult(), facing)
		"b":   # Bạo Khí Trường — nổ khí quanh thân
			if not Game.spend_qi(22.0): return
			_bk_cd[k] = 7.0
			Vfx.spawn(get_parent(), "xf_gale_vortex", gp, {"color": Color(0.7, 0.95, 1.0), "scale": 0.8, "fps": 30})
			shake(0.3)
			_aoe_dmg(gp, 110.0, 18.0 * Game.qi_blast_mult())
		"h":   # Hồi Xuân Thuật — PHẬT ĐÀ hiện thân từ bi
			if not Game.spend_qi(45.0): return
			_bk_cd[k] = 16.0
			Game.heal(Game.max_hp * 0.3)
			Vfx.spawn(get_parent(), "xf_ascend", gp + Vector2(0, 36), {"color": Color(0.6, 1.0, 0.7), "scale": 0.5, "fps": 24, "anchor": "bottom"})
			Vfx.buddha(get_parent(), gp + Vector2(0, -90))
		"m":   # Mê Ảnh Phân Thân
			if not Game.spend_qi(20.0): return
			_bk_cd[k] = 9.0
			invuln = maxf(invuln, 1.0)
			for i in 4:
				_spawn_afterimage(Color(0.7, 0.9, 1.0, 0.55))
		"u":   # Uy Long Hống — gầm chấn lùi
			if not Game.spend_qi(25.0): return
			_bk_cd[k] = 9.0
			shake(0.5)
			Game.hitstop(0.05)
			Vfx.light_pulse(get_parent(), gp, Color(1.0, 0.8, 0.5), 2.0, 0.4, 1.3)
			_aoe_dmg(gp, 220.0, 6.0)
		"o":   # Oanh Thiên Chưởng — NHƯ LAI THẦN CHƯỞNG dội ngược lên trời
			if not Game.spend_qi(26.0): return
			_bk_cd[k] = 7.0
			var ua := Vfx.spawn(get_parent(), "xf_moon_arc", gp + Vector2(0, -70), {"color": Color(1.0, 0.9, 0.6), "scale": 0.8, "fps": 26})
			if ua: ua.rotation = -PI / 2.0
			Vfx.buddha_palm(get_parent(), gp, false)
			_aoe_dmg(gp + Vector2(0, -110), 120.0, 30.0 * Game.sword_mult())
		"n":   # Ngũ Lôi Oanh Đỉnh — KIM CANG hộ pháp giáng lôi
			if not Game.spend_qi(38.0): return
			_bk_cd[k] = 12.0
			get_tree().call_group("level", "weather_surge", "long")
			Vfx.vajra_pair(get_parent(), gp)
			for i in 5:
				_rain_strike(Vector2(gp.x + (70.0 + i * 100.0) * facing, gp.y + 60.0), i * 0.1)
		"i":   # Ẩn Nhẫn Thuật
			if not Game.spend_qi(24.0): return
			_bk_cd[k] = 12.0
			invuln = maxf(invuln, 2.0)
			_spr.modulate.a = 0.4
			var tw := create_tween()
			tw.tween_interval(1.8)
			tw.tween_property(_spr, "modulate:a", 1.0, 0.25)
		"y":   # Nguyệt Hoa Chú — hút linh lực trời đất
			_bk_cd[k] = 20.0
			Game.restore_qi(40.0)
			Vfx.glints(get_parent(), gp + Vector2(0, -20), Color(0.8, 0.95, 1.0), 16, 200.0)
		"v":   # Vạn Vật Trì Hoãn — thời gian chậm
			if not Game.spend_qi(30.0): return
			_bk_cd[k] = 18.0
			Engine.time_scale = 0.55
			var tm := get_tree().create_timer(1.6, true, false, true)
			tm.timeout.connect(func () -> void: Engine.time_scale = 1.0)
		"z":   # Tọa Vong Hoán Nguyên — đốt khí huyết đổi linh lực
			_bk_cd[k] = 15.0
			Game.take_damage(Game.max_hp * 0.15)
			Game.restore_qi(Game.max_qi)
			Vfx.light_pulse(get_parent(), gp, Color(1.0, 0.5, 0.5), 1.4, 0.3, 0.8)
		"q":   # Quy Tức Thuật — nhập định tức thì
			_bk_cd[k] = 10.0
			_idle_t = 5.0
			resting = true
	_tech_popup(meta.name)

func _aoe_dmg(center: Vector2, radius: float, dmg: float) -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Node2D and e.has_method("take_damage") and e.global_position.distance_to(center) <= radius:
			e.take_damage(dmg, signi(int(e.global_position.x - center.x)) if e.global_position.x != center.x else facing)

func _nearest_foe(rng: float) -> Node2D:
	var best: Node2D = null
	var bd := rng
	for e in get_tree().get_nodes_in_group("enemy"):
		if e is Node2D and e.has_method("take_damage") and not e.get("_dead"):
			var d: float = e.global_position.distance_to(global_position)
			if d < bd:
				bd = d
				best = e
	return best

# ════════ TAM TẠNG PHÁP QUYỂN (Tây Du Ký) — phép kích hoạt ngẫu nhiên ════════
var _cdv_t := 0.0   # Cân Đẩu Vân: tăng tốc tạm

## Địa Sát 72 phép (Ngộ Không) — gọi khi hạ địch: phân thân nổ / cân đẩu vân / tàng hình
func _phep_kill_proc(pos: Vector2) -> void:
	if not Game.has_artifact("dia_sat_72") or randf() > 0.18:
		return
	_tech_popup(Game.learn_phep("ds"))
	match randi() % 3:
		0:
			# Phân Thân: bóng phân thân nổ tại xác địch — lan sát thương
			for i in 3:
				_spawn_afterimage(Color(1.0, 0.85, 0.4, 0.5))
			Vfx.spawn(get_parent(), "xf_gale_vortex", pos, {"color": Color(1.0, 0.85, 0.4), "scale": 0.6, "fps": 30})
			Vfx.glints(get_parent(), pos, Color(1.0, 0.85, 0.4), 10, 180.0)
			for e in get_tree().get_nodes_in_group("enemy"):
				if e is Node2D and e.has_method("take_damage") and e.global_position.distance_to(pos) < 110.0:
					e.take_damage(16.0 * Game.sword_mult(), facing)
		1:
			# Cân Đẩu Vân: thân pháp như mây — tăng tốc 3 giây
			_cdv_t = 3.0
			Vfx.glints(get_parent(), global_position + Vector2(0, 20), Color(1.0, 0.9, 0.55), 12, 160.0)
		2:
			# Tàng Hình: ẩn thân thoát sát — bất tử ngắn
			invuln = maxf(invuln, 1.3)
			_spr.modulate.a = 0.45
			var tw := create_tween()
			tw.tween_interval(1.1)
			tw.tween_property(_spr, "modulate:a", 1.0, 0.25)

## Tên chiêu thức hiện trên đầu — võ học có danh có phận (kungfu-manuscript)
func _tech_popup(txt: String) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 19)
	l.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.05))
	l.z_index = 40
	l.position = global_position + Vector2(-64, -88)
	get_parent().add_child(l)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 26.0, 0.7)
	tw.tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)

# ── Kiếm khí (bắn được chéo/lên khi giữ LÊN) ──
func _fire_qi_blast(aim := Vector2.ZERO) -> void:
	if not Game.spend_qi(QI_BLAST_COST):
		return
	if aim == Vector2.ZERO:
		aim = Vector2(facing, 0)
	_play_once("cast")
	shake(0.12)
	Audio.sfx("qi_blast")
	var blast := preload("res://scripts/QiBlast.gd").new()
	blast.setup_vec(aim)
	blast.global_position = global_position + aim * 40.0 + Vector2(0, -10)
	get_parent().add_child(blast)
	# linh ảnh hộ pháp đòn xa: bắn ngang = 12 CON GIÁP lao theo (xoay vòng chi);
	# bắn chéo/lên = 5 THẦN THÚ thay nhau hiện
	if aim.y == 0.0:
		Vfx.zodiac_charge(get_parent(), global_position + Vector2(-26 * facing, -14), facing)
	else:
		Vfx.beast_cycle(get_parent(), global_position + Vector2(-20 * facing, -30), facing)
	get_tree().call_group("level", "weather_surge", "gust")   # kiếm khí thường: gió nổi nhẹ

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
	# YẾN TỬ XUYÊN LÂM: bấm Chém trong lúc lướt — mũi kiếm đâm xuyên dọc đường
	if not _dash_strike and Input.is_action_just_pressed("attack"):
		_dash_strike = true
		_tech_popup("Yến Tử Xuyên Lâm")
		Audio.sfx("slash", 1.25)
		var arc := Vfx.spawn(get_parent(), "xf_moon_arc", global_position + Vector2(40 * facing, -6),
			{"color": Color(0.8, 1.0, 0.95), "scale": 0.5, "fps": 30, "anchor": "forward", "flip": facing < 0})
		if arc:
			arc.rotation = 0.0
	if _dash_strike:
		var dmg := ATTACK_DAMAGE * 0.9 * Game.sword_mult()
		for e in get_tree().get_nodes_in_group("enemy"):
			if e in _dash_hit or not (e is Node2D) or not e.has_method("take_damage"):
				continue
			var d: Vector2 = e.global_position - global_position
			if absf(d.x) < 80.0 and absf(d.y) < 64.0:
				e.take_damage(dmg, facing)
				_dash_hit.append(e)
				Vfx.sparks(get_parent(), e.global_position + Vector2(0, -16), Color(0.85, 1.0, 0.95), 8, 220.0)
	# LƯU TINH CẢN NGUYỆT (pháp bảo Lưu Tinh Phiến): Kiếm khí trong lúc lướt — quạt 3 đạo
	if Input.is_action_just_pressed("qi_blast") and Game.has_artifact("luu_tinh_phien") \
			and Game.spend_qi(20.0):
		_tech_popup("Lưu Tinh Cản Nguyệt")
		Audio.sfx("qi_blast", 1.1)
		# linh ảnh KỲ LÂN phi nước đại theo đường lướt
		Vfx.beast(get_parent(), global_position + Vector2(-40 * facing, -30), "ky_lan", facing < 0, Vector2(50 * facing, -16))
		get_tree().call_group("level", "weather_surge", "lan")
		for ang in [-0.26, 0.0, 0.26]:
			var blast := preload("res://scripts/QiBlast.gd").new()
			blast.setup_vec(Vector2(facing, 0).rotated(ang))
			blast.global_position = global_position + Vector2(36 * facing, -10)
			get_parent().add_child(blast)
	# rải dư ảnh dọc đường lướt
	_after_t += delta
	if _after_t >= 0.03:
		_after_t = 0.0
		_spawn_afterimage(_dash_ghost_color())
	if dash_time_left <= 0.0:
		is_dashing = false
		_anim_lock = ""
		_dash_strike = false
		_dash_hit.clear()
		velocity.x *= 0.4

# ── Nhận sát thương ──
func take_damage(amount: float, from_dir: int = 0) -> void:
	if invuln > 0.0 or _dead:
		return
	if flying:
		_dismount()   # trúng đòn giữa trời — rơi khỏi kiếm
	# Thiên Cang 36 phép (Bát Giới): trúng đòn có cơ duyên hộ thể
	if Game.has_artifact("thien_cang_36") and randf() < 0.22:
		_tech_popup(Game.learn_phep("tc"))
		invuln = 0.5
		Vfx.vajra_pair(get_parent(), global_position)   # Kim Cang hiện thân đỡ đòn
		Audio.sfx("clank", 0.9)
		Vfx.light_pulse(get_parent(), global_position + Vector2(0, -16), Color(1.0, 0.88, 0.45), 1.6, 0.3, 0.9)
		Vfx.glints(get_parent(), global_position + Vector2(0, -16), Color(1.0, 0.88, 0.45), 12, 200.0)
		if randi() % 2 == 0:
			# Chấn Sơn Hám Địa: chấn lùi mọi địch quanh thân
			for e in get_tree().get_nodes_in_group("enemy"):
				if e is Node2D and e.has_method("take_damage") and e.global_position.distance_to(global_position) < 140.0:
					e.take_damage(8.0, signi(int(e.global_position.x - global_position.x)))
		return   # Hộ Thể Kim Quang — miễn thương lần này
	# THỦ (xuống + lùi): chặn đòn từ PHÍA TRƯỚC — chỉ còn 25% sát thương, không choáng
	if guarding and (from_dir == 0 or from_dir == -facing):
		Game.take_damage(amount * GUARD_REDUCE)
		invuln = 0.25
		velocity.x = -facing * 130.0   # lún nhẹ theo đòn
		shake(0.15)
		Audio.sfx("clank", 1.3)        # tiếng kiếm chặn — vang như kim loại
		var gp := global_position + Vector2(26 * facing, -14)
		Vfx.sparks(get_parent(), gp, Color(0.6, 0.95, 1.0), 10, 220.0)
		Vfx.light_pulse(get_parent(), gp, QI, 1.2, 0.18, 0.5)
		if Game.hp <= 0.0:
			_die()
		return
	Game.take_damage(amount)
	invuln = 0.6
	shake(0.5)
	Vfx.sparks(get_parent(), global_position + Vector2(0, -12), Color(1.0, 0.45, 0.4), 8, 200.0)
	Audio.sfx("hurt")
	Game.hitstop(0.09)
	var kb := from_dir if from_dir != 0 else -facing
	velocity = Vector2(220.0 * kb, -360.0)
	_spr.rotation = -0.22 * kb   # ngã người theo đòn — lean tự hồi trong _update_anim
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
	Game.hitstop(0.16)
	_spr.rotation = 0.0
	_spr.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_play_once("death")
	Audio.sfx("clank", 0.65)   # kiếm tuột tay rơi xuống đá
	Audio.play_music("menu")
	# hồn phách lìa thân — bay lên chậm từng sợi
	for i in 3:
		Vfx.spawn(get_parent(), "xf_soul_wisp",
			global_position + Vector2(randf_range(-18, 18), -10 - i * 14),
			{"color": Color(0.75, 0.9, 1.0, 0.9 - 0.2 * i), "scale": 0.45, "fps": 16 + i * 3})
	Vfx.light_pulse(get_parent(), global_position + Vector2(0, -16), Color(0.8, 0.9, 1.0), 1.1, 0.8, 0.9)
	await get_tree().create_timer(2.0).timeout
	Game.game_over()

func _on_realm_up() -> void:
	# Đột phá cảnh giới — trụ sáng thăng thiên
	Vfx.spawn(get_parent(), "xf_ascend", global_position + Vector2(0, 36),
		{"color": Color(1.0, 0.86, 0.45), "scale": 0.7, "fps": 24, "anchor": "bottom"})
	shake(0.4)
