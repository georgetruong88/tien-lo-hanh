extends Node
## Game — autoload singleton.
## Quản lý: input map, chỉ số nhân vật, cảnh giới tu luyện, chuyển màn, lưu/đọc game.
## Là nguồn dữ liệu trung tâm; HUD và các màn đều đọc/ghi qua đây.

signal stats_changed       ## phát khi HP / Linh lực / linh thạch đổi
signal realm_changed       ## phát khi thăng cảnh giới
signal skills_changed      ## phát khi mở kĩ năng / đổi Đạo điểm

# ── Cảnh giới tu luyện (giống Hercules mạnh dần qua thử thách) ──
const REALMS := [
	"Luyện Khí",   # Qi Condensation
	"Trúc Cơ",     # Foundation Establishment
	"Kim Đan",     # Golden Core
	"Nguyên Anh",  # Nascent Soul
	"Hóa Thần",    # Spirit Severing
	"Luyện Hư",    # Void Refinement
	"Hợp Thể",     # Body Integration
	"Đại Thừa",    # Great Ascension
	"Độ Kiếp",     # Tribulation
]

# ── Chỉ số nhân vật (lưu ở singleton để HUD bám theo & giữ qua các màn) ──
var max_hp: float = 100.0
var hp: float = 100.0
var max_qi: float = 100.0
var qi: float = 100.0
var spirit_stones: int = 0        # linh thạch (tiền tệ)
var realm_index: int = 0
var cultivation: float = 0.0      # linh khí đã hấp thu trong cảnh giới hiện tại
var cultivation_needed: float = 120.0   # màn dài 15' (12/2026): nhiều quái hơn → cần nhiều hơn mỗi cảnh giới

# ── Khả năng cơ bản (mở sẵn cho cảm giác platformer mượt) ──
var can_double_jump: bool = true
var can_qi_blast: bool = true
var can_dash: bool = true

# ── Cây kĩ năng (Đạo Pháp) — mở khoá bằng Đạo điểm kiếm được khi đột phá ──
const START_SKILL_POINTS := 1
const POINTS_PER_BREAKTHROUGH := 2

## Mỗi nút: id, tên, mô tả (thay %d bằng giá trị mỗi bậc), nhánh (cột), hàng,
## realm_req (cảnh giới tối thiểu), max_rank, cost (Đạo điểm/bậc), requires (nút tiên quyết).
const SKILLS := [
	# Nhánh Kiếm Đạo
	{"id": "sharp_edge", "name": "Lợi Kiếm", "branch": 0, "row": 0,
		"desc": "Kiếm chém mạnh thêm %d%% mỗi bậc.",
		"realm_req": 0, "max_rank": 3, "cost": 1, "requires": []},
	{"id": "qi_surge", "name": "Kiếm Khí Thao Thiên", "branch": 0, "row": 1,
		"desc": "Kiếm khí mạnh thêm %d%% mỗi bậc.",
		"realm_req": 1, "max_rank": 3, "cost": 1, "requires": ["sharp_edge"]},
	{"id": "sword_rain", "name": "Phá Thiên Nhất Kiếm", "branch": 0, "row": 2,
		"desc": "Kiếm khí xuyên thấu, đâm qua nhiều địch.",
		"realm_req": 3, "max_rank": 1, "cost": 2, "requires": ["qi_surge"]},
	# Nhánh Thân Pháp
	{"id": "swift_wind", "name": "Phong Hành", "branch": 1, "row": 0,
		"desc": "Giảm %d%% hồi chiêu lướt mỗi bậc.",
		"realm_req": 0, "max_rank": 3, "cost": 1, "requires": []},
	{"id": "void_step", "name": "Lăng Không Độ", "branch": 1, "row": 1,
		"desc": "Nhảy thêm một lần (nhảy ba).",
		"realm_req": 2, "max_rank": 1, "cost": 2, "requires": ["swift_wind"]},
	{"id": "gale_body", "name": "Kim Phong Thân", "branch": 1, "row": 2,
		"desc": "Lướt bất tử lâu thêm %d phần trăm giây mỗi bậc.",
		"realm_req": 2, "max_rank": 2, "cost": 1, "requires": ["swift_wind"]},
	# Nhánh Luyện Thể
	{"id": "iron_body", "name": "Kim Cang Quyết", "branch": 2, "row": 0,
		"desc": "Tăng %d Khí huyết tối đa mỗi bậc.",
		"realm_req": 0, "max_rank": 3, "cost": 1, "requires": []},
	{"id": "spirit_sea", "name": "Linh Hải Quyết", "branch": 2, "row": 1,
		"desc": "Tăng %d Linh lực tối đa & hồi khí nhanh hơn mỗi bậc.",
		"realm_req": 1, "max_rank": 3, "cost": 1, "requires": ["iron_body"]},
	{"id": "blood_return", "name": "Hấp Tinh Đại Pháp", "branch": 2, "row": 2,
		"desc": "Chém trúng hút %d%% sát thương thành Khí huyết mỗi bậc.",
		"realm_req": 4, "max_rank": 2, "cost": 2, "requires": ["iron_body"]},
]

