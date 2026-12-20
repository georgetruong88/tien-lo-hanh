extends Node2D
class_name Npc
## NPC tương tác: đứng idle, hiện dấu "E" khi tới gần, bấm E để thoại.

@export var frames_path := "res://assets/frames/hero_staffbeggar.tres"
@export var npc_name := "Túy Kiếm Tiên"
@export var voice := "voice_master"
@export var sprite_scale := 1.15
@export var face := -1

var lines: Array = []       # mảng chuỗi lời thoại
var on_done: Callable = Callable()
var _in_range := false
var _spr: AnimatedSprite2D
var _prompt: Label
var _t := 0.0

func _ready() -> void:
	add_to_group("npc")
	_build()

func _build() -> void:
	_spr = AnimatedSprite2D.new()
	_spr.sprite_frames = load(frames_path)
	_spr.scale = Vector2(sprite_scale, sprite_scale)
	_spr.offset = Vector2(0, -6)
	_spr.flip_h = face < 0
	if _spr.sprite_frames and _spr.sprite_frames.has_animation("idle"):
		_spr.play("idle")
	add_child(_spr)

	var shadow := Vfx.blob_shadow(0.95)
	shadow.position = Vector2(0, 62)
	add_child(shadow)

	var area := Area2D.new()
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 80.0
	cs.shape = sh
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_enter)
	area.body_exited.connect(_on_exit)

	_prompt = Label.new()
	_prompt.text = "E"
	_prompt.position = Vector2(-12, -96)
	_prompt.add_theme_font_size_override("font_size", 26)
	_prompt.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	_prompt.add_theme_constant_override("outline_size", 5)
	_prompt.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.2))
	_prompt.visible = false
	add_child(_prompt)

func _process(delta: float) -> void:
	if _prompt and _prompt.visible:
		_t += delta
		_prompt.position.y = -96 + sin(_t * 4.0) * 5.0
	if _in_range:
		# quay mặt về phía nhân vật chính khi ở gần
		var ps := get_tree().get_nodes_in_group("player")
		if ps.size() > 0:
			_spr.flip_h = ps[0].global_position.x < global_position.x
	if _in_range and not Dialogue.is_busy() and not Dialogue.just_closed() \
			and Input.is_action_just_pressed("interact"):
		_talk()

func _on_enter(b: Node) -> void:
	if b.is_in_group("player"):
		_in_range = true
		_prompt.visible = true

func _on_exit(b: Node) -> void:
	if b.is_in_group("player"):
		_in_range = false
		_prompt.visible = false

func _talk() -> void:
	var arr: Array = []
	for t in lines:
		arr.append({"speaker": npc_name, "text": t, "voice": voice})
	if on_done.is_valid():
		if not Dialogue.finished.is_connected(_relay):
			Dialogue.finished.connect(_relay, CONNECT_ONE_SHOT)
	Dialogue.show_lines(arr)

func _relay() -> void:
	if on_done.is_valid():
		on_done.call()
