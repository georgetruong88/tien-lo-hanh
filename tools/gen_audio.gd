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
	# SFX cơ quan (arc steampunk)
	_save("clank", _clank()); _save("steam_hiss", _steam_hiss()); _save("gear_break", _gear_break())
	# Voice blips
	_save("voice_narrator", _blip(175.0, 0.3)); _save("voice_hero", _blip(265.0, 0.0))
	_save("voice_heroine", _blip(330.0, 0.0)); _save("voice_master", _blip(150.0, 0.5))
	_save("voice_villain", _blip(115.0, 0.25))
	# Nhạc nền (loop) — hạ 22.05kHz (synth ngũ cung không có hài âm cao, nhẹ nửa dung lượng)
	_save_music("music_menu", _music_menu())
	_save_music("music_explore", _music_explore())
	_save_music("music_boss", _music_boss())
	_save_music("music_stone", _music_stone())
	_save_music("music_cloud", _music_cloud())
	_save_music("music_dark", _music_dark())
	_save_music("music_machine", _music_machine())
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

# ── Khối DSP nâng cao cho SFX "đầy" hơn ──

## Envelope percussion: attack tức thì, tắt dần exponential (tự nhiên hơn fade tuyến tính)
func _exp_env(buf: PackedFloat32Array, attack: float, decay_rate: float) -> void:
	var a := maxi(1, int(attack * RATE))
	for i in buf.size():
		var g := minf(float(i) / a, 1.0) * exp(-float(i) / RATE * decay_rate)
		buf[i] *= g

## Noise qua bandpass quét tần số (state-variable filter) — tiếng gió/lưỡi kiếm rạch không khí
func _bp_sweep(buf: PackedFloat32Array, fc0: float, fc1: float, q: float, amp: float) -> void:
	var lp := 0.0; var bp := 0.0
	var n := buf.size()
	for i in n:
		var fc := lerpf(fc0, fc1, float(i) / n)
		var f := 2.0 * sin(PI * fc / RATE)
		var x := randf_range(-1.0, 1.0)
		var hp := x - lp - q * bp
		bp += f * hp
		lp += f * bp
		buf[i] += bp * amp

## Thump kiểu trống: sine rơi tần số exponential — thân của va chạm/tiếp đất
func _thump(buf: PackedFloat32Array, f0: float, f1: float, amp: float, drop := 14.0) -> void:
	var ph := 0.0
	var n := buf.size()
	for i in n:
		var t := float(i) / RATE
		var f := f1 + (f0 - f1) * exp(-t * drop)
		ph += TAU * f / RATE
		buf[i] += sin(ph) * amp

## Transient click 2-4ms mở đầu — cho đòn đánh "cắn" vào tai
func _click(buf: PackedFloat32Array, dur: float, amp: float) -> void:
	var n := mini(buf.size(), int(dur * RATE))
	for i in n:
		buf[i] += randf_range(-1.0, 1.0) * amp * (1.0 - float(i) / n)

func _normalize(buf: PackedFloat32Array, target := 0.6) -> void:
	var peak := 0.0001
	for v in buf: peak = maxf(peak, absf(v))
	var g := target / peak
	for i in buf.size(): buf[i] *= g

# ════════ SFX ════════
## Nhiệm vụ mỗi tiếng: jump=bật hơi, land=khối lượng chạm đất, slash=lưỡi kiếm rạch gió,
## qi_blast=năng lượng phóng đi, hit=đòn cắn vào địch, hurt=MÌNH bị thương (đáng lo hơn hit),
## footstep=nhịp bước nhẹ, pickup=linh khí (gảy đàn — giữ nguyên).
func _jump() -> PackedFloat32Array:
	# phụt hơi + đà bật lên — ít "beep", nhiều gió
	var b := _new(0.18)
	_bp_sweep(b, 500, 1600, 0.9, 0.55)
	_sine(b, 250, 430, 0.18)
	_exp_env(b, 0.004, 22.0)
	_normalize(b, 0.55); return b
func _land() -> PackedFloat32Array:
	# thump trầm + bụi — nghe ra KHỐI LƯỢNG
	var b := _new(0.22)
	_thump(b, 160, 52, 0.8, 18.0)
	_bp_sweep(b, 900, 250, 0.7, 0.22)
	_click(b, 0.003, 0.5)
	_exp_env(b, 0.002, 20.0)
	_normalize(b, 0.62); return b
