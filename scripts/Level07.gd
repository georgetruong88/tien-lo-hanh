extends LevelBase
## Màn 7 — "Hàn Phong Lĩnh": đỉnh gió lạnh, bầy quái hỗn hợp phục kích trên gờ đá hẹp.

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.14, 0.18, 0.32), Color(0.55, 0.62, 0.78))
	build_depth_background("03")
	build_ambient(Color(0.85, 0.92, 1.0, 0.85))   # tuyết linh khí

	set_spawn(Vector2(130, 420))
	add_hud()

	add_ground(0, 560, 560, 220)
	add_ground(720, 480, 480, 300)
	add_ground(1360, 560, 640, 220)         # lòng chảo — ổ phục kích
	add_ground(2160, 480, 460, 300)
	add_ground(2780, 560, 820, 220)

	add_ground(590, 400, 100, 28, Color(0.3, 0.34, 0.46))
	add_ground(1240, 400, 90, 28, Color(0.3, 0.34, 0.46))
	add_ground(2040, 400, 90, 28, Color(0.3, 0.34, 0.46))
	add_ground(2660, 400, 90, 28, Color(0.3, 0.34, 0.46))
	add_ground(1560, 330, 110, 28, Color(0.3, 0.34, 0.46))

	spawn_pickup(Vector2(350, 500), Pickup.Kind.LINH_KHI, 32)
	spawn_pickup(Vector2(640, 340), Pickup.Kind.LINH_KHI, 32)
	spawn_pickup(Vector2(1610, 270), Pickup.Kind.DAN_DUOC, 55)
	spawn_pickup(Vector2(2085, 340), Pickup.Kind.LINH_THACH, 18)
	spawn_pickup(Vector2(3100, 500), Pickup.Kind.LINH_KHI, 34)

	# ổ phục kích lòng chảo: 2 cận chiến + 1 bay
	spawn_enemy(Vector2(1500, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 120.0, "attack_damage": 20.0, "chase_mult": 1.4})
	spawn_enemy(Vector2(1750, 500), {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 150.0, "attack_damage": 21.0, "move_speed": 75.0, "col_size": Vector2(44, 60), "sprite_scale": 0.9})
	spawn_enemy(Vector2(1650, 380), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 75.0, "attack_damage": 20.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 380.0})
	spawn_enemy(Vector2(900, 420), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 135.0, "attack_damage": 20.0, "move_speed": 130.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9})
	spawn_enemy(Vector2(2350, 420), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 135.0, "attack_damage": 20.0, "move_speed": 130.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9})
	spawn_enemy(Vector2(3000, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 120.0, "attack_damage": 20.0})
	spawn_enemy(Vector2(3350, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 100.0, "attack_damage": 20.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)})

	add_prop("bg_xianxia_deco_01_02", Vector2(300, 560), 0.4, true)
	add_prop("bg_xianxia_deco_01_05", Vector2(1450, 560), 0.45)
	add_prop("bg_xianxia_deco_01_02", Vector2(2900, 560), 0.42)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level08.tscn")

	spawn_player()
	Audio.play_music("explore")
	title_card("Hàn Phong Lĩnh", Color(0.85, 0.92, 1.0), Color(0.08, 0.12, 0.22))
