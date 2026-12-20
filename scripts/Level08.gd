extends LevelBase
## Màn 8 — "Ma Khí Sâm Lâm": rừng tre nhiễm ma khí — trời tím sẫm, quái elite nhuộm tím,
## mật độ địch cao nhất trước boss.

func _ready() -> void:
	super._ready()
	terrain_set = "bamboo"
	build_sky(Color(0.12, 0.07, 0.20), Color(0.42, 0.24, 0.42))
	build_depth_background("01")
	build_ambient(Color(0.72, 0.45, 0.9, 0.85))   # tàn tro tím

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

	spawn_pickup(Vector2(400, 500), Pickup.Kind.LINH_KHI, 34)
	spawn_pickup(Vector2(1255, 300), Pickup.Kind.DAN_DUOC, 60)
	spawn_pickup(Vector2(1700, 370), Pickup.Kind.LINH_THACH, 20)
	spawn_pickup(Vector2(2250, 500), Pickup.Kind.LINH_KHI, 36)
	spawn_pickup(Vector2(3050, 500), Pickup.Kind.DAN_DUOC, 60)

	var MA := Color(0.85, 0.6, 1.0)   # tint ma khí
	spawn_enemy(Vector2(550, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 140.0, "attack_damage": 22.0, "chase_mult": 1.45, "tint": MA})
	spawn_enemy(Vector2(1100, 500), {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 180.0, "attack_damage": 23.0, "move_speed": 80.0, "col_size": Vector2(44, 60), "sprite_scale": 0.95, "tint": MA})
	spawn_enemy(Vector2(1400, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 110.0, "attack_damage": 22.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44), "tint": MA})
	spawn_enemy(Vector2(2000, 500), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 160.0, "attack_damage": 23.0, "move_speed": 135.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9, "tint": MA})
	spawn_enemy(Vector2(2300, 400), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 85.0, "attack_damage": 22.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 400.0, "tint": MA})
	spawn_enemy(Vector2(2900, 500), {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 180.0, "attack_damage": 23.0, "move_speed": 80.0, "col_size": Vector2(44, 60), "sprite_scale": 0.95, "tint": MA})
	spawn_enemy(Vector2(3250, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 145.0, "attack_damage": 23.0, "chase_mult": 1.45, "tint": MA})

	add_prop("bg_xianxia_deco_01_00", Vector2(300, 560), 0.2)
	add_prop("bg_xianxia_deco_01_00", Vector2(1500, 560), 0.18, true)
	add_prop("bg_xianxia_deco_01_02", Vector2(2150, 560), 0.42)
	add_prop("bg_xianxia_deco_01_00", Vector2(3350, 560), 0.2)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level09.tscn")

	spawn_player()
	Audio.play_music("explore")
	title_card("Ma Khí Sâm Lâm", Color(0.85, 0.6, 1.0), Color(0.12, 0.04, 0.18))
