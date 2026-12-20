extends SceneTree
## Chụp (tạm) HUD ở scale 70% và 130% để soát tràn mép / chữ quá nhỏ.
var frames := 0
var _t := -1

func _initialize() -> void:
	change_scene_to_file("res://scenes/levels/Level01.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames < 20:
		return false
	var d = get_root().get_node_or_null("Dialogue")
	if _t < 0:
		if d and d.is_busy():
			d.call("_advance")
			return false
		if frames < 60:
			return false
		_t = 0
		return false
	_t += 1
	if _t == 10:
		get_root().get_node("Game").set_hud_scale(0.7)
	if _t == 20:
		var hud = get_root().get_node_or_null("Level/HUD")
		if hud == null:
			for n in get_root().get_children():
				var c = n.find_child("HUD", true, false)
				if c: hud = c; break
		if hud:
			var left = hud.get("_left")
			print("HUD scale=", left.scale, " left pos=", left.position)
			for ch in left.get_children():
				var extra = (" expand=" + str(ch.expand_mode) + " min=" + str(ch.get_combined_minimum_size())) if ch is TextureRect else ""
				print("  ", ch.get_class(), " size=", ch.size if ch is Control else "n/a", extra)
		_grab("res://_shot_hud_70.png")
		get_root().get_node("Game").set_hud_scale(1.3)
	if _t == 30:
		_grab("res://_shot_hud_130.png")
		get_root().get_node("Game").set_hud_scale(1.0)
	if _t >= 40:
		return true
	return false

func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