var skill_points: int = START_SKILL_POINTS
var skill_ranks: Dictionary = {}   # id -> bậc đã mở

# ── PHÁP BẢO: nhặt trong thế giới → mở khoá TUYỆT KĨ (hướng + nút đánh) ──
var artifacts: Dictionary = {}     # id -> true
const ARTIFACTS := {
	"tran_nhac_an": {"name": "Trấn Nhạc Ấn", "icon": "icon_xianxia_heavy_01_02",
		"move": "Lạc Nhạn Trảm: trên không giữ XUỐNG + Chém — bổ thẳng xuống, chấn động quanh điểm rơi"},
	"kiem_tran_do": {"name": "Kiếm Trận Đồ", "icon": "icon_xianxia_blade_01_03",
		"move": "Vạn Kiếm Hộ Thân: giữ XUỐNG + Kiếm khí — kiếm trận nổ quanh thân, đánh bật mọi địch"},
	"phong_loi_chau": {"name": "Phong Lôi Châu", "icon": "icon_xianxia_dark_01_04",
		"move": "Thanh Long Thăng Thiên: giữ LÊN + Chém trên mặt đất — vọt lên trời chém xoáy"},
	"ngu_kiem_quyet": {"name": "Ngự Kiếm Quyết", "icon": "icon_xianxia_blade_01_05",
		"move": "Ngự Kiếm Phi Hành: trên không giữ LÊN + Lướt — cưỡi kiếm bay tự do (tốn linh lực)"},
	"luu_tinh_phien": {"name": "Lưu Tinh Phiến", "icon": "icon_xianxia_ranged_01_01",
		"move": "Lưu Tinh Cản Nguyệt: đang LƯỚT bấm Kiếm khí — quạt 3 đạo kiếm khí xòe ra"},
	"kiem_vu_quyet": {"name": "Kiếm Vũ Quyết", "icon": "icon_xianxia_blade_01_01",
		"move": "Thiên Ngoại Kiếm Vũ: trên không giữ XUỐNG + Kiếm khí — mưa kiếm giáng xuống phía trước"},
	# ── Tam Tạng Pháp Quyển (Tây Du Ký) — trường phái phép kích hoạt ngẫu nhiên ──
	"dia_sat_72": {"name": "Địa Sát Quyển · Ngộ Không", "icon": "icon_xianxia_dark_01_02",
		"move": "72 phép Địa Sát: HẠ ĐỊCH có cơ duyên kích phép (phân thân nổ, cân đẩu vân, tàng hình) — lĩnh ngộ đủ 72 phép"},
	"thien_cang_36": {"name": "Thiên Cang Quyển · Bát Giới", "icon": "icon_xianxia_heavy_01_04",
		"move": "36 phép Thiên Cang: TRÚNG ĐÒN có cơ duyên hộ thể (kim quang miễn thương / chấn địa đẩy lùi) — lĩnh ngộ đủ 36 phép"},
	"sa_mon_18": {"name": "Sa Môn Quyển · Sa Tăng", "icon": "icon_xianxia_ranged_01_03",
		"move": "18 phép Sa Môn: NHẶT vật phẩm có cơ duyên nhân đôi — lĩnh ngộ đủ 18 phép"},
}

