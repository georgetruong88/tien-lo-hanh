extends LevelBase
## Màn 7 — "Thiết Phong Quan" (arc Cơ Quan Môn): tiền đồn cơ quan trên đỉnh gió lạnh.
## Hàn Phong Lĩnh cũ bị Cơ Quan Môn chiếm — ống đồng men theo đường, bánh răng gắn vách,
## ống xả hơi lệch pha (hazard mới), đội khôi lỗi phục kích lòng chảo.

const BR := Color(1.0, 0.87, 0.62)   # tint đồng thau cho quái cơ quan

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.14, 0.18, 0.32), Color(0.55, 0.62, 0.78))
	build_depth_background("03")
	build_ambient(Color(0.85, 0.92, 1.0, 0.85))   # tuyết linh khí
	_mech_backdrop()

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

	# ── Trang trí cơ quan: ống đồng men theo đường, leo vách; bánh răng ăn khớp; đồng hồ ──
	Mech.pipe_h(_world_root, 60, 584, 430)
	Mech.pipe_v(_world_root, 544, 562, 150)          # ống đổ xuống vách khối đầu
	Mech.pipe_v(_world_root, 734, 486, 200)          # ống leo khối cao
	Mech.gear(_world_root, Vector2(762, 560), 18, 9, 0.12)
	Mech.gear(_world_root, Vector2(788, 578), 12, 7, -0.18)   # cặp bánh răng ăn khớp
	Mech.pipe_h(_world_root, 1395, 586, 560)
	Mech.gauge(_world_root, Vector2(1420, 536), 1.2)
	Mech.pipe_v(_world_root, 2596, 486, 200)
	Mech.gear(_world_root, Vector2(2574, 574), 16, 8, -0.1)
	Mech.pipe_h(_world_root, 2820, 584, 700)
	Mech.gauge(_world_root, Vector2(3330, 534), 1.2)

	# ── Ống xả hơi — lệch pha tạo nhịp platforming; ống đầu (x430) dạy hazard trước ổ phục kích ──
	_vent(430, 560, 2.1)
	_vent(1480, 560, 0.0)
	_vent(1840, 560, 1.4)
	_vent(3080, 560, 2.8)

	spawn_pickup(Vector2(350, 500), Pickup.Kind.LINH_KHI, 32)
	spawn_pickup(Vector2(640, 340), Pickup.Kind.LINH_KHI, 32)
	spawn_pickup(Vector2(1610, 270), Pickup.Kind.DAN_DUOC, 55)
	spawn_pickup(Vector2(2085, 340), Pickup.Kind.LINH_THACH, 18)
	spawn_pickup(Vector2(3100, 500), Pickup.Kind.LINH_KHI, 34)

	# ổ phục kích lòng chảo: 2 khôi lỗi + 1 mộc diên bay (cân bằng giữ như bầy cũ)
	spawn_enemy(Vector2(1500, 500), {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 120.0, "attack_damage": 20.0, "chase_mult": 1.4, "col_size": Vector2(40, 60), "sprite_scale": 0.9})
	spawn_enemy(Vector2(1750, 500), {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 120.0, "attack_damage": 20.0, "col_size": Vector2(40, 60), "sprite_scale": 0.9})
	spawn_enemy(Vector2(1650, 380), {"frames_path": "res://assets/frames/mob_thunderbird.tres", "mechanical": true, "face_left": true, "tint": BR, "flies": true, "max_health": 75.0, "attack_damage": 20.0, "sprite_scale": 0.75, "col_size": Vector2(46, 38), "detect_range": 380.0})
	# cơ giáp binh đi tuần 2 đầu đèo
	spawn_enemy(Vector2(900, 420), {"frames_path": "res://assets/frames/mob_soldier.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 150.0, "attack_damage": 21.0, "move_speed": 85.0, "col_size": Vector2(44, 62), "sprite_scale": 0.9})
	spawn_enemy(Vector2(2350, 420), {"frames_path": "res://assets/frames/mob_soldier.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 150.0, "attack_damage": 21.0, "move_speed": 85.0, "col_size": Vector2(44, 62), "sprite_scale": 0.9})
	spawn_enemy(Vector2(3000, 500), {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "face_left": true, "tint": BR, "max_health": 120.0, "attack_damage": 20.0, "col_size": Vector2(40, 60), "sprite_scale": 0.9})
	spawn_enemy(Vector2(3350, 400), {"frames_path": "res://assets/frames/mob_thunderbird.tres", "mechanical": true, "face_left": true, "tint": BR, "flies": true, "max_health": 75.0, "attack_damage": 20.0, "sprite_scale": 0.75, "col_size": Vector2(46, 38), "detect_range": 380.0})

	add_prop("bg_xianxia_deco_01_02", Vector2(300, 560), 0.4, true)
	add_prop("bg_xianxia_deco_01_02", Vector2(2900, 560), 0.42)

	# đệ tử chạy nạn — báo Cơ Quan Môn chiếm đèo + dạy luật đèn đỏ của ống xả
	var scholar := spawn_npc(Vector2(300, 496), {
		"npc_name": "Thư Sinh Chạy Nạn",
		"frames_path": "res://assets/frames/hero_fanscholar.tres",
		"voice": "voice_hero",
		"face": -1,   # người chơi tới từ bên trái
	})
	scholar.lines = [
		"Đạo hữu, quay lại mau! Cơ Quan Môn đã chiếm Hàn Phong Lĩnh — giờ nó là Thiết Phong Quan của bọn chúng!",
		"Bọn chúng bỏ tu luyện, chế khôi lỗi đồng chạy bằng linh thạch... còn khoan cả vào linh mạch của núi!",
		"Coi chừng ống xả hơi — hễ đèn ĐỎ bật sáng là nó sắp phụt. Ta... ta đi trước đây!",
	]

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level08.tscn")

	spawn_player()
	Audio.play_music("machine")
	title_card("Thiết Phong Quan", Color(0.95, 0.82, 0.52), Color(0.14, 0.1, 0.08))

## Ống xả cắm đúng mặt đất cong
func _vent(x: float, top_y: float, phase: float) -> void:
	Mech.vent(_world_root, Vector2(x, top_y + ground_dy_at(x)), phase)

## Hậu cảnh tiền đồn: ống khói + bánh răng lớn quay chậm — silhouette chìm trong sương lạnh
func _mech_backdrop() -> void:
	var pbg := ParallaxBackground.new()
	pbg.layer = -45
	add_child(pbg)
	var pl := ParallaxLayer.new()
	pl.motion_scale = Vector2(0.24, 0.24)
	pbg.add_child(pl)
	var sil := Color(0.18, 0.17, 0.26)
	Mech.smokestack(pl, Vector2(430, 640), 180.0, 40.0, sil)
	var g := Mech.gear(pl, Vector2(760, 520), 44, 12, 0.03, "iron", 0)
	g.modulate = Color(0.22, 0.2, 0.3)
	var g2 := Mech.gear(pl, Vector2(824, 562), 26, 9, -0.05, "iron", 0)
	g2.modulate = Color(0.22, 0.2, 0.3)
	Mech.smokestack(pl, Vector2(1080, 648), 230.0, 52.0, sil)
	Mech.smokestack(pl, Vector2(1500, 644), 200.0, 46.0, sil)
	pl.motion_mirroring = Vector2(1800, 0)
