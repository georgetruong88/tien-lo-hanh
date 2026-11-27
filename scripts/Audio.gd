extends Node
## Audio — autoload. Phát SFX (pool player) + nhạc nền loop.
## Audio.sfx("slash"), Audio.play_music().

const NAMES := ["jump", "land", "slash", "qi_blast", "hit", "hurt", "pickup", "breakthrough", "footstep"]
const VOL := {        # chỉnh âm lượng từng tiếng (dB)
	"jump": -8.0, "land": -8.0, "slash": -7.0, "qi_blast": -6.0, "hit": -6.0,
	"hurt": -5.0, "pickup": -8.0, "breakthrough": -3.0, "footstep": -16.0,
}

var _sfx := {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer

func _ready() -> void:
	for n in NAMES:
		var s = load("res://assets/audio/%s.wav" % n)
		if s:
			_sfx[n] = s
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://assets/audio/music_loop.wav")
	_music.volume_db = -16.0
	add_child(_music)

func sfx(name: String, pitch := 1.0) -> void:
	if not _sfx.has(name):
		return
	var p := _free_player()
	p.stream = _sfx[name]
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.volume_db = VOL.get(name, -8.0)
	p.play()

func _free_player() -> AudioStreamPlayer:
	for p in _players:
		if not p.playing:
			return p
	return _players[0]

func play_music() -> void:
	if _music and not _music.playing:
		_music.play()

func stop_music() -> void:
	if _music:
		_music.stop()
