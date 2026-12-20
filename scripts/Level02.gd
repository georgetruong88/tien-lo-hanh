extends LevelBase
## Màn 2 — "Trúc Lâm U Cốc": thung lũng tre rậm, sói + hồ ly đông hơn, hố rộng hơn Màn 1.

func _ready() -> void:
	super._ready()
	terrain_set = "bamboo"
	build_sky(Color(0.20, 0.34, 0.40), Color(0.72, 0.78, 0.58))
	build_depth_background("01")
	build_ambient(Color(0.75, 0.95, 0.6, 0.8))   # lá tre bay

	set_spawn(Vector2(140, 420))
	add_hud()

	add_ground(0, 560, 640, 220)
	add_ground(820, 560, 560, 220)          # hố 1: 180px
	add_ground(1560, 560, 820, 220)         # hố 2: 180px
	add_ground(2560, 560, 1040, 220)        # hố 3: 180px

	add_ground(640, 430, 140, 28, Color(0.3, 0.4, 0.3))
	add_ground(1400, 420, 130, 28, Color(0.3, 0.4, 0.3))
	add_ground(2400, 430, 130, 28, Color(0.3, 0.4, 0.3))
	add_ground(1900, 360, 150, 28, Color(0.3, 0.4, 0.3))   # bệ cao giữa màn — linh thạch

	spawn_pickup(Vector2(420, 500), Pickup.Kind.LINH_KHI, 22)
	spawn_pickup(Vector2(705, 370), Pickup.Kind.LINH_KHI, 25)
	spawn_pickup(Vector2(1465, 360), Pickup.Kind.LINH_KHI, 25)
	spawn_pickup(Vector2(1975, 300), Pickup.Kind.LINH_THACH, 12)
	spawn_pickup(Vector2(2300, 500), Pickup.Kind.DAN_DUOC, 40)
	spawn_pickup(Vector2(3100, 500), Pickup.Kind.LINH_KHI, 28)

	spawn_enemy(Vector2(1000, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 60.0, "attack_damage": 13.0})
	spawn_enemy(Vector2(1250, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 55.0, "attack_damage": 13.0, "patrol_range": 180.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)})
	spawn_enemy(Vector2(1800, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 60.0, "attack_damage": 13.0})
	spawn_enemy(Vector2(2100, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 60.0, "attack_damage": 13.0})
	spawn_enemy(Vector2(2900, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 55.0, "attack_damage": 13.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)})
	spawn_enemy(Vector2(3250, 500), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 65.0, "attack_damage": 14.0})

	add_prop("bg_xianxia_deco_01_03", Vector2(300, 560), 0.24)
	add_prop("bg_xianxia_deco_01_01", Vector2(520, 560), 0.16, true)
	add_prop("bg_xianxia_deco_01_03", Vector2(1100, 560), 0.22, true)
	add_prop("bg_xianxia_deco_01_00", Vector2(1700, 560), 0.17)
	add_prop("bg_xianxia_deco_01_02", Vector2(2700, 560), 0.4)
	add_prop("bg_xianxia_deco_01_01", Vector2(3300, 560), 0.16)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level03.tscn")

	spawn_player()
	Audio.play_music("explore")
	title_card("Trúc Lâm U Cốc")
