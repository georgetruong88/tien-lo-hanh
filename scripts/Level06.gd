extends LevelBase
## Màn 6 — "Vân Hải Phi Đạo" — CHƯƠNG ~15 phút (redesign 12/2026).
## Đường bay trên biển mây: ĐẢO MÂY + BỆ NỔI là bài chính, yêu điểu dày đặc.
## 4 hồi: bến mây → quần đảo gió → đảo lớn giữa trời (linh tuyền) → phi đạo cuối.

const BAT := {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 72.0, "attack_damage": 18.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 370.0}
const FOX := {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 92.0, "attack_damage": 18.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 120.0, "attack_damage": 19.0, "move_speed": 128.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const JIANG := {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 140.0, "attack_damage": 19.0, "move_speed": 74.0, "col_size": Vector2(44, 60), "sprite_scale": 0.92}
const DECOS := [["bg_xianxia_deco_01_05", 0.44], ["bg_xianxia_deco_01_01", 0.15], ["bg_xianxia_deco_01_04", 0.3]]
const PLAT := Color(0.72, 0.76, 0.85)

func _ready() -> void:
	super._ready()
	terrain_set = "cloud"
	build_sky(Color(0.30, 0.42, 0.62), Color(0.95, 0.88, 0.80))
	build_depth_background("04")
	build_ambient(Color(1.0, 1.0, 1.0, 0.75))
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — BẾN MÂY: đường băng mây đầu tiên ═══
	var r1 := cursor_x
	var m1 := seg_run(1150)
	decorate(r1, cursor_x, DECOS, 430.0)
	spawn_pickup(Vector2(420, 500), Pickup.Kind.LINH_KHI, 30)
	mob_at(m1 - 120, FOX)
	mob_at(m1 + 220, BAT)
	seg_gap(170)
	var i1 := cursor_x
	seg_isles(3, 300, 175)
	mob_at(i1 + 150, BAT)
	spawn_pickup(Vector2(i1 + 300 + 175 + 150, 490), Pickup.Kind.LINH_KHI, 30)
	seg_gap(160)
	var m2 := seg_run(700)
	mob_at(m2, SWORD)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — QUẦN ĐẢO GIÓ: bệ nổi dài + trận pháp trên đảo rộng ═══
	seg_gap(150)
	seg_plats(5, 115, 140, 420, 90)
	seg_gap(70)
	var m3 := seg_run(680)
	mob_at(m3 - 60, BAT)
	mob_at(m3 + 180, JIANG)
	seg_gap(180)
	var a1 := cursor_x
	seg_run(980)
	add_arena(a1 + 80, cursor_x - 80, [
		[BAT, FOX, BAT],
		[SWORD, JIANG, BAT],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — ĐẢO LỚN GIỮA TRỜI: đồi mây + linh tuyền + bí mật trên cao ═══
	seg_gap(160)
	seg_steps(3, 65, 245, true)
	var hill := cursor_x
	add_ground(cursor_x, 365, 820, 415)
	cursor_x += 820
	spawn_enemy(Vector2(hill + 240, 305), FOX)
	spawn_enemy(Vector2(hill + 540, 305), SWORD)
	spawn_pickup(Vector2(hill + 400, 300), Pickup.Kind.DAN_DUOC, 52)
	seg_steps(3, 65, 245, false)
	var m4 := seg_run(620)
	add_spring(m4)
	# thang bệ lên cao — linh thạch giữa trời
	add_ground(cursor_x - 420, 400, 115, 28, PLAT)
	add_ground(cursor_x - 230, 290, 115, 28, PLAT)
	spawn_pickup(Vector2(cursor_x - 175, 250), Pickup.Kind.LINH_THACH, 18)
	add_checkpoint(cursor_x - 70)

	# ═══ Hồi 4 — PHI ĐẠO CUỐI: nhịp đảo dồn dập + trận không chiến ═══
	seg_gap(170)
	var i2 := cursor_x
	seg_isles(4, 270, 180)
	mob_at(i2 + 135, BAT)
	mob_at(i2 + (270 + 180) * 2 + 135, BAT)
	seg_gap(160)
	var a2 := cursor_x
	seg_run(960)
	add_arena(a2 + 80, cursor_x - 80, [
		[BAT, BAT, FOX],
		[SWORD, BAT, JIANG],
	])
	seg_gap(150)
	var r4 := cursor_x
	var m6 := seg_run(1100)
	decorate(r4, cursor_x, DECOS, 430.0)
	mob_at(m6 - 80, JIANG)
	mob_at(m6 + 240, FOX)
	# THỦY QUỶ biển mây — yokai nước lượn giữa trời
	mob_at(m2 + 300, {"frames_path": "res://assets/frames/mob_waterghost.tres", "flies": true, "max_health": 90.0, "attack_damage": 18.0, "sprite_scale": 0.85, "col_size": Vector2(44, 52), "detect_range": 380.0})
	mob_at(m4 + 380, {"frames_path": "res://assets/frames/mob_waterghost.tres", "flies": true, "max_health": 90.0, "attack_damage": 18.0, "sprite_scale": 0.85, "col_size": Vector2(44, 52), "detect_range": 380.0})
	spawn_pickup(Vector2(m6 + 430, 500), Pickup.Kind.LINH_KHI, 32)

	# ═══ BOSS MÀN: GIAO LONG VÂN HẢI — rơi 【Ngự Kiếm Quyết】 ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/boss_jiaolong.tres",
		"boss_name": "Giao Long Vân Hải",
		"sprite_scale": 1.0, "col_size": Vector2(110, 110),
		"max_hp": 600.0, "attack_damage": 22.0, "touch_damage": 16.0,
		"move_speed": 150.0, "hover": true,
		"special": "dive", "drop_artifact": "ngu_kiem_quyet",
		"arc_color": Color(0.5, 0.9, 1.0),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level07.tscn")

	spawn_player()
	Audio.play_music("cloud")
	title_card("Vân Hải Phi Đạo", Color(1.0, 1.0, 0.95), Color(0.2, 0.3, 0.45))