# ── Phép đã lĩnh ngộ theo trường phái (ds/tc/sm -> mảng index) ──
var phep_learned := {"ds": [], "tc": [], "sm": []}

# ── Cửu Cửu 81 Nạn (Tây Du Ký) — nạn hiện tại ──
var trib_index := 1

# ── BÍ KÍP PHÍM ĐẠO: cả bàn phím là kho chiêu — mỗi phím trống một bí kíp,
# lĩnh ngộ dần theo ĐỘT PHÁ cảnh giới + HẠ BOSS (thứ tự cố định) ──
const KEY_SKILLS := {
	"r": {"key": KEY_R, "name": "Liệt Diễm Phá", "desc": "bùng lửa trước mặt"},
	"f": {"key": KEY_F, "name": "Phong Nhận Song Phi", "desc": "kiếm khí hai hướng"},
	"g": {"key": KEY_G, "name": "Giáng Lôi Thuật", "desc": "sét đánh địch gần nhất"},
	"b": {"key": KEY_B, "name": "Bạo Khí Trường", "desc": "nổ khí quanh thân"},
	"h": {"key": KEY_H, "name": "Hồi Xuân Thuật", "desc": "hồi 30% khí huyết"},
	"m": {"key": KEY_M, "name": "Mê Ảnh Phân Thân", "desc": "phân thân né đòn"},
	"u": {"key": KEY_U, "name": "Uy Long Hống", "desc": "gầm chấn lùi mọi địch"},
	"o": {"key": KEY_O, "name": "Oanh Thiên Chưởng", "desc": "chưởng dội lên trời"},
	"n": {"key": KEY_N, "name": "Ngũ Lôi Oanh Đỉnh", "desc": "5 đạo lôi giáng phía trước"},
	"i": {"key": KEY_I, "name": "Ẩn Nhẫn Thuật", "desc": "ẩn thân 2 giây"},
	"y": {"key": KEY_Y, "name": "Nguyệt Hoa Chú", "desc": "hút linh lực trời đất"},
	"v": {"key": KEY_V, "name": "Vạn Vật Trì Hoãn", "desc": "thời gian chậm lại"},
	"z": {"key": KEY_Z, "name": "Tọa Vong Hoán Nguyên", "desc": "đốt khí huyết đổi linh lực"},
	"q": {"key": KEY_Q, "name": "Quy Tức Thuật", "desc": "nhập định tức thì"},
}
const KEY_ORDER := ["r", "f", "g", "b", "h", "m", "u", "o", "n", "i", "y", "v", "z", "q"]
var key_skills := {}   # letter -> true

func grant_key_skill() -> void:
	for k in KEY_ORDER:
		if not key_skills.get(k, false):
			key_skills[k] = true
			var meta: Dictionary = KEY_SKILLS[k]
			Audio.cue("cue_discovery")
			_artifact_toast_text("Lĩnh ngộ bí kíp 【phím %s】 %s" % [k.to_upper(), meta.name], meta.desc)
			return

## Toast chữ tự do (bí kíp phím) — cùng phong cách toast pháp bảo
func _artifact_toast_text(title: String, sub: String) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 60
	add_child(cl)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER_TOP)
	vb.offset_top = 86
	vb.offset_left = -340
	vb.offset_right = 340
	cl.add_child(vb)
	var t := Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 26)
	t.add_theme_color_override("font_color", Color(0.75, 1.0, 0.85))
	t.add_theme_constant_override("outline_size", 6)
	t.add_theme_color_override("font_outline_color", Color(0.08, 0.2, 0.12))
	vb.add_child(t)
	var d := Label.new()
	d.text = sub
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.add_theme_font_size_override("font_size", 16)
	d.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	d.add_theme_constant_override("outline_size", 4)
	d.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.2))
	vb.add_child(d)
	var tw := cl.create_tween()
	tw.tween_interval(3.6)
	tw.tween_property(vb, "modulate:a", 0.0, 0.7)
	tw.tween_callback(cl.queue_free)

