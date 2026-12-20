extends LevelBase
## Màn 1 — "Thanh Vân Sơn Lộ" (Đường lên núi Thanh Vân).
## Thiếu niên Lý Huyền rời thôn, men theo sườn núi tới Linh môn, hấp thu linh khí
## và đụng độ yêu thú đầu tiên. Màn tutorial dạy chạy/nhảy/đánh/kiếm khí.

func _ready() -> void:
	super._ready()
	terrain_set = "bamboo"
	build_sky(Color(0.26, 0.40, 0.62), Color(0.86, 0.72, 0.70))
	build_depth_background("01")
	build_ambient()

	set_spawn(Vector2(140, 420))
	add_hud()

	# ── Địa hình: nền đất + khoảng trống + bệ bay ──
	add_ground(0, 560, 760, 220)          # khởi đầu
	add_ground(900, 560, 520, 220)         # sau hố thứ nhất
	add_ground(1560, 560, 900, 220)        # khu giữa (nhiều địch)
	add_ground(2600, 560, 1000, 220)       # khu cuối

	# bệ đứng bay (floating platforms) tập nhảy đôi
	add_ground(760, 440, 140, 28, Color(0.34, 0.26, 0.5))
	add_ground(1120, 380, 160, 28, Color(0.34, 0.26, 0.5))
	add_ground(1360, 300, 140, 28, Color(0.34, 0.26, 0.5))
	add_ground(2460, 420, 120, 28, Color(0.34, 0.26, 0.5))

	# ── Trang trí mặt đất (lan/nấm/thạch/măng/sen/cỏ) — phá sự đơn điệu ──
	add_prop("bg_xianxia_deco_01_01", Vector2(250, 560), 0.16)           # lan
	add_prop("bg_xianxia_deco_01_05", Vector2(540, 560), 0.5)            # cỏ đá
	add_prop("bg_xianxia_deco_01_00", Vector2(690, 560), 0.16, true)     # nấm
	add_prop("bg_xianxia_deco_01_03", Vector2(1000, 560), 0.22)          # măng
	add_prop("bg_xianxia_deco_01_05", Vector2(1310, 560), 0.45, true)    # cỏ đá
	add_prop("bg_xianxia_deco_01_02", Vector2(1620, 560), 0.38)          # thạch anh hồ
	add_prop("bg_xianxia_deco_01_01", Vector2(1960, 560), 0.15, true)    # lan
	add_prop("bg_xianxia_deco_01_00", Vector2(2210, 560), 0.18)          # nấm
	add_prop("bg_xianxia_deco_01_05", Vector2(2380, 560), 0.45)          # cỏ đá
	add_prop("bg_xianxia_deco_01_03", Vector2(2720, 560), 0.24, true)    # măng
	add_prop("bg_xianxia_deco_01_01", Vector2(3040, 560), 0.16)          # lan
	add_prop("bg_xianxia_deco_01_02", Vector2(3330, 560), 0.42)          # thạch cạnh Linh môn

	# ── Linh khí (tu luyện) rải theo đường đi ──
	spawn_pickup(Vector2(400, 500), Pickup.Kind.LINH_KHI, 20)
	spawn_pickup(Vector2(830, 400), Pickup.Kind.LINH_KHI, 20)
	spawn_pickup(Vector2(1200, 340), Pickup.Kind.LINH_KHI, 25)
	spawn_pickup(Vector2(1430, 260), Pickup.Kind.LINH_THACH, 10)
	spawn_pickup(Vector2(2000, 500), Pickup.Kind.DAN_DUOC, 40)
	spawn_pickup(Vector2(3100, 500), Pickup.Kind.LINH_KHI, 30)

	# ── Yêu thú ──
	spawn_enemy(Vector2(1750, 500), {"frames_path": "res://assets/frames/mob_wolf.tres"})
	spawn_enemy(Vector2(2050, 500), {"frames_path": "res://assets/frames/mob_foxfire.tres", "patrol_range": 200.0, "sprite_scale": 0.7, "col_size": Vector2(44, 44)})
	spawn_enemy(Vector2(2900, 500), {"frames_path": "res://assets/frames/mob_swordspirit.tres", "max_health": 70.0, "move_speed": 120.0, "col_size": Vector2(40, 64), "sprite_scale": 0.9})
	spawn_enemy(Vector2(3200, 500), {"frames_path": "res://assets/frames/mob_wolf.tres"})

	# ── Cổng linh môn: hoàn thành màn ──
	# NPC nữ hiệp giữa đường — gợi ý về boss
	var heroine := spawn_npc(Vector2(2300, 496), {
		"npc_name": "Lâm Tố Tố",
		"frames_path": "res://assets/frames/hero_heroine.tres",
		"voice": "voice_heroine",
		"face": -1,
	})
	heroine.lines = [
		"Đứng lại! Ngươi cũng lên Thanh Vân Sơn tìm Linh môn sao?",
		"Cẩn thận... phía trước Đoạn Hồn Nhai có một Ma Kiếm Tiên trấn giữ. Hắn chính là vị tiên đã sa ngã năm xưa.",
		"Hấp thu đủ linh khí rồi hãy qua cổng. Ta... sẽ đợi tin ngươi.",
	]

	add_goal(Vector2(3480, 460))
	set_next_scene("res://scenes/levels/Level02.tscn")

	spawn_player()
	Audio.play_music("explore")
	_story_and_npc()

func _story_and_npc() -> void:
	_title_card("Thanh Vân Sơn Lộ")
	# Sư phụ Túy Kiếm Tiên đứng gần điểm xuất phát
	var master := spawn_npc(Vector2(360, 496), {
		"npc_name": "Túy Kiếm Tiên",
		"frames_path": "res://assets/frames/hero_staffbeggar.tres",
		"voice": "voice_master",
		"face": 1,
	})
	master.lines = [
		"Khụ... tiểu tử, ngươi tỉnh rồi à?",
		"Ta nhặt được ngươi bất tỉnh bên vực. Trong người ngươi... có linh căn của một vị tiên đã sa ngã.",
		"Muốn sống, muốn báo thù, thì phải tu. Hấp thu linh khí (viên sáng lam) để đột phá cảnh giới.",
		"Đi đi. Chém yêu thú bằng J, phóng kiếm khí bằng K, lướt né bằng L. Tới Linh môn cuối đường.",
		"Ta sẽ dõi theo... *ực* (một ngụm rượu).",
	]
	# Lời dẫn truyện mở đầu (giọng narrator) — tự chạy sau 1 nhịp.
	# Chết rồi tu luyện lại thì vào thẳng gameplay, không bắt xem lại.
	if Game.intro_seen:
		return
	Game.intro_seen = true
	await get_tree().create_timer(0.6).timeout
	Dialogue.show_lines([
		{"speaker": "", "text": "Thiên Huyền đại lục — thời đại tiên ma tranh đấu.", "voice": "voice_narrator"},
		{"speaker": "", "text": "Ngàn năm trước, một vị Kiếm Tiên sa ngã, linh hồn tan thành vạn mảnh rơi xuống phàm trần.", "voice": "voice_narrator"},
		{"speaker": "", "text": "Một mảnh, trú trong thân thể thiếu niên Lý Huyền...", "voice": "voice_narrator"},
	])

func _title_card(text: String) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 20
	add_child(cl)
	var l := Label.new()
	l.text = text
	l.position = Vector2(640 - 250, 120)
	l.custom_minimum_size = Vector2(500, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.25))
	cl.add_child(l)
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(cl.queue_free)
