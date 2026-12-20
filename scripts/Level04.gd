extends LevelBase
## Màn 4 — "Hồng Nhai Đạo": đường vách đất đỏ bậc thang, cương thi xuất hiện.

func _ready() -> void:
	super._ready()
	terrain_set = "redclay"
	build_sky(Color(0.34, 0.20, 0.26), Color(0.92, 0.62, 0.42))
	build_depth_background("03")
	build_ambient(Color(1.0, 0.7, 0.45, 0.8))   # bụi đỏ hoàng hôn

	set_spawn(Vector2(130, 420))
	add_hud()

	# bậc thang lên dần rồi xuống — địa hình cao độ đổi
	add_ground(0, 560, 700, 220)
	add_ground(860, 480, 560, 300)          # bậc cao hơn 80px
	add_ground(1580, 400, 520, 380)         # bậc cao nhất
	add_ground(2260, 480, 540, 300)         # xuống bậc
	add_ground(2960, 560, 640, 220)

	add_ground(730, 400, 110, 28, Color(0.5, 0.3, 0.26))
	add_ground(1460, 330, 100, 28, Color(0.5, 0.3, 0.26))
	add_ground(2140, 400, 100, 28, Color(0.5, 0.3, 0.26))
	add_ground(2840, 480, 100, 28, Color(0.5, 0.3, 0.26))

	spawn_pickup(Vector2(500, 500), Pickup.Kind.LINH_KHI, 26)
	spawn_pickup(Vector2(785, 340), Pickup.Kind.LINH_KHI, 28)
	spawn_pickup(Vector2(1510, 270), Pickup.Kind.LINH_THACH, 14)
	spawn_pickup(Vector2(1840, 340), Pickup.Kind.DAN_DUOC, 45)
	spawn_pickup(Vector2(2890, 420), Pickup.Kind.LINH_KHI, 30)
	spawn_pickup(Vector2(3300, 500), Pickup.Kind.LINH_KHI, 30)

	spawn_enemy(Vector2(1050, 420), {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 110.0, "attack_damage": 16.0, "move_speed": 70.0, "col_size": Vector2(44, 60), "sprite_scale": 0.9})
	spawn_enemy(Vector2(1300, 420), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 85.0, "attack_damage": 16.0})
	spawn_enemy(Vector2(1800, 340), {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 110.0, "attack_damage": 16.0, "move_speed": 70.0, "col_size": Vector2(44, 60), "sprite_scale": 0.9})
	spawn_enemy(Vector2(2050, 300), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 55.0, "attack_damage": 16.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36)})
	spawn_enemy(Vector2(2500, 420), {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 120.0, "attack_damage": 17.0, "move_speed": 75.0, "col_size": Vector2(44, 60), "sprite_scale": 0.9})
	spawn_enemy(Vector2(3250, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 90.0, "attack_damage": 16.0})

	add_prop("bg_xianxia_deco_01_02", Vector2(350, 560), 0.4)
	add_prop("bg_xianxia_deco_01_03", Vector2(1150, 480), 0.24, true)
	add_prop("bg_xianxia_deco_01_02", Vector2(1900, 400), 0.36)
	add_prop("bg_xianxia_deco_01_05", Vector2(3150, 560), 0.45)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level05.tscn")

	spawn_player()
	Audio.play_music("explore")
	title_card("Hồng Nhai Đạo", Color(1.0, 0.8, 0.6), Color(0.3, 0.1, 0.08))
