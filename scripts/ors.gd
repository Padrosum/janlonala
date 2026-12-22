class_name Ors
extends Ekran
## Semyaza'nın örsü: silah yükseltme ve tılsım birleştirme.

const SOZ := ["\"Zincirim ağır değil. Hatırladıklarım ağır.\"", "\"Büyüyü Azazel öğretti. Ben yalnızca bakmadım.\"", "\"Oğlum yukarıda, kulelerde. Onu gördüysen... söyleme.\"", "\"Demir unutmaz. Döversen başka bir şey hatırlar.\""]
var kip := 0
var a := -1
var b := -1
var _govde: Control
var _ust: Label

func kur_ekran() -> void:
	baslik("SEMYAZA'NIN ÖRSÜ", SOZ.pick_random())
	_ust = koy(Kit.etiket("", 30), Vector2(980, 50))
	var s := Kit.kutu(false, 12)
	s.add_child(Kit.dugme("Silah döv", func(): _kip(0), 260))
	s.add_child(Kit.dugme("Tılsım birleştir", func(): _kip(1), 260))
	s.add_child(Kit.dugme("Ayrıl", geri, 160))
	koy(s, Vector2(60, 136))
	_govde = Control.new()
	koy(_govde, Vector2(60, 216))
	_kip(0)

func _kip(k: int) -> void:
	kip = k
	a = -1
	b = -1
	tazele()

func geri() -> void:
	Oyun.kaydet()
	arayuz.kapat()

func _ekle(c: Control, p: Vector2) -> void:
	c.position = p
	_govde.add_child(c)

func tazele() -> void:
	_ust.text = servet()
	Kit.bosalt(_govde)
	if kip == 0: _dov()
	else: _birlestir()

func _dov() -> void:
	var hepsi: Array = (Oyun.silahlar + Oyun.canta).filter(func(e): return e != null and e.t == "silah")
	var g := GridContainer.new()
	g.columns = 6
	a = clampi(a, 0, hepsi.size() - 1)
	for i in hepsi.size():
		var y := Kit.yuva(hepsi[i], 96, func():
			a = i
			tazele(), func(_e): pass, i == a)
		g.add_child(y)
		if i == a: Kit.odakla(y)
	_ekle(Kit.cerceve(g, Vector2(660, 520)), Vector2.ZERO)
	var e: Dictionary = hepsi[a]
	var v := Kit.kutu(true, 10)
	v.add_child(Kit.etiket(Esya.ad(e), 40, Esya.renk(e), false, 560))
	v.add_child(Kit.etiket(Esya.aciklama(e), 25, Kit.KEMIK, false, 560))
	if e.sv < Esya.SV_MAX:
		var c := Esya.yukselt_bedeli(e)
		var y := e.duplicate()
		y.sv += 1
		v.add_child(Kit.etiket("Hasar %d -> %d" % [Esya.silah_hasari(e), Esya.silah_hasari(y)] + ("     +1 tılsım yuvası" if e.sv + 1 == 3 else ""), 28, Color("9fe07a")))
		v.add_child(Kit.dugme("Döv: +%d   (%d kül, %d ruh)" % [e.sv + 1, c.kul, c.ruh], func(): dov(e), 560, Oyun.kul >= c.kul and Oyun.ruh >= c.ruh))
	else: v.add_child(Kit.etiket("Bu demir artık her şeyi hatırlıyor.", 26, Kit.ALTIN))
	_ekle(Kit.cerceve(v, Vector2(620, 520)), Vector2(690, 0))

func dov(e: Dictionary) -> void:
	var c := Esya.yukselt_bedeli(e)
	if e.sv >= Esya.SV_MAX or Oyun.kul < c.kul or Oyun.ruh < c.ruh: return
	Oyun.kul -= c.kul
	Oyun.ruh -= c.ruh
	e.sv += 1
	if e.sv == 3: e.yuva.append(null)
	Ses.cal("kritik", -4)
	Oyun.hesapla()
	Oyun.kaydet()
	tazele()

func _birlestir() -> void:
	var g := GridContainer.new()
	g.columns = 6
	for i in Oyun.canta.size():
		var e: Dictionary = Oyun.canta[i]
		if e.t != "tilsim": continue
		var y := Kit.yuva(e, 96, func(): _sec(i), func(_e): pass, i == a or i == b)
		if a >= 0 and b < 0 and i != a and Esya.birlestir(Oyun.canta[a], e).is_empty(): y.modulate.a = 0.35
		g.add_child(y)
		if i == maxi(a, 0): Kit.odakla(y)
	if g.get_child_count() == 0: g.add_child(Kit.etiket("Çantanda tılsım yok. Kuşandıkların burada görünmez.", 26, Kit.SOLUK, false, 560))
	_ekle(Kit.cerceve(g, Vector2(660, 520)), Vector2.ZERO)
	var v := Kit.kutu(true, 8)
	if a < 0:
		v.add_child(Kit.etiket("İki aynı tılsım bir üst rütbeye çıkar. İki farklı tılsımdan bazıları bambaşka bir şeye dönüşür.", 26, Kit.KEMIK, false, 560))
		v.add_child(Kit.etiket("SEMYAZA'NIN BİLDİKLERİ", 26, Kit.ALTIN))
		for t: String in Esya.TARIF:
			var p := t.split("+")
			v.add_child(Kit.etiket("%s + %s = %s" % [Esya.TILSIM[p[0]].ad, Esya.TILSIM[p[1]].ad, Esya.TILSIM[Esya.TARIF[t]].ad], 23, Kit.SOLUK))
	else:
		v.add_child(Kit.etiket(Esya.ad(Oyun.canta[a]) + ("  +  " + Esya.ad(Oyun.canta[b]) if b >= 0 else "  +  ?"), 30, Kit.KEMIK, false, 560))
		if b < 0: v.add_child(Kit.etiket(Esya.aciklama(Oyun.canta[a]) + "\n\nParlak kalan tılsımlar bununla birleşir.", 25, Kit.SOLUK, false, 560))
		else:
			var s := Esya.birlestir(Oyun.canta[a], Oyun.canta[b])
			if s.is_empty(): v.add_child(Kit.etiket("Bu ikisi birbirini tanımıyor.", 28, Kit.KIZIL))
			else:
				var c: int = 8 * s.rutbe + (10 if Oyun.canta[a].ad != Oyun.canta[b].ad else 0)
				v.add_child(Kit.etiket(Esya.ad(s), 40, Esya.renk(s)))
				v.add_child(Kit.etiket(Esya.aciklama(s), 25, Kit.KEMIK, false, 560))
				v.add_child(Kit.dugme("Birleştir   (%d kül)" % c, func(): birlestir(c), 560, Oyun.kul >= c))
		v.add_child(Kit.dugme("Seçimi bırak", func(): _kip(1), 560, true, 26))
	_ekle(Kit.cerceve(v, Vector2(620, 520)), Vector2(690, 0))

func _sec(i: int) -> void:
	if a < 0: a = i
	elif i == a: a = b; b = -1
	elif i == b: b = -1
	else: b = i
	tazele()

func birlestir(c: int) -> void:
	var s := Esya.birlestir(Oyun.canta[a], Oyun.canta[b])
	if s.is_empty() or Oyun.kul < c: return
	Oyun.kul -= c
	Oyun.canta.remove_at(maxi(a, b))
	Oyun.canta.remove_at(mini(a, b))
	Oyun.canta.append(s)
	Ses.cal("me")
	Oyun.kaydet()
	arayuz.bildir(Esya.ad(s) + " doğdu", Esya.renk(s))
	_kip(1)
