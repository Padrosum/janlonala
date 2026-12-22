class_name Ayarlar
extends Ekran

var _geri: Callable

func kur(geri_: Callable) -> Ayarlar:
	_geri = geri_
	return self

func geri() -> void: _geri.call()

func kur_ekran() -> void:
	baslik("AYARLAR")
	var v := Kit.kutu(true, 16)
	for a in [["Müzik", "muzik"], ["Efektler", "efekt"], ["Ekran sarsıntısı", "sarsinti"]]:
		var s := Kit.kutu(false, 14)
		var l := Kit.etiket(a[0], 32)
		l.custom_minimum_size.x = 300
		s.add_child(l)
		var y := Kit.etiket("", 32, Kit.ALTIN, true)
		y.custom_minimum_size.x = 110
		var yaz := func(): y.text = "%%%d" % roundi(Oyun.ayar[a[1]] * 100)
		var deg := func(f: float):
			Oyun.ayar[a[1]] = clampf(snappedf(Oyun.ayar[a[1]] + f, 0.1), 0, 1)
			Oyun.ayar_kaydet()
			yaz.call()
		s.add_child(Kit.dugme("-", func(): deg.call(-0.1), 60))
		s.add_child(y)
		s.add_child(Kit.dugme("+", func(): deg.call(0.1), 60))
		yaz.call()
		v.add_child(s)
	v.add_child(_tam_ekran_dugmesi())
	var g := Kit.dugme("Geri", geri, 580)
	v.add_child(g)
	koy(Kit.cerceve(v), Vector2(400, 210))
	Kit.odakla(g)

func _tam_ekran_dugmesi() -> Button:
	var b := Kit.dugme("", func(): pass, 580)
	var yaz := func(): b.text = "Tam ekran: " + ("açık" if Oyun.ayar.tamekran else "kapalı")
	b.pressed.connect(func():
		Oyun.ayar.tamekran = not Oyun.ayar.tamekran
		Oyun.ayar_kaydet()
		yaz.call())
	yaz.call()
	return b