## Lĩnh ngộ một phép chưa biết (hết bộ thì ôn lại phép cũ) — trả về chuỗi hiển thị
func learn_phep(school: String) -> String:
	var lst: Array = Phep.list_of(school)
	var known: Array = phep_learned.get(school, [])
	var name: String
	if known.size() < lst.size():
		var i := randi() % lst.size()
		while known.has(i):
			i = (i + 1) % lst.size()
		known.append(i)
		phep_learned[school] = known
		name = "%s·%s (%d/%d)" % [Phep.school_label(school), lst[i], known.size(), lst.size()]
	else:
		name = "%s·%s" % [Phep.school_label(school), lst[randi() % lst.size()]]
	return name

func has_artifact(id: String) -> bool:
	return artifacts.get(id, false)

func grant_artifact(id: String) -> void:
	if artifacts.get(id, false):
		return
	artifacts[id] = true
	Audio.cue("cue_discovery")
	_artifact_toast(id)
	skills_changed.emit()   # pháp bảo cộng điểm tiến trình — đạo bào MC đổi theo
	save_run()

## Banner "Thu được pháp bảo" + dòng hướng dẫn tuyệt kĩ — tự phai
func _artifact_toast(id: String) -> void:
	var meta: Dictionary = ARTIFACTS.get(id, {})
	var cl := CanvasLayer.new()
	cl.layer = 60
	add_child(cl)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER_TOP)
	vb.offset_top = 86
	vb.offset_left = -340
	vb.offset_right = 340
	cl.add_child(vb)
	var t := Label.new()
	t.text = "Thu được pháp bảo 【%s】" % meta.get("name", id)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 30)
	t.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	t.add_theme_constant_override("outline_size", 6)
	t.add_theme_color_override("font_outline_color", Color(0.2, 0.12, 0.05))
	vb.add_child(t)
	var d := Label.new()
	d.text = meta.get("move", "")
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.add_theme_font_size_override("font_size", 17)
	d.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	d.add_theme_constant_override("outline_size", 4)
	d.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.2))
	vb.add_child(d)
	var tw := cl.create_tween()
	tw.tween_interval(4.2)
	tw.tween_property(vb, "modulate:a", 0.0, 0.8)
	tw.tween_callback(cl.queue_free)

func skill_def(id: String) -> Dictionary:
	for s in SKILLS:
		if s.id == id:
			return s
	return {}

func rank(id: String) -> int:
	return skill_ranks.get(id, 0)

## Giá trị hiển thị ở panel cho mô tả (%d) — khớp theo id.
func skill_value(id: String) -> int:
	match id:
		"sharp_edge": return 18
		"qi_surge": return 25
		"swift_wind": return 12
		"gale_body": return 6
		"iron_body": return 40
		"spirit_sea": return 35
		"blood_return": return 8
		_: return 0

## Vì sao chưa mở được (""=mở được, nếu đã tối đa trả "max").
func lock_reason(id: String) -> String:
	var s := skill_def(id)
	if s.is_empty():
		return "?"
	if rank(id) >= s.max_rank:
		return "max"
	if realm_index < s.realm_req:
		return "Cần %s" % REALMS[s.realm_req]
	for req in s.requires:
		if rank(req) <= 0:
			return "Cần: %s" % skill_def(req).name
	if skill_points < s.cost:
		return "Thiếu Đạo điểm"
	return ""

func unlock_skill(id: String) -> bool:
	if lock_reason(id) != "":
		return false
	var s := skill_def(id)
	skill_points -= s.cost
	skill_ranks[id] = rank(id) + 1
	Audio.sfx("breakthrough", 1.4)
	refresh_caps(false)
	skills_changed.emit()
	return true

# ── Hệ số phái sinh từ kĩ năng (Player/QiBlast đọc) ──
func sword_mult() -> float:
	return damage_mult() * (1.0 + 0.18 * rank("sharp_edge"))

func qi_blast_mult() -> float:
	return damage_mult() * (1.0 + 0.25 * rank("qi_surge"))

func qi_blast_pierce() -> bool:
	return rank("sword_rain") > 0

func dash_cd_mult() -> float:
	return maxf(0.3, 1.0 - 0.12 * rank("swift_wind"))

