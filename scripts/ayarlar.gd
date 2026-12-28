class_name Ayarlar
extends Ekran

var _geri: Callable

func kur(geri_: Callable) -> Ayarlar:
	_geri = geri_
	return self

func geri() -> void: _geri.call()

func kur_ekran() -> void:
	baslik(Dil.c("SETTINGS"))
	var v := Kit.kutu(true, 16)
	for a in [[Dil.c("Music"), "muzik"], [Dil.c("Effects"), "efekt"], [Dil.c("Screen shake"), "sarsinti"]]:
		var s := Kit.kutu(false, 14)
		var l := Kit.etiket(a[0], 32)
		l.custom_minimum_size.x = 300
		s.add_child(l)
		var y := Kit.etiket("", 32, Kit.ALTIN, true)
		y.custom_minimum_size.x = 110
		var yaz := func(): y.text = Dil.c("%d%%") % roundi(Oyun.ayar[a[1]] * 100)
		var deg := func(f: float):
			Oyun.ayar[a[1]] = clampf(snappedf(Oyun.ayar[a[1]] + f, 0.1), 0.0, 1.0)
			Oyun.ayar_kaydet()
			yaz.call()
		s.add_child(Kit.dugme("-", func(): deg.call(-0.1), 72 if Kit.mobil else 60))
		s.add_child(y)
		s.add_child(Kit.dugme("+", func(): deg.call(0.1), 72 if Kit.mobil else 60))
		yaz.call()
		v.add_child(s)
	var iki := Kit.kutu(false, 14)
	if not OS.has_feature("web") or Kit.mobil:
		iki.add_child(_ac_kapa(Dil.c("Vibration"), "titresim") if Kit.mobil else _ac_kapa(Dil.c("Fullscreen"), "tamekran"))
	iki.add_child(Kit.dugme(Dil.c("Language: English"), func():
		Oyun.ayar.dil = "en" if Dil.turkce else "tr"
		Oyun.ayar_kaydet()
		arayuz.ekran_ac(Ayarlar.new().kur(_geri)), 283))
	v.add_child(iki)
	v.add_child(_ac_kapa(Dil.c("Shadows and glow"), "isik", 580))
	if Kit.mobil: v.add_child(Kit.dugme(Dil.c("Touch controls"), func(): arayuz.ekran_ac(DugmeDuzeni.new().kur(func(): arayuz.ekran_ac(Ayarlar.new().kur(_geri)))), 580))
	v.add_child(Kit.etiket(Dil.c("Icons by Lorc and Guard13007, game-icons.net, CC BY 3.0 (modified)\nTouch stick by Marco Fazio, MIT. Font: Jersey 10, OFL. Made with Godot Engine, MIT"), 20, Kit.SOLUK, true))
	var g := Kit.dugme(Dil.c("Back"), geri, 580)
	v.add_child(g)
	koy(Kit.cerceve(v), Vector2(400, 100 if Kit.mobil else 175))
	Kit.odakla(g)

func _ac_kapa(ad: String, anahtar: String, en := 283) -> Button:
	var b := Kit.dugme("", func(): pass, en)
	var yaz := func(): b.text = ad + ": " + (Dil.c("on") if Oyun.ayar[anahtar] else Dil.c("off"))
	b.pressed.connect(func():
		Oyun.ayar[anahtar] = not Oyun.ayar[anahtar]
		if anahtar == "isik": Oyun.ayar.isik_secildi = true          # oyun artık kendiliğinden değiştirmez
		Oyun.ayar_kaydet()
		yaz.call())
	yaz.call()
	return b
