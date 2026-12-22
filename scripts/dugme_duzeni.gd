class_name DugmeDuzeni
extends Ekran
## Dokunmatik düğmeleri parmakla taşı; boy, saydamlık ve sol el seçimi.

var _geri: Callable
var _cizim: Control
var _tutulan := {}              # parmak -> [ad, tutma payı, eski yer]
var _bilgi: Label

func kur(geri_: Callable) -> DugmeDuzeni:
	_geri = geri_
	return self

func geri() -> void:
	Oyun.ayar_kaydet()
	_geri.call()

func kur_ekran() -> void:
	baslik(Dil.c("TOUCH CONTROLS"))
	_cizim = Control.new()
	_cizim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cizim.draw.connect(_ciz)
	add_child(_cizim)
	var v := Kit.kutu(true, 12)
	_bilgi = Kit.etiket("", 26, Kit.SOLUK, true)
	v.add_child(_bilgi)
	for a in [[Dil.c("Size"), "dugme", 0.7, 1.3], [Dil.c("Opacity"), "saydam", 0.4, 1.0]]:
		var s := Kit.kutu(false, 12)
		var l := Kit.etiket(a[0], 32)
		l.custom_minimum_size.x = 180
		s.add_child(l)
		var y := Kit.etiket("", 32, Kit.ALTIN, true)
		y.custom_minimum_size.x = 110
		var yaz := func(): y.text = Dil.c("%d%%") % roundi(Oyun.ayar[a[1]] * 100)
		var deg := func(f: float):
			Oyun.ayar[a[1]] = clampf(snappedf(Oyun.ayar[a[1]] + f, 0.1), a[2], a[3])
			_sigdir()
			yaz.call()
		s.add_child(Kit.dugme("-", func(): deg.call(-0.1), 84))
		s.add_child(y)
		s.add_child(Kit.dugme("+", func(): deg.call(0.1), 84))
		yaz.call()
		v.add_child(s)
	var alt := Kit.kutu(false, 12)
	var el := Kit.dugme("", func(): pass, 235, true, 28)
	var el_yaz := func(): el.text = Dil.c("Buttons: ") + (Dil.c("left") if Oyun.ayar.solak else Dil.c("right"))
	el.pressed.connect(func():
		Oyun.ayar.solak = not Oyun.ayar.solak
		el_yaz.call())
	el_yaz.call()
	alt.add_child(el)
	alt.add_child(Kit.dugme(Dil.c("Reset"), func():
		Oyun.ayar.merge({dugme = 1.0, saydam = 1.0, solak = false, yer = {}}, true)
		arayuz.ekran_ac(DugmeDuzeni.new().kur(_geri)), 235, true, 28))
	v.add_child(alt)
	var g := Kit.dugme(Dil.c("Done"), geri, 482)
	v.add_child(g)
	koy(Kit.cerceve(v), Vector2(455, 120))
	_soyle()
	Kit.odakla(g)

func _soyle(s := Dil.c("Drag the buttons where your thumb wants them"), renk := Kit.SOLUK) -> void:
	_bilgi.text = s
	_bilgi.add_theme_color_override("font_color", renk)

func _process(_d: float) -> void: _cizim.queue_redraw()

func _input(o: InputEvent) -> void:
	var dk: Dokunma = arayuz.dokunma
	if o is InputEventScreenTouch and o.pressed:
		var l := dk.dugmeler(true)
		for ad: String in l:
			if o.position.distance_to(l[ad][0]) < l[ad][1] and not _panelde(o.position):
				_tutulan[o.index] = [ad, l[ad][0] - o.position, Dokunma.yeri(ad)]
				_soyle()
				get_viewport().set_input_as_handled()
				return
	elif o is InputEventScreenDrag and _tutulan.has(o.index):
		var t: Array = _tutulan[o.index]
		_koy(t[0], o.position + t[1])
	elif o is InputEventScreenTouch and _tutulan.has(o.index):
		var t: Array = _tutulan[o.index]
		_tutulan.erase(o.index)
		if t[0] in _cakisan():
			Oyun.ayar.yer[t[0]] = [t[2].x, t[2].y]
			_soyle(Dil.c("No room there: it went back"), Kit.KIZIL)

func _panelde(p: Vector2) -> bool: return Rect2(find_children("*", "PanelContainer", true, false)[0].global_position, find_children("*", "PanelContainer", true, false)[0].size).has_point(p)

## Kendi yarısında ve ekranın içinde tut.
func _koy(ad: String, p: Vector2) -> void:
	var dk: Dokunma = arayuz.dokunma
	var r: float = Dokunma.YER[ad][2]
	var v := dk.koseye(p)
	var k: float = Oyun.ayar.dugme
	v.x = clampf(v.x, r, (arayuz.sag - arayuz.sol) * 0.5 / k - r)
	v.y = clampf(v.y, r, 610 / k - r)
	Oyun.ayar.yer[ad] = [v.x, v.y]

func _sigdir() -> void:              # boy büyüyünce taşan düğmeyi içeri al
	for ad: String in Oyun.ayar.yer.keys(): _koy(ad, arayuz.dokunma.koseden(Dokunma.yeri(ad)))

func _cakisan() -> Array:
	var l: Dictionary = arayuz.dokunma.dugmeler(true)
	var s := []
	for a: String in l:
		for b: String in l:
			if a != b and l[a][0].distance_to(l[b][0]) < l[a][1] + l[b][1] - 1: s.append(a)
	return s

func _ciz() -> void:
	var dk: Dokunma = arayuz.dokunma
	var l := dk.dugmeler(true)
	var c := _cakisan()
	var tut := _tutulan.values().map(func(t): return t[0])
	for ad: String in l: dk.ciz_dugme(_cizim, ad, l[ad][0] - Vector2(position.x, 0), l[ad][1], ad in tut, Kit.KIZIL if ad in c else Color.TRANSPARENT)
	var m := Vector2((arayuz.sag - 200 if Oyun.ayar.solak else arayuz.sol + 200) - position.x, 610)
	_cizim.draw_arc(m, Dokunma.CUBUK, 0, TAU, 48, Color(Kit.BRONZ, 0.5), 4)
	Dokunma._yazi(_cizim, m, Dil.c("MOVE"), 32, Color(Kit.KEMIK, 0.6))
