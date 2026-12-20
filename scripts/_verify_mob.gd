extends SceneTree
## Kiểm thử (tạm) đòn đánh quái + boss: ghi frame clip attack đúng lúc người chơi mất máu
## (kỳ vọng frame 1 — frame vồ/chém) + speed_scale khi quái đuổi (kỳ vọng ~1.3).
var frames := 0
var _t := -1
var _phase := "mob"
var _p: Node = null
var _e: Node = null
var _hp0 := -1.0
var _busy_t := -1
var _chase_scale := -1.0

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

	if _phase == "mob":
		return _run_mob()
	return _run_boss()

func _run_mob() -> bool:
	if _t == 10:
		var a := get_nodes_in_group("player")
		var es := get_nodes_in_group("enemy")
		if a.size() > 0 and es.size() > 0:
			_p = a[0]
			_e = es[0]
			# đặt xa hơn attack_range (76) một chút để thấy pha đuổi trước
			_p.global_position = _e.global_position + Vector2(-140, -10)
			_p.velocity = Vector2.ZERO
			_hp0 = _game().hp
	if _t > 10 and _e and is_instance_valid(_e):
		var spr = _e.get("_spr")
		# ghi speed_scale lúc đang đuổi (chưa vào đòn)
		if not _e.get("_busy") and spr.animation == "run" and absf(_e.velocity.x) > 100.0:
			_chase_scale = spr.speed_scale
		if _e.get("_busy") and _busy_t < 0:
			_busy_t = _t
		var shp = _e.get("_atk_shape")
		if _e.get("_busy") and shp and not shp.disabled:
			print("hitbox ON: dx=", "%.0f" % (_p.global_position.x - _e.global_position.x),
				" overlaps=", _e.get("_atk_area").get_overlapping_bodies().size(),
				" clip frame=", spr.frame, " anim=", spr.animation)
		if _hp0 > 0 and _game().hp < _hp0:
			print("MOB: trung don o clip frame ", spr.frame, " (anim=", spr.animation,
				") sau ", (_t - _busy_t), " frame tu luc vao don | speed_scale duoi = ", "%.2f" % _chase_scale)
			_grab("res://_shot_verify_mob.png")
			_phase = "boss"
			_t = -1
			frames = 20
			_game().hp = _game().max_hp
			change_scene_to_file("res://scenes/levels/Level10.tscn")
			_p = null; _e = null; _hp0 = -1.0; _busy_t = -1
			return false
	if _t > 400:
		print("!! MOB: het gio — khong ghi nhan duoc don danh")
		return true
	return false

func _run_boss() -> bool:
	if _t == 10:
		var a := get_nodes_in_group("player")
		var bs := get_nodes_in_group("boss")
		if a.size() > 0 and bs.size() > 0:
			_p = a[0]
			_e = bs[0]
	# chờ boss qua intro rồi áp sát để nó chém
	if _t > 10 and _p and _e and is_instance_valid(_e):
		if _e.get("_state") == "chase" and _hp0 < 0:
			_p.global_position = _e.global_position + Vector2(-120, -10)
			_p.velocity = Vector2.ZERO
			_hp0 = _game().hp
		var spr = _e.get("_spr")
		if _hp0 > 0 and _e.get("_busy") and _busy_t < 0:
			_busy_t = _t
		if _hp0 > 0 and _game().hp < _hp0:
			print("BOSS: trung don o clip frame ", spr.frame, " (anim=", spr.animation,
				") sau ", (_t - _busy_t), " frame tu luc vao don")
			_grab("res://_shot_verify_boss.png")
			return true
	if _t > 600:
		print("!! BOSS: het gio — khong ghi nhan duoc don danh")
		return true
	return false

func _game() -> Node:
	return get_root().get_node("Game")

func _grab(path: String) -> void:
	get_root().get_texture().get_image().save_png(path)
	print("saved ", path)
