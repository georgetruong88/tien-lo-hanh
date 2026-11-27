extends SceneTree
## Tổng hợp SFX + nhạc nền (.wav) bằng DSP đơn giản, lưu vào res://assets/audio/.
## Chạy: godot --headless --path <proj> --script res://tools/gen_audio.gd

const RATE := 44100
const OUT := "res://assets/audio/"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_save("jump", _jump())
	_save("land", _land())
	_save("slash", _slash())
	_save("qi_blast", _qiblast())
	_save("hit", _hit())
	_save("hurt", _hurt())
	_save("pickup", _pickup())
	_save("breakthrough", _breakthrough())
	_save("footstep", _footstep())
	_save("music_loop", _music())
	print("[gen_audio] DONE")
	quit()

# ── Khối tổng hợp ──
func _env(buf: PackedFloat32Array, attack: float, release: float) -> void:
	var n := buf.size()
	var a := int(attack * RATE)
	var r := int(release * RATE)
	for i in n:
		var g := 1.0
		if i < a:
			g = float(i) / maxf(1.0, a)
		if i > n - r:
			g = float(n - i) / maxf(1.0, r)
		buf[i] *= g

func _sine(buf: PackedFloat32Array, f0: float, f1: float, amp: float) -> void:
	var n := buf.size()
	var ph := 0.0
	for i in n:
		var t := float(i) / n
		var f := lerpf(f0, f1, t)
		ph += TAU * f / RATE
		buf[i] += sin(ph) * amp

func _noise(buf: PackedFloat32Array, amp: float, lp: float) -> void:
	var prev := 0.0
	for i in buf.size():
		var w := randf_range(-1.0, 1.0)
		prev = lerpf(prev, w, lp)   # low-pass thô
		buf[i] += prev * amp

func _new(sec: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(sec * RATE))
	return b

# ── Từng tiếng ──
func _jump() -> PackedFloat32Array:
	var b := _new(0.22); _sine(b, 320, 680, 0.5); _env(b, 0.005, 0.12); return b

func _land() -> PackedFloat32Array:
	var b := _new(0.20); _sine(b, 150, 70, 0.6); _noise(b, 0.25, 0.25); _env(b, 0.002, 0.16); return b

func _slash() -> PackedFloat32Array:
	var b := _new(0.18); _noise(b, 0.6, 0.55); _sine(b, 900, 300, 0.15); _env(b, 0.004, 0.14); return b

func _qiblast() -> PackedFloat32Array:
	var b := _new(0.35); _sine(b, 680, 160, 0.45); _sine(b, 1020, 320, 0.2); _noise(b, 0.12, 0.6); _env(b, 0.006, 0.26); return b

func _hit() -> PackedFloat32Array:
	var b := _new(0.16); _noise(b, 0.7, 0.4); _sine(b, 220, 90, 0.4); _env(b, 0.001, 0.12); return b

func _hurt() -> PackedFloat32Array:
	var b := _new(0.3); _sine(b, 300, 140, 0.5); _noise(b, 0.2, 0.5); _env(b, 0.003, 0.22); return b

func _pickup() -> PackedFloat32Array:
	var b := _new(0.3)
	var b1 := _new(0.15); _sine(b1, 880, 880, 0.4); _env(b1, 0.004, 0.1)
	var b2 := _new(0.18); _sine(b2, 1320, 1320, 0.4); _env(b2, 0.004, 0.14)
	for i in b1.size(): b[i] += b1[i]
	for i in b2.size(): b[i + int(0.09 * RATE)] += b2[i]
	return b

func _breakthrough() -> PackedFloat32Array:
	# hợp âm ngũ cung dâng lên — tiếng đột phá
	var b := _new(1.4)
	for f in [262.0, 330.0, 392.0, 523.0]:
		var layer := _new(1.4); _sine(layer, f * 0.5, f, 0.16); _env(layer, 0.25, 0.9)
		for i in b.size(): b[i] += layer[i]
	return b

func _footstep() -> PackedFloat32Array:
	var b := _new(0.09); _noise(b, 0.35, 0.3); _sine(b, 120, 80, 0.2); _env(b, 0.001, 0.07); return b

func _music() -> PackedFloat32Array:
	# Nhạc nền ambient ngũ cung (C D E G A) nhẹ, lặp liền mạch ~16s
	var sec := 16.0
	var b := _new(sec)
	var scale := [262.0, 294.0, 330.0, 392.0, 440.0, 523.0]
	var step := 2.0   # mỗi nốt 2s
	var count := int(sec / step)
	for k in count:
		var f: float = scale[k % scale.size()]
		var note := _new(step * 1.6)
		# pad mềm: 2 sóng sin + harmonics nhẹ
		_sine(note, f, f, 0.12)
		_sine(note, f * 2.0, f * 2.0, 0.04)
		_sine(note, f * 1.5, f * 1.5, 0.03)
		_env(note, 0.5, 1.4)
		var off := int(k * step * RATE)
		for i in note.size():
			var idx := (off + i) % b.size()
			b[idx] += note[i]
	# chuẩn hoá tránh clip
	var peak := 0.0001
	for v in b: peak = maxf(peak, absf(v))
	var g := 0.5 / peak
	for i in b.size(): b[i] *= g
	return b

# ── Lưu WAV ──
func _save(name: String, buf: PackedFloat32Array) -> void:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		var s := clampf(buf[i], -1.0, 1.0)
		var v := int(s * 32767.0)
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	if name == "music_loop":
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = buf.size()
	var path := OUT + name + ".wav"
	var err := wav.save_to_wav(path)
	print("[gen_audio] %s  %.2fs  (err %d)" % [name, float(buf.size()) / RATE, err])
