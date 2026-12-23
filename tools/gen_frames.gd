extends SceneTree
## Tool chạy headless dựng SpriteFrames (.tres) từ các thư mục frame PNG của
## Xianxia Pixel Pack, lưu vào res://assets/frames/. Runtime chỉ load .tres (an toàn khi xuất EXE).
## Chạy: godot --headless --path <proj> --script res://tools/gen_frames.gd

const CHARS := "res://assets/xianxia/characters"
const OUT := "res://assets/frames"

func _initialize() -> void:
	_ensure_dir()
	_run()
	quit()

func _run() -> void:

	# ── Hero: Lý Huyền (swordsman) — smooth cho idle/run/attack, base cho phần còn lại ──
	_gen("swordsman", [
		{"a": "idle",   "f": CHARS + "/smooth/xf_hero_swordsman_idle_frames",   "fps": 14.0, "loop": true},
		{"a": "run",    "f": CHARS + "/smooth/xf_hero_swordsman_walk_frames",   "fps": 16.0, "loop": true},
		{"a": "attack", "f": CHARS + "/smooth/xf_hero_swordsman_attack_frames", "fps": 20.0, "loop": false},
		{"a": "combo",  "f": CHARS + "/smooth/xf_hero_swordsman_combo1_frames", "fps": 20.0, "loop": false},
		{"a": "jump",   "f": CHARS + "/xf_hero_swordsman_jump_frames",          "fps": 8.0,  "loop": false},
		{"a": "fall",   "f": CHARS + "/xf_hero_swordsman_fall_frames",          "fps": 8.0,  "loop": false},
		{"a": "dash",   "f": CHARS + "/xf_hero_swordsman_dash_frames",          "fps": 14.0, "loop": false},
		{"a": "cast",   "f": CHARS + "/xf_hero_swordsman_cast_frames",          "fps": 12.0, "loop": false},
		{"a": "block",  "f": CHARS + "/xf_hero_swordsman_block_frames",         "fps": 12.0, "loop": false},
		{"a": "hurt",   "f": CHARS + "/xf_hero_swordsman_hurt_frames",          "fps": 8.0,  "loop": false},
		{"a": "death",  "f": CHARS + "/xf_hero_swordsman_death_frames",         "fps": 8.0,  "loop": false},
	])

	# ── ĐẠO BÀO theo tiến trình (12/2026): 3 bộ y phục biến thể của swordsman ──
	for v: String in ["green", "red", "black"]:
		var vb := CHARS + "/xf_hero_swordsman_v_" + v
		_gen("swordsman_" + v, [
			{"a": "idle",   "f": vb + "_idle_frames",   "fps": 8.0,  "loop": true},
			{"a": "run",    "f": vb + "_walk_frames",   "fps": 14.0, "loop": true},
			{"a": "attack", "f": vb + "_attack_frames", "fps": 20.0, "loop": false},
			{"a": "jump",   "f": vb + "_jump_frames",   "fps": 8.0,  "loop": false},
			{"a": "fall",   "f": vb + "_fall_frames",   "fps": 8.0,  "loop": false},
			{"a": "dash",   "f": vb + "_dash_frames",   "fps": 14.0, "loop": false},
			{"a": "cast",   "f": vb + "_cast_frames",   "fps": 12.0, "loop": false},
			{"a": "block",  "f": vb + "_block_frames",  "fps": 12.0, "loop": false},
			{"a": "hurt",   "f": vb + "_hurt_frames",   "fps": 8.0,  "loop": false},
			{"a": "death",  "f": vb + "_death_frames",  "fps": 8.0,  "loop": false},
		])

	# ── NPC / hero phụ (dùng frame base): sư phụ staffbeggar, nữ hiệp heroine ──
	for h in ["staffbeggar", "heroine", "fanscholar", "monk"]:   # monk: linh ảnh La Hán/Phật
		_gen_hero_base(h)

	# ── Quái: idle/move(->run)/attack/hurt/death ──
	# golem/paperdoll/soldier/thunderbird: chassis cho quái CƠ QUAN (arc steampunk L7-8)
	for m in ["wolf", "bat", "swordspirit", "foxfire", "treant", "jiangshi",
			"golem", "paperdoll", "soldier", "thunderbird", "ghost",
			"toad", "foxdemon",    # linh ảnh Huyền Vũ / Kỳ Lân (hologram)
			"snake", "peachspirit",    # linh ảnh 12 con giáp: Tỵ / Mùi
			"skeleton", "waterghost"]: # zombie Khô Lâu / yokai Thủy Quỷ (12/2026)
		_gen_mob(m)

	# ── Boss phụ (mỗi màn một boss, 12/2026): ninetail + jiaolong ──
	for b in ["ninetail", "jiaolong"]:
		_gen("boss_" + b, [
			{"a": "idle",     "f": CHARS + "/xf_boss_%s_idle_frames" % b,     "fps": 6.0,  "loop": true},
			{"a": "run",      "f": CHARS + "/xf_boss_%s_move_frames" % b,     "fps": 8.0,  "loop": true},
			{"a": "attack",   "f": CHARS + "/xf_boss_%s_attack_a_frames" % b, "fps": 10.0, "loop": false},
			{"a": "attack_b", "f": CHARS + "/xf_boss_%s_attack_b_frames" % b, "fps": 10.0, "loop": false},
			{"a": "special",  "f": CHARS + "/xf_boss_%s_special_frames" % b,  "fps": 10.0, "loop": false},
			{"a": "hurt",     "f": CHARS + "/xf_boss_%s_hurt_frames" % b,     "fps": 8.0,  "loop": false},
			{"a": "death",    "f": CHARS + "/xf_boss_%s_death_frames" % b,    "fps": 7.0,  "loop": false},
		])

	# ── Boss: Tiên-sa-ngã ──
	_gen("boss_fallenimmortal", [
		{"a": "idle",     "f": CHARS + "/xf_boss_fallenimmortal_idle_frames",     "fps": 6.0,  "loop": true},
		{"a": "run",      "f": CHARS + "/xf_boss_fallenimmortal_move_frames",     "fps": 8.0,  "loop": true},
		{"a": "attack",   "f": CHARS + "/xf_boss_fallenimmortal_attack_a_frames", "fps": 10.0, "loop": false},
		{"a": "attack_b", "f": CHARS + "/xf_boss_fallenimmortal_attack_b_frames", "fps": 10.0, "loop": false},
		{"a": "special",  "f": CHARS + "/xf_boss_fallenimmortal_special_frames",  "fps": 10.0, "loop": false},
		{"a": "hurt",     "f": CHARS + "/xf_boss_fallenimmortal_hurt_frames",     "fps": 8.0,  "loop": false},
		{"a": "death",    "f": CHARS + "/xf_boss_fallenimmortal_death_frames",    "fps": 7.0,  "loop": false},
	])

	print("[gen_frames] DONE")

