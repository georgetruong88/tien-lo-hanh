extends Area2D
class_name Pickup
## Vật phẩm nhặt: linh khí (tu luyện), đan dược (hồi máu), linh thạch.
## Hình = hiệu ứng pill_light phát sáng, bồng bềnh + quầng sáng; nhặt có VFX + thu nhỏ.

enum Kind { LINH_KHI, DAN_DUOC, LINH_THACH, PHAP_BAO }

@export var kind: Kind = Kind.LINH_KHI
@export var amount: float = 20.0
@export var artifact_id := ""      # PHAP_BAO: id trong Game.ARTIFACTS — nhặt mở tuyệt kĩ

var _t := 0.0
var _base_y := 0.0
var _spr: AnimatedSprite2D
var _glow: PointLight2D
var _tint := Color(0.6, 0.9, 1.0)

func _ready() -> void:
	match kind:
		Kind.LINH_KHI:   _tint = Color(0.55, 0.9, 1.0)
		Kind.DAN_DUOC:   _tint = Color(1.0, 0.8, 0.35)  # vàng kim đan — đỏ dành riêng cho nguy hiểm
		Kind.LINH_THACH: _tint = Color(0.7, 1.0, 0.65)
		Kind.PHAP_BAO:   _tint = Color(1.0, 0.92, 0.6)  # pháp bảo — vàng kim rực

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 18.0
	col.shape = shape
	add_child(col)

	_spr = AnimatedSprite2D.new()
	_spr.sprite_frames = _loop_frames("xf_pill_light", 22.0)
	_spr.scale = Vector2.ONE * 0.22
	_spr.modulate = _tint
	_spr.play("loop")
	add_child(_spr)

	_glow = Vfx.point_light(_tint, 0.45, 0.8)
	add_child(_glow)

	# PHÁP BẢO: icon hiện vật nổi trong quầng + glow to hơn — phải thấy "đây là đồ xịn" từ xa
	if kind == Kind.PHAP_BAO:
		_spr.modulate.a = 0.5
		_glow.texture_scale = 0.75
		_glow.energy = 1.1
		var meta: Dictionary = Game.ARTIFACTS.get(artifact_id, {})
		var icon: Texture2D = load("res://assets/xianxia/icons/%s.png" % meta.get("icon", "icon_xianxia_blade_01_00"))
		if icon:
			var ic := Sprite2D.new()
			ic.texture = icon
			ic.scale = Vector2.ONE * (30.0 / icon.get_width())
			add_child(ic)

	_base_y = position.y
	body_entered.connect(_on_body)

func _process(delta: float) -> void:
	_t += delta
	position.y = _base_y + sin(_t * 3.0) * 7.0
	if _spr:
		var pulse := 1.0 + sin(_t * 4.0) * 0.12
		_spr.scale = Vector2.ONE * 0.22 * pulse
	if _glow:
		_glow.energy = 0.65 + sin(_t * 4.0) * 0.25

func _on_body(b: Node) -> void:
	if not b.is_in_group("player"):
		return
	# Sa Môn 18 phép (Sa Tăng): nhặt vật phẩm có cơ duyên NHÂN ĐÔI
	if kind != Kind.PHAP_BAO and Game.has_artifact("sa_mon_18") and randf() < 0.25:
		amount *= 2.0
		Vfx.light_pulse(get_parent(), global_position, _tint, 1.5, 0.35, 0.8)
		get_tree().call_group("player", "_tech_popup", Game.learn_phep("sm"))
	match kind:
		Kind.LINH_KHI:   Game.absorb_cultivation(amount)
		Kind.DAN_DUOC:   Game.heal(amount)
		Kind.LINH_THACH: Game.add_spirit_stones(int(amount))
		Kind.PHAP_BAO:
			Game.grant_artifact(artifact_id)
			# nghi thức nhận pháp bảo: trụ sáng thăng thiên + lấp lánh
			Vfx.spawn(get_parent(), "xf_ascend", global_position + Vector2(0, 20),
				{"color": _tint, "scale": 0.6, "fps": 24, "anchor": "bottom"})
			Vfx.glints(get_parent(), global_position, _tint, 16, 200.0)
			Vfx.light_pulse(get_parent(), global_position, _tint, 1.8, 0.5, 1.0)
	Vfx.spawn(get_parent(), "xf_pill_light", global_position, {"color": _tint, "scale": 0.5, "fps": 30})
	Vfx.sparks(get_parent(), global_position, _tint, 8, 160.0)
	Audio.sfx("pickup")
	queue_free()

func _loop_frames(sheet: String, fps: float) -> SpriteFrames:
	var tex: Texture2D = load("res://assets/xianxia/fx/" + sheet + ".png")
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("loop")
	sf.set_animation_loop("loop", true)
	sf.set_animation_speed("loop", fps)
	if tex:
		var cell := tex.get_height()
		var n := int(tex.get_width() / cell)
		for i in n:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * cell, 0, cell, cell)
			sf.add_frame("loop", at)
	return sf
