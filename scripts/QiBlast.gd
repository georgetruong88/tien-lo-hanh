extends Area2D
class_name QiBlast
## Kiếm khí phóng ra: dùng hiệu ứng flying_sword (animated) bay thẳng,
## trúng địch gây sát thương + nổ kĩ xảo rồi biến mất.

const SPEED := 760.0
const DAMAGE := 20.0
const LIFETIME := 1.6
const QI := Color(0.5, 0.88, 1.0)

var _dir := 1
var _life := LIFETIME

func setup(dir: int) -> void:
	_dir = dir

func _ready() -> void:
	var col := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 10.0
	shape.height = 40.0
	col.shape = shape
	col.rotation = PI / 2.0
	add_child(col)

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
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = sf
		spr.scale = Vector2.ONE * 0.42
		spr.modulate = QI
		spr.flip_h = _dir < 0
		spr.play("fly")   # sprite giữ blend đặc — phải đọc được trên nền mây trắng; glow do PointLight
		add_child(spr)
	add_child(Vfx.point_light(QI, 0.55, 1.2))

	monitoring = true
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position.x += SPEED * _dir * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()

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