func _slash() -> PackedFloat32Array:
	# whoosh bandpass quét xuống + ánh thép mảnh — khớp 0.09s contact của đòn chém
	var b := _new(0.17)
	_bp_sweep(b, 2600, 480, 1.1, 0.85)
	_sine(b, 1900, 1750, 0.07)
	_exp_env(b, 0.006, 24.0)
	_normalize(b, 0.58); return b
func _qiblast() -> PackedFloat32Array:
	# năng lượng tụ rồi phóng: shimmer 2 sine lệch tần + gió dâng-hạ
	var b := _new(0.34)
	_sine(b, 660, 170, 0.4)
	_sine(b, 664, 172, 0.28)
	_bp_sweep(b, 700, 2300, 1.0, 0.3)
	_exp_env(b, 0.01, 11.0)
	_normalize(b, 0.58); return b
func _hit() -> PackedFloat32Array:
	# click transient + thump + crack giữa — đòn "cắn"
	var b := _new(0.14)
	_click(b, 0.0035, 0.9)
	_thump(b, 210, 70, 0.7, 20.0)
	_bp_sweep(b, 1100, 700, 0.8, 0.35)
	_exp_env(b, 0.001, 26.0)
	_normalize(b, 0.65); return b
func _hurt() -> PackedFloat32Array:
	# MÌNH trúng đòn — tối + nghịch âm (quãng b2) cho cảm giác nguy, dài hơn hit
	var b := _new(0.28)
	_thump(b, 260, 95, 0.55, 12.0)
	_sine(b, 285, 130, 0.3)
	_sine(b, 302, 138, 0.22)   # lệch ~nửa cung → gắt, báo động
	_bp_sweep(b, 800, 300, 0.8, 0.25)
	_exp_env(b, 0.003, 13.0)
	_normalize(b, 0.6); return b
func _pickup() -> PackedFloat32Array:
	var b := _new(0.3); _pluck(b, 0.0, 880, 0.18, 0.5, 6.0); _pluck(b, 0.08, 1320, 0.2, 0.5, 6.0)
	_normalize(b, 0.58); return b   # 2 nốt chồng nhau từng vượt 1.0 → clip
func _footstep() -> PackedFloat32Array:
	# tap ngắn qua bandpass thấp — mềm, không lặp gắt (pitch đã random ±5% lúc phát)
	var b := _new(0.07)
	_bp_sweep(b, 420, 240, 0.8, 0.6)
	_thump(b, 110, 70, 0.25, 25.0)
	_exp_env(b, 0.001, 38.0)
	_normalize(b, 0.5); return b

# ── SFX cơ quan (arc steampunk) ──
func _clank() -> PackedFloat32Array:
	# trúng máy: kim loại — bộ hoạ âm KHÔNG điều hoà (420/637/1180Hz) decay nhanh + click + thump
	var b := _new(0.17)
	_click(b, 0.003, 0.8)
	_thump(b, 190, 85, 0.5, 22.0)
	var n := b.size()
	for pt in [[420.0, 0.34], [637.0, 0.26], [1180.0, 0.18], [1831.0, 0.09]]:
		var ph := 0.0
		for i in n:
			var t := float(i) / RATE
			ph += TAU * pt[0] / RATE
			b[i] += sin(ph) * pt[1] * exp(-t * 17.0)
	_exp_env(b, 0.001, 15.0)
	_normalize(b, 0.62); return b

func _steam_hiss() -> PackedFloat32Array:
	# xì hơi: noise bandpass quét xuống, attack mềm — telegraph ống xả (pitch chỉnh lúc phát)
	var b := _new(0.55)
	_bp_sweep(b, 3400, 1700, 0.6, 0.8)
	_bp_sweep(b, 900, 600, 0.5, 0.2)
	_env(b, 0.06, 0.3)
	_normalize(b, 0.5); return b

