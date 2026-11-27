extends SceneTree
## Tổng hợp SFX + voice blips + nhạc nền instrumental (cổ tranh ngũ cung) + cue incidental.
## Chạy: godot --headless --path <proj> --script res://tools/gen_audio.gd

const RATE := 44100
const OUT := "res://assets/audio/"

# Ngũ cung Trưng (C major pentatonic) — 2 quãng tám
const PENTA := [261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 587.33, 659.25, 783.99, 880.00, 1046.50]
# Ngũ cung thứ (C minor pentatonic) cho boss — u ám
const PENTA_MIN := [261.63, 311.13, 349.23, 392.00, 466.16, 523.25, 622.25, 698.46, 783.99, 932.33, 1046.50]

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	# SFX
	_save("jump", _jump()); _save("land", _land()); _save("slash", _slash())
	_save("qi_blast", _qiblast()); _save("hit", _hit()); _save("hurt", _hurt())
	_save("pickup", _pickup()); _save("footstep", _footstep())
	# Voice blips
	_save("voice_narrator", _blip(175.0, 0.3)); _save("voice_hero", _blip(265.0, 0.0))
	_save("voice_heroine", _blip(330.0, 0.0)); _save("voice_master", _blip(150.0, 0.5))
	_save("voice_villain", _blip(115.0, 0.25))
	# Nhạc nền (loop)
	_save_loop("music_menu", _music_menu())
	_save_loop("music_explore", _music_explore())
	_save_loop("music_boss", _music_boss())
	_save_loop("music_loop", _music_explore())   # alias tương thích
	# Cue incidental (one-shot)
	_save("breakthrough", _cue_breakthrough())
	_save("cue_victory", _cue_victory())
	_save("cue_boss_intro", _cue_boss_intro())
	_save("cue_discovery", _cue_discovery())
	_save("cue_gameover", _cue_gameover())
	print("[gen_audio] DONE")
	quit()

# ════════ Khối tổng hợp cơ bản ════════
func _new(sec: float) -> PackedFloat32Array:
	var b := PackedFloat32Array(); b.resize(int(sec * RATE)); return b

func _env(buf: PackedFloat32Array, attack: float, release: float) -> void:
	var n := buf.size(); var a := int(attack * RATE); var r := int(release * RATE)
	for i in n:
		var g := 1.0
		if i < a: g = float(i) / maxf(1.0, a)
		if i > n - r: g = minf(g, float(n - i) / maxf(1.0, r))
		buf[i] *= g

func _sine(buf: PackedFloat32Array, f0: float, f1: float, amp: float) -> void:
	var n := buf.size(); var ph := 0.0
	for i in n:
		var f := lerpf(f0, f1, float(i) / n); ph += TAU * f / RATE
		buf[i] += sin(ph) * amp

func _noise(buf: PackedFloat32Array, amp: float, lp: float) -> void:
	var prev := 0.0
	for i in buf.size():
		prev = lerpf(prev, randf_range(-1.0, 1.0), lp); buf[i] += prev * amp

## Nốt gảy kiểu cổ tranh: chồng hoạ âm + tắt dần (decay nhanh = tiếng dây)
func _pluck(buf: PackedFloat32Array, start: float, freq: float, dur: float, amp: float, decay := 4.5) -> void:
	var s0 := int(start * RATE); var n := int(dur * RATE)
	for i in n:
		var idx := s0 + i
		if idx < 0 or idx >= buf.size(): continue
		var t := float(i) / RATE
		var d := exp(-t * decay)
		var v := sin(TAU * freq * t)
		v += sin(TAU * freq * 2.0 * t) * 0.5 * exp(-t * 7.0)
		v += sin(TAU * freq * 3.0 * t) * 0.25 * exp(-t * 10.0)
		buf[idx] += v * d * amp

## Nốt pad mềm (sustain) cho nền hoà âm
func _pad(buf: PackedFloat32Array, start: float, freq: float, dur: float, amp: float) -> void:
	var s0 := int(start * RATE); var n := int(dur * RATE)
	for i in n:
		var idx := s0 + i
		if idx < 0 or idx >= buf.size(): continue
		var t := float(i) / RATE
		var env := minf(t / 0.5, 1.0) * minf((dur - t) / 0.7, 1.0)
		env = clampf(env, 0.0, 1.0)
		var v := sin(TAU * freq * t) + sin(TAU * freq * 1.003 * t) * 0.5 + sin(TAU * freq * 2.0 * t) * 0.18
		buf[idx] += v * env * amp

