extends LevelBase
## Màn 3 — "Thạch Kiều Vạn Trượng" — CHƯƠNG ~15 phút (redesign 12/2026).
## Cầu đá gãy khúc trên biển mây: platforming là bài chính, yêu điểu tuần không.
## Pháp bảo 【Trấn Nhạc Ấn】trên nhịp cầu cao — mở Lạc Nhạn Trảm.

const WOLF := {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 70.0, "attack_damage": 14.0}
const BAT := {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 48.0, "attack_damage": 14.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 340.0}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 88.0, "attack_damage": 15.0, "move_speed": 122.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const FOX := {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 72.0, "attack_damage": 14.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)}
const DECOS := [["bg_xianxia_deco_01_02", 0.38], ["bg_xianxia_deco_01_05", 0.45], ["bg_xianxia_deco_01_01", 0.15]]
const PLAT := Color(0.3, 0.34, 0.46)

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.22, 0.28, 0.48), Color(0.80, 0.66, 0.62))
	build_depth_background("02")
	build_ambient(Color(0.85, 0.9, 1.0, 0.7))
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — ĐẦU CẦU: nhịp đầu tiên, yêu điểu chào sân ═══
	var r1 := cursor_x
	var m1 := seg_run(1100)
	decorate(r1, cursor_x, DECOS, 420.0)
	spawn_pickup(Vector2(400, 500), Pickup.Kind.LINH_KHI, 24)
	mob_at(m1, WOLF)
	mob_at(m1 + 320, BAT)
	seg_gap(170)
	var i1 := cursor_x
	seg_isles(3, 320, 165)
	spawn_pickup(Vector2(i1 + 160, 490), Pickup.Kind.LINH_KHI, 24)
	mob_at(i1 + 320 + 165 + 160, BAT)
	seg_gap(160)
	var m2 := seg_run(760)
	mob_at(m2 - 80, SWORD)
	spawn_pickup(Vector2(m2 + 200, 500), Pickup.Kind.LINH_KHI, 24)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — NHỊP GÃY: chuỗi bệ nổi dài + trận pháp trên nhịp rộng ═══
	seg_gap(150)
	seg_plats(5, 115, 135, 425, 85)
	seg_gap(70)
	var m3 := seg_run(680)
	mob_at(m3 - 60, BAT)
	mob_at(m3 + 180, WOLF)
	seg_gap(180)
	var a1 := cursor_x
	seg_run(980)
	add_arena(a1 + 80, cursor_x - 80, [
		[BAT, WOLF, BAT],
		[SWORD, FOX, WOLF],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — NHỊP CAO: thang bệ lên pháp bảo + linh tuyền ═══
	seg_gap(150)
	var r3 := cursor_x
	var m4 := seg_run(900)
	decorate(r3, cursor_x, DECOS, 420.0)
	mob_at(m4 - 150, FOX)
	mob_at(m4 + 170, BAT)
	# thang bệ lên trời — pháp bảo Trấn Nhạc Ấn trên đỉnh
	add_ground(cursor_x - 500, 430, 120, 28, PLAT)
	add_ground(cursor_x - 310, 320, 120, 28, PLAT)
	add_ground(cursor_x - 500, 210, 120, 28, PLAT)
	spawn_artifact(Vector2(cursor_x - 445, 175), "tran_nhac_an")
	spawn_pickup(Vector2(cursor_x - 255, 280), Pickup.Kind.LINH_THACH, 14)
	var m5 := seg_run(520)
	add_spring(m5)
	seg_gap(170)
	var i2 := cursor_x
	seg_isles(4, 280, 170)
	mob_at(i2 + 140, BAT)
	mob_at(i2 + (280 + 170) * 2 + 140, BAT)
	spawn_pickup(Vector2(cursor_x - 140, 490), Pickup.Kind.LINH_KHI, 26)
	add_checkpoint(cursor_x - 80)

	# ═══ Hồi 4 — CUỐI CẦU: trận pháp không chiến + nước rút về cổng ═══
	seg_gap(160)
	var a2 := cursor_x
	seg_run(950)
	add_arena(a2 + 80, cursor_x - 80, [
		[BAT, BAT, WOLF],
		[SWORD, BAT, FOX],
	])
	seg_gap(150)
	var r4 := cursor_x
	var m6 := seg_run(1200)
	decorate(r4, cursor_x, DECOS, 420.0)
	mob_at(m6 - 120, SWORD)
	mob_at(m6 + 160, WOLF)
	spawn_pickup(Vector2(m6 + 60, 500), Pickup.Kind.DAN_DUOC, 45)

	# ═══ BOSS MÀN: ĐIỂU VƯƠNG PHONG VŨ ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/mob_thunderbird.tres",
		"boss_name": "Điểu Vương Phong Vũ",
		"sprite_scale": 1.35, "col_size": Vector2(100, 70),
		"max_hp": 400.0, "attack_damage": 18.0, "touch_damage": 14.0,
		"move_speed": 150.0, "hover": true,
		"special": "dive",
		"tint": Color(0.85, 0.8, 1.1), "arc_color": Color(0.8, 0.7, 1.0),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level04.tscn")

	spawn_player()
	Audio.play_music("stone")
	title_card("Thạch Kiều Vạn Trượng", Color(0.9, 0.93, 1.0), Color(0.12, 0.16, 0.3))