func _gear_break() -> PackedFloat32Array:
	# máy chết: clank to + chuỗi lạch cạch thưa dần (bánh răng văng nảy) + thump trầm
	var b := _new(0.6)
	_click(b, 0.004, 0.9)
	_thump(b, 150, 55, 0.7, 14.0)
	var n := b.size()
	for pt in [[310.0, 0.3], [472.0, 0.26], [883.0, 0.2]]:
		var ph := 0.0
		for i in n:
			var t := float(i) / RATE
			ph += TAU * pt[0] / RATE
			b[i] += sin(ph) * pt[1] * exp(-t * 9.0)
	# lạch cạch nảy: click nhỏ tại nhịp giãn dần, cao độ tụt dần
	var at := 0.12
	var gap := 0.07
	var k := 0
	while at < 0.55:
		var s0 := int(at * RATE)
		var cn := int(0.012 * RATE)
		var f := 640.0 * pow(0.82, k)
		var ph2 := 0.0
		for i in cn:
			if s0 + i >= n: break
			ph2 += TAU * f / RATE
			b[s0 + i] += (sin(ph2) * 0.7 + randf_range(-0.3, 0.3)) * 0.35 * (1.0 - float(i) / cn)
		at += gap; gap *= 1.35; k += 1
	_bp_sweep(b, 2600, 500, 0.8, 0.12)
	_env(b, 0.001, 0.2)
	_normalize(b, 0.62); return b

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

func _music_stone() -> PackedFloat32Array:
	# Vùng núi đá (Thạch Kiều/Cổ Tự/Hàn Phong/Thiên Thê): trầm hùng, bass hành quân. bpm 84
	var sec := 60.0 / 84.0 * 48.0
	var b := _new(sec)
	var mel := [
		[0,2,2],[2,4,1],[3,5,1],[4,7,2],[6,4,2],
		[8,5,1],[9,7,1],[10,8,2],[12,7,2],[14,5,2],
		[16,4,2],[18,2,2],[20,4,1],[21,5,1],[22,7,2],
		[24,8,2],[26,7,1],[27,5,1],[28,4,2],[30,2,2],
		[32,2,2],[34,4,2],[36,5,2],[38,7,2],
		[40,8,1],[41,9,1],[42,8,2],[44,5,2],[46,4,2],
	]
	var pad := [[0,0,8],[8,2,8],[16,0,8],[24,3,8],[32,2,8],[40,0,8]]
	_render(b, PENTA, mel, 84, 0.3, "pluck")
	_render(b, PENTA, pad, 84, 0.09, "pad")
	var spb := 60.0 / 84.0
	var bi := 0
	while bi < 48:
		_pluck(b, bi * spb, PENTA[0] * 0.5, spb * 2.0, 0.2, 2.5)
		_pluck(b, (bi + 3) * spb, PENTA[3] * 0.5, spb, 0.14, 3.0)
		bi += 4
	_normalize(b, 0.55); return b

func _music_cloud() -> PackedFloat32Array:
	# Vân Hải: thoáng đãng, nốt cao thưa, pad dài như gió. bpm 56
	var sec := 60.0 / 56.0 * 24.0
	var b := _new(sec)
	var mel := [
		[0,9,3],[4,7,2],[6,8,2],[8,10,4],
		[12,8,3],[16,7,2],[18,9,2],[20,8,4],
	]
	var pad := [[0,4,8],[8,5,8],[16,4,8]]
	_render(b, PENTA, mel, 56, 0.24, "pluck")
	_render(b, PENTA, pad, 56, 0.12, "pad")
	_pad(b, 0.0, PENTA[0], sec, 0.07)
	_normalize(b, 0.5); return b

func _music_dark() -> PackedFloat32Array:
	# Ma Khí Sâm Lâm: ngũ cung thứ chậm, drone trầm rền cả bài. bpm 66
	var sec := 60.0 / 66.0 * 32.0
	var b := _new(sec)
	var mel := [
		[0,4,3],[4,3,2],[6,2,2],[8,4,3],[12,6,4],
		[16,4,3],[20,3,2],[22,2,2],[24,1,4],[28,2,4],
	]
	_render(b, PENTA_MIN, mel, 66, 0.26, "pluck")
	_pad(b, 0.0, PENTA_MIN[0] * 0.5, sec, 0.14)          # drone rền
	_pad(b, 0.0, PENTA_MIN[0] * 0.5 * 1.01, sec, 0.08)   # lệch tần — rung tối
	var spb := 60.0 / 66.0
	for k in 8:
		_pluck(b, k * 4.0 * spb, PENTA_MIN[0] * 0.5, spb * 3.0, 0.16, 1.8)
	_normalize(b, 0.55); return b

