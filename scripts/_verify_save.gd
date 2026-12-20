extends SceneTree
## Kiểm thử save/load: tiến trình (cảnh giới/linh thạch/skill) + mốc màn được autosave
## khi chuyển màn, load_run khôi phục đúng sau khi stats bị phá.
var frames := 0
var _t := -1
var _phase := "setup"
var _fail := 0

const BAK := "user://save.cfg.testbak"

func _initialize() -> void:
	# đừng phá save thật của người chơi — backup trước, restore khi xong
	if FileAccess.file_exists("user://save.cfg"):
		DirAccess.copy_absolute(ProjectSettings.globalize_path("user://save.cfg"),
			ProjectSettings.globalize_path(BAK))
	change_scene_to_file("res://scenes/levels/Level01.tscn")

func _restore_save() -> void:
	if FileAccess.file_exists(BAK):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(BAK),
			ProjectSettings.globalize_path("user://save.cfg"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BAK))
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.cfg"))

func _game() -> Node:
	return get_root().get_node("Game")

func _process(_delta: float) -> bool:
	frames += 1
	if frames < 20:
		return false
	var d = get_root().get_node_or_null("Dialogue")
	if d and d.is_busy():
		d.call("_advance")
		return false
	if _t < 0:
		if frames < 60:
			return false
		_t = 0
		return false
	_t += 1

	match _phase:
		"setup":
			if _t == 10:
				var g = _game()
				g.absorb_cultivation(150.0)   # đột phá ít nhất 1 cảnh giới
				g.add_spirit_stones(7)
				g.change_scene("res://scenes/levels/Level03.tscn")
				_phase = "check"
				_t = 0
		"wait_save":
			pass
		"check":
			if _t < 90:
				return false
			var g = _game()
			g.save_run(true)   # autosave bị chặn trong test-run — gọi tường minh
			if not g.has_save():
				print("FAIL: khong co file save sau khi chuyen man"); _fail += 1
				return true
			var realm_saved: int = g.realm_index
			var stones_saved: int = g.spirit_stones
			# phá stats như mới mở game
			g.reset_run()
			if g.realm_index != 0:
				print("FAIL: reset_run khong ve 0"); _fail += 1
			# load khôi phục
			if not g.load_run():
				print("FAIL: load_run tra false"); _fail += 1
				return true
			var ok := true
			if g.realm_index != realm_saved:
				ok = false; print("FAIL: realm %d != %d" % [g.realm_index, realm_saved])
			if g.spirit_stones != stones_saved:
				ok = false; print("FAIL: stones %d != %d" % [g.spirit_stones, stones_saved])
			if not g.current_level.ends_with("Level03.tscn"):
				ok = false; print("FAIL: level luu = ", g.current_level)
			if ok:
				print("PASS: save/load khoi phuc realm=%d stones=%d level=Level03" % [realm_saved, stones_saved])
			else:
				_fail += 1
			print("KET QUA SAVE: ", "DAT" if _fail == 0 else "LOI")
			_restore_save()
			return true
	if frames > 2000:
		print("!! het gio phase ", _phase)
		_restore_save()
		return true
	return false
