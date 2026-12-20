extends LevelBase
## Màn 2 — "Đoạn Hồn Nhai" (Vực Đoạn Hồn): đấu trường boss Tiên-sa-ngã.
## Không gian kín, player đấu boss; boss bại → lời kết + về menu.

var _boss: Boss

func _ready() -> void:
	super._ready()
	terrain_set = "bluestone"
	build_sky(Color(0.10, 0.08, 0.22), Color(0.42, 0.20, 0.30))
	build_depth_background("01")
	build_ambient(Color(0.8, 0.5, 0.9, 0.8))   # tàn tro tím

	set_spawn(Vector2(180, 400))
	add_hud()

	# Nền đất + tường chắn hai bên (đấu trường kín)
	add_ground(-40, 560, 1720, 240)
	add_barrier(-60, -200, 40, 900)
	add_barrier(1640, -200, 40, 900)
	# vài bệ đứng để né (tránh dưới chỗ boss spawn x=1200)
	add_ground(380, 430, 150, 26, Color(0.3, 0.34, 0.46))
	add_ground(820, 400, 150, 26, Color(0.3, 0.34, 0.46))

	# trang trí đấu trường — đá cảnh + cỏ, thưa để không rối mắt lúc đấu boss
	add_prop("bg_xianxia_deco_01_02", Vector2(120, 560), 0.42)
	add_prop("bg_xianxia_deco_01_05", Vector2(560, 560), 0.45, true)
	add_prop("bg_xianxia_deco_01_05", Vector2(1080, 560), 0.45)
	add_prop("bg_xianxia_deco_01_02", Vector2(1560, 560), 0.4, true)

	# đan dược hồi máu
	spawn_pickup(Vector2(420, 400), Pickup.Kind.DAN_DUOC, 40)
	spawn_pickup(Vector2(1180, 400), Pickup.Kind.DAN_DUOC, 40)

	_boss = Boss.new()
	_boss.position = Vector2(1200, 420)
	add_child(_boss)
	_boss.defeated.connect(_on_boss_defeated)

	spawn_player()
	_title_card("Đoạn Hồn Nhai")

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
	l.add_theme_color_override("font_color", Color(1.0, 0.82, 0.85))
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.12))
	cl.add_child(l)
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(cl.queue_free)

func _on_boss_defeated() -> void:
	Audio.play_music("menu")
	await get_tree().create_timer(1.0).timeout
	Dialogue.show_lines([
		{"speaker": "", "text": "Ma Kiếm Tiên gục xuống, mảnh hồn tan vào thân thể Lý Huyền.", "voice": "voice_narrator"},
		{"speaker": "Lý Huyền", "text": "Sức mạnh này... ta đã tiến thêm một bước trên Tiên Lộ.", "voice": "voice_hero"},
		{"speaker": "Túy Kiếm Tiên", "text": "Khá lắm tiểu tử. Nhưng đây mới chỉ là khởi đầu. Con đường phi thăng còn dài...", "voice": "voice_master"},
		{"speaker": "", "text": "— Hết Chương Một —", "voice": "voice_narrator"},
	])
	if not Dialogue.finished.is_connected(_to_menu):
		Dialogue.finished.connect(_to_menu, CONNECT_ONE_SHOT)

func _to_menu() -> void:
	Game.change_scene("res://scenes/MainMenu.tscn")
