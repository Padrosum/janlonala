class_name Ayarlar
extends Ekran

var _geri: Callable

func kur(geri_: Callable) -> Ayarlar:
	_geri = geri_
	return self

func geri() -> void: _geri.call()

func kur_ekran() -> void:
	baslik("SETTINGS")
	var v := Kit.kutu(true, 16)
	for a in [["Music", "muzik"], ["Effects", "efekt"], ["Screen shake", "sarsinti"]] + ([["Button size", "dugme"]] if Kit.mobil else []):
		var s := Kit.kutu(false, 14)
		var l := Kit.etiket(a[0], 32)
		l.custom_minimum_size.x = 300
		s.add_child(l)
		var y := Kit.etiket("", 32, Kit.ALTIN, true)
		y.custom_minimum_size.x = 110
		var yaz := func(): y.text = "%d%%" % roundi(Oyun.ayar[a[1]] * 100)
		var deg := func(f: float):
			Oyun.ayar[a[1]] = clampf(snappedf(Oyun.ayar[a[1]] + f, 0.1), 0.7 if a[1] == "dugme" else 0.0, 1.3 if a[1] == "dugme" else 1.0)
			Oyun.ayar_kaydet()
			yaz.call()
		s.add_child(Kit.dugme("-", func(): deg.call(-0.1), 72 if Kit.mobil else 60))
		s.add_child(y)
		s.add_child(Kit.dugme("+", func(): deg.call(0.1), 72 if Kit.mobil else 60))
		yaz.call()
		v.add_child(s)
	v.add_child(_ac_kapa("Vibration", "titresim") if Kit.mobil else _ac_kapa("Fullscreen", "tamekran"))
	var g := Kit.dugme("Back", geri, 580)
	v.add_child(g)
	koy(Kit.cerceve(v), Vector2(400, 140 if Kit.mobil else 210))
	Kit.odakla(g)

func _ac_kapa(ad: String, anahtar: String) -> Button:
	var b := Kit.dugme("", func(): pass, 580)
	var yaz := func(): b.text = ad + ": " + ("on" if Oyun.ayar[anahtar] else "off")
	b.pressed.connect(func():
		Oyun.ayar[anahtar] = not Oyun.ayar[anahtar]
		Oyun.ayar_kaydet()
		yaz.call())
	yaz.call()
	return b
