extends LevelBase
## Màn 5 — "Cổ Tự Hoang Phế" — CHƯƠNG ~15 phút (redesign 12/2026).
## Chùa đổ giữa núi: hành lang đổ nát → sân ngoài (trận) → chính điện (THỤ YÊU elite
## + pháp bảo Kiếm Trận Đồ) → hậu viện. Lâm Tố Tố chờ trước cổng chùa.

const FOX := {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 78.0, "attack_damage": 17.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)}
const BAT := {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 62.0, "attack_damage": 17.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 350.0}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 108.0, "attack_damage": 17.0, "move_speed": 125.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const JIANG := {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 130.0, "attack_damage": 18.0, "move_speed": 72.0, "col_size": Vector2(44, 60), "sprite_scale": 0.9}
const TREANT := {"frames_path": "res://assets/frames/mob_treant.tres", "max_health": 320.0, "attack_damage": 24.0, "touch_damage": 18.0, "move_speed": 55.0, "chase_mult": 1.15, "attack_range": 95.0, "col_size": Vector2(64, 78), "sprite_scale": 1.15, "tint": Color(1.0, 0.75, 0.7), "cult_reward": 90.0, "stone_reward": 12}
const DECOS := [["bg_xianxia_deco_01_02", 0.4], ["bg_xianxia_deco_01_01", 0.16], ["bg_xianxia_deco_01_05", 0.44]]
const PLAT := Color(0.3, 0.34, 0.46)

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.16, 0.20, 0.30), Color(0.58, 0.52, 0.62))
	build_depth_background("02")
	build_ambient(Color(0.8, 0.85, 1.0, 0.6))
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — HÀNH LANG ĐỔ: đường đá rêu, hồ ly hoang ═══
	var r1 := cursor_x
	var m1 := seg_run(1350)
	decorate(r1, cursor_x, DECOS, 400.0)
	spawn_pickup(Vector2(430, 500), Pickup.Kind.LINH_KHI, 28)
	mob_at(m1 - 200, FOX)
	mob_at(m1 + 140, SWORD)
	spawn_pickup(Vector2(m1 + 420, 500), Pickup.Kind.LINH_KHI, 28)
	seg_gap(160)
	var m2 := seg_run(820)
	mob_at(m2 - 80, JIANG)
	mob_at(m2 + 260, BAT)
	# OÁN LINH cổ tự: quỷ tím vất vưởng + khô lâu thủ hộ mộ tháp
	mob_at(m1 + 520, {"frames_path": "res://assets/frames/mob_ghost.tres", "flies": true, "max_health": 80.0, "attack_damage": 17.0, "sprite_scale": 0.85, "col_size": Vector2(44, 56), "detect_range": 360.0, "tint": Color(0.8, 0.6, 1.0)})
	mob_at(m2 + 420, {"frames_path": "res://assets/frames/mob_skeleton.tres", "max_health": 115.0, "attack_damage": 17.0, "move_speed": 78.0, "col_size": Vector2(40, 60), "sprite_scale": 0.92})
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — SÂN NGOÀI: Lâm Tố Tố + trận pháp giữ cổng ═══
	seg_gap(150)
	var r2 := cursor_x
	var m3 := seg_run(1100)
	decorate(r2, cursor_x, DECOS, 400.0)
	var heroine := spawn_npc(Vector2(m3 - 280, 496), {
		"npc_name": "Lâm Tố Tố",
		"frames_path": "res://assets/frames/hero_heroine.tres",
		"voice": "voice_heroine",
		"face": 1,
	})
	heroine.lines = [
		"Lại gặp ngươi! Tu vi của ngươi... tiến nhanh thật.",
		"Cổ tự phía trước có thụ yêu nghìn năm trấn giữ. Đòn của nó nặng lắm — đừng tiếc kiếm khí.",
		"Nghe đồn trong chính điện còn giấu một bức Kiếm Trận Đồ... Hạ được thụ yêu thì vào mà tìm.",
	]
	mob_at(m3 + 180, FOX)
	spawn_pickup(Vector2(m3 + 400, 500), Pickup.Kind.DAN_DUOC, 50)
	var a1 := cursor_x
	seg_run(960)
	add_arena(a1 + 80, cursor_x - 80, [
		[FOX, SWORD, FOX],
		[JIANG, BAT, SWORD],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — CHÍNH ĐIỆN: THỤ YÊU trấn giữ + pháp bảo ═══
	seg_gap(150)
	var i1 := cursor_x
	seg_isles(3, 300, 160)
	mob_at(i1 + 150, BAT)
	spawn_pickup(Vector2(cursor_x - 150, 490), Pickup.Kind.LINH_KHI, 30)
	seg_gap(150)
	var r3 := cursor_x
	var m4 := seg_run(1400)   # sân chính điện — đấu thụ yêu
	decorate(r3, cursor_x, DECOS, 400.0)
	spawn_pickup(Vector2(m4 - 420, 500), Pickup.Kind.DAN_DUOC, 50)
	mob_at(m4, TREANT)   # THỤ YÊU nghìn năm — elite
	spawn_artifact(Vector2(m4 + 380, 480), "kiem_tran_do")   # Kiếm Trận Đồ sau lưng thụ yêu
	var m5 := seg_run(560)
	add_spring(m5)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 4 — HẬU VIỆN: vườn hoang + trận pháp tiễn khách ═══
	seg_gap(160)
	seg_plats(4, 115, 130, 425, 85)
	seg_gap(60)
	var a2 := cursor_x
	seg_run(950)
	add_arena(a2 + 80, cursor_x - 80, [
		[SWORD, JIANG],
		[FOX, BAT, SWORD],
	])
	seg_gap(150)
	var r4 := cursor_x
	var m6 := seg_run(1150)
	decorate(r4, cursor_x, DECOS, 400.0)
	mob_at(m6 - 100, JIANG)
	mob_at(m6 + 220, BAT)
	spawn_pickup(Vector2(m6 + 420, 500), Pickup.Kind.LINH_KHI, 30)

	# ═══ BOSS MÀN: HỒ TIÊN CỬU VĨ — rơi 【Lưu Tinh Phiến】 ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/boss_ninetail.tres",
		"boss_name": "Hồ Tiên Cửu Vĩ",
		"sprite_scale": 1.0, "col_size": Vector2(84, 120),
		"max_hp": 520.0, "attack_damage": 20.0, "touch_damage": 15.0,
		"move_speed": 130.0,
		"special": "orb_volley", "drop_artifact": "luu_tinh_phien",
		"arc_color": Color(1.0, 0.6, 0.4),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level06.tscn")

	spawn_player()
	Audio.play_music("stone")
	title_card("Cổ Tự Hoang Phế", Color(0.85, 0.88, 1.0), Color(0.14, 0.12, 0.26))