func dash_iframe_bonus() -> float:
	return 0.06 * rank("gale_body")

func max_jumps() -> int:
	return (2 if can_double_jump else 1) + rank("void_step")

func qi_regen_mult() -> float:
	return 1.0 + 0.4 * rank("spirit_sea")

func lifesteal_frac() -> float:
	return 0.08 * rank("blood_return")

var _fade: ColorRect

const CFG := "user://settings.cfg"
var master_volume := 0.9
signal hud_scale_changed
var hud_scale := 1.0

func _ready() -> void:
	_setup_input()
	_build_fade()
	_load_settings()
	set_master_volume(master_volume)
	refresh_caps(true)

func set_master_volume(v: float) -> void:
	master_volume = clampf(v, 0.0, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))
	_save_settings()

func set_hud_scale(v: float) -> void:
	hud_scale = clampf(v, 0.7, 1.3)
	hud_scale_changed.emit()
	_save_settings()

# ── Save/Load tiến trình ──
const SAVE := "user://save.cfg"

func has_save() -> bool:
	return FileAccess.file_exists(SAVE)

## Đang chạy dưới driver kiểm thử (-s script)? — không đụng save thật của người chơi
func _is_test_run() -> bool:
	return Engine.get_main_loop().get_script() != null

## Chốt mốc: màn hiện tại + toàn bộ tu vi/kĩ năng/linh thạch (gọi khi vào màn mới)
func save_run(force := false) -> void:
	if _is_test_run() and not force:
		return
	var cf := ConfigFile.new()
	cf.set_value("run", "level", current_level)
	cf.set_value("run", "realm_index", realm_index)
	cf.set_value("run", "cultivation", cultivation)
	cf.set_value("run", "cultivation_needed", cultivation_needed)
	cf.set_value("run", "spirit_stones", spirit_stones)
	cf.set_value("run", "skill_points", skill_points)
	cf.set_value("run", "skill_ranks", skill_ranks)
	cf.set_value("run", "artifacts", artifacts)
	cf.set_value("run", "phep_learned", phep_learned)
	cf.set_value("run", "trib_index", trib_index)
	cf.set_value("run", "key_skills", key_skills)
	cf.save(SAVE)

## Khôi phục mốc đã lưu (hồi đầy máu/linh lực). Trả false nếu chưa có save.
func load_run() -> bool:
	var cf := ConfigFile.new()
	if cf.load(SAVE) != OK:
		return false
	current_level = cf.get_value("run", "level", "res://scenes/levels/Level01.tscn")
	realm_index = cf.get_value("run", "realm_index", 0)
	cultivation = cf.get_value("run", "cultivation", 0.0)
	cultivation_needed = cf.get_value("run", "cultivation_needed", 120.0)
	spirit_stones = cf.get_value("run", "spirit_stones", 0)
	skill_points = cf.get_value("run", "skill_points", START_SKILL_POINTS)
	skill_ranks = cf.get_value("run", "skill_ranks", {})
	artifacts = cf.get_value("run", "artifacts", {})
	phep_learned = cf.get_value("run", "phep_learned", {"ds": [], "tc": [], "sm": []})
	trib_index = cf.get_value("run", "trib_index", 1)
	key_skills = cf.get_value("run", "key_skills", {})
	refresh_caps(true)
	skills_changed.emit()
	stats_changed.emit()
	return true

func _load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(CFG) == OK:
		master_volume = cf.get_value("audio", "master", 0.9)
		hud_scale = clampf(cf.get_value("ui", "hud_scale", 1.0), 0.7, 1.3)

func _save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "master", master_volume)
	cf.set_value("ui", "hud_scale", hud_scale)
	cf.save(CFG)

var _flash_rect: ColorRect

## Chớp màn hình cho sự kiện LỚN hiếm (đột phá / boss / chiến thắng) — không dùng cho đòn thường
func flash(color: Color, strength := 0.3, dur := 0.5) -> void:
	if _flash_rect == null:
		var cl := CanvasLayer.new()
		cl.layer = 95
		add_child(cl)
		_flash_rect = ColorRect.new()
		_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cl.add_child(_flash_rect)
	_flash_rect.color = Color(color.r, color.g, color.b, strength)
	var tw := create_tween()
	tw.tween_property(_flash_rect, "color:a", 0.0, dur)

