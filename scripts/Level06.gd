extends LevelBase
## Màn 6 — "Vân Hải Phi Đạo": đường bay trên biển mây — đảo mây nhỏ, hố nhiều,
## yêu điểu + hồ ly lửa quấy rối giữa không trung.

func _ready() -> void:
	super._ready()
	terrain_set = "cloud"
	build_sky(Color(0.30, 0.42, 0.62), Color(0.95, 0.88, 0.80))
	build_depth_background("04")
	build_ambient(Color(1.0, 1.0, 1.0, 0.75))

	set_spawn(Vector2(130, 420))
	add_hud()

	# đảo mây: nhịp ngắn dần, đòi hỏi nhảy chuẩn (có nhảy đôi từ đầu game)
	add_ground(0, 560, 420, 220)
	add_ground(580, 560, 320, 220)
	add_ground(1060, 560, 300, 220)
	add_ground(1540, 560, 340, 220)
	add_ground(2060, 560, 320, 220)
	add_ground(2560, 560, 300, 220)
	add_ground(3020, 560, 580, 220)

	# bệ mây lửng giữa các hố — tuyến phụ ăn linh thạch
	add_ground(440, 430, 110, 26, Color(0.8, 0.85, 0.95))
	add_ground(920, 420, 110, 26, Color(0.8, 0.85, 0.95))
	add_ground(1400, 430, 110, 26, Color(0.8, 0.85, 0.95))
	add_ground(1920, 420, 110, 26, Color(0.8, 0.85, 0.95))
	add_ground(2420, 430, 110, 26, Color(0.8, 0.85, 0.95))
	add_ground(2900, 420, 90, 26, Color(0.8, 0.85, 0.95))
	add_ground(1680, 310, 120, 26, Color(0.8, 0.85, 0.95))   # bệ cao — đan dược

	spawn_pickup(Vector2(495, 370), Pickup.Kind.LINH_KHI, 30)
	spawn_pickup(Vector2(975, 360), Pickup.Kind.LINH_KHI, 30)
	spawn_pickup(Vector2(1455, 370), Pickup.Kind.LINH_THACH, 16)
	spawn_pickup(Vector2(1740, 250), Pickup.Kind.DAN_DUOC, 55)
	spawn_pickup(Vector2(1975, 360), Pickup.Kind.LINH_KHI, 32)
	spawn_pickup(Vector2(2945, 360), Pickup.Kind.LINH_THACH, 16)

	spawn_enemy(Vector2(750, 410), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 65.0, "attack_damage": 18.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 360.0})
	spawn_enemy(Vector2(1210, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 90.0, "attack_damage": 18.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)})
	spawn_enemy(Vector2(1770, 400), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 65.0, "attack_damage": 18.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 360.0})
	spawn_enemy(Vector2(2210, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 90.0, "attack_damage": 18.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)})
	spawn_enemy(Vector2(2700, 400), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 70.0, "attack_damage": 19.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 360.0})
	spawn_enemy(Vector2(3300, 500), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 120.0, "attack_damage": 19.0, "move_speed": 130.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9})

	add_prop("bg_xianxia_deco_01_04", Vector2(250, 560), 0.22)
	add_prop("bg_xianxia_deco_01_04", Vector2(1650, 560), 0.2, true)
	add_prop("bg_xianxia_deco_01_04", Vector2(3200, 560), 0.22)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level07.tscn")

	spawn_player()
	Audio.play_music("explore")
	title_card("Vân Hải Phi Đạo", Color(1.0, 1.0, 0.95), Color(0.2, 0.3, 0.45))