func _music_machine() -> PackedFloat32Array:
	# Cơ Quan Môn (L7-8): NHỊP MÁY làm bộ gõ — tick-tock kim loại + chuff hơi nước,
	# giai điệu ngũ cung thứ thưa phía trên (cổ tranh vẫn chủ đạo), drone trầm lệch tần. bpm 92
	var sec := 60.0 / 92.0 * 48.0
	var b := _new(sec)
	var spb := 60.0 / 92.0
	var bi := 0
	while bi < 48:
		_metal_tick(b, bi * spb, 980.0, 0.10)
		_metal_tick(b, (bi + 1) * spb, 740.0, 0.07)
		_metal_tick(b, (bi + 2) * spb, 980.0, 0.10)
		_metal_tick(b, (bi + 3) * spb, 560.0, 0.13)
		_chuff(b, (bi + 1) * spb, 0.09)
		_chuff(b, (bi + 3) * spb, 0.12)
		bi += 4
	var mel := [
		[0, 4, 2], [3, 3, 1], [4, 2, 2], [8, 4, 2], [11, 6, 1], [12, 4, 3],
		[16, 2, 2], [19, 1, 1], [20, 2, 2], [24, 4, 2], [27, 6, 1], [28, 7, 3],
		[32, 6, 2], [35, 4, 1], [36, 3, 2], [40, 2, 2], [43, 1, 1], [44, 0, 3],
	]
	_render(b, PENTA_MIN, mel, 92, 0.26, "pluck")
	_pad(b, 0.0, PENTA_MIN[0] * 0.5, sec, 0.11)
	_pad(b, 0.0, PENTA_MIN[0] * 0.5 * 1.004, sec, 0.06)   # lệch tần — rung tối công nghiệp
	_normalize(b, 0.55); return b

## Gõ kim loại ngắn: 3 hoạ âm KHÔNG điều hoà decay siêu nhanh — tick của đồng hồ máy
func _metal_tick(buf: PackedFloat32Array, start: float, f: float, amp: float) -> void:
	var s0 := int(start * RATE)
	var n := int(0.07 * RATE)
	for partial in [[1.0, 1.0], [1.51, 0.6], [2.76, 0.35]]:
		var ph := 0.0
		for i in n:
			if s0 + i >= buf.size():
				break
			var t := float(i) / RATE
			ph += TAU * f * partial[0] / RATE
			buf[s0 + i] += sin(ph) * amp * partial[1] * exp(-t * 55.0)

## Chuff hơi nước ngắn: noise bandpass thấp decay nhanh — nhịp thở của máy
func _chuff(buf: PackedFloat32Array, start: float, amp: float) -> void:
	var s0 := int(start * RATE)
	var n := int(0.12 * RATE)
	var lp := 0.0
	var bp := 0.0
	for i in n:
		if s0 + i >= buf.size():
			break
		var f := 2.0 * sin(PI * lerpf(900.0, 500.0, float(i) / n) / RATE)
		var x := randf_range(-1.0, 1.0)
		var hp := x - lp - 0.8 * bp
		bp += f * hp
		lp += f * bp
		buf[s0 + i] += bp * amp * exp(-float(i) / RATE * 30.0)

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

## Nhạc nền: decimate 2:1 xuống 22.05kHz kèm lọc trung bình chống alias
func _save_music(name: String, buf: PackedFloat32Array) -> void:
	var half := PackedFloat32Array()
	half.resize(buf.size() / 2)
	for i in half.size():
		half[i] = (buf[i * 2] + buf[mini(i * 2 + 1, buf.size() - 1)]) * 0.5
	_write(name, half, true, RATE / 2)

func _write(name: String, buf: PackedFloat32Array, loop: bool, rate := RATE) -> void:
	var bytes := PackedByteArray(); bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate; wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD; wav.loop_begin = 0; wav.loop_end = buf.size()
	var err := wav.save_to_wav(OUT + name + ".wav")
	var peak := 0.0; var sq := 0.0
	for v in buf: peak = maxf(peak, absf(v)); sq += v * v
	var rms := sqrt(sq / maxf(1.0, buf.size()))
	print("[gen_audio] %s  %.2fs @%dHz%s  peak %.2f  rms %.3f (err %d)"
		% [name, float(buf.size()) / rate, rate, (" loop" if loop else ""), peak, rms, err])
