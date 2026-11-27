extends Node
class_name Vfx
## Hệ thống kĩ xảo: cắt sheet hiệu ứng (256px/cell, trắng→xám tint được) thành
## animation một-lần, phát tại vị trí rồi tự huỷ. Dùng cho chém, kiếm khí, va chạm,
## đột phá cảnh giới, nhặt đồ...

const FX := "res://assets/xianxia/fx/"
static var _cache := {}   # sheet -> SpriteFrames (dựng 1 lần, tái dùng)

## opts: color, scale, fps, flip(bool), anchor("center"/"forward"/"bottom"), z
static func spawn(parent: Node, sheet: String, pos: Vector2, opts := {}) -> AnimatedSprite2D:
	if parent == null or not parent.is_inside_tree():
		return null
	var sf := _frames_for(sheet, float(opts.get("fps", 26.0)))
	if sf == null:
		return null
	var cell := sf.get_frame_texture("fx", 0).get_height()
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sf
	spr.modulate = opts.get("color", Color(1, 1, 1))
	spr.scale = Vector2.ONE * float(opts.get("scale", 1.0))
	spr.z_index = int(opts.get("z", 20))
	spr.flip_h = bool(opts.get("flip", false))

	var anchor: String = opts.get("anchor", "center")
	match anchor:
		"forward":
			spr.offset.x = (cell / 2.0) * (-1.0 if spr.flip_h else 1.0)
		"bottom":
			spr.offset.y = -cell / 2.0
		_:
			pass
	spr.position = pos
	parent.add_child(spr)
	spr.play("fx")
	spr.animation_finished.connect(spr.queue_free)
	return spr

static func _frames_for(sheet: String, fps: float) -> SpriteFrames:
	var key := "%s@%s" % [sheet, fps]
	if _cache.has(key):
		return _cache[key]
	var tex: Texture2D = load(FX + sheet + ".png")
	if tex == null:
		push_warning("[Vfx] missing " + sheet)
		return null
	var cell := tex.get_height()
	var n := int(tex.get_width() / cell)
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("fx")
	sf.set_animation_loop("fx", false)
	sf.set_animation_speed("fx", fps)
	for i in n:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cell, 0, cell, cell)
		sf.add_frame("fx", at)
	_cache[key] = sf
	return sf
