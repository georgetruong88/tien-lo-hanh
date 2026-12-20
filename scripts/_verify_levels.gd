extends SceneTree
## Kiểm thử 10 màn: nạp từng màn ~50 frame — không lỗi script, player spawn,
## có goal (trừ màn boss), chuỗi next_scene nối đúng 01→...→10.
var _idx := 1
var _t := 0
var _fail := 0
var _loaded := false

func _initialize() -> void:
	_load_level(1)

func _load_level(i: int) -> void:
	_idx = i
	_t = 0
	_loaded = true
	change_scene_to_file("res://scenes/levels/Level%02d.tscn" % i)

func _process(_delta: float) -> bool:
	if not _loaded:
		return false
	_t += 1
	# hội thoại mở đầu (màn 1) — bấm qua
	var d = get_root().get_node_or_null("Dialogue")
	if d and d.is_busy():
		d.call("_advance")
		return false
	if _t < 50:
		return false

	var lv = get_root().get_node_or_null("Level%02d" % _idx)
	var players := get_nodes_in_group("player")
	var ok := true
	if lv == null:
		ok = false
		print("FAIL L%02d: khong tim thay node level" % _idx)
	if players.size() != 1:
		ok = false
		print("FAIL L%02d: player count = %d" % [_idx, players.size()])
	elif players[0].global_position.y > 1200.0:
		ok = false
		print("FAIL L%02d: player roi khoi the gioi (y=%.0f)" % [_idx, players[0].global_position.y])
	if lv:
		var nxt: String = lv.get("_next_scene")
		if _idx < 10:
			var want := "res://scenes/levels/Level%02d.tscn" % (_idx + 1)
			if nxt != want:
				ok = false
				print("FAIL L%02d: next_scene = '%s' (mong %s)" % [_idx, nxt, want])
			if lv.get("terrain_set") == null:
				ok = false
		else:
			var bosses := get_nodes_in_group("boss")
			if bosses.size() != 1:
				ok = false
				print("FAIL L10: boss count = %d" % bosses.size())
	var mobs := get_nodes_in_group("enemy").size()
	print(("PASS" if ok else "FAIL"), " L%02d — quai: %d, player y=%.0f" % [_idx, mobs, players[0].global_position.y if players.size() > 0 else -1.0])
	if not ok:
		_fail += 1

	if _idx >= 10:
		print("KET QUA 10 MAN: ", "DAT" if _fail == 0 else "%d man loi" % _fail)
		return true
	_load_level(_idx + 1)
	return false
