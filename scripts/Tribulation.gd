extends LevelBase
## CỬU CỬU BÁT THẬP NHẤT NẠN (Tây Du Ký): 81 màn sinh tự động, mỗi nạn một BOSS
## theo yêu quái Tây Du. Địa hình ghép deterministic theo số nạn (seg builder),
## độ khó leo thang; qua cổng → nạn kế; nạn 81 (Ngưu Ma Vương) → viên mãn.

# chassis: [frames, col_size BOSS, scale BOSS]
const CHAS := {
	"wolf": ["res://assets/frames/mob_wolf.tres", Vector2(92, 70), 1.5],
	"bat": ["res://assets/frames/mob_bat.tres", Vector2(72, 52), 1.7],
	"sword": ["res://assets/frames/mob_swordspirit.tres", Vector2(60, 96), 1.5],
	"fox": ["res://assets/frames/mob_foxfire.tres", Vector2(66, 66), 1.6],
	"treant": ["res://assets/frames/mob_treant.tres", Vector2(84, 100), 1.45],
	"jiang": ["res://assets/frames/mob_jiangshi.tres", Vector2(70, 100), 1.5],
	"golem": ["res://assets/frames/mob_golem.tres", Vector2(84, 96), 1.5],
	"doll": ["res://assets/frames/mob_paperdoll.tres", Vector2(62, 92), 1.45],
	"troop": ["res://assets/frames/mob_soldier.tres", Vector2(68, 94), 1.45],
	"bird": ["res://assets/frames/mob_thunderbird.tres", Vector2(100, 70), 1.4],
	"ghost": ["res://assets/frames/mob_ghost.tres", Vector2(70, 90), 1.5],
	"toad": ["res://assets/frames/mob_toad.tres", Vector2(80, 66), 1.5],
	"snake": ["res://assets/frames/mob_snake.tres", Vector2(90, 56), 1.5],
	"peach": ["res://assets/frames/mob_peachspirit.tres", Vector2(58, 72), 1.5],
	"skel": ["res://assets/frames/mob_skeleton.tres", Vector2(62, 92), 1.5],
	"water": ["res://assets/frames/mob_waterghost.tres", Vector2(68, 80), 1.5],
	"foxd": ["res://assets/frames/mob_foxdemon.tres", Vector2(74, 84), 1.45],
	"nine": ["res://assets/frames/boss_ninetail.tres", Vector2(84, 120), 1.0],
	"jiao": ["res://assets/frames/boss_jiaolong.tres", Vector2(110, 110), 1.0],
	"fallen": ["res://assets/frames/boss_fallenimmortal.tres", Vector2(70, 140), 0.95],
}

