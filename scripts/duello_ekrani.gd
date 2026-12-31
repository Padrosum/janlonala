class_name DuelloEkrani
extends Ekran
## Düello girişi: silah seç, oda kur ya da kodla katıl. Kayda dokunmaz; ad ve görünüş son kayıttan gelir.

static var silah := "kilic"        # maçtan maça hatırlansın
var ag: Ag
var _sag: BoxContainer
var _tus := {}

func kur_ekran() -> void:
	baslik(Dil.c("DUEL"), Dil.c("Two fighters, equal strength: 100 health, one flask, a plain weapon. First to win two rounds. Your save is not touched."))
	var y := 0
	var en := 0
	for i in [1, 2, 3]:
		if Oyun.dolu(i) and FileAccess.get_modified_time(Oyun.yol(i)) >= en and not Oyun.ozet(i).is_empty():
			en = FileAccess.get_modified_time(Oyun.yol(i))
			y = i
	var d := Oyun.ozet(y) if y else {}
	Oyun.isim = str(d.get("isim", Dil.c("Nameless"))).left(16)
	Oyun.gorunus = Gorunus.duzelt(d.get("gorunus", {})) if y else Gorunus.varsayilan()
	koy(Kit.etiket(Dil.c("Your weapon"), 34, Kit.ALTIN), Vector2(62, 140))
	var g := GridContainer.new()
	g.columns = 2
	for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 8)
	for ad: String in Esya.siradan():
		var b := Kit.dugme(Dil.c(Esya.SILAH[ad].ad), func(): _sec(ad), 330, true, 28)
		b.icon = Kit.ikon({t = "silah", ad = ad})
		b.toggle_mode = true
		g.add_child(b)
		_tus[ad] = b
	koy(g, Vector2(60, 188))
	_sag = Kit.kutu(true, 14)
	_sag.custom_minimum_size.x = 560
	koy(_sag, Vector2(800, 188))
	_sec(silah)
	_giris()

func _sec(ad: String) -> void:
	silah = ad
	for k in _tus: _tus[k].set_pressed_no_signal(k == ad)

func _yazi(ipucu: String, deger: String, en: int) -> LineEdit:
	var l := LineEdit.new()
	l.placeholder_text = ipucu
	l.text = deger
	l.max_length = en
	l.alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(560, 68)
	l.add_theme_font_override("font", Kit.YAZI)
	l.add_theme_font_size_override("font_size", 38)
	l.add_theme_color_override("font_color", Kit.KEMIK)
	l.add_theme_stylebox_override("normal", Kit.stil(Color("1c1722"), Color("4a2a1c")))
	l.add_theme_stylebox_override("focus", Kit.stil(Color(0, 0, 0, 0), Kit.ALTIN))
	return l

func _not(yazi: String, renk := Kit.SOLUK) -> void:
	var e := Kit.etiket(yazi, 26, renk, true, 560)
	e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sag.add_child(e)

func _giris(uyari := "") -> void:
	_kes()
	Kit.bosalt(_sag)
	for k in _tus: _tus[k].disabled = false
	if Ag.SUNUCU == "" and not Oyun.arg.has("sunucu"):
		_not(Dil.c("Duel server address"))
		var a := _yazi("ws://192.168.1.20:8787", Oyun.ayar.sunucu, 120)
		a.text_changed.connect(func(t: String): Oyun.ayar.sunucu = t)
		_sag.add_child(a)
	var kur := Kit.dugme(Dil.c("Create a room"), func(): _baglan(true, Ag.yeni_kod()), 560, true, 38)
	_sag.add_child(kur)
	_not(Dil.c("or join with your friend's code"))
	var kod := _yazi(Dil.c("CODE"), "", 5)
	_sag.add_child(kod)
	var katil := func(): _baglan(false, Ag.kod_duzelt(kod.text))
	kod.text_submitted.connect(func(_t): katil.call())
	_sag.add_child(Kit.dugme(Dil.c("Join"), katil, 560, true, 38))
	if uyari != "": _not(uyari, Kit.KIZIL)
	_sag.add_child(Kit.dugme(Dil.c("Fight the AI"), _yz_sec, 560, true, 38))
	_sag.add_child(Kit.dugme(Dil.c("Back"), geri, 560, true, 30))
	Kit.odakla(kur)

## Çevrimdışı rakip yalnız kılıçla ve kum halkasında eğitildi.
func _yz_sec() -> void:
	Kit.bosalt(_sag)
	for k in _tus: _tus[k].disabled = true
	_not(Dil.c("No internet needed. You both carry a sword. It learned by fighting itself."), Kit.KEMIK)
	var ilk: Button
	for i in YzRakip.DUZEY.size():
		var b := Kit.dugme(Dil.c(YzRakip.DUZEY[i].ad), func(): arayuz.ana.duello_baslat(YzRakip.new().kur(i), "kilic"), 560, true, 38)
		_sag.add_child(b)
		if i == 1: ilk = b
	_sag.add_child(Kit.dugme(Dil.c("Back"), _giris, 560, true, 30))
	Kit.odakla(ilk)

func _baglan(kur: bool, kod: String) -> void:
	if Ag.adres() == "": return _giris(Dil.c("Enter the server address first."))
	if kod.length() < 5: return _giris(Dil.c("A code has five letters or digits."))
	Oyun.ayar_kaydet()
	_kes()
	ag = Ag.new()
	add_child(ag)
	ag.acildi.connect(func(): _bekle(kod))
	ag.eslesti.connect(_eslesti)
	ag.koptu.connect(func(neden: String): _giris({yok = Dil.c("No room with that code."), dolu = Dil.c("That room is full."), sure = Dil.c("No one came, so the room was closed."), gitti = Dil.c("Your opponent left or the connection was lost.")}.get(neden, Dil.c("The server could not be reached."))))
	Kit.bosalt(_sag)
	for k in _tus: _tus[k].disabled = true
	_not(Dil.c("Connecting..."), Kit.KEMIK)
	_iptal()
	ag.baglan(kur, kod)

func _iptal() -> void:
	var b := Kit.dugme(Dil.c("Cancel"), _giris, 560, true, 34)
	_sag.add_child(b)
	Kit.odakla(b)

func _bekle(kod: String) -> void:
	Kit.bosalt(_sag)
	_not(Dil.c("Give this code to your friend"), Kit.KEMIK)
	_sag.add_child(Kit.etiket(kod, 130, Kit.ALTIN, true, 560))
	_sag.add_child(Kit.dugme(Dil.c("Copy the code"), func(): DisplayServer.clipboard_set(kod), 560, true, 34))
	_not(Dil.c("Waiting for your opponent..."))
	_iptal()

func _eslesti() -> void:
	var a := ag
	ag = null
	for s in [a.acildi, a.eslesti, a.koptu]: for b in s.get_connections(): s.disconnect(b.callable)
	remove_child(a)
	arayuz.ana.duello_baslat(a, silah)

func _kes() -> void:
	if ag:
		ag.kapat()
		ag.queue_free()
		ag = null

func geri() -> void:
	_kes()
	arayuz.ana.ana_menu()