func _normalize(buf: PackedFloat32Array, target := 0.6) -> void:
	var peak := 0.0001
	for v in buf: peak = maxf(peak, absf(v))
	var g := target / peak
	for i in buf.size(): buf[i] *= g

# ════════ SFX ════════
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
	var b := _new(0.3); _pluck(b, 0.0, 880, 0.18, 0.5, 6.0); _pluck(b, 0.08, 1320, 0.2, 0.5, 6.0); return b
func _footstep() -> PackedFloat32Array:
	var b := _new(0.09); _noise(b, 0.35, 0.3); _sine(b, 120, 80, 0.2); _env(b, 0.001, 0.07); return b

func _blip(freq: float, rasp: float) -> PackedFloat32Array:
	var b := _new(0.07); var n := b.size(); var ph := 0.0
	for i in n:
		ph += TAU * freq / RATE
		b[i] = (sign(sin(ph)) * 0.5 + sin(ph) * 0.3) * 0.5
	if rasp > 0.0: _noise(b, rasp * 0.3, 0.5)
	_env(b, 0.004, 0.05); return b

# ════════ Nhạc nền ════════
## melody: mảng [beat, scaleIdx(-1=nghỉ), durBeats]
func _render(buf: PackedFloat32Array, scale: Array, seq: Array, bpm: float, amp: float, mode := "pluck") -> void:
	var spb := 60.0 / bpm
	for note in seq:
		if note[1] < 0: continue
		var start: float = note[0] * spb
		var freq: float = scale[note[1]]
		var dur: float = note[2] * spb
		if mode == "pluck": _pluck(buf, start, freq, dur, amp)
		else: _pad(buf, start, freq, dur, amp)

func _music_explore() -> PackedFloat32Array:
	# ~24s, thanh bình: giai điệu cổ tranh + pad + bass nhẹ. bpm 72, 4/4, 48 nhịp (loop liền)
	var sec := 60.0 / 72.0 * 48.0
	var b := _new(sec)
	var mel := [
		[0,4,2],[2,3,1],[3,5,1],[4,7,2],[6,5,2],
		[8,4,1],[9,3,1],[10,2,2],[12,3,2],[14,4,2],
		[16,5,2],[18,7,1],[19,8,1],[20,7,2],[22,5,2],
		[24,4,2],[26,5,1],[27,4,1],[28,3,2],[30,2,2],
		[32,4,2],[34,3,1],[35,5,1],[36,7,2],[38,9,2],
		[40,7,2],[42,5,2],[44,4,2],[46,3,2],
	]
	var pad := [[0,0,4],[4,2,4],[8,0,4],[12,1,4],[16,2,4],[20,4,4],[24,0,4],[28,1,4],[32,2,4],[36,4,4],[40,2,4],[44,0,4]]
	var bass := [[0,0,4],[8,0,4],[16,3,4],[24,0,4],[32,2,4],[40,0,4]]
	_render(b, PENTA, mel, 72, 0.32, "pluck")
	_render(b, PENTA, pad, 72, 0.10, "pad")
	var low := []
	for x in bass: low.append([x[0], x[1], x[2]])
	for note in low:
		_pad(b, note[0] * (60.0/72.0), PENTA[note[1]] * 0.5, note[2] * (60.0/72.0), 0.12)
	_normalize(b, 0.55); return b

func _music_menu() -> PackedFloat32Array:
	# ~20s, thoáng đãng: pad + gảy thưa
	var b := _new(60.0 / 60.0 * 20.0)
	var mel := [[0,7,3],[4,5,3],[8,4,4],[12,5,2],[14,7,2],[16,9,4]]
	var pad := [[0,0,6],[6,2,6],[12,4,4],[16,2,4]]
	_render(b, PENTA, mel, 60, 0.26, "pluck")
	_render(b, PENTA, pad, 60, 0.11, "pad")
	_normalize(b, 0.5); return b