# 81 nạn: n=tên boss/nạn, c=chassis, s=tuyệt kĩ, h=bay, m=cơ quan, t=tint
const TRIBS := [
	{"n": "Hắc Hùng Tinh", "c": "golem", "s": "shockwave", "t": Color(0.5, 0.5, 0.6)},
	{"n": "Hoàng Phong Quái", "c": "foxd", "s": "orb_volley", "t": Color(1.0, 0.9, 0.5)},
	{"n": "Bạch Cốt Tinh · Nhất Biến", "c": "skel", "s": "summon", "t": Color(1.05, 1.05, 1.1)},
	{"n": "Bạch Cốt Tinh · Nhị Biến", "c": "ghost", "s": "orb_volley", "h": true, "t": Color(1.05, 1.05, 1.1)},
	{"n": "Bạch Cốt Tinh · Tam Biến", "c": "nine", "s": "seal_rain", "t": Color(1.05, 1.05, 1.15)},
	{"n": "Hoàng Bào Quái (Khuê Mộc Lang)", "c": "troop", "s": "summon", "t": Color(1.1, 0.95, 0.5)},
	{"n": "Kim Giác Đại Vương", "c": "golem", "s": "shockwave", "t": Color(1.25, 1.0, 0.45)},
	{"n": "Ngân Giác Đại Vương", "c": "golem", "s": "summon", "t": Color(0.95, 1.0, 1.15)},
	{"n": "Cửu Vĩ Hồ Lão Mẫu", "c": "nine", "s": "orb_volley", "t": Color(0.95, 0.8, 1.0)},
	{"n": "Hồng Hài Nhi · Tam Muội Chân Hỏa", "c": "fox", "s": "orb_volley", "t": Color(1.25, 0.5, 0.35)},
	{"n": "Đà Long Hắc Thủy Hà", "c": "jiao", "s": "dive", "h": true, "t": Color(0.5, 0.6, 0.8)},
	{"n": "Hổ Lực Đại Tiên", "c": "wolf", "s": "seal_rain", "t": Color(1.1, 0.8, 0.4)},
	{"n": "Lộc Lực Đại Tiên", "c": "foxd", "s": "summon", "t": Color(0.8, 1.0, 0.7)},
	{"n": "Dương Lực Đại Tiên", "c": "toad", "s": "shockwave", "t": Color(0.9, 0.9, 1.1)},
	{"n": "Linh Cảm Đại Vương (Kim Ngư)", "c": "water", "s": "orb_volley", "h": true, "t": Color(1.1, 0.75, 0.5)},
	{"n": "Độc Giác Tỷ Đại Vương", "c": "golem", "s": "shockwave", "t": Color(0.55, 0.75, 0.6)},
	{"n": "Tỳ Bà Tinh (Yết Tử)", "c": "peach", "s": "orb_volley", "t": Color(1.1, 0.6, 0.75)},
	{"n": "Lục Nhĩ Mỹ Hầu", "c": "doll", "s": "seal_rain", "t": Color(1.0, 0.85, 0.55)},
	{"n": "Thiết Phiến Công Chúa", "c": "nine", "s": "dive", "t": Color(0.7, 0.95, 1.0)},
	{"n": "Ngưu Ma Vương · Sơ Chiến", "c": "treant", "s": "shockwave", "t": Color(0.8, 0.65, 0.5)},
	{"n": "Cửu Đầu Trùng", "c": "jiao", "s": "dive", "h": true, "t": Color(0.75, 0.6, 1.0)},
	{"n": "Hoàng Mi Lão Phật", "c": "toad", "s": "seal_rain", "t": Color(1.2, 1.05, 0.5)},
	{"n": "Mãng Xà Tinh Đà La Trang", "c": "snake", "s": "summon", "t": Color(0.6, 1.0, 0.6)},
	{"n": "Trại Thái Tuế (Kim Mao Hống)", "c": "wolf", "s": "orb_volley", "t": Color(1.2, 0.85, 0.4)},
	{"n": "Tri Thù Tinh Thất Muội", "c": "peach", "s": "summon", "t": Color(0.9, 0.7, 1.0)},
	{"n": "Đa Mục Quái (Bách Nhãn Ma Quân)", "c": "ghost", "s": "orb_volley", "h": true, "t": Color(1.0, 0.85, 0.4)},
	{"n": "Thanh Sư Tinh", "c": "wolf", "s": "shockwave", "t": Color(0.5, 0.8, 1.0)},
	{"n": "Bạch Tượng Tinh", "c": "golem", "s": "summon", "t": Color(1.05, 1.05, 1.1)},
	{"n": "Kim Sí Đại Bàng", "c": "bird", "s": "dive", "h": true, "t": Color(1.25, 1.0, 0.45)},
	{"n": "Bạch Lộc Tinh", "c": "foxd", "s": "seal_rain", "t": Color(1.05, 1.05, 1.0)},
	{"n": "Bạch Diện Hồ Ly", "c": "nine", "s": "orb_volley", "t": Color(1.1, 0.9, 0.95)},
	{"n": "Địa Dũng Phu Nhân (Lão Thử Tinh)", "c": "bat", "s": "summon", "h": true, "t": Color(0.75, 0.7, 0.75)},
	{"n": "Tịch Hàn Đại Vương", "c": "golem", "s": "orb_volley", "t": Color(0.6, 0.85, 1.1)},
	{"n": "Tịch Thử Đại Vương", "c": "golem", "s": "shockwave", "t": Color(1.15, 0.7, 0.45)},
	{"n": "Tịch Trần Đại Vương", "c": "golem", "s": "summon", "t": Color(0.8, 0.75, 0.65)},
	{"n": "Ngọc Thỏ Tinh", "c": "peach", "s": "seal_rain", "t": Color(1.1, 1.05, 1.15)},
	{"n": "Thanh Ngưu Tinh (Kim Cang Trác)", "c": "treant", "s": "shockwave", "t": Color(0.55, 0.7, 0.85)},
	{"n": "Hoàng Sư Tinh Trộm Binh Khí", "c": "wolf", "s": "summon", "t": Color(1.15, 0.95, 0.5)},
	{"n": "Cửu Linh Nguyên Thánh", "c": "nine", "s": "seal_rain", "t": Color(0.85, 0.85, 1.05)},
	{"n": "Hồng Lân Đại Mãng", "c": "snake", "s": "dive", "t": Color(1.2, 0.5, 0.45)},
	{"n": "Nam Sơn Đại Vương", "c": "wolf", "s": "summon", "t": Color(0.95, 0.75, 0.55)},
	{"n": "Ngô Công Tinh", "c": "snake", "s": "orb_volley", "t": Color(0.75, 0.6, 0.4)},
	{"n": "Nạn Sông Lưu Sa", "c": "water", "s": "orb_volley", "h": true, "t": Color(0.8, 0.85, 0.7)},
	{"n": "Nạn Hỏa Diệm Sơn", "c": "fox", "s": "seal_rain", "t": Color(1.3, 0.55, 0.3)},
	{"n": "Nạn Thông Thiên Hà", "c": "water", "s": "dive", "h": true, "t": Color(0.6, 0.8, 1.05)},
	{"n": "Nạn Nữ Nhi Quốc", "c": "peach", "s": "orb_volley", "t": Color(1.1, 0.8, 0.9)},
	{"n": "Nạn Bàn Ti Động", "c": "peach", "s": "summon", "t": Color(0.85, 0.65, 0.95)},
	{"n": "Nạn Sư Đà Lĩnh", "c": "bird", "s": "dive", "h": true, "t": Color(0.95, 0.85, 1.1)},
	{"n": "Nạn Tiểu Lôi Âm Tự", "c": "ghost", "s": "seal_rain", "h": true, "t": Color(1.15, 1.0, 0.55)},
	{"n": "Nạn Hãm Không Sơn", "c": "bat", "s": "orb_volley", "h": true, "t": Color(0.7, 0.65, 0.85)},
	{"n": "Hắc Hùng Tinh Tái Chiến", "c": "golem", "s": "summon", "t": Color(0.45, 0.45, 0.55)},
	{"n": "Xa Trì Quốc Đấu Pháp", "c": "troop", "s": "seal_rain", "t": Color(0.9, 0.8, 1.0)},
	{"n": "Thanh Long Sơn Tê Ngưu Tinh", "c": "treant", "s": "orb_volley", "t": Color(0.6, 0.9, 0.9)},
	{"n": "Báo Tử Tinh Ẩn Vụ Sơn", "c": "wolf", "s": "shockwave", "t": Color(0.95, 0.9, 0.5)},
	{"n": "Huỳnh Hoa Quán Đạo Sĩ", "c": "foxd", "s": "orb_volley", "t": Color(1.05, 0.95, 0.6)},
	{"n": "Mộc Tiên Am Thụ Tinh", "c": "treant", "s": "summon", "t": Color(0.7, 0.95, 0.6)},
	{"n": "Nạn Bình Đính Sơn", "c": "golem", "s": "seal_rain", "t": Color(0.85, 0.8, 0.7)},
	{"n": "Nạn Ô Kê Quốc Giả Vương", "c": "ghost", "s": "summon", "h": true, "t": Color(0.75, 0.9, 1.05)},
	{"n": "Nạn Hắc Phong Động", "c": "bat", "s": "dive", "h": true, "t": Color(0.55, 0.55, 0.7)},
	{"n": "Nạn Bạch Hổ Lĩnh", "c": "wolf", "s": "seal_rain", "t": Color(1.1, 1.1, 1.15)},
	{"n": "Thiết Phiến · Tái Chiến", "c": "nine", "s": "orb_volley", "t": Color(0.65, 0.9, 1.05)},
	{"n": "Ngưu Ma Vương · Hiện Nguyên Hình", "c": "treant", "s": "summon", "t": Color(0.75, 0.6, 0.45)},
	{"n": "Nạn Lôi Âm Giả Phật", "c": "toad", "s": "orb_volley", "t": Color(1.2, 1.1, 0.6)},
	{"n": "Nạn Quán Âm Thiền Viện", "c": "skel", "s": "seal_rain", "t": Color(0.9, 0.85, 0.8)},
	{"n": "Nạn Ngũ Trang Quán", "c": "peach", "s": "shockwave", "t": Color(0.85, 1.05, 0.7)},
	{"n": "Trấn Nguyên Tử Thử Thách", "c": "treant", "s": "seal_rain", "t": Color(0.75, 1.0, 0.8)},
	{"n": "Nạn Thủy Liêm Động Giả Hầu", "c": "doll", "s": "summon", "t": Color(1.0, 0.8, 0.5)},
	{"n": "Nạn Tê Trì Quốc", "c": "water", "s": "orb_volley", "h": true, "t": Color(0.7, 0.9, 0.95)},
	{"n": "Nạn Chu Tử Quốc Cứu Hậu", "c": "wolf", "s": "dive", "t": Color(1.15, 0.8, 0.5)},
	{"n": "Nạn Thiên Trúc Giả Công Chúa", "c": "peach", "s": "seal_rain", "t": Color(1.05, 1.0, 1.1)},
	{"n": "Nạn Đồng Đài Phủ", "c": "troop", "s": "shockwave", "t": Color(0.8, 0.85, 0.95)},
	{"n": "Nạn Ẩn Vụ Sơn Chiết Nhạc", "c": "foxd", "s": "summon", "t": Color(0.9, 0.75, 0.6)},
	{"n": "Nạn Phượng Tiên Quận Cầu Vũ", "c": "bird", "s": "orb_volley", "h": true, "t": Color(0.8, 0.9, 1.1)},
	{"n": "Nạn Ngọc Hoa Châu Truyền Nghệ", "c": "sword", "s": "seal_rain", "t": Color(1.05, 0.95, 0.6)},
	{"n": "Nạn Kim Bình Phủ Tam Tê", "c": "golem", "s": "dive", "t": Color(0.7, 0.8, 0.9)},
	{"n": "Nạn Bồn Khê Động", "c": "snake", "s": "shockwave", "t": Color(0.65, 0.9, 0.55)},
	{"n": "Nạn Bát Giới Khảo Nghiệm", "c": "toad", "s": "summon", "t": Color(1.05, 0.85, 0.75)},
	{"n": "Nạn Sa Tăng Khảo Nghiệm", "c": "water", "s": "seal_rain", "h": true, "t": Color(0.8, 0.9, 1.0)},
	{"n": "Nạn Ngộ Không Khảo Nghiệm", "c": "doll", "s": "orb_volley", "t": Color(1.15, 0.9, 0.45)},
	{"n": "Vô Để Động Kim Tị Bạch Mao Thử", "c": "bat", "s": "summon", "h": true, "t": Color(1.0, 0.95, 1.05)},
	{"n": "NGƯU MA VƯƠNG · QUYẾT CHIẾN", "c": "fallen", "s": "seal_rain", "t": Color(1.1, 0.75, 0.6)},
]

