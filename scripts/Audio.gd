extends Node
## Audio — autoload. SFX (pool), voice blips, nhạc nền nhiều track (crossfade), cue incidental.
## Audio.sfx("slash") • Audio.voice("voice_master") • Audio.play_music("explore"/"boss"/"menu") • Audio.cue("cue_victory")

const SFX_NAMES := ["jump", "land", "slash", "qi_blast", "hit", "hurt", "pickup", "footstep",
	"clank", "steam_hiss", "gear_break",
	"voice_narrator", "voice_hero", "voice_heroine", "voice_master", "voice_villain",
	"breakthrough", "cue_victory", "cue_boss_intro", "cue_discovery", "cue_gameover"]
const MUSIC := ["menu", "explore", "boss", "stone", "cloud", "dark", "machine"]
const VOL := {
	"jump": -8.0, "land": -8.0, "slash": -7.0, "qi_blast": -6.0, "hit": -6.0,
	"hurt": -5.0, "pickup": -8.0, "footstep": -16.0,
	"clank": -7.0, "steam_hiss": -12.0, "gear_break": -5.0,
	"voice_narrator": -12.0, "voice_hero": -13.0, "voice_heroine": -13.0,
	"voice_master": -12.0, "voice_villain": -11.0,
	"breakthrough": -3.0, "cue_victory": -3.0, "cue_boss_intro": -2.0,
	"cue_discovery": -6.0, "cue_gameover": -3.0,
}
const MUSIC_VOL := -15.0

var _sfx := {}
var _players: Array[AudioStreamPlayer] = []
var _tracks := {}
var _mus_a: AudioStreamPlayer
var _mus_b: AudioStreamPlayer
var _cur := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # vẫn phát SFX/UI khi game tạm dừng (mở Đạo Pháp)
	for n in SFX_NAMES:
		var s = load("res://assets/audio/%s.wav" % n)
		if s:
			_sfx[n] = s
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	for m in MUSIC:
		var s = load("res://assets/audio/music_%s.wav" % m)
		if s:
			_tracks[m] = s
	_mus_a = AudioStreamPlayer.new(); add_child(_mus_a)
	_mus_b = AudioStreamPlayer.new(); add_child(_mus_b)

func sfx(name: String, pitch := 1.0) -> void:
	if not _sfx.has(name):
		return
	var p := _free_player()
	p.stream = _sfx[name]
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.volume_db = VOL.get(name, -8.0)
	p.play()

func voice(name: String, pitch := 1.0) -> void:
	sfx(name, pitch)

func cue(name: String) -> void:
	sfx(name, 1.0)

func _free_player() -> AudioStreamPlayer:
	for p in _players:
		if not p.playing:
			return p
	return _players[0]

## Phát nhạc nền theo track, crossfade mượt
func play_music(track := "explore") -> void:
	if _cur == track:
		return
	if not _tracks.has(track):
		return
	_cur = track
	var from := _mus_a if _mus_a.playing else _mus_b
	var to := _mus_b if _mus_a.playing else _mus_a
	to.stream = _tracks[track]
	to.volume_db = -40.0
	to.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(to, "volume_db", MUSIC_VOL, 1.2)
	if from.playing:
		tw.tween_property(from, "volume_db", -40.0, 1.2)
		tw.chain().tween_callback(from.stop)

func stop_music() -> void:
	_cur = ""
	_mus_a.stop(); _mus_b.stop()

# tương thích gọi cũ
func play_music_default() -> void:
	play_music("explore")
