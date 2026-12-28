class_name Yaratici
extends Ekran
## Karakter yaratma ve (eşikteki aynada) yeniden giydirme.

var yuva_no := 1
var ayna := false            # yalnız görünüş ve isim
var tasi := false            # eski sürüm kaydı: ilerlemeyi koru
var g := {}
var koken_ := "tas"
var _isim: LineEdit
var _on: TextureRect
var _doku := AtlasTexture.new()
var _t := 0.0
var _deger := {}
var _koken_d := {}
var _koken_y: Label
var _kilit: Label             # kilitli seçeneğin nasıl açıldığı
var _tamam: Button

func kur(y: int, ayna_: bool, tasi_ := false) -> Yaratici:
	yuva_no = y
	ayna = ayna_
	tasi = tasi_
	kapanir = ayna
	return self

func kur_ekran() -> void:
	g = Oyun.gorunus.duplicate() if ayna else Gorunus.rastgele()
	koken_ = Oyun.koken if ayna else "tas"
	if not ayna: get_child(0).color = Color("100b16")
	baslik(Dil.c("MIRROR") if ayna else Dil.c("WHO WERE YOU?"), Dil.c("Nothingness does not remember you. Remember yourself."))
	# önizleme
	var o := Kit.kutu(true, 14)
	_on = TextureRect.new()
	_on.texture = _doku
	_on.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_on.custom_minimum_size = Vector2(336, 392)
	_on.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_on.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	o.add_child(_on)
	_isim = LineEdit.new()
	_isim.placeholder_text = Dil.c("Your name")
	_isim.max_length = 16
	_isim.text = Oyun.isim if ayna else ""
	_isim.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_isim.add_theme_font_override("font", Kit.YAZI)
	_isim.add_theme_font_size_override("font_size", 36)
	_isim.add_theme_color_override("font_color", Kit.KEMIK)
	_isim.add_theme_stylebox_override("normal", Kit.stil(Color("1c1722"), Color("4a2a1c")))
	_isim.add_theme_stylebox_override("focus", Kit.stil(Color(0, 0, 0, 0), Kit.ALTIN))
	o.add_child(_isim)
	var m := Kit.mobil
	koy(Kit.cerceve(o), Vector2(14, 126) if m else Vector2(60, 150))
	# parçalar
	var p := Kit.kutu(true, 8)
	for x in Gorunus.PARCALAR:
		var s := Kit.kutu(false, 8)
		var l := Kit.etiket(Dil.c(x[1]), 30, Kit.SOLUK)
		l.custom_minimum_size.x = 100
		s.add_child(l)
		s.add_child(Kit.dugme("<", func(): degis(x[0], -1), 72 if m else 48))
		var d := Kit.etiket("", 30, Kit.KEMIK, true)
		d.custom_minimum_size.x = 190
		_deger[x[0]] = d
		s.add_child(d)
		s.add_child(Kit.dugme(">", func(): degis(x[0], 1), 72 if m else 48))
		p.add_child(s)
	p.add_child(Kit.dugme(Dil.c("Random"), func():
		g = Gorunus.rastgele()
		tazele(), 430))
	_kilit = Kit.etiket("", 23, Kit.SOLUK, true, 430)
	_kilit.custom_minimum_size.y = 60
	p.add_child(_kilit)
	koy(Kit.cerceve(p), Vector2(400, 126) if m else Vector2(460, 150))
	# köken
	if not ayna:
		var k := Kit.kutu(true, 8)
		k.add_child(Kit.etiket(Dil.c("ORIGIN"), 34, Kit.ALTIN))
		var kl: Container = k
		if m:
			kl = GridContainer.new()
			kl.columns = 2
			k.add_child(kl)
		for ad: String in Oyun.KOKEN:
			var b := Kit.dugme(Dil.c(Oyun.KOKEN[ad].ad), func(): koken_sec(ad), 240 if m else 400, true, 25 if m else 32)
			b.focus_entered.connect(func(): koken_sec(ad))
			_koken_d[ad] = b
			kl.add_child(b)
		_koken_y = Kit.etiket("", 26, Kit.KEMIK, false, 480 if m else 400)
		_koken_y.custom_minimum_size.y = 200
		k.add_child(_koken_y)
		koy(Kit.cerceve(k), Vector2(908, 126) if m else Vector2(950, 116))
	var alt := Kit.kutu(false, 14)
	var tamam := Kit.dugme(Dil.c("Save") if ayna else Dil.c("Awaken"), bitir, 250)
	_tamam = tamam
	alt.add_child(tamam)
	alt.add_child(Kit.dugme(Dil.c("Cancel"), geri, 190))
	koy(alt, Vector2(908, 36) if m else Vector2(460, 714))
	koken_sec(koken_)
	tazele()
	Kit.odakla(tamam)

