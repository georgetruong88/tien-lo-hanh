extends LevelBase
## Màn 7 — "Thiết Phong Quan" — CHƯƠNG ~15 phút (arc Cơ Quan Môn, redesign 12/2026).
## Tiền đồn cơ quan trên đỉnh gió lạnh: ống đồng men đường, bánh răng gắn vách,
## ỐNG XẢ HƠI lệch pha, đội khôi lỗi. 4 hồi: tiền tiêu → lòng chảo phục kích →
## xưởng ngoài → cổng quan.

const BR := Color(1.0, 0.87, 0.62)   # tint đồng thau cho quái cơ quan

const DOLL := {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "tint": BR, "max_health": 120.0, "attack_damage": 20.0, "col_size": Vector2(40, 60), "sprite_scale": 0.9}
const DOLL_HUNT := {"frames_path": "res://assets/frames/mob_paperdoll.tres", "mechanical": true, "tint": BR, "max_health": 120.0, "attack_damage": 20.0, "chase_mult": 1.4, "col_size": Vector2(40, 60), "sprite_scale": 0.9}
const TROOP := {"frames_path": "res://assets/frames/mob_soldier.tres", "mechanical": true, "tint": BR, "max_health": 150.0, "attack_damage": 21.0, "move_speed": 85.0, "col_size": Vector2(44, 62), "sprite_scale": 0.9}
const KITE := {"frames_path": "res://assets/frames/mob_thunderbird.tres", "mechanical": true, "tint": BR, "flies": true, "max_health": 75.0, "attack_damage": 20.0, "sprite_scale": 0.75, "col_size": Vector2(46, 38), "detect_range": 380.0}
const DECOS := [["bg_xianxia_deco_01_02", 0.4], ["bg_xianxia_deco_01_05", 0.44]]
const PLAT := Color(0.3, 0.34, 0.46)

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.14, 0.18, 0.32), Color(0.55, 0.62, 0.78))
	build_depth_background("03")
	build_ambient(Color(0.85, 0.92, 1.0, 0.85))   # tuyết linh khí
	_mech_backdrop()
	add_hud()
	set_spawn(Vector2(140, 420))

	# ═══ Hồi 1 — TIỀN TIÊU: thư sinh chạy nạn, ống đầu tiên dạy luật đèn đỏ ═══
	var r1 := cursor_x
	var m1 := seg_run(1500)
	decorate(r1, cursor_x, DECOS, 450.0)
	Mech.pipe_h(_world_root, r1 + 60, 584, 1380)
	var scholar := spawn_npc(Vector2(330, 496), {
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
	spawn_pickup(Vector2(520, 500), Pickup.Kind.LINH_KHI, 32)
	_vent(m1 - 230, 1.2)
	mob_at(m1 + 60, DOLL)
	_vent(m1 + 330, 0.0)
	mob_at(m1 + 560, TROOP)
	seg_gap(160)
	var m2 := seg_run(850)
	Mech.pipe_h(_world_root, m2 - 365, 584, 730)
	Mech.gauge(_world_root, Vector2(m2 - 300, 534), 1.2)
	mob_at(m2 + 60, KITE)
	spawn_pickup(Vector2(m2 + 280, 500), Pickup.Kind.LINH_KHI, 32)
	add_checkpoint(cursor_x - 90)

	# ═══ Hồi 2 — LÒNG CHẢO PHỤC KÍCH: trận pháp khôi lỗi giữa 2 ống xả ═══
	seg_gap(170)
	var i1 := cursor_x
	seg_isles(3, 300, 165)
	mob_at(i1 + 150, KITE)
	spawn_pickup(Vector2(cursor_x - 150, 490), Pickup.Kind.LINH_THACH, 18)
	seg_gap(150)
	var a1 := cursor_x
	seg_run(1050)
	Mech.gear(_world_root, Vector2(a1 + 90, 560), 18, 9, 0.12)
	Mech.gear(_world_root, Vector2(a1 + 116, 578), 12, 7, -0.18)
	_vent(a1 + 260, 0.0)
	_vent(cursor_x - 260, 2.1)
	add_arena(a1 + 80, cursor_x - 80, [
		[DOLL_HUNT, DOLL_HUNT],
		[KITE, TROOP, DOLL],
	])
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 3 — XƯỞNG NGOÀI: đồi ống dẫn + linh tuyền + tuần tra dày ═══
	seg_steps(3, 68, 250, true)
	var hill := cursor_x
	add_ground(cursor_x, 356, 820, 424)
	cursor_x += 820
	Mech.pipe_h(_world_root, hill + 40, 380, 740)
	Mech.pipe_v(_world_root, hill + 60, 380, 170)
	spawn_enemy(Vector2(hill + 260, 296), TROOP)
	spawn_enemy(Vector2(hill + 560, 296), DOLL)
	spawn_pickup(Vector2(hill + 410, 290), Pickup.Kind.DAN_DUOC, 55)
	seg_steps(3, 68, 250, false)
	var m3 := seg_run(640)
	add_spring(m3 - 100)
	Mech.gauge(_world_root, Vector2(m3 + 120, 534), 1.2)
	_vent(m3 + 200, 1.4)
	seg_gap(150)
	seg_plats(4, 115, 130, 425, 85)
	seg_gap(60)
	var r3 := cursor_x
	var m4 := seg_run(1000)
	decorate(r3, cursor_x, DECOS, 450.0)
	Mech.pipe_h(_world_root, r3 + 50, 584, 900)
	mob_at(m4 - 180, TROOP)
	mob_at(m4 + 120, KITE)
	mob_at(m4 + 380, DOLL)
	add_checkpoint(cursor_x - 100)

	# ═══ Hồi 4 — CỔNG QUAN: trận pháp cuối giữa rừng ống xả ═══
	seg_gap(160)
	var a2 := cursor_x
	seg_run(1000)
	_vent(a2 + 200, 0.0)
	_vent(a2 + 500, 1.4)
	_vent(a2 + 800, 2.8)
	add_arena(a2 + 80, cursor_x - 80, [
		[TROOP, DOLL_HUNT],
		[KITE, DOLL, TROOP],
	])
	seg_gap(150)
	var r4 := cursor_x
	var m5 := seg_run(1150)
	decorate(r4, cursor_x, DECOS, 450.0)
	Mech.pipe_h(_world_root, r4 + 50, 584, 1050)
	mob_at(m5 - 80, DOLL)
	mob_at(m5 + 260, KITE)
	spawn_pickup(Vector2(m5 + 60, 500), Pickup.Kind.LINH_KHI, 34)

	# ═══ BOSS MÀN: THIẾT VỆ NGUYÊN SOÁI — golem sắt chỉ huy tiền đồn ═══
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": "res://assets/frames/mob_golem.tres",
		"boss_name": "Thiết Vệ Nguyên Soái",
		"sprite_scale": 1.4, "col_size": Vector2(78, 90),
		"max_hp": 650.0, "attack_damage": 23.0, "touch_damage": 17.0,
		"move_speed": 70.0, "mechanical": true,
		"special": "summon", "summon_cfg": [DOLL_HUNT], "drop_artifact": "dia_sat_72",
		"tint": Color(0.85, 0.9, 1.1), "arc_color": Color(1.0, 0.85, 0.5),
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("res://scenes/levels/Level08.tscn")

	spawn_player()
	Audio.play_music("machine")
	title_card("Thiết Phong Quan", Color(0.95, 0.82, 0.52), Color(0.14, 0.1, 0.08))

## Ống xả cắm đúng mặt đất cong
func _vent(x: float, phase: float) -> void:
	Mech.vent(_world_root, Vector2(x, GY + ground_dy_at(x)), phase)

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
