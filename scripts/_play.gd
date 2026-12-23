extends SceneTree
## Playtest nhanh một màn với tu vi giữa game (không đụng save thật — guard _is_test_run):
## PLAY_LV=07 REALM=5 godot --path . -s res://scripts/_play.gd
func _initialize() -> void:
	var lv := OS.get_environment("PLAY_LV")
	if lv == "":
		lv = "07"
	var target := 5
	if OS.get_environment("REALM") != "":
		target = int(OS.get_environment("REALM"))
	var g := get_root().get_node("Game")
	while g.realm_index < target:
		g.absorb_cultivation(g.cultivation_needed - g.cultivation)
	g.hp = g.max_hp
	g.qi = g.max_qi
	g.add_spirit_stones(60)
	# mô phỏng đã nhặt pháp bảo đầu (L3/L5) + Ngự Kiếm Quyết để thử bay;
	# Phong Lôi Châu/Lưu Tinh Phiến/Kiếm Vũ Quyết đoạt từ boss L8/L5/L9
	g.artifacts = {"tran_nhac_an": true, "kiem_tran_do": true, "ngu_kiem_quyet": true,
		"dia_sat_72": true, "thien_cang_36": true, "sa_mon_18": true}   # thử cả 3 pháp quyển
	for k in g.KEY_ORDER:   # mở toàn bộ bí kíp phím để thử
		g.key_skills[k] = true
	print("[play] vao Level%s voi canh gioi %s, %d Dao diem chua tieu" % [lv, g.REALMS[g.realm_index], g.skill_points])
	change_scene_to_file("res://scenes/levels/Level%s.tscn" % lv)
