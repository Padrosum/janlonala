class_name Ors
extends Ekran
## Semyaza'nın örsü: silah yükseltme ve tılsım birleştirme.

const SOZ := ["\"My chain is not heavy. What I remember is.\"", "\"Azazel taught the magic. I only looked away.\"", "\"My son is down there, in the towers. If you have seen him... do not say.\"", "\"Iron does not forget. Forge it, and it remembers something else.\""]
var kip := 0
var a := -1
var b := -1
var _govde: Control
var _ust: Label
var _sag: Control

func kur_ekran() -> void:
	baslik(Dil.c("SEMYAZA'S ANVIL"), Dil.c(SOZ.pick_random()))
	_ust = koy(Kit.etiket("", 30), Vector2(980, 50))
	var s := Kit.kutu(false, 12)
	s.add_child(Kit.dugme(Dil.c("Forge weapon"), func(): _kip(0), 260))
	s.add_child(Kit.dugme(Dil.c("Fuse talismans"), func(): _kip(1), 260))
	s.add_child(Kit.dugme(Dil.c("Leave"), geri, 160))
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
		v.add_child(Kit.etiket(Dil.c("Damage %d -> %d") % [Esya.silah_hasari(e), Esya.silah_hasari(y)] + (Dil.c("     +1 talisman slot") if e.sv + 1 == 3 else ""), 28, Color("9fe07a")))
		v.add_child(Kit.dugme(Dil.c("Forge: +%d   (%d ash, %d souls)") % [e.sv + 1, c.kul, c.ruh], func(): dov(e), 560, Oyun.kul >= c.kul and Oyun.ruh >= c.ruh))
	else: v.add_child(Kit.etiket(Dil.c("This iron remembers everything now."), 26, Kit.ALTIN))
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
		if not Kit.mobil:
			# ertelenir: liste yenilenirken fareden çıkan yuva, ağaç değişirken paneli silip oyunu çökertiyordu
			y.mouse_entered.connect(func(): if kip == 1 and i != a and i != b: _birlesme(e), CONNECT_DEFERRED)
			y.mouse_exited.connect(func(): if kip == 1 and i != a and i != b: _birlesme(), CONNECT_DEFERRED)
		if a >= 0 and b < 0 and i != a and Esya.birlestir(Oyun.canta[a], e).is_empty(): y.modulate.a = 0.35
		g.add_child(y)
		if i == maxi(a, 0): Kit.odakla(y)
	if g.get_child_count() == 0: g.add_child(Kit.etiket(Dil.c("No talismans in your bag. Equipped ones are not shown here."), 26, Kit.SOLUK, false, 560))
	_ekle(Kit.cerceve(g, Vector2(660, 520)), Vector2.ZERO)
	_birlesme()

func _onizle(e: Dictionary) -> Onizleme: return Onizleme.new().kur(e, Vector2(560, 156))

## Sağ taraf: üstüne gelinen tılsım, yoksa tarifler ya da seçilen çift.
func _birlesme(bakilan: Variant = null) -> void:
	if is_instance_valid(_sag): _sag.free()
	var v := Kit.kutu(true, 4 if Kit.mobil and a < 0 else 8)
	if bakilan != null:
		v.add_child(Kit.etiket(Esya.ad(bakilan), 40, Esya.renk(bakilan)))
		v.add_child(_onizle(bakilan))
		v.add_child(Kit.etiket(Esya.aciklama(bakilan), 25, Kit.KEMIK, false, 560))
	elif a < 0:
		v.add_child(Kit.etiket(Dil.c("Two identical talismans rise one rank. Some pairs of different talismans become something else entirely."), 26, Kit.KEMIK, false, 560))
		v.add_child(Kit.etiket(Dil.c("WHAT SEMYAZA KNOWS"), 26, Kit.ALTIN))
		for t: String in Esya.TARIF:
			var p := t.split("+")
			v.add_child(Kit.etiket("%s + %s = %s" % [Dil.c(Esya.TILSIM[p[0]].ad), Dil.c(Esya.TILSIM[p[1]].ad), Dil.c(Esya.TILSIM[Esya.TARIF[t]].ad)], 23, Kit.SOLUK))
	else:
		var alt := Kit.kutu(false, 10)
		v.add_child(Kit.etiket(Esya.ad(Oyun.canta[a]) + ("  +  " + Esya.ad(Oyun.canta[b]) if b >= 0 else "  +  ?"), 30, Kit.KEMIK, false, 560))
		if b < 0:
			v.add_child(_onizle(Oyun.canta[a]))
			v.add_child(Kit.etiket(Esya.aciklama(Oyun.canta[a]) + Dil.c("\n\nTalismans that stay bright can be fused with this one."), 25, Kit.SOLUK, false, 560))
		else:
			var s := Esya.birlestir(Oyun.canta[a], Oyun.canta[b])
			if s.is_empty(): v.add_child(Kit.etiket(Dil.c("These two do not know each other."), 28, Kit.KIZIL))
			else:
				var c: int = 8 * s.rutbe + (10 if Oyun.canta[a].ad != Oyun.canta[b].ad else 0)
				v.add_child(Kit.etiket(Esya.ad(s), 40, Esya.renk(s)))
				v.add_child(_onizle(s))
				v.add_child(Kit.etiket(Esya.aciklama(s).split("\n\n")[0], 25, Kit.KEMIK, false, 560))
				alt.add_child(Kit.dugme(Dil.c("Fuse   (%d ash)") % c, func(): birlestir(c), 330, Oyun.kul >= c, 30))
		alt.add_child(Kit.dugme(Dil.c("Clear selection"), func(): _kip(1), 220 if alt.get_child_count() else 560, true, 26))
		v.add_child(alt)
	_sag = Kit.cerceve(v, Vector2(620, 520))
	_ekle(_sag, Vector2(690, 0))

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
	arayuz.bildir(Esya.ad(s) + Dil.c(" is born"), Esya.renk(s))
	_kip(1)
