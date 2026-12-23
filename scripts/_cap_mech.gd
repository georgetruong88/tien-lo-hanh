extends SceneTree
## Chụp arc cơ quan tại vị trí bất kỳ: LEVEL=07 MX=1600 godot -s res://scripts/_cap_mech.gd
var frames := 0
var _lv := "07"
var _mx := 1600.0

func _initialize() -> void:
	var e := OS.get_environment("LEVEL")
	if e != "":
		_lv = e
	var m := OS.get_environment("MX")
	if m != "":
		_mx = float(m)
	change_scene_to_file("res://scenes/levels/Level%s.tscn" % _lv)

func _process(_delta: float) -> bool:
	frames += 1
	var d = get_root().get_node_or_null("Dialogue")
	if d and d.is_busy():
		d.call("_advance")
		return false
	if frames == 20:
		var ps := get_root().get_tree().get_nodes_in_group("player")
		if ps.size() > 0:
			ps[0].global_position = Vector2(_mx, 420.0)
			ps[0].reset_physics_interpolation()
	if frames == 150:
		get_root().get_texture().get_image().save_png("res://_shot_mech_%s_%d.png" % [_lv, int(_mx)])
		print("saved mech shot ", _lv, " ", _mx)
		return true
	return false
