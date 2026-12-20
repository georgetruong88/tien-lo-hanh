extends LevelBase
## Màn 9 — "Thiên Thê": thang trời — gauntlet cuối cùng trước Đoạn Hồn Nhai.
## Sư phụ Túy Kiếm Tiên chờ ở chân thang dặn dò lần cuối.

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.10, 0.12, 0.26), Color(0.70, 0.52, 0.58))
	build_depth_background("02")
	build_ambient(Color(0.95, 0.85, 1.0, 0.7))

	set_spawn(Vector2(130, 420))
	add_hud()

	# thang trời: bậc lên liên tục, mỗi bậc một trạm gác
	add_ground(0, 560, 640, 220)
	add_ground(800, 480, 520, 300)
	add_ground(1480, 400, 520, 380)
	add_ground(2160, 320, 520, 460)
	add_ground(2840, 400, 760, 380)         # sân thượng trước cổng boss

	add_ground(660, 400, 120, 28, Color(0.3, 0.34, 0.46))
	add_ground(1340, 330, 120, 28, Color(0.3, 0.34, 0.46))
	add_ground(2020, 250, 120, 28, Color(0.3, 0.34, 0.46))
	add_ground(2720, 330, 100, 28, Color(0.3, 0.34, 0.46))

	spawn_pickup(Vector2(715, 340), Pickup.Kind.LINH_KHI, 36)
	spawn_pickup(Vector2(1395, 270), Pickup.Kind.LINH_KHI, 36)
	spawn_pickup(Vector2(2075, 190), Pickup.Kind.LINH_THACH, 22)
	spawn_pickup(Vector2(2450, 260), Pickup.Kind.DAN_DUOC, 65)
	spawn_pickup(Vector2(3150, 340), Pickup.Kind.DAN_DUOC, 65)

	spawn_enemy(Vector2(1000, 420), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 180.0, "attack_damage": 24.0, "move_speed": 140.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9})
	spawn_enemy(Vector2(1150, 380), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 95.0, "attack_damage": 24.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 400.0})
	spawn_enemy(Vector2(1700, 340), {"frames_path": "res://assets/frames/mob_jiangshi.tres", "max_health": 200.0, "attack_damage": 25.0, "move_speed": 85.0, "col_size": Vector2(44, 60), "sprite_scale": 0.95})
	spawn_enemy(Vector2(2400, 260), {"frames_path": "res://assets/frames/mob_wolf.tres", "max_health": 160.0, "attack_damage": 25.0, "chase_mult": 1.5})
	spawn_enemy(Vector2(2550, 220), {"frames_path": "res://assets/frames/mob_bat.tres", "flies": true, "max_health": 95.0, "attack_damage": 24.0, "sprite_scale": 0.7, "col_size": Vector2(40, 36), "detect_range": 400.0})
	# trạm cuối: thụ yêu elite thứ hai — cổng gác sân thượng
	spawn_enemy(Vector2(3100, 330), {"frames_path": "res://assets/frames/mob_treant.tres", "max_health": 380.0, "attack_damage": 28.0, "touch_damage": 20.0, "move_speed": 60.0, "chase_mult": 1.2, "attack_range": 95.0, "col_size": Vector2(64, 78), "sprite_scale": 1.2, "tint": Color(0.8, 0.65, 1.0), "cult_reward": 120.0, "stone_reward": 15})

	var master := spawn_npc(Vector2(380, 496), {
		"npc_name": "Túy Kiếm Tiên",
		"frames_path": "res://assets/frames/hero_staffbeggar.tres",
		"voice": "voice_master",
		"face": 1,
	})
	master.lines = [
		"Tiểu tử, ngươi đã tới được Thiên Thê... Ta không nhìn lầm người.",
		"Trên kia là Đoạn Hồn Nhai — nơi Ma Kiếm Tiên chờ ngươi. Hắn chính là chủ nhân của mảnh linh căn trong người ngươi.",
		"Nhớ kỹ: lướt né khi hắn thu mình, và đừng đứng yên khi trận ấn đỏ hiện dưới chân.",
		"Đi đi. Uống với ta một chén khi ngươi trở về... *ực*",
	]

	add_prop("bg_xianxia_deco_01_02", Vector2(500, 560), 0.44)
	add_prop("bg_xianxia_deco_01_05", Vector2(1600, 400), 0.45, true)
	add_prop("bg_xianxia_deco_01_02", Vector2(2950, 400), 0.4)

	add_goal(Vector2(3500, 300))
	set_next_scene("res://scenes/levels/Level10.tscn")

	spawn_player()
	Audio.play_music("explore")
	title_card("Thiên Thê", Color(1.0, 0.9, 0.6), Color(0.2, 0.12, 0.3))
