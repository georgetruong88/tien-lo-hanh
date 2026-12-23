extends LevelBase
## Màn 5 — "Cổ Tự Hoang Phế": chùa đổ nát giữa núi, THỤ YÊU cổ thụ trấn giữ (elite),
## Lâm Tố Tố chờ trước cổng chùa.

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.16, 0.20, 0.30), Color(0.58, 0.52, 0.62))
	build_depth_background("02")
	build_ambient(Color(0.8, 0.85, 1.0, 0.6))

	set_spawn(Vector2(130, 420))
	add_hud()

	add_ground(0, 560, 900, 220)
	add_ground(1060, 560, 760, 220)
	add_ground(1980, 560, 620, 220)         # sân chùa — đấu thụ yêu
	add_ground(2760, 560, 840, 220)

	add_ground(920, 440, 130, 28, Color(0.3, 0.34, 0.46))
	add_ground(1300, 420, 130, 28, Color(0.3, 0.34, 0.46))
	add_ground(1860, 430, 110, 28, Color(0.3, 0.34, 0.46))
	add_ground(2660, 440, 90, 28, Color(0.3, 0.34, 0.46))

	spawn_pickup(Vector2(450, 500), Pickup.Kind.LINH_KHI, 28)
	spawn_pickup(Vector2(985, 380), Pickup.Kind.LINH_KHI, 28)
	spawn_pickup(Vector2(1365, 360), Pickup.Kind.LINH_THACH, 15)
	spawn_pickup(Vector2(1700, 500), Pickup.Kind.DAN_DUOC, 50)
	spawn_pickup(Vector2(2500, 500), Pickup.Kind.DAN_DUOC, 50)   # trước + sau thụ yêu
	# PHÁP BẢO trong sân chùa — phần thưởng hạ thụ yêu: mở Vạn Kiếm Hộ Thân
	spawn_artifact(Vector2(2380, 480), "kiem_tran_do")
	spawn_pickup(Vector2(3200, 500), Pickup.Kind.LINH_KHI, 32)

	spawn_enemy(Vector2(650, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "max_health": 75.0, "attack_damage": 17.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)})
	spawn_enemy(Vector2(1500, 500), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 105.0, "attack_damage": 17.0, "move_speed": 125.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9})
	# THỤ YÊU — elite cổ thụ: trâu bò, đòn nặng, chậm; nhuộm đỏ ma khí
	spawn_enemy(Vector2(2300, 490), {"frames_path": "res://assets/frames/mob_treant.tres", "max_health": 300.0, "attack_damage": 24.0, "touch_damage": 18.0, "move_speed": 55.0, "chase_mult": 1.15, "attack_range": 95.0, "col_size": Vector2(64, 78), "sprite_scale": 1.15, "tint": Color(1.0, 0.75, 0.7), "cult_reward": 90.0, "stone_reward": 12})
	spawn_enemy(Vector2(3050, 500), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 60.0, "attack_damage": 17.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36)})

	var heroine := spawn_npc(Vector2(1750, 496), {
		"npc_name": "Lâm Tố Tố",
		"frames_path": "res://assets/frames/hero_heroine.tres",
		"voice": "voice_heroine",
		"face": 1,
	})
	heroine.lines = [
		"Lại gặp ngươi! Tu vi của ngươi... tiến nhanh thật.",
		"Cổ tự phía trước có thụ yêu nghìn năm trấn giữ. Đòn của nó nặng lắm — đừng tiếc kiếm khí.",
		"Qua được nó, đường lên Vân Hải mới mở. Bảo trọng.",
	]

	add_prop("bg_xianxia_deco_01_02", Vector2(400, 560), 0.42)
	add_prop("bg_xianxia_deco_01_00", Vector2(1200, 560), 0.18, true)
	add_prop("bg_xianxia_deco_01_02", Vector2(2050, 560), 0.4, true)
	add_prop("bg_xianxia_deco_01_01", Vector2(2900, 560), 0.16)

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level06.tscn")

	spawn_player()
	Audio.play_music("stone")
	title_card("Cổ Tự Hoang Phế", Color(0.85, 0.9, 1.0), Color(0.1, 0.12, 0.2))