func _build_fade() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 100
	add_child(cl)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_fade)

func _setup_input() -> void:
	# Cấu hình phím bằng code (dùng physical_keycode nên không phụ thuộc layout bàn phím)
	_bind("move_left",  [KEY_A, KEY_LEFT])
	_bind("move_right", [KEY_D, KEY_RIGHT])
	_bind("jump",       [KEY_SPACE, KEY_W, KEY_UP])
	_bind("up",         [KEY_W, KEY_UP])   # giữ LÊN — nhắm đòn hướng lên (tách khỏi jump just_pressed)
	_bind("down",       [KEY_S, KEY_DOWN])
	_bind("attack",     [KEY_J, KEY_X])
	_bind("qi_blast",   [KEY_K, KEY_C])
	_bind("dash",       [KEY_L, KEY_SHIFT])
	_bind("interact",   [KEY_E, KEY_ENTER])
	_bind("pause",      [KEY_ESCAPE, KEY_P])
	_bind("skills",     [KEY_T, KEY_TAB])
	# bí kíp phím đạo — mỗi phím trống một chiêu (mở dần)
	for k in KEY_SKILLS:
		_bind("bk_" + k, [KEY_SKILLS[k].key])

func _bind(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

# ── API chỉ số ──
func take_damage(amount: float) -> void:
	hp = clampf(hp - amount, 0.0, max_hp)
	stats_changed.emit()
	# Player.gd tự xử lý animation chết rồi gọi Game.game_over()

func heal(amount: float) -> void:
	hp = clampf(hp + amount, 0.0, max_hp)
	stats_changed.emit()

func spend_qi(amount: float) -> bool:
	if qi < amount:
		return false
	qi = clampf(qi - amount, 0.0, max_qi)
	stats_changed.emit()
	return true

func restore_qi(amount: float) -> void:
	qi = clampf(qi + amount, 0.0, max_qi)
	stats_changed.emit()

func add_spirit_stones(n: int) -> void:
	spirit_stones += n
	stats_changed.emit()

func absorb_cultivation(amount: float) -> void:
	cultivation += amount
	while cultivation >= cultivation_needed and realm_index < REALMS.size() - 1:
		cultivation -= cultivation_needed
		_advance_realm()
	stats_changed.emit()

func _advance_realm() -> void:
	realm_index += 1
	cultivation_needed *= 1.65   # màn dài: thu nhập linh khí ~4× → giữ nhịp đột phá ~1 lần/màn
	# Thăng cảnh giới → tăng tiềm lực (hồi đầy) + thưởng Đạo điểm
	skill_points += POINTS_PER_BREAKTHROUGH
	grant_key_skill()   # mỗi đột phá lĩnh ngộ thêm một bí kíp phím
	refresh_caps(true)
	Audio.sfx("breakthrough")
	flash(Color(1.0, 0.88, 0.5), 0.32, 0.55)   # chớp vàng kim — đột phá cảnh giới
	realm_changed.emit()
	skills_changed.emit()
	stats_changed.emit()

# ── Tiềm lực tối đa = nền theo cảnh giới + thưởng từ kĩ năng ──
func _base_max_hp() -> float:
	return 100.0 + realm_index * 25.0

func _base_max_qi() -> float:
	return 100.0 + realm_index * 20.0

func max_hp_bonus() -> float:
	return 40.0 * rank("iron_body")

func max_qi_bonus() -> float:
	return 35.0 * rank("spirit_sea")

## Tính lại Khí huyết / Linh lực tối đa. heal_full=true thì hồi đầy (đột phá),
## ngược lại chỉ giữ giá trị hiện tại trong giới hạn mới.
func refresh_caps(heal_full: bool) -> void:
	max_hp = _base_max_hp() + max_hp_bonus()
	max_qi = _base_max_qi() + max_qi_bonus()
	if heal_full:
		hp = max_hp
		qi = max_qi
	else:
		hp = minf(hp, max_hp)
		qi = minf(qi, max_qi)
	stats_changed.emit()

func current_realm_name() -> String:
	return REALMS[realm_index]

## Hệ số sát thương theo cảnh giới — càng tu cao càng mạnh (giống Hercules mạnh dần).
func damage_mult() -> float:
	return 1.0 + realm_index * 0.35

var current_level := ""
var intro_seen := false   # đã xem lời dẫn mở đầu (phiên này) — retry không bắt xem lại

# ── Bia trận (checkpoint giữa màn, theo PHIÊN): chết hồi về bia gần nhất.
# Sang màn khác / ván mới thì xoá. Không ghi vào save — thoát game thì màn chơi lại từ đầu.
var checkpoint_level := ""
var checkpoint_pos := Vector2.ZERO

func set_checkpoint(lv: String, pos: Vector2) -> void:
	checkpoint_level = lv
	checkpoint_pos = pos

func take_checkpoint(lv: String) -> Vector2:
	return checkpoint_pos if checkpoint_level == lv else Vector2.ZERO

## Màn hình thua — gọi từ Player sau animation chết.
func game_over() -> void:
	get_tree().paused = true
	var cl := CanvasLayer.new()
	cl.layer = 90
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(cl)
	Audio.cue("cue_gameover")
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.0, 0.03, 0.0)
	cl.add_child(dim)
	var t := create_tween()
	t.tween_property(dim, "color:a", 0.82, 0.8)

	var title := Label.new()
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.offset_left = -400; title.offset_right = 400; title.offset_top = -140; title.offset_bottom = -60
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.text = "ĐẠO TIÊU HÌNH DIỆT"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.85, 0.2, 0.25))
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", Color(0.1, 0.0, 0.05))
	cl.add_child(title)

	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER)
	vb.offset_left = -150; vb.offset_right = 150; vb.offset_top = 10; vb.offset_bottom = 160
	vb.add_theme_constant_override("separation", 16)
	cl.add_child(vb)
	_go_button(vb, "Tu luyện lại", func ():
		get_tree().paused = false
		cl.queue_free()
		# khôi phục mốc đầu màn (giữ cảnh giới/kĩ năng) — chết màn sau không về trắng tay
		if not load_run():
			reset_run()
		change_scene(current_level if current_level != "" else "res://scenes/levels/Level01.tscn"))
	_go_button(vb, "Về menu chính", func ():
		get_tree().paused = false
		cl.queue_free()
		reset_run()
		change_scene("res://scenes/MainMenu.tscn"))

