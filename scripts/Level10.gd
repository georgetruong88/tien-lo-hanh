extends LevelBase
## Màn 10 — "Đoạn Hồn Nhai" — CHƯƠNG CUỐI (~15 phút, redesign 12/2026).
## Đường hành hương cuối cùng qua tàn tích tiên môn (gauntlet ~2/3 màn)
## → ĐẤU TRƯỜNG KÍN: Ma Kiếm Tiên. Bia trận ngay trước cửa boss.

const WOLF := {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 175.0, "attack_damage": 25.0, "chase_mult": 1.5}
const JIANG := {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 215.0, "attack_damage": 25.0, "move_speed": 82.0, "col_size": Vector2(44, 60), "sprite_scale": 0.95}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 190.0, "attack_damage": 25.0, "move_speed": 138.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const BAT := {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 100.0, "attack_damage": 24.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 410.0}
const DECOS := [["bg_xianxia_deco_01_02", 0.42], ["bg_xianxia_deco_01_05", 0.44]]

var _boss: Boss

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.10, 0.08, 0.22), Color(0.42, 0.20, 0.30))
	build_depth_background("01")
	build_ambient(Color(0.8, 0.5, 0.9, 0.8))   # tàn tro tím
	add_hud()
	set_spawn(Vector2(180, 400))

	# ═══ Hồi 1 — TÀN TÍCH TIÊN MÔN: hành lang ma khí ═══
	var r1 := cursor_x
	var m1 := seg_run(1250)
	decorate(r1, cursor_x, DECOS, 450.0)
	spawn_pickup(Vector2(420, 500), Pickup.Kind.LINH_KHI, 36)
	mob_at(m1 - 100, SWORD)
	mob_at(m1 + 260, WOLF)
	seg_gap(160)
	var m2 := seg_run(820)
	mob_at(m2 - 60, JIANG)
	mob_at(m2 + 200, BAT)
	spawn_pickup(Vector2(m2 + 360, 500), Pickup.Kind.DAN_DUOC, 60)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — CẦU VONG HỒN: đảo gãy + trận pháp vệ binh cuối ═══
	seg_gap(170)
	var i1 := cursor_x
	seg_isles(3, 300, 170)
	mob_at(i1 + 150, BAT)
	spawn_pickup(Vector2(cursor_x - 150, 490), Pickup.Kind.LINH_KHI, 36)
	seg_gap(160)
	var a1 := cursor_x
	seg_run(1020)
	add_arena(a1 + 80, cursor_x - 80, [
		[JIANG, SWORD],
		[WOLF, BAT, SWORD],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — DỐC ĐOẠN HỒN: leo lên miệng nhai + linh tuyền quyết chiến ═══
	seg_steps(4, 75, 250, true)
	var top := cursor_x
	add_ground(cursor_x, 260, 900, 520)
	cursor_x += 900
	spawn_enemy(Vector2(top + 240, 200), SWORD)
	spawn_enemy(Vector2(top + 540, 200), JIANG)
	spawn_pickup(Vector2(top + 400, 198), Pickup.Kind.DAN_DUOC, 60)
	seg_steps(2, 75, 250, false)
	var m3 := seg_run(760)
	add_spring(m3)              # hồi đầy — nghi thức trước cửa tử
	add_checkpoint(m3 + 220)    # bia trận NGAY TRƯỚC cửa boss
	spawn_pickup(Vector2(m3 + 300, 500), Pickup.Kind.LINH_KHI, 36)

	# ═══ Hồi 4 — ĐẤU TRƯỜNG ĐOẠN HỒN NHAI: Ma Kiếm Tiên ═══
	seg_gap(140)
	var ax := cursor_x
	seg_run(1720)
	add_barrier(ax + 1680, -200, 40, 900)      # vách cuối đấu trường
	# bệ né đòn trong đấu trường
	add_ground(ax + 380, 430, 150, 26, Color(0.3, 0.34, 0.46))
	add_ground(ax + 820, 400, 150, 26, Color(0.3, 0.34, 0.46))
	add_prop("bg_xianxia_deco_01_02", Vector2(ax + 120, GY), 0.42)
	add_prop("bg_xianxia_deco_01_05", Vector2(ax + 1080, GY), 0.45, true)
	spawn_pickup(Vector2(ax + 420, 400), Pickup.Kind.DAN_DUOC, 40)
	spawn_pickup(Vector2(ax + 1180, 400), Pickup.Kind.DAN_DUOC, 40)
	_boss = Boss.new()
	_boss.position = Vector2(ax + 1200, 420)
	add_child(_boss)
	_boss.defeated.connect(_on_boss_defeated)
	# cửa trận đóng sau lưng khi bước vào đấu trường
	var gate_trigger := Area2D.new()
	gate_trigger.position = Vector2(ax + 260, GY - 140)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(60, 280)
	cs.shape = rect
	gate_trigger.add_child(cs)
	var st := {"shut": false}
	gate_trigger.body_entered.connect(func (b: Node) -> void:
		if st.shut or not b.is_in_group("player"):
			return
		st.shut = true
		add_barrier(ax + 60, -200, 40, 900)   # trận môn đóng — tử chiến
		Audio.cue("cue_boss_intro")
		Vfx.light_pulse(_world_root, Vector2(ax + 80, GY - 140), Color(0.8, 0.3, 0.9), 1.8, 0.5, 1.2))
	add_child(gate_trigger)

	spawn_player()
	Audio.play_music("dark")
	title_card("Đoạn Hồn Nhai", Color(1.0, 0.82, 0.85), Color(0.15, 0.05, 0.12))

func _on_boss_defeated() -> void:
	Audio.play_music("menu")
	await get_tree().create_timer(1.0).timeout
	Dialogue.show_lines([
		{"speaker": "", "text": "Ma Kiếm Tiên gục xuống, mảnh hồn tan vào thân thể Lý Huyền.", "voice": "voice_narrator"},
		{"speaker": "Lý Huyền", "text": "Sức mạnh này... ta đã tiến thêm một bước trên Tiên Lộ.", "voice": "voice_hero"},
		{"speaker": "Túy Kiếm Tiên", "text": "Khá lắm tiểu tử. Nhưng đây mới chỉ là khởi đầu. Con đường phi thăng còn dài...", "voice": "voice_master"},
		{"speaker": "", "text": "— Hết Chương Một —", "voice": "voice_narrator"},
	])
	if not Dialogue.finished.is_connected(_to_menu):
		Dialogue.finished.connect(_to_menu, CONNECT_ONE_SHOT)

func _to_menu() -> void:
	Game.change_scene("res://scenes/MainMenu.tscn")