func _music_boss() -> PackedFloat32Array:
	# ~18s, căng thẳng: ngũ cung thứ, bass dồn, giai điệu gấp. bpm 128
	var sec := 60.0 / 128.0 * 64.0
	var b := _new(sec)
	var mel := [
		[0,4,1],[1,3,1],[2,4,1],[3,6,1],[4,4,2],[6,3,2],
		[8,2,1],[9,4,1],[10,3,1],[11,2,1],[12,4,2],[14,6,2],
		[16,4,1],[17,3,1],[18,4,1],[19,6,1],[20,7,2],[22,6,2],
		[24,4,2],[26,3,2],[28,2,2],[30,4,2],
		[32,4,1],[33,3,1],[34,4,1],[35,6,1],[36,4,2],[38,3,2],
		[40,6,1],[41,7,1],[42,6,1],[43,4,1],[44,3,2],[46,2,2],
		[48,4,2],[50,6,2],[52,7,2],[54,9,2],[56,7,2],[58,6,2],[60,4,2],[62,3,2],
	]
	var bass := []
	var bi := 0
	while bi < 64:
		bass.append([bi, 0, 1]); bass.append([bi + 1, 0, 1]); bi += 2
	_render(b, PENTA_MIN, mel, 128, 0.30, "pluck")
	for note in bass:
		_pluck(b, note[0] * (60.0/128.0), PENTA_MIN[0] * 0.5, 0.5 * (60.0/128.0), 0.22, 3.0)
	_normalize(b, 0.6); return b

# ════════ Cue incidental (one-shot) ════════
func _cue_breakthrough() -> PackedFloat32Array:
	# hợp âm ngũ cung dâng + lấp lánh — tiếng đột phá cảnh giới
	var b := _new(1.8)
	var arp := [0, 2, 4, 5, 7, 9]
	for k in arp.size():
		_pluck(b, k * 0.08, PENTA[arp[k]], 1.4, 0.3, 2.5)
	_pad(b, 0.2, PENTA[0], 1.5, 0.12); _pad(b, 0.2, PENTA[4], 1.5, 0.10); _pad(b, 0.2, PENTA[7], 1.5, 0.10)
	_normalize(b, 0.6); return b

func _cue_victory() -> PackedFloat32Array:
	# khúc khải hoàn ngắn
	var b := _new(3.0)
	var seq := [[0,4,1],[1,5,1],[2,7,2],[4,5,1],[5,7,1],[6,9,3]]
	_render(b, PENTA, seq, 120, 0.34, "pluck")
	_pad(b, 0.0, PENTA[0], 3.0, 0.1); _pad(b, 2.0, PENTA[4], 1.0, 0.12)
	_normalize(b, 0.6); return b

func _cue_boss_intro() -> PackedFloat32Array:
	# tiếng trầm u ám dâng lên — boss xuất hiện
	var b := _new(2.6)
	_sine(b, 60, 110, 0.5)
	_pluck(b, 0.0, PENTA_MIN[0] * 0.5, 2.5, 0.3, 1.2)
	_pluck(b, 1.3, PENTA_MIN[2] * 0.5, 1.3, 0.3, 1.5)
	_noise(b, 0.08, 0.3); _env(b, 0.2, 0.8)
	_normalize(b, 0.6); return b

func _cue_discovery() -> PackedFloat32Array:
	# 3 nốt lấp lánh — phát hiện / mở khoá
	var b := _new(1.2)
	_pluck(b, 0.0, PENTA[4], 0.6, 0.4, 5.0); _pluck(b, 0.15, PENTA[7], 0.6, 0.4, 5.0); _pluck(b, 0.3, PENTA[9], 0.8, 0.4, 4.0)
	_normalize(b, 0.55); return b

func _cue_gameover() -> PackedFloat32Array:
	# khúc buồn đi xuống
	var b := _new(3.0)
	var seq := [[0,7,2],[2,5,2],[4,4,2],[6,2,4]]
	_render(b, PENTA_MIN, seq, 80, 0.3, "pluck")
	_pad(b, 0.0, PENTA_MIN[0], 3.0, 0.12)
	_normalize(b, 0.55); return b

# ════════ Lưu WAV ════════
func _save(name: String, buf: PackedFloat32Array) -> void:
	_write(name, buf, false)
func _save_loop(name: String, buf: PackedFloat32Array) -> void:
	_write(name, buf, true)

func _write(name: String, buf: PackedFloat32Array, loop: bool) -> void:
	var bytes := PackedByteArray(); bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE; wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD; wav.loop_begin = 0; wav.loop_end = buf.size()
	var err := wav.save_to_wav(OUT + name + ".wav")
	print("[gen_audio] %s  %.2fs%s (err %d)" % [name, float(buf.size()) / RATE, (" loop" if loop else ""), err])