func _gen_hero_base(name: String) -> void:
	var base := CHARS + "/xf_hero_" + name
	_gen("hero_" + name, [
		{"a": "idle",   "f": base + "_idle_frames", "fps": 6.0,  "loop": true},
		{"a": "run",    "f": base + "_walk_frames", "fps": 12.0, "loop": true},
		{"a": "attack", "f": base + "_attack_frames", "fps": 14.0, "loop": false},
		{"a": "cast",   "f": base + "_cast_frames", "fps": 10.0, "loop": false},
		{"a": "hurt",   "f": base + "_hurt_frames", "fps": 8.0,  "loop": false},
	])

func _gen_mob(name: String) -> void:
	var base := CHARS + "/xf_mob_" + name
	_gen("mob_" + name, [
		{"a": "idle",   "f": base + "_idle_frames",   "fps": 7.0,  "loop": true},
		{"a": "run",    "f": base + "_move_frames",   "fps": 9.0,  "loop": true},
		{"a": "attack", "f": base + "_attack_frames", "fps": 11.0, "loop": false},
		{"a": "hurt",   "f": base + "_hurt_frames",   "fps": 8.0,  "loop": false},
		{"a": "death",  "f": base + "_death_frames",  "fps": 8.0,  "loop": false},
	])

func _gen(out_name: String, specs: Array) -> void:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	for spec in specs:
		var frames := _list_pngs(spec["f"])
		if frames.is_empty():
			push_warning("[gen_frames] no frames in " + spec["f"])
			continue
		sf.add_animation(spec["a"])
		sf.set_animation_speed(spec["a"], spec["fps"])
		sf.set_animation_loop(spec["a"], spec["loop"])
		for path in frames:
			var tex: Texture2D = load(path)
			if tex:
				sf.add_frame(spec["a"], tex)
	var dst := OUT + "/" + out_name + ".tres"
	var err := ResourceSaver.save(sf, dst)
	print("[gen_frames] %s  anims=%d  -> %s (err %d)" % [out_name, sf.get_animation_names().size(), dst, err])

func _list_pngs(folder: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(folder)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".png"):
			out.append(folder + "/" + f)
	out.sort()
	return out

func _ensure_dir() -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(OUT)):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
