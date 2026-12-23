extends LevelBase
## Màn 3 — "Thạch Kiều Vạn Trượng": cầu đá gãy khúc trên biển mây, yêu điểu (dơi bay) xuất hiện.

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.22, 0.28, 0.48), Color(0.80, 0.66, 0.62))
	build_depth_background("02")
	build_ambient(Color(0.85, 0.9, 1.0, 0.7))

	set_spawn(Vector2(130, 420))
	add_hud()

	# cầu đá: nhiều nhịp ngắn, hố liên tiếp — bài platforming chính
	add_ground(0, 560, 480, 220)
	add_ground(640, 560, 380, 220)
	add_ground(1180, 560, 420, 220)
	add_ground(1770, 560, 360, 220)
	add_ground(2300, 560, 460, 220)
	add_ground(2940, 560, 660, 220)

	add_ground(500, 440, 120, 28, Color(0.3, 0.34, 0.46))
	add_ground(1060, 430, 100, 28, Color(0.3, 0.34, 0.46))
	add_ground(1640, 440, 110, 28, Color(0.3, 0.34, 0.46))
	add_ground(2160, 430, 120, 28, Color(0.3, 0.34, 0.46))
	add_ground(2800, 440, 120, 28, Color(0.3, 0.34, 0.46))

	spawn_pickup(Vector2(560, 380), Pickup.Kind.LINH_KHI, 25)
	spawn_pickup(Vector2(1110, 370), Pickup.Kind.LINH_KHI, 25)
	spawn_pickup(Vector2(1695, 380), Pickup.Kind.LINH_THACH, 12)
	spawn_pickup(Vector2(2220, 370), Pickup.Kind.LINH_KHI, 28)
	spawn_pickup(Vector2(2550, 500), Pickup.Kind.DAN_DUOC, 45)
	spawn_pickup(Vector2(3350, 500), Pickup.Kind.LINH_KHI, 30)
	# PHÁP BẢO trên nhịp cầu cao cuối — phần thưởng leo trèo: mở Lạc Nhạn Trảm
	spawn_artifact(Vector2(2860, 385), "tran_nhac_an")

	# yêu điểu bay lượn trên các nhịp cầu
	spawn_enemy(Vector2(850, 400), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 45.0, "attack_damage": 14.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 340.0})
	spawn_enemy(Vector2(1400, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 70.0, "attack_damage": 14.0})
	spawn_enemy(Vector2(1980, 390), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 45.0, "attack_damage": 14.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 340.0})
	spawn_enemy(Vector2(2500, 500), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 85.0, "attack_damage": 15.0, "move_speed": 120.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9})
	spawn_enemy(Vector2(3150, 400), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 50.0, "attack_damage": 15.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 340.0})

	add_prop("bg_xianxia_deco_01_02", Vector2(250, 560), 0.38)
	add_prop("bg_xianxia_deco_01_05", Vector2(1350, 560), 0.45, true)
	add_prop("bg_xianxia_deco_01_02", Vector2(3100, 560), 0.42, true)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level04.tscn")

	spawn_player()
	Audio.play_music("stone")
	title_card("Thạch Kiều Vạn Trượng")
