extends SceneTree
## Chụp màn hình panel Đạo Pháp để kiểm tra trực quan. Chạy:
##   godot --path . --script res://scripts/_cap_skills.gd
var frames := 0
var _opened := false
func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")
func _process(_delta: float) -> bool:
	frames += 1
	var g := get_root().get_node_or_null("Game")
	if frames == 30 and g:
		# giả lập đã tu lên Nguyên Anh (index 3) và có Đạo điểm
		g.set("realm_index", 3)
		g.set("cultivation_needed", 100.0 * pow(1.6, 3))
		g.set("skill_points", 6)
		g.call("refresh_caps", true)
		# mở sẵn vài nút để thấy bậc/màu
		g.call("unlock_skill", "sharp_edge")
		g.call("unlock_skill", "sharp_edge")
		g.call("unlock_skill", "iron_body")
	if frames == 36 and not _opened:
		_opened = true
		var SkillTreeScript = load("res://scripts/SkillTree.gd")
		var panel = SkillTreeScript.new()
		get_current_scene().add_child(panel)
	if frames == 70:
		get_root().get_texture().get_image().save_png("res://_shot_skilltree.png")
		print("saved skilltree shot; points=", get_root().get_node("Game").get("skill_points"))
	if frames > 74:
		return true
	return false
