extends Node
## Ses efektleri (havuz) ve yumuşak geçişli müzik.

var _onbellek := {}
var _havuz: Array[AudioStreamPlayer] = []
var _muzik: AudioStreamPlayer
var _calan := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14:
		var p := AudioStreamPlayer.new()
		p.bus = "Efekt"
		add_child(p)
		_havuz.append(p)
	_muzik = AudioStreamPlayer.new()
	_muzik.bus = "Muzik"
	add_child(_muzik)

func _al(ad: String) -> AudioStream:
	if not _onbellek.has(ad):
		var y := "res://assets/ses/%s.wav" % ad
		_onbellek[ad] = load(y if ResourceLoader.exists(y) else y.replace(".wav", ".ogg"))
	return _onbellek[ad]

func cal(ad: String, db := -6.0, sapma := 0.08) -> void:
	for p in _havuz:
		if not p.playing:
			p.stream = _al(ad)
			p.volume_db = db
			p.pitch_scale = randf_range(1.0 - sapma, 1.0 + sapma)
			p.play()
			return

func muzik(ad: String) -> void:
	if ad == _calan:
		return
	_calan = ad
	var t := create_tween()
	if _muzik.playing:
		t.tween_property(_muzik, "volume_db", -50.0, 0.7)
	t.tween_callback(func():
		_muzik.stop()
		if ad != "":
			var s: AudioStreamOggVorbis = _al(ad)
			s.loop = true
			_muzik.stream = s
			_muzik.volume_db = -11.0
			_muzik.play())
