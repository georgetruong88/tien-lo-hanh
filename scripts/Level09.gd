extends LevelBase
## Màn 9 — "Thiên Thê" — CHƯƠNG ~15 phút (redesign 12/2026).
## Thang trời lên Đoạn Hồn Nhai: GAUNTLET leo cao, địch mạnh nhất trước boss.
## 4 hồi: chân thê (sư phụ dặn dò) → trung thê (trận) → vọng vân đài (linh tuyền)
## → thượng thê (trận chót + nước rút).

const WOLF := {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 160.0, "attack_damage": 24.0, "chase_mult": 1.45}
const JIANG := {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 200.0, "attack_damage": 24.0, "move_speed": 80.0, "col_size": Vector2(44, 60), "sprite_scale": 0.95}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 175.0, "attack_damage": 24.0, "move_speed": 135.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const BAT := {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 90.0, "attack_damage": 23.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 400.0}
const FOX := {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 125.0, "attack_damage": 23.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)}
const DECOS := [["bg_xianxia_deco_01_02", 0.42], ["bg_xianxia_deco_01_05", 0.44]]
const PLAT := Color(0.3, 0.34, 0.46)

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.10, 0.12, 0.26), Color(0.70, 0.52, 0.58))
	build_depth_background("02")
	build_ambient(Color(0.95, 0.85, 1.0, 0.7))
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — CHÂN THÊ: sư phụ dặn dò lần cuối ═══
	var r1 := cursor_x
	var m1 := seg_run(1300)
	decorate(r1, cursor_x, DECOS, 440.0)
	var master := spawn_npc(Vector2(380, 496), {
		"npc_name": "Túy Kiếm Tiên",
		"frames_path": "res://assets/frames/hero_staffbeggar.tres",
		"voice": "voice_master",
		"face": 1,
	})
	master.lines = [
		"Tiểu tử, ngươi đã tới được Thiên Thê... Ta không nhìn lầm người.",
		"Trên kia là Đoạn Hồn Nhai — nơi Ma Kiếm Tiên chờ ngươi. Hắn chính là chủ nhân của mảnh linh căn trong người ngươi.",
		"Nhớ kỹ: lướt né khi hắn thu mình, và đừng đứng yên khi trận ấn đỏ hiện dưới chân.",
		"Đi đi. Uống với ta một chén khi ngươi trở về... *ực*",
	]
	spawn_pickup(Vector2(560, 500), Pickup.Kind.LINH_KHI, 34)
	mob_at(m1 + 120, WOLF)
	mob_at(m1 + 420, SWORD)
	seg_gap(160)
	var m2 := seg_run(800)
	mob_at(m2 - 60, JIANG)
	mob_at(m2 + 240, BAT)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — TRUNG THÊ: bậc đá dốc + trận pháp giữa lưng trời ═══
	seg_steps(4, 75, 250, true)
	var top1 := cursor_x
	add_ground(cursor_x, 260, 950, 520)   # thềm trung thê
	cursor_x += 950
	spawn_enemy(Vector2(top1 + 240, 200), JIANG)
	spawn_enemy(Vector2(top1 + 560, 200), WOLF)
	spawn_enemy(Vector2(top1 + 760, 110), BAT)
	spawn_pickup(Vector2(top1 + 420, 198), Pickup.Kind.DAN_DUOC, 60)
	seg_steps(4, 75, 250, false)
	var a1 := cursor_x
	seg_run(1000)
	add_arena(a1 + 80, cursor_x - 80, [
		[SWORD, JIANG],
		[WOLF, BAT, SWORD],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — VỌNG VÂN ĐÀI: đảo mây hẹp + linh tuyền cuối cùng ═══
	seg_gap(170)
	var i1 := cursor_x
	seg_isles(4, 280, 175)
	mob_at(i1 + 140, BAT)
	mob_at(i1 + (280 + 175) * 2 + 140, BAT)
	spawn_pickup(Vector2(cursor_x - 140, 490), Pickup.Kind.LINH_KHI, 34)
	seg_gap(160)
	var m3 := seg_run(700)
	add_spring(m3 - 80)   # linh tuyền CUỐI trước boss
	spawn_pickup(Vector2(m3 + 200, 500), Pickup.Kind.LINH_THACH, 22)
	# bệ cao bí mật — đan dược dự phòng
	add_ground(cursor_x - 400, 395, 115, 28, PLAT)
	add_ground(cursor_x - 200, 285, 115, 28, PLAT)
	spawn_pickup(Vector2(cursor_x - 145, 245), Pickup.Kind.DAN_DUOC, 60)
	add_checkpoint(cursor_x - 70)

	# ═══ Hồi 4 — THƯỢNG THÊ: gauntlet hai trận liền + nước rút lên đỉnh ═══
	seg_gap(160)
	var a2 := cursor_x
	seg_run(1000)
	add_arena(a2 + 80, cursor_x - 80, [
		[JIANG, SWORD, FOX],
		[WOLF, BAT, JIANG],
		[SWORD, SWORD],
	])
	seg_gap(150)
	seg_plats(4, 115, 135, 420, 90)
	seg_gap(60)
	var r4 := cursor_x
	var m4 := seg_run(1100)
	decorate(r4, cursor_x, DECOS, 440.0)
	mob_at(m4 - 120, WOLF)
	mob_at(m4 + 160, JIANG)
	# MA QUỶ chặn thang trời: huyết quỷ (quỷ đỏ bay) + ma hồ
	mob_at(m2 + 380, {"frames_path": "res://assets/frames/mob_ghost.tres", "flies": true, "max_health": 120.0, "attack_damage": 24.0, "sprite_scale": 0.9, "col_size": Vector2(44, 56), "detect_range": 400.0, "tint": Color(1.0, 0.45, 0.5)})
	mob_at(m3 + 360, {"frames_path": "res://assets/frames/mob_foxdemon.tres", "max_health": 170.0, "attack_damage": 24.0, "move_speed": 140.0, "chase_mult": 1.4, "col_size": Vector2(48, 56), "sprite_scale": 0.95, "tint": Color(1.0, 0.6, 0.65)})
	spawn_pickup(Vector2(m4 + 400, 500), Pickup.Kind.LINH_KHI, 36)

	# ═══ BOSS MÀN: KIẾM LINH VƯƠNG — rơi 【Kiếm Vũ Quyết】 ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/mob_swordspirit.tres",
		"boss_name": "Kiếm Linh Vương",
		"sprite_scale": 1.5, "col_size": Vector2(60, 96),
		"max_hp": 760.0, "attack_damage": 25.0, "touch_damage": 18.0,
		"move_speed": 160.0,
		"special": "seal_rain", "drop_artifact": "kiem_vu_quyet",
		"tint": Color(1.2, 1.05, 0.5), "arc_color": Color(1.0, 0.9, 0.5),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level10.tscn")

	spawn_player()
	Audio.play_music("stone")
	title_card("Thiên Thê", Color(1.0, 0.9, 0.6), Color(0.2, 0.12, 0.3))
