extends LevelBase
## Màn 1 — "Thanh Vân Sơn Lộ" — CHƯƠNG ~15 phút (redesign 12/2026).
## 4 hồi: Thôn ngoại (dạy di chuyển/đánh) → Sơn kính (trận pháp đầu tiên) →
## Trúc lâm thượng (đồi + linh tuyền) → Cận Linh môn. Bia trận hồi sinh giữa màn.

const WOLF := {"frames_path": "res://assets/frames/mob_wolf.tres"}
const FOX := {"frames_path": "res://assets/frames/mob_foxfire.tres", "patrol_range": 200.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 70.0, "move_speed": 120.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const DECOS := [["bg_xianxia_deco_01_01", 0.16], ["bg_xianxia_deco_01_05", 0.45],
	["bg_xianxia_deco_01_00", 0.17], ["bg_xianxia_deco_01_03", 0.22], ["bg_xianxia_deco_01_02", 0.4]]
const PLAT := Color(0.34, 0.26, 0.5)

func _ready() -> void:
	super._ready()
	terrain_set = "bamboo"
	build_sky(Color(0.26, 0.40, 0.62), Color(0.86, 0.72, 0.70))
	build_depth_background("01")
	build_ambient()
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — THÔN NGOẠI: sư phụ dặn dò, tập chạy nhảy, con sói đầu tiên ═══
	var r1a := cursor_x
	var m1 := seg_run(1600)
	decorate(r1a, cursor_x, DECOS)
	spawn_pickup(Vector2(420, 500), Pickup.Kind.LINH_KHI, 20)
	spawn_pickup(Vector2(820, 500), Pickup.Kind.LINH_KHI, 20)
	spawn_pickup(Vector2(1180, 500), Pickup.Kind.LINH_KHI, 20)
	mob_at(m1 + 420, WOLF)
	add_ground(cursor_x - 220, 445, 130, 28, PLAT)   # bệ tập nhảy trước hố đầu tiên
	seg_gap(150)
	var r1b := cursor_x
	var m2 := seg_run(820)
	decorate(r1b, cursor_x, DECOS)
	mob_at(m2, WOLF)
	spawn_pickup(Vector2(m2 + 230, 500), Pickup.Kind.LINH_KHI, 22)
	# bí mật: thang bệ lên cao — linh thạch
	add_ground(cursor_x - 360, 420, 120, 28, PLAT)
	add_ground(cursor_x - 160, 300, 120, 28, PLAT)
	spawn_pickup(Vector2(cursor_x - 100, 260), Pickup.Kind.LINH_THACH, 12)
	add_checkpoint(cursor_x - 90)
	seg_gap(160)
	var r1c := cursor_x
	var m3 := seg_run(880)
	decorate(r1c, cursor_x, DECOS)
	mob_at(m3 - 160, FOX)
	mob_at(m3 + 200, WOLF)
	spawn_pickup(Vector2(m3, 500), Pickup.Kind.DAN_DUOC, 40)

	# ═══ Hồi 2 — SƠN KÍNH: cầu đảo gãy, Lâm Tố Tố, trận pháp đầu tiên ═══
	seg_gap(150)
	var i2 := cursor_x
	seg_isles(3, 330, 150)
	spawn_pickup(Vector2(i2 + 165, 490), Pickup.Kind.LINH_KHI, 22)
	mob_at(i2 + 330 + 150 + 165, FOX)   # đảo giữa
	spawn_pickup(Vector2(cursor_x - 165, 490), Pickup.Kind.LINH_KHI, 22)
	seg_gap(150)
	var r2a := cursor_x
	var m4 := seg_run(1250)
	decorate(r2a, cursor_x, DECOS)
	var heroine := spawn_npc(Vector2(m4 - 320, 496), {
		"npc_name": "Lâm Tố Tố",
		"frames_path": "res://assets/frames/hero_heroine.tres",
		"voice": "voice_heroine",
		"face": -1,
	})
	heroine.lines = [
		"Đứng lại! Ngươi cũng lên Thanh Vân Sơn tìm Linh môn sao?",
		"Cẩn thận... phía trước Đoạn Hồn Nhai có một Ma Kiếm Tiên trấn giữ. Hắn chính là vị tiên đã sa ngã năm xưa.",
		"Đường còn dài lắm — thấy BIA TRẬN thì nhớ chạm vào khắc dấu, lỡ ngã còn có chỗ quay về.",
	]
	mob_at(m4 + 180, WOLF)
	mob_at(m4 + 420, WOLF)
	var a1x := cursor_x
	seg_run(950)
	add_arena(a1x + 80, cursor_x - 80, [
		[WOLF, WOLF],
		[WOLF, FOX, WOLF],
	])
	add_checkpoint(cursor_x - 110)

	# ═══ Hồi 3 — TRÚC LÂM THƯỢNG: đồi cao, linh tuyền, bệ nổi ═══
	seg_steps(3, 65, 250, true)
	var hill0 := cursor_x
	add_ground(cursor_x, 365, 760, 415)   # đỉnh đồi
	cursor_x += 760
	spawn_enemy(Vector2(hill0 + 240, 305), WOLF)
	spawn_enemy(Vector2(hill0 + 520, 305), FOX)
	spawn_pickup(Vector2(hill0 + 380, 300), Pickup.Kind.LINH_KHI, 26)
	seg_steps(3, 65, 250, false)
	var r3a := cursor_x
	var m5 := seg_run(620)
	decorate(r3a, cursor_x, DECOS)
	add_spring(m5)   # linh tuyền — hồi đầy trước đoạn bệ nổi
	seg_gap(140)
	seg_plats(4, 115, 125, 430, 80)
	seg_gap(60)
	var r3b := cursor_x
	var m6 := seg_run(1050)
	decorate(r3b, cursor_x, DECOS)
	mob_at(m6 - 220, FOX)
	mob_at(m6 + 60, FOX)
	mob_at(m6 + 330, SWORD)   # kiếm linh đầu tiên — địch nhanh
	spawn_pickup(Vector2(m6, 500), Pickup.Kind.DAN_DUOC, 40)
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 4 — CẬN LINH MÔN: trận pháp cuối + nước rút ═══
	seg_gap(150)
	var a2x := cursor_x
	seg_run(950)
	add_arena(a2x + 80, cursor_x - 80, [
		[WOLF, WOLF, FOX],
		[SWORD, WOLF],
	])
	seg_gap(160)
	var r4a := cursor_x
	var m7 := seg_run(1350)
	decorate(r4a, cursor_x, DECOS)
	mob_at(m7 - 150, SWORD)
	mob_at(m7 + 200, WOLF)
	spawn_pickup(Vector2(m7 + 450, 500), Pickup.Kind.LINH_KHI, 30)

	# ═══ BOSS MÀN: SÓI VƯƠNG HẮC PHONG ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/mob_wolf.tres",
		"boss_name": "Sói Vương Hắc Phong",
		"sprite_scale": 1.5, "col_size": Vector2(92, 70),
		"max_hp": 320.0, "attack_damage": 16.0, "touch_damage": 12.0,
		"move_speed": 150.0, "atk_range": 125.0,
		"special": "summon", "summon_cfg": [WOLF],
		"tint": Color(0.7, 0.75, 0.95), "arc_color": Color(0.75, 0.82, 1.0),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level02.tscn")

	spawn_player()
	Audio.play_music("explore")
	_story_and_npc()

func _story_and_npc() -> void:
	title_card("Thanh Vân Sơn Lộ")
	# Sư phụ Túy Kiếm Tiên đứng gần điểm xuất phát
	var master := spawn_npc(Vector2(360, 496), {
		"npc_name": "Túy Kiếm Tiên",
		"frames_path": "res://assets/frames/hero_staffbeggar.tres",
		"voice": "voice_master",
		"face": 1,
	})
	master.lines = [
		"Khụ... tiểu tử, ngươi tỉnh rồi à?",
		"Ta nhặt được ngươi bất tỉnh bên vực. Trong người ngươi... có linh căn của một vị tiên đã sa ngã.",
		"Muốn sống, muốn báo thù, thì phải tu. Hấp thu linh khí (viên sáng lam) để đột phá cảnh giới.",
		"Chém yêu thú bằng J, phóng kiếm khí bằng K, lướt né bằng L. Giữ XUỐNG + lùi là THỦ thế chặn đòn.",
		"Đường lên Linh môn dài lắm — gặp bia trận thì chạm vào khắc dấu. Ta sẽ dõi theo... *ực*.",
	]
	# Lời dẫn truyện mở đầu (giọng narrator) — tự chạy sau 1 nhịp.
	# Chết rồi tu luyện lại thì vào thẳng gameplay, không bắt xem lại.
	if Game.intro_seen:
		return
	Game.intro_seen = true
	await get_tree().create_timer(0.6).timeout
	Dialogue.show_lines([
		{"speaker": "", "text": "Thiên Huyền đại lục — thời đại tiên ma tranh đấu.", "voice": "voice_narrator"},
		{"speaker": "", "text": "Ngàn năm trước, một vị Kiếm Tiên sa ngã, linh hồn tan thành vạn mảnh rơi xuống phàm trần.", "voice": "voice_narrator"},
		{"speaker": "", "text": "Một mảnh, trú trong thân thể thiếu niên Lý Huyền...", "voice": "voice_narrator"},
	])
