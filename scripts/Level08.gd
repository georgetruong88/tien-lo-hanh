extends LevelBase
## Màn 8 — "Linh Hư Cơ Xưởng" — CHƯƠNG ~15 phút (arc Cơ Quan Môn, redesign 12/2026).
## Công xưởng hút linh mạch giữa rừng tàn — trời tím = KHÍ THẢI máy hút mạch.
## 4 hồi: bìa rừng nhiễm độc → sân xưởng (trận) → lõi xưởng (ống xả dày nhất) →
## cổng sau: MINI-BOSS THIẾT CỰ LINH rơi 【Phong Lôi Châu】.

const MA := Color(0.85, 0.6, 1.0)      # thú nhiễm khí thải
const BR := Color(0.95, 0.8, 0.68)     # máy — đồng thau ám khói

const WOLF_MA := {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 140.0, "attack_damage": 22.0, "chase_mult": 1.45, "tint": MA}
const FOX_MA := {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 110.0, "attack_damage": 22.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44), "tint": MA}
const DOLL := {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "tint": BR, "max_health": 150.0, "attack_damage": 23.0, "move_speed": 95.0, "col_size": Vector2(40, 60), "sprite_scale": 0.95}
const TROOP := {"frames_path": "res://assets/frames/mob_soldier.tres", "mechanical": true, "tint": BR, "max_health": 180.0, "attack_damage": 23.0, "move_speed": 80.0, "col_size": Vector2(44, 62), "sprite_scale": 0.95}
const KITE := {"frames_path": "res://assets/frames/mob_thunderbird.tres", "mechanical": true, "tint": BR, "flies": true, "max_health": 85.0, "attack_damage": 22.0, "sprite_scale": 0.75, "col_size": Vector2(46, 38), "detect_range": 400.0}
const GOLEM := {"frames_path": "res://assets/frames/mob_golem.tres", "mechanical": true,
	"tint": Color(1.3, 0.84, 0.5), "max_health": 420.0, "attack_damage": 26.0, "touch_damage": 16.0,
	"move_speed": 55.0, "chase_mult": 1.15, "attack_range": 92.0, "detect_range": 360.0,
	"patrol_range": 90.0, "col_size": Vector2(58, 66), "sprite_scale": 1.15,
	"cult_reward": 120.0, "stone_reward": 25, "drop_artifact": "phong_loi_chau"}
const DECOS := [["bg_xianxia_deco_01_00", 0.18], ["bg_xianxia_deco_01_02", 0.4]]
const PLAT := Color(0.32, 0.24, 0.4)

