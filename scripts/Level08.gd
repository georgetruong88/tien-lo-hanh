extends LevelBase
## Màn 8 — "Linh Hư Cơ Xưởng" (arc Cơ Quan Môn): công xưởng hút linh mạch giữa rừng tàn.
## Trời tím KHÔNG phải ma khí — là khí thải linh lực từ máy hút mạch (hậu cảnh).
## Thú rừng nhiễm khí thải (tint tím) lẫn đội khôi lỗi; cuối màn mini-boss
## THIẾT CỰ LINH (golem đồng) gác cổng. Mật độ địch cao nhất trước boss.

const MA := Color(0.85, 0.6, 1.0)      # thú nhiễm khí thải
const BR := Color(0.95, 0.8, 0.68)     # máy — đồng thau ám khói

func _ready() -> void:
	super._ready()
	terrain_set = "bamboo"
	build_sky(Color(0.12, 0.07, 0.20), Color(0.42, 0.24, 0.42))
	build_depth_background("01")
	build_ambient(Color(0.72, 0.45, 0.9, 0.85))   # tàn tro tím — khí thải
	_mech_backdrop()

	set_spawn(Vector2(130, 420))
	add_hud()

	add_ground(0, 560, 760, 220)
	add_ground(920, 560, 700, 220)
	add_ground(1780, 560, 760, 220)
	add_ground(2700, 560, 900, 220)

	add_ground(780, 430, 120, 28, Color(0.32, 0.24, 0.4))
	add_ground(1640, 430, 120, 28, Color(0.32, 0.24, 0.4))
	add_ground(2560, 430, 120, 28, Color(0.32, 0.24, 0.4))
	add_ground(1200, 360, 130, 28, Color(0.32, 0.24, 0.4))

	# ── Đường ống hút mạch chạy XUYÊN màn — nối các khối về phía máy chủ; bánh răng + đồng hồ ──
	Mech.pipe_h(_world_root, 80, 585, 640, "copper")
	Mech.pipe_v(_world_root, 744, 562, 150, "copper")       # ống cắm xuống linh mạch
	Mech.gauge(_world_root, Vector2(500, 535), 1.2)
	Mech.pipe_h(_world_root, 950, 585, 640, "copper")
	Mech.gear(_world_root, Vector2(1300, 566), 20, 10, 0.08, "copper")
	Mech.gear(_world_root, Vector2(1329, 582), 13, 7, -0.13, "copper")
	Mech.pipe_v(_world_root, 1604, 562, 150, "copper")
	Mech.pipe_h(_world_root, 1810, 585, 700, "copper")
	Mech.gauge(_world_root, Vector2(2450, 535), 1.2)
	Mech.pipe_h(_world_root, 2730, 585, 840, "copper")
	Mech.gear(_world_root, Vector2(3050, 568), 18, 9, 0.1, "copper")

	# ── Ống xả hơi — nhịp dày hơn màn 7 (xưởng đang chạy hết công suất) ──
	_vent(560, 560, 0.9)
	_vent(1160, 560, 0.0)
	_vent(1420, 560, 2.0)
	_vent(2100, 560, 1.1)
	_vent(2920, 560, 2.6)

	spawn_pickup(Vector2(400, 500), Pickup.Kind.LINH_KHI, 34)
	spawn_pickup(Vector2(1255, 300), Pickup.Kind.DAN_DUOC, 60)
	spawn_pickup(Vector2(1700, 370), Pickup.Kind.LINH_THACH, 20)
	spawn_pickup(Vector2(2250, 500), Pickup.Kind.LINH_KHI, 36)
	spawn_pickup(Vector2(3050, 500), Pickup.Kind.DAN_DUOC, 60)

	# thú rừng nhiễm khí thải (tint tím — "ma khí" chính là khí thải máy)
	spawn_enemy(Vector2(550, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 140.0, "attack_damage": 22.0, "chase_mult": 1.45, "tint": MA})
	spawn_enemy(Vector2(1400, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 110.0, "attack_damage": 22.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44), "tint": MA})
	spawn_enemy(Vector2(3250, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 145.0, "attack_damage": 23.0, "chase_mult": 1.45, "tint": MA})
	# đội cơ quan vận hành xưởng
	spawn_enemy(Vector2(1100, 500), {"frames_path": "res://assets/frames/mob_soldier.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 180.0, "attack_damage": 23.0, "move_speed": 80.0, "col_size": Vector2(44, 62), "sprite_scale": 0.95})
	spawn_enemy(Vector2(2000, 500), {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 150.0, "attack_damage": 23.0, "move_speed": 95.0, "col_size": Vector2(40, 60), "sprite_scale": 0.95})
	spawn_enemy(Vector2(2300, 400), {"frames_path": "res://assets/frames/mob_thunderbird.tres", "mechanical": true, "face_left": true, "tint": BR, "flies": true, "max_health": 85.0, "attack_damage": 22.0, "sprite_scale": 0.75, "col_size": Vector2(46, 38), "detect_range": 400.0})
	spawn_enemy(Vector2(2900, 500), {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 150.0, "attack_damage": 23.0, "col_size": Vector2(40, 60), "sprite_scale": 0.95})

	# ── MINI-BOSS: THIẾT CỰ LINH — golem đồng gác cổng linh môn ──
	spawn_enemy(Vector2(3330, 490), {
		"frames_path": "res://assets/frames/mob_golem.tres",
		"mechanical": true,
		"face_left": true,
		"tint": Color(1.3, 0.84, 0.5),   # đẩy mạnh kênh đỏ+vàng — đá xám thành giáp đồng, nổi giữa nền tím
		"max_health": 420.0,
		"attack_damage": 26.0,
		"touch_damage": 16.0,
		"move_speed": 55.0,
		"chase_mult": 1.15,
		"attack_range": 92.0,
		"detect_range": 360.0,
		"patrol_range": 90.0,
		"col_size": Vector2(58, 66),
		"sprite_scale": 1.15,
		"cult_reward": 120.0,
		"stone_reward": 25,
	})

	add_prop("bg_xianxia_deco_01_00", Vector2(300, 560), 0.2)
	add_prop("bg_xianxia_deco_01_00", Vector2(1500, 560), 0.18, true)
	add_prop("bg_xianxia_deco_01_02", Vector2(2150, 560), 0.42)
	add_prop("bg_xianxia_deco_01_00", Vector2(3350, 560), 0.2)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level09.tscn")

	spawn_player()
	Audio.play_music("machine")
	title_card("Linh Hư Cơ Xưởng", Color(0.95, 0.75, 0.9), Color(0.12, 0.04, 0.18))

func _vent(x: float, top_y: float, phase: float) -> void:
	Mech.vent(_world_root, Vector2(x, top_y + ground_dy_at(x)), phase)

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