func geri() -> void:
	if ayna: arayuz.kapat()
	else:
		Oyun.yuklu = false
		arayuz.ana.ana_menu()

func degis(parca: String, yon: int) -> void:
	g[parca] = posmod(g[parca] + yon, Gorunus.secenek_sayisi(parca))
	tazele()

func tazele() -> void:
	_doku.atlas = Gorunus.doku(g)
	var kilitli: Array = []
	for p: String in _deger:
		_deger[p].text = Gorunus.ad(p, g[p])
		if not Basarim.acik_mi(p, g[p]):
			_deger[p].add_theme_color_override("font_color", Color("6d6a7a"))
			var b := Basarim.bul(Basarim.kilit(p, g[p]))
			kilitli.append(Dil.c("Locked: %s") % Dil.c(b.alt))
		elif p == "bas": _deger[p].add_theme_color_override("font_color", Kit.KEMIK)
		else: _deger[p].add_theme_color_override("font_color", Color(Gorunus.RENK[p][g[p]][-1]))
	_kilit_goster(kilitli)

func _kilit_goster(l: Array) -> void:
	_kilit.text = l[0] if l else ""
	_tamam.disabled = not l.is_empty()

func koken_sec(ad: String) -> void:
	if ayna: return
	koken_ = ad
	var k: Dictionary = Oyun.KOKEN[ad]
	for b: String in _koken_d: _koken_d[b].add_theme_stylebox_override("normal", Kit.stil(Color("3a2a38") if b == ad else Color("221c2a"), Kit.ALTIN if b == ad else Color("4a2a1c")))
	var y: String = Dil.c(k.aciklama) + Dil.c("\n\nWeapon: ") + Dil.c(Esya.SILAH[k.silah].ad) + Dil.c("\nTalisman: ") + Dil.c(Esya.TILSIM[k.tilsim].ad) + (", " + Dil.c(Esya.TILSIM[k.etkin].ad) if k.has("etkin") else "")
	var st: Array = k.st.keys().map(func(s): return Esya.stat_yazi(s, k.st[s]).replace("+-", "-"))
	_koken_y.text = y + "\n" + ", ".join(st)

func bitir() -> void:
	var ad := _isim.text.strip_edges()
	if ad == "": ad = Dil.c("Nameless")
	if ayna:
		Oyun.isim = ad
		Oyun.gorunus = g
		arayuz.dunya.oyuncu.gorunus_guncelle()
		Oyun.kaydet()
		arayuz.kapat()
		return
	var eski := {ruh = Oyun.ruh, kalinti = Oyun.kalinti, dongu = Oyun.dongu, olum = Oyun.olum, en_derin = Oyun.en_derin, okunan = Oyun.okunan}
	Oyun.yeni_oyun(yuva_no, ad, koken_, g)
	if tasi:
		for k: String in eski: Oyun.set(k, eski[k])
	Oyun.kaydet()
	arayuz.ana.oyuna_gir(true)

func _process(d: float) -> void:
	if Kit.mobil:                                        # ekran klavyesi isim kutusunu örtmesin
		var kl := DisplayServer.virtual_keyboard_get_height() * 810.0 / maxf(1, get_window().size.y) if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0.0
		position.y = lerpf(position.y, minf(0, 810 - kl - 630) if kl > 0 else 0.0, minf(1, d * 14))
	_t += d
	var kos := fmod(_t, 5.0) > 2.6                       # kâh durur kâh koşar
	_doku.region = Rect2((4 + int(_t / 0.085) % 6 if kos else int(_t / 0.23) % 4) * 24, 0, 24, 28)
