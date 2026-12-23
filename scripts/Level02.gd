extends LevelBase
## Màn 2 — "Trúc Lâm U Cốc" — CHƯƠNG ~15 phút (redesign 12/2026).
## Thung lũng tre: rừng rậm → lòng cốc (trận đầu) → suối ngầm (linh tuyền) → ra khỏi cốc.
## Dạy yêu điểu (bat bay) + kiếm linh; mật độ tăng nhẹ so với màn 1.

const WOLF := {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 60.0, "attack_damage": 13.0}
const FOX := {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 60.0, "attack_damage": 13.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)}
const BAT := {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 40.0, "attack_damage": 13.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 330.0}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 78.0, "attack_damage": 14.0, "move_speed": 120.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const DECOS := [["bg_xianxia_deco_01_03", 0.22], ["bg_xianxia_deco_01_05", 0.45],
	["bg_xianxia_deco_01_00", 0.17], ["bg_xianxia_deco_01_01", 0.16]]
const PLAT := Color(0.3, 0.42, 0.34)

func _ready() -> void:
	super._ready()
	terrain_set = "bamboo"
	build_sky(Color(0.20, 0.34, 0.40), Color(0.72, 0.78, 0.58))
	build_depth_background("01")
	build_ambient(Color(0.75, 0.95, 0.6, 0.8))   # lá tre bay
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — RỪNG TRE RẬM: đường vào cốc, yêu điểu đầu tiên ═══
	var r1 := cursor_x
	var m1 := seg_run(1400)
	decorate(r1, cursor_x, DECOS, 380.0)
	spawn_pickup(Vector2(380, 500), Pickup.Kind.LINH_KHI, 22)
	mob_at(m1 - 220, WOLF)
	mob_at(m1 + 160, BAT)   # yêu điểu — tập chém thốc lên
	spawn_pickup(Vector2(m1 + 420, 500), Pickup.Kind.LINH_KHI, 22)
	mob_at(m1 + 560, FOX)
	seg_gap(150)
	var m2 := seg_run(820)
	mob_at(m2 - 100, WOLF)
	mob_at(m2 + 220, WOLF)
	add_ground(cursor_x - 420, 410, 130, 28, PLAT)
	spawn_pickup(Vector2(cursor_x - 360, 360), Pickup.Kind.LINH_THACH, 12)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — LÒNG CỐC: cầu đảo + trận pháp giữa trúc lâm ═══
	seg_gap(170)
	var i1 := cursor_x
	seg_isles(4, 290, 155)
	mob_at(i1 + 145, BAT)
	spawn_pickup(Vector2(i1 + 290 + 155 + 145, 490), Pickup.Kind.LINH_KHI, 24)
	mob_at(cursor_x - 145, BAT)
	seg_gap(150)
	var r2 := cursor_x
	var m3 := seg_run(1150)
	decorate(r2, cursor_x, DECOS, 380.0)
	mob_at(m3 - 250, FOX)
	mob_at(m3 + 100, SWORD)
	spawn_pickup(Vector2(m3 + 350, 500), Pickup.Kind.DAN_DUOC, 42)
	var a1 := cursor_x
	seg_run(920)
	add_arena(a1 + 80, cursor_x - 80, [
		[WOLF, FOX, WOLF],
		[BAT, SWORD, WOLF],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — SUỐI NGẦM: đồi tre + linh tuyền + bệ nổi ═══
	seg_steps(3, 60, 240, true)
	var hill := cursor_x
	add_ground(cursor_x, 380, 700, 400)
	cursor_x += 700
	spawn_enemy(Vector2(hill + 220, 320), FOX)
	spawn_enemy(Vector2(hill + 480, 320), WOLF)
	spawn_pickup(Vector2(hill + 350, 315), Pickup.Kind.LINH_KHI, 26)
	seg_steps(3, 60, 240, false)
	var m4 := seg_run(600)
	add_spring(m4)
	seg_gap(150)
	seg_plats(5, 110, 130, 430, 85)
	seg_gap(60)
	var r3 := cursor_x
	var m5 := seg_run(1000)
	decorate(r3, cursor_x, DECOS, 380.0)
	mob_at(m5 - 200, BAT)
	mob_at(m5 + 80, SWORD)
	mob_at(m5 + 340, FOX)
	# YÊU QUÁI rừng tre: thiềm dư yêu (cóc) + đào yêu (tinh cây đào)
	mob_at(m5 - 420, {"frames_path": "res://assets/frames/mob_toad.tres", "max_health": 95.0, "attack_damage": 14.0, "move_speed": 55.0, "col_size": Vector2(52, 44), "sprite_scale": 0.85})
	mob_at(m3 + 420, {"frames_path": "res://assets/frames/mob_peachspirit.tres", "max_health": 50.0, "attack_damage": 13.0, "move_speed": 130.0, "chase_mult": 1.5, "col_size": Vector2(38, 46), "sprite_scale": 0.8})
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 4 — RA KHỎI CỐC: trận pháp cuối + nước rút ═══
	seg_gap(160)
	var a2 := cursor_x
	seg_run(950)
	add_arena(a2 + 80, cursor_x - 80, [
		[WOLF, SWORD, FOX],
		[BAT, BAT, WOLF],
	])
	seg_gap(150)
	var r4 := cursor_x
	var m6 := seg_run(1250)
	decorate(r4, cursor_x, DECOS, 380.0)
	mob_at(m6 - 120, WOLF)
	mob_at(m6 + 180, SWORD)
	spawn_pickup(Vector2(m6 + 420, 500), Pickup.Kind.LINH_KHI, 26)

	# ═══ BOSS MÀN: QUỶ ẢNH U CỐC ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/mob_ghost.tres",
		"boss_name": "Quỷ Ảnh U Cốc",
		"sprite_scale": 1.5, "col_size": Vector2(70, 90),
		"max_hp": 360.0, "attack_damage": 17.0, "touch_damage": 13.0,
		"move_speed": 120.0, "hover": true,
		"special": "orb_volley", "drop_artifact": "sa_mon_18",
		"tint": Color(0.8, 1.0, 0.92), "arc_color": Color(0.55, 0.95, 0.8),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level03.tscn")

	spawn_player()
	Audio.play_music("explore")
	title_card("Trúc Lâm U Cốc")