const THEMES := [
	["bamboo", "01", Color(0.26, 0.40, 0.62), Color(0.86, 0.72, 0.70), "explore"],
	["bluestone", "02", Color(0.22, 0.28, 0.48), Color(0.80, 0.66, 0.62), "stone"],
	["redclay", "03", Color(0.34, 0.20, 0.26), Color(0.92, 0.62, 0.42), "stone"],
	["cloud", "04", Color(0.30, 0.42, 0.62), Color(0.95, 0.88, 0.80), "cloud"],
	["bamboo", "01", Color(0.12, 0.07, 0.20), Color(0.42, 0.24, 0.42), "dark"],
	["bluestone", "03", Color(0.14, 0.18, 0.32), Color(0.55, 0.62, 0.78), "machine"],
]
# bầy quái theo theme (chassis thường) — chỉ số scale theo nạn trong _mcfg
const POOLS := [
	["wolf", "fox", "bat", "peach"],
	["sword", "skel", "bat", "ghost"],
	["jiang", "skel", "wolf", "bat"],
	["bat", "water", "fox", "sword"],
	["ghost", "foxd", "jiang", "water"],
	["doll", "troop", "bird", "skel"],
]

func _ready() -> void:
	super._ready()
	var n: int = clampi(Game.trib_index, 1, 81)
	var trib: Dictionary = TRIBS[n - 1]
	var th: Array = THEMES[(n - 1) % THEMES.size()]
	terrain_set = th[0]
	build_sky(th[2], th[3])
	build_depth_background(th[1])
	build_ambient()
	add_hud()
	set_spawn(Vector2(140, 420))

	var pool: Array = POOLS[(n - 1) % POOLS.size()]
	var mech_theme: bool = (n - 1) % THEMES.size() == 5

	# ═ Hành trình ~3 chặng, biến tấu deterministic theo nạn ═
	var m1 := seg_run(1000 + (n % 3) * 180)
	spawn_pickup(Vector2(m1 - 250, 500), Pickup.Kind.LINH_KHI, 24 + n)
	mob_at(m1 - 60, _mcfg(pool[n % 4], n, mech_theme))
	mob_at(m1 + 260, _mcfg(pool[(n + 1) % 4], n, mech_theme))
	seg_gap(140 + (n % 3) * 15)
	match n % 3:
		0:
			seg_isles(3, 300, 150 + (n % 2) * 15)
			mob_at(cursor_x - 150, _mcfg(pool[(n + 2) % 4], n, mech_theme))
		1:
			seg_plats(4, 115, 125, 425, 80)
			seg_gap(60)
		2:
			seg_steps(3, 65, 250, true)
			add_ground(cursor_x, 365, 600, 415)
			spawn_enemy(Vector2(cursor_x + 300, 305), _mcfg(pool[(n + 2) % 4], n, mech_theme))
			cursor_x += 600
			seg_steps(3, 65, 250, false)
	var m2 := seg_run(800)
	mob_at(m2, _mcfg(pool[(n + 3) % 4], n, mech_theme))
	add_checkpoint(cursor_x - 90)
	seg_gap(150)
	var a1 := cursor_x
	seg_run(950)
	add_arena(a1 + 80, cursor_x - 80, [
		[_mcfg(pool[0], n, mech_theme), _mcfg(pool[1], n, mech_theme)],
		[_mcfg(pool[2], n, mech_theme), _mcfg(pool[3], n, mech_theme), _mcfg(pool[0], n, mech_theme)],
	])
	if n % 2 == 0:
		var m3 := seg_run(520)
		add_spring(m3)
	add_checkpoint(cursor_x - 90)

	# ═ BOSS NẠN: yêu quái Tây Du, leo thang theo số nạn + PHASE 2 ═
	seg_gap(150)
	var bx := cursor_x
	seg_run(1500)
	var ch: Array = CHAS[trib.c]
	add_boss_arena(bx + 60, cursor_x - 240, {
		"frames_path": ch[0], "boss_name": "Nạn %d · %s" % [n, trib.n],
		"sprite_scale": ch[2], "col_size": ch[1],
		"max_hp": 380.0 + n * 48.0,
		"attack_damage": 15.0 + n * 0.33, "touch_damage": 10.0 + n * 0.12,
		"move_speed": minf(90.0 + n * 0.9, 180.0),
		"special": trib.s, "hover": trib.get("h", false),
		"mechanical": trib.get("m", false) or (mech_theme and trib.c in ["golem", "doll", "troop"]),
		"tint": trib.t, "arc_color": trib.t,
		"summon_cfg": [_mcfg(pool[0], n, mech_theme), _mcfg(pool[1], n, mech_theme)],
	})

	add_goal(Vector2(cursor_x - 110, 460))
	set_next_scene("")   # xử lý riêng trong _on_goal_reached

	spawn_player()
	Audio.play_music(th[4])
	title_card("Nạn %d/81 — %s" % [n, trib.n], Color(1.0, 0.88, 0.5), Color(0.2, 0.1, 0.05))