func _go_button(parent: Node, text: String, cb: Callable) -> void:
	var b := UiKit.button(text, cb, 300.0)
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(b)

func reset_run() -> void:
	spirit_stones = 0
	realm_index = 0
	cultivation = 0.0
	cultivation_needed = 120.0
	skill_ranks = {}
	skill_points = START_SKILL_POINTS
	artifacts = {}
	phep_learned = {"ds": [], "tc": [], "sm": []}
	trib_index = 1
	key_skills = {}
	checkpoint_level = ""
	checkpoint_pos = Vector2.ZERO
	refresh_caps(true)
	skills_changed.emit()

# ── Juice: hit-stop (khựng khung giây lát khi va chạm mạnh) ──
var _hitstop_busy := false
func hitstop(sec: float) -> void:
	if _hitstop_busy:
		return
	_hitstop_busy = true
	Engine.time_scale = 0.04
	# timer bỏ qua time_scale để đếm theo thời gian thực
	await get_tree().create_timer(sec, true, false, true).timeout
	Engine.time_scale = 1.0
	_hitstop_busy = false

# ── Chuyển màn (có fade) ──
func change_scene(path: String) -> void:
	Engine.time_scale = 1.0
	if path.contains("/levels/"):
		if path != checkpoint_level:
			checkpoint_level = ""
			checkpoint_pos = Vector2.ZERO
		current_level = path
		save_run()   # autosave đầu mỗi màn
	if _fade:
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.35)
		await tw.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	if _fade:
		var tw2 := create_tween()
		tw2.tween_property(_fade, "color:a", 0.0, 0.35)
