extends Node
## Game — autoload singleton.
## Quản lý: input map, chỉ số nhân vật, cảnh giới tu luyện, chuyển màn, lưu/đọc game.
## Là nguồn dữ liệu trung tâm; HUD và các màn đều đọc/ghi qua đây.

signal stats_changed       ## phát khi HP / Linh lực / linh thạch đổi
signal realm_changed       ## phát khi thăng cảnh giới

# ── Cảnh giới tu luyện (giống Hercules mạnh dần qua thử thách) ──
const REALMS := [
	"Luyện Khí",   # Qi Condensation
	"Trúc Cơ",     # Foundation Establishment
	"Kim Đan",     # Golden Core
	"Nguyên Anh",  # Nascent Soul
	"Hóa Thần",    # Spirit Severing
	"Luyện Hư",    # Void Refinement
	"Hợp Thể",     # Body Integration
	"Đại Thừa",    # Great Ascension
	"Độ Kiếp",     # Tribulation
]

# ── Chỉ số nhân vật (lưu ở singleton để HUD bám theo & giữ qua các màn) ──
var max_hp: float = 100.0
var hp: float = 100.0
var max_qi: float = 100.0
var qi: float = 100.0
var spirit_stones: int = 0        # linh thạch (tiền tệ)
var realm_index: int = 0
var cultivation: float = 0.0      # linh khí đã hấp thu trong cảnh giới hiện tại
var cultivation_needed: float = 100.0

# ── Khả năng mở khoá theo cảnh giới ──
var can_double_jump: bool = true  # mở sẵn từ đầu cho cảm giác platformer mượt
var can_qi_blast: bool = true
var can_dash: bool = true

var _fade: ColorRect

func _ready() -> void:
	_setup_input()
	_build_fade()

func _build_fade() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 100
	add_child(cl)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_fade)

func _setup_input() -> void:
	# Cấu hình phím bằng code (dùng physical_keycode nên không phụ thuộc layout bàn phím)
	_bind("move_left",  [KEY_A, KEY_LEFT])
	_bind("move_right", [KEY_D, KEY_RIGHT])
	_bind("jump",       [KEY_SPACE, KEY_W, KEY_UP])
	_bind("down",       [KEY_S, KEY_DOWN])
	_bind("attack",     [KEY_J, KEY_X])
	_bind("qi_blast",   [KEY_K, KEY_C])
	_bind("dash",       [KEY_L, KEY_SHIFT])
	_bind("interact",   [KEY_E, KEY_ENTER])
	_bind("pause",      [KEY_ESCAPE, KEY_P])

func _bind(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

# ── API chỉ số ──
func take_damage(amount: float) -> void:
	hp = clampf(hp - amount, 0.0, max_hp)
	stats_changed.emit()
	if hp <= 0.0:
		_on_player_died()

func heal(amount: float) -> void:
	hp = clampf(hp + amount, 0.0, max_hp)
	stats_changed.emit()

func spend_qi(amount: float) -> bool:
	if qi < amount:
		return false
	qi = clampf(qi - amount, 0.0, max_qi)
	stats_changed.emit()
	return true

func restore_qi(amount: float) -> void:
	qi = clampf(qi + amount, 0.0, max_qi)
	stats_changed.emit()

func add_spirit_stones(n: int) -> void:
	spirit_stones += n
	stats_changed.emit()

func absorb_cultivation(amount: float) -> void:
	cultivation += amount
	while cultivation >= cultivation_needed and realm_index < REALMS.size() - 1:
		cultivation -= cultivation_needed
		_advance_realm()
	stats_changed.emit()

func _advance_realm() -> void:
	realm_index += 1
	cultivation_needed *= 1.6
	# Thăng cảnh giới → tăng tiềm lực (hồi đầy, giống Hercules mạnh lên)
	max_hp += 25.0
	max_qi += 20.0
	hp = max_hp
	qi = max_qi
	Audio.sfx("breakthrough")
	realm_changed.emit()
	stats_changed.emit()

func current_realm_name() -> String:
	return REALMS[realm_index]

func _on_player_died() -> void:
	# Tạm thời: hồi sinh về menu. M2+ sẽ có màn hình thua.
	reset_run()
	change_scene("res://scenes/MainMenu.tscn")

func reset_run() -> void:
	max_hp = 100.0
	hp = 100.0
	max_qi = 100.0
	qi = 100.0
	spirit_stones = 0
	realm_index = 0
	cultivation = 0.0
	cultivation_needed = 100.0
	stats_changed.emit()

# ── Juice: hit-stop (khựng khung giây lát khi va chạm mạnh) ──
var _hitstop_busy := false
func hitstop(sec: float) -> void:
	if _hitstop_busy:
		return
	_hitstop_busy = true
	Engine.time_scale = 0.04
	# timer bỏ qua time_scale để đếm theo thời gian thực
	await get_tree().create_timer(sec, true, false, true).timeout
	Engine.time_scale = 1.0
	_hitstop_busy = false

# ── Chuyển màn (có fade) ──
func change_scene(path: String) -> void:
	Engine.time_scale = 1.0
	if _fade:
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.35)
		await tw.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	if _fade:
		var tw2 := create_tween()
		tw2.tween_property(_fade, "color:a", 0.0, 0.35)
