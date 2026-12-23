extends Area2D
class_name QiBlast
## Kiếm khí phóng ra: dùng hiệu ứng flying_sword (animated) bay thẳng,
## trúng địch gây sát thương + nổ kĩ xảo rồi biến mất.

const SPEED := 760.0
const DAMAGE := 20.0
const LIFETIME := 1.6
const QI := Color(0.5, 0.88, 1.0)

const GOLD := Color(1.0, 0.85, 0.45)   # dạng Phá Thiên Nhất Kiếm (xuyên thấu)

var _dir := 1
var _vec := Vector2.RIGHT   # hướng bay (chuẩn hoá) — hỗ trợ bắn chéo/lên
var _life := LIFETIME
var _spr: AnimatedSprite2D
var _tint := QI
var _trail_t := 0.0

func setup(dir: int) -> void:
	_dir = dir
	_vec = Vector2(dir, 0)

func setup_vec(v: Vector2) -> void:
	_vec = v.normalized() if v.length() > 0.0 else Vector2.RIGHT
	_dir = -1 if _vec.x < 0.0 else 1

func _ready() -> void:
	var col := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 10.0
	shape.height = 40.0
	col.shape = shape
	col.rotation = _vec.angle() + PI / 2.0   # capsule nằm dọc hướng bay
	add_child(col)

	# Phá Thiên Nhất Kiếm: kiếm khí vàng kim, lớn hơn
	var pierce := Game.qi_blast_pierce()
	_tint = GOLD if pierce else QI
	# hình kiếm khí = hiệu ứng flying_sword lặp
	var tex: Texture2D = load("res://assets/xianxia/fx/xf_flying_sword.png")
	if tex:
		var cell := tex.get_height()
		var n := int(tex.get_width() / cell)
		var sf := SpriteFrames.new()
		sf.remove_animation("default")
		sf.add_animation("fly")
		sf.set_animation_speed("fly", 28.0)
		for i in n:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * cell, 0, cell, cell)
			sf.add_frame("fly", at)
		_spr = AnimatedSprite2D.new()
		_spr.sprite_frames = sf
		_spr.scale = Vector2.ONE * (0.52 if pierce else 0.42)
		_spr.modulate = _tint
		_spr.flip_h = _dir < 0
		# bắn chéo/lên: xoay mũi kiếm theo hướng bay (flip lo chiều ngang, rotation lo góc)
		if _vec.y != 0.0:
			_spr.rotation = _vec.angle() if _dir > 0 else atan2(-_vec.y, -_vec.x)
		_spr.play("fly")   # sprite giữ blend đặc — phải đọc được trên nền mây trắng; glow do PointLight
		add_child(_spr)
	add_child(Vfx.point_light(_tint, 0.55, 1.2))

	monitoring = true
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position += SPEED * _vec * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	# vệt sáng đuôi kiếm: dư ảnh cộng màu phai dần
	_trail_t += delta
	if _trail_t >= 0.035 and _spr and _spr.sprite_frames:
		_trail_t = 0.0
		var tex := _spr.sprite_frames.get_frame_texture(_spr.animation, _spr.frame)
		if tex and get_parent():
			var g := Sprite2D.new()
			g.texture = tex
			g.global_position = global_position
			g.scale = _spr.scale
			g.flip_h = _spr.flip_h
			g.rotation = _spr.rotation
			g.modulate = Color(_tint.r, _tint.g, _tint.b, 0.45)
			g.material = Vfx.add_material()
			g.z_index = 19
			get_parent().add_child(g)
			var tw := g.create_tween()
			tw.tween_property(g, "modulate:a", 0.0, 0.22)
			tw.tween_callback(g.queue_free)

func _on_body_entered(b: Node) -> void:
	if b.is_in_group("enemy") and b.has_method("take_damage"):
		b.take_damage(DAMAGE * Game.qi_blast_mult(), _dir)
		# Phá Thiên Nhất Kiếm: kiếm khí xuyên thấu, không biến mất khi trúng địch
		if Game.qi_blast_pierce():
			Vfx.spawn(get_parent(), "xf_ink_splash", global_position, {"color": QI, "scale": 0.35, "fps": 30})
		else:
			_impact()
	elif b.is_in_group("world"):
		_impact()

func _impact() -> void:
	Vfx.spawn(get_parent(), "xf_ink_splash", global_position, {"color": QI, "scale": 0.45, "fps": 30})
	queue_free()