func _ready() -> void:
	super._ready()
	terrain_set = "bamboo"
	build_sky(Color(0.12, 0.07, 0.20), Color(0.42, 0.24, 0.42))
	build_depth_background("01")
	build_ambient(Color(0.72, 0.45, 0.9, 0.85))   # tàn tro tím — khí thải
	_mech_backdrop()
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — BÌA RỪNG NHIỄM ĐỘC: thú tím + đường ống hút mạch ═══
	var r1 := cursor_x
	var m1 := seg_run(1400)
	decorate(r1, cursor_x, DECOS, 440.0)
	Mech.pipe_h(_world_root, r1 + 70, 585, 1260, "copper")
	Mech.gauge(_world_root, Vector2(500, 535), 1.2)
	spawn_pickup(Vector2(420, 500), Pickup.Kind.LINH_KHI, 34)
	mob_at(m1 - 220, WOLF_MA)
	_vent(m1 + 40, 0.9)
	mob_at(m1 + 300, FOX_MA)
	spawn_pickup(Vector2(m1 + 520, 500), Pickup.Kind.LINH_KHI, 34)
	seg_gap(160)
	var m2 := seg_run(850)
	Mech.pipe_v(_world_root, m2 + 300, 562, 150, "copper")   # ống cắm xuống linh mạch
	mob_at(m2 - 100, TROOP)
	mob_at(m2 + 200, KITE)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — SÂN XƯỞNG: trận pháp giữa bánh răng đồng đỏ ═══
	seg_gap(150)
	var i1 := cursor_x
	seg_isles(3, 310, 160)
	mob_at(i1 + 155, KITE)
	spawn_pickup(Vector2(cursor_x - 155, 490), Pickup.Kind.LINH_THACH, 20)
	seg_gap(150)
	var a1 := cursor_x
	seg_run(1050)
	Mech.gear(_world_root, Vector2(a1 + 110, 566), 20, 10, 0.08, "copper")
	Mech.gear(_world_root, Vector2(a1 + 139, 582), 13, 7, -0.13, "copper")
	_vent(a1 + 320, 0.0)
	_vent(cursor_x - 280, 2.0)
	add_arena(a1 + 80, cursor_x - 80, [
		[DOLL, TROOP],
		[KITE, DOLL, WOLF_MA],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — LÕI XƯỞNG: hành lang ống xả dày nhất + linh tuyền ═══
	seg_gap(160)
	var r3 := cursor_x
	var m3 := seg_run(1500)
	decorate(r3, cursor_x, DECOS, 440.0)
	Mech.pipe_h(_world_root, r3 + 50, 585, 1400, "copper")
	Mech.gauge(_world_root, Vector2(m3 + 260, 535), 1.2)
	_vent(r3 + 260, 0.0)
	_vent(r3 + 620, 1.1)
	_vent(r3 + 980, 2.2)
	_vent(r3 + 1340, 0.6)
	mob_at(m3 - 420, DOLL)
	mob_at(m3 + 180, TROOP)
	# NHỤC KHÔI (biobot): xác cương thi + khô lâu bị Cơ Quan Môn cấy máy — thí nghiệm tà đạo
	mob_at(m3 - 150, {"frames_path": "res://assets/frames/mob_jiangshi.tres", "mechanical": true, "max_health": 190.0, "attack_damage": 24.0, "move_speed": 76.0, "col_size": Vector2(44, 60), "sprite_scale": 0.95, "tint": Color(0.72, 1.0, 0.68)})
	mob_at(m1 + 560, {"frames_path": "res://assets/frames/mob_skeleton.tres", "mechanical": true, "max_health": 160.0, "attack_damage": 23.0, "move_speed": 85.0, "col_size": Vector2(40, 60), "sprite_scale": 0.95, "tint": Color(0.8, 0.95, 0.75)})
	spawn_pickup(Vector2(m3, 500), Pickup.Kind.DAN_DUOC, 60)
	seg_gap(150)
	seg_plats(4, 115, 130, 425, 85)
	seg_gap(60)
	var m4 := seg_run(680)
	add_spring(m4 - 60)
	mob_at(m4 + 180, FOX_MA)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 4 — CỔNG SAU: trận chót + THIẾT CỰ LINH gác cổng ═══
	seg_gap(160)
	var a2 := cursor_x
	seg_run(1000)
	Mech.gear(_world_root, Vector2(a2 + 120, 568), 18, 9, 0.1, "copper")
	_vent(a2 + 360, 1.4)
	add_arena(a2 + 80, cursor_x - 80, [
		[TROOP, DOLL, KITE],
		[WOLF_MA, DOLL, TROOP],
	])
	seg_gap(150)
	var r4 := cursor_x
	var m5 := seg_run(1300)
	decorate(r4, cursor_x, DECOS, 440.0)
	Mech.pipe_h(_world_root, r4 + 50, 585, 1200, "copper")
	mob_at(m5 - 280, WOLF_MA)
	spawn_pickup(Vector2(m5 - 80, 500), Pickup.Kind.DAN_DUOC, 60)

	# ═══ BOSS MÀN: THIẾT CỰ LINH (thăng cấp từ mini-boss) — rơi 【Phong Lôi Châu】 ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/mob_golem.tres",
		"boss_name": "Thiết Cự Linh",
		"sprite_scale": 1.5, "col_size": Vector2(84, 96),
		"max_hp": 700.0, "attack_damage": 25.0, "touch_damage": 18.0,
		"move_speed": 62.0, "mechanical": true,
		"special": "shockwave", "drop_artifact": "phong_loi_chau",
		"tint": Color(1.3, 0.84, 0.5), "arc_color": Color(1.0, 0.8, 0.4),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level09.tscn")

	spawn_player()
	Audio.play_music("machine")
	title_card("Linh Hư Cơ Xưởng", Color(0.95, 0.75, 0.9), Color(0.12, 0.04, 0.18))

func _vent(x: float, phase: float) -> void:
	Mech.vent(_world_root, Vector2(x, GY + ground_dy_at(x)), phase)

## Hậu cảnh: MÁY HÚT LINH MẠCH + ống khói — nguồn của "ma khí" tím
func _mech_backdrop() -> void:
	var pbg := ParallaxBackground.new()
	pbg.layer = -45
	add_child(pbg)
	var pl := ParallaxLayer.new()
	pl.motion_scale = Vector2(0.22, 0.22)
	pbg.add_child(pl)
	var sil := Color(0.15, 0.11, 0.22)
	Mech.vein_drill(pl, Vector2(380, 650), 1.0)
	Mech.smokestack(pl, Vector2(700, 648), 210.0, 48.0, sil)
	Mech.vein_drill(pl, Vector2(1150, 655), 1.25)
	Mech.smokestack(pl, Vector2(1520, 646), 170.0, 42.0, sil)
	pl.motion_mirroring = Vector2(1850, 0)