## Bầy quái tầm thường theo chassis + scale theo nạn
func _mcfg(c: String, n: int, mech: bool) -> Dictionary:
	var ch: Array = CHAS[c]
	var fly := c in ["bat", "ghost", "water", "bird"]
	var cfg := {
		"frames_path": ch[0],
		"max_health": 44.0 + n * 6.5,
		"attack_damage": 10.0 + n * 0.3,
		"touch_damage": 8.0 + n * 0.14,
		"move_speed": 80.0 + minf(n, 50) * 1.0,
		"col_size": Vector2(ch[1].x / ch[2] * 0.82, ch[1].y / ch[2] * 0.82),
		"sprite_scale": 0.85,
		"cult_reward": 22.0 + n * 1.3,
	}
	if fly:
		cfg["flies"] = true
	if mech and c in ["doll", "troop", "skel", "jiang"]:
		cfg["mechanical"] = true
		cfg["tint"] = Color(1.0, 0.87, 0.62)
	return cfg

## Qua cổng: nạn kế — nạn 81 xong là VIÊN MÃN
func _on_goal_reached(b: Node) -> void:
	if not b.is_in_group("player"):
		return
	if Game.trib_index >= 81:
		_trib_victory()
		return
	Game.trib_index += 1
	Game.save_run()
	Game.change_scene(scene_file_path)

func _trib_victory() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 50
	add_child(cl)
	var c := ColorRect.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.color = Color(0.05, 0.05, 0.12, 0.88)
	cl.add_child(c)
	var l := Label.new()
	l.text = "CỬU CỬU QUY NHẤT — 81 NẠN VIÊN MÃN\nCông đức viên mãn, phi thăng thành tiên.\nCảnh giới: %s" % Game.current_realm_name()
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 42)
	l.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	cl.add_child(l)
	Audio.cue("cue_victory")
	Game.flash(Color(1.0, 0.9, 0.6), 0.35, 1.0)
	await get_tree().create_timer(5.0).timeout
	Game.trib_index = 1
	Game.change_scene("res://scenes/MainMenu.tscn")
