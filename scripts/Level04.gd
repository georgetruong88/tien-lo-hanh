extends LevelBase
## Màn 4 — "Hồng Nhai Đạo" — CHƯƠNG ~15 phút (redesign 12/2026).
## Vách đỏ hoàng hôn: BẬC THANG là bài chính, cương thi xuất hiện.
## 4 hồi: chân nhai → thang lớn thứ nhất → yên ngựa (linh tuyền) → thềm trời.

const WOLF := {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 85.0, "attack_damage": 15.0}
const BAT := {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 58.0, "attack_damage": 15.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 350.0}
const JIANG := {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 115.0, "attack_damage": 17.0, "move_speed": 70.0, "col_size": Vector2(44, 60), "sprite_scale": 0.9}
const SWORD := {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 95.0, "attack_damage": 16.0, "move_speed": 125.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9}
const DECOS := [["bg_xianxia_deco_01_02", 0.4], ["bg_xianxia_deco_01_05", 0.42], ["bg_xianxia_deco_01_03", 0.2]]
const PLAT := Color(0.46, 0.3, 0.26)

func _ready() -> void:
	super._ready()
	terrain_set = "redclay"
	build_sky(Color(0.34, 0.20, 0.26), Color(0.92, 0.62, 0.42))
	build_depth_background("03")
	build_ambient(Color(1.0, 0.7, 0.45, 0.8))   # bụi đỏ hoàng hôn
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — CHÂN NHAI: cương thi đầu tiên chặn đường ═══
	var r1 := cursor_x
	var m1 := seg_run(1300)
	decorate(r1, cursor_x, DECOS, 410.0)
	spawn_pickup(Vector2(420, 500), Pickup.Kind.LINH_KHI, 26)
	mob_at(m1 - 180, WOLF)
	mob_at(m1 + 180, JIANG)   # cương thi — đòn nặng, chậm
	spawn_pickup(Vector2(m1 + 460, 500), Pickup.Kind.LINH_KHI, 26)
	seg_gap(160)
	var m2 := seg_run(800)
	mob_at(m2, BAT)
	mob_at(m2 + 240, WOLF)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — THANG LỚN THỨ NHẤT: leo bậc giữa cương thi ═══
	seg_steps(4, 72, 250, true)
	var top1 := cursor_x
	add_ground(cursor_x, 272, 900, 508)   # thềm cao thứ nhất
	cursor_x += 900
	spawn_enemy(Vector2(top1 + 220, 212), JIANG)
	spawn_enemy(Vector2(top1 + 520, 212), WOLF)
	spawn_pickup(Vector2(top1 + 380, 210), Pickup.Kind.LINH_KHI, 28)
	spawn_pickup(Vector2(top1 + 700, 210), Pickup.Kind.DAN_DUOC, 45)
	seg_steps(4, 72, 250, false)
	var a1 := cursor_x
	seg_run(950)
	add_arena(a1 + 80, cursor_x - 80, [
		[JIANG, WOLF],
		[BAT, JIANG, WOLF],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — YÊN NGỰA: lòng chảo giữa hai thang, linh tuyền + đảo ═══
	seg_gap(170)
	var i1 := cursor_x
	seg_isles(3, 310, 165)
	mob_at(i1 + 155, BAT)
	spawn_pickup(Vector2(i1 + 310 + 165 + 155, 490), Pickup.Kind.LINH_KHI, 28)
	seg_gap(150)
	var m3 := seg_run(700)
	add_spring(m3 - 120)
	mob_at(m3 + 160, SWORD)
	# THÂY MA vách đỏ: khô lâu binh trồi từ đất táng
	mob_at(m2 + 420, {"frames_path": "res://assets/frames/mob_skeleton.tres", "max_health": 100.0, "attack_damage": 16.0, "move_speed": 75.0, "col_size": Vector2(40, 60), "sprite_scale": 0.9})
	mob_at(m1 - 420, {"frames_path": "res://assets/frames/mob_skeleton.tres", "max_health": 100.0, "attack_damage": 16.0, "move_speed": 75.0, "col_size": Vector2(40, 60), "sprite_scale": 0.9})
	# bệ kín đáo trên cao — linh thạch
	add_ground(cursor_x - 380, 400, 120, 28, PLAT)
	add_ground(cursor_x - 180, 290, 120, 28, PLAT)
	spawn_pickup(Vector2(cursor_x - 120, 250), Pickup.Kind.LINH_THACH, 16)
	add_checkpoint(cursor_x - 70)

	# ═══ Hồi 4 — THỀM TRỜI: leo đỉnh, tử chiến trên thềm cao, xuống cổng ═══
	seg_steps(4, 72, 250, true)
	var a2x := cursor_x
	add_ground(cursor_x, 272, 1500, 508)   # thềm trời — mặt y=272, quái đặt tay
	cursor_x += 1500
	spawn_enemy(Vector2(a2x + 200, 212), WOLF)
	spawn_enemy(Vector2(a2x + 500, 212), JIANG)
	spawn_enemy(Vector2(a2x + 760, 212), JIANG)
	spawn_enemy(Vector2(a2x + 1020, 212), SWORD)
	spawn_enemy(Vector2(a2x + 880, 130), BAT)
	spawn_pickup(Vector2(a2x + 650, 210), Pickup.Kind.DAN_DUOC, 48)
	spawn_pickup(Vector2(a2x + 1240, 210), Pickup.Kind.LINH_KHI, 30)
	seg_steps(3, 72, 250, false)
	var r4 := cursor_x
	var m5 := seg_run(900)
	decorate(r4, cursor_x, DECOS, 410.0)
	mob_at(m5, WOLF)

	# ═══ BOSS MÀN: CƯƠNG THI VƯƠNG ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/mob_jiangshi.tres",
		"boss_name": "Cương Thi Vương",
		"sprite_scale": 1.5, "col_size": Vector2(70, 100),
		"max_hp": 460.0, "attack_damage": 20.0, "touch_damage": 15.0,
		"move_speed": 92.0,
		"special": "shockwave", "drop_artifact": "thien_cang_36",
		"tint": Color(0.75, 1.0, 0.72), "arc_color": Color(0.6, 0.95, 0.5),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level05.tscn")

	spawn_player()
	Audio.play_music("stone")
	title_card("Hồng Nhai Đạo", Color(1.0, 0.8, 0.6), Color(0.3, 0.1, 0.08))
