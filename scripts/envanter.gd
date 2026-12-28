class_name Envanter
extends Ekran
## Çanta: solda kuşanılanlar ve değerler, ortada 30 göz, sağda ayrıntı ve işlemler.

var sec_i := -1                  # çantada seçili
var sec_yer := ""                # ya da kuşanılan yer: silah/pasif/etkin
var sec_n := 0
var yuva_modu := false           # silah yuvasına tılsım seçiliyor
var _sol: VBoxContainer
var _izgara: GridContainer
var _sag: VBoxContainer
var _ust: Label

func kur_ekran() -> void:
	var H := 650 if Kit.mobil else 610
	baslik(Dil.c("BAG"), Oyun.isim + "   ·   " + Dil.c(Oyun.KOKEN[Oyun.koken].ad))
	_ust = koy(Kit.etiket("", 30, Kit.KEMIK), Vector2(890 if Kit.mobil else 980, 50))
	_sol = Kit.kutu(true, 8)
	koy(Kit.cerceve(_sol, Vector2(390, H)), Vector2(50, 140))
	_izgara = GridContainer.new()
	_izgara.columns = 5
	for k in ["h_separation", "v_separation"]: _izgara.add_theme_constant_override(k, 8)
	koy(Kit.cerceve(_izgara, Vector2(490, H)), Vector2(456, 140))
	_sag = Kit.kutu(true, 6)
	koy(Kit.cerceve(_sag, Vector2(430, H)), Vector2(962, 140))
	if Kit.mobil: koy(Kit.dugme(Dil.c("Close"), geri, 170, true, 30), Vector2(1222, 40))
	else: koy(Kit.etiket(Dil.c("Pick an item, then choose what to do with it on the right.   Esc / Tab: close"), 24, Kit.SOLUK), Vector2(60, 766))
	tazele()

func _secili() -> Variant:
	if sec_i >= 0 and sec_i < Oyun.canta.size(): return Oyun.canta[sec_i]
	match sec_yer:
		"silah": return Oyun.silahlar[sec_n]
		"pasif": return Oyun.pasif[sec_n]
		"etkin": return Oyun.etkin
	return null

func _sec(i: int, yer := "", n := 0) -> void:
	if yuva_modu and i >= 0 and i < Oyun.canta.size():
		_yuvaya(i)
		return
	yuva_modu = false
	sec_i = i
	sec_yer = yer
	sec_n = n
	tazele()

## Eşya gözü. Seçim varken fareyle üstüne gelinen eşya geçici olarak gösterilir, fare çekilince seçili olan döner.
func _goz(e: Variant, boy: int, bas: Callable, bak: Callable, secili := false, bos_yazi := "") -> Button:
	var b := Kit.yuva(e, boy, bas, bak, secili, bos_yazi)
	if e != null and not Kit.mobil:
		b.mouse_entered.connect(func(): if _secili() != null: _goster(e, is_same(e, _secili())), CONNECT_DEFERRED)
		b.mouse_exited.connect(func(): if _secili() != null: _goster(_secili(), true), CONNECT_DEFERRED)
	return b

func _bak(e: Variant) -> void: if e != null: ayrinti(e, false)

func tazele() -> void:
	_ust.text = servet()
	Kit.bosalt(_sol)
	Kit.bosalt(_izgara)
	var odak: Button = null
	_sol.add_child(Kit.etiket(Dil.c("WEAPONS") + ("" if Kit.mobil else Dil.c("   (X or wheel: switch)")), 24, Kit.SOLUK))
	var s := Kit.kutu(false, 8)
	for i in 2: s.add_child(_goz(Oyun.silahlar[i], 96, func(): _sec(-1, "silah", i), _bak, sec_yer == "silah" and sec_n == i, Dil.c("empty")))
	s.add_child(Kit.etiket(Dil.c("In hand:\n") + Esya.ad(Oyun.silah()), 24, Esya.renk(Oyun.silah()), false, 130))
	_sol.add_child(s)
	_sol.add_child(Kit.etiket(Dil.c("TALISMANS") + ("" if Kit.mobil else Dil.c("   (F: use the active one)")), 24, Kit.SOLUK))
	s = Kit.kutu(false, 8)
	s.add_child(_goz(Oyun.etkin, 80, func(): _sec(-1, "etkin"), _bak, sec_yer == "etkin", "etkin"))
	for i in Oyun.pasif_sayisi(): s.add_child(_goz(Oyun.pasif[i], 80, func(): _sec(-1, "pasif", i), _bak, sec_yer == "pasif" and sec_n == i, Dil.c("empty")))
	_sol.add_child(s)
	_sol.add_child(Kit.etiket(Dil.c("STATS"), 24, Kit.SOLUK))
	var d := (Dil.c("Health %d   Stamina %d\nFlasks %d   Hit %d") if Kit.mobil else Dil.c("Health %d   Stamina %d   Flasks %d\nHit %d")) % [Oyun.can_max(), Oyun.dayan_max(), Oyun.testi_max(), Esya.silah_hasari(Oyun.silah()) * (1 + Oyun.stat("hasar"))]
	for k: String in Esya.STAT:
		if k not in ["can", "dayan", "testi"] and not is_zero_approx(Oyun.stat(k)): d += "\n" + Esya.stat_yazi(k, Oyun.stat(k))
	var kay := ScrollContainer.new()
	kay.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kay.add_child(Kit.etiket(d, 24, Kit.KEMIK, false, 330))
	_sol.add_child(kay)
	for i in Esya.CANTA:
		var e: Variant = Oyun.canta[i] if i < Oyun.canta.size() else null
		var b := _goz(e, 80, func(): _sec(i), _bak, i == sec_i)
		if yuva_modu and (e == null or e.t != "tilsim" or Esya.etkin_mi(e)): b.modulate.a = 0.3
		_izgara.add_child(b)
		if i == maxi(sec_i, 0): odak = b
	var e: Variant = _secili()
	if e != null: ayrinti(e, true)
	else:
		Kit.bosalt(_sag)
		_sag.add_child(Kit.etiket(Dil.c("%d / %d items in the bag") % [Oyun.canta.size(), Esya.CANTA], 28, Kit.SOLUK))
	if yuva_modu or sec_yer == "": Kit.odakla(odak)

func ayrinti(e: Dictionary, islem: bool) -> void:
	if not islem and _secili() != null: return          # seçim varken tuşla gezinme ayrıntıyı bozmaz
	_goster(e, islem)

func _goster(e: Dictionary, islem: bool) -> void:
	Kit.bosalt(_sag)
	var ic := Kit.ayrinti(_sag, e)
	if islem and e.t == "silah" and sec_i >= 0:           # eldekiyle karşılaştır
		var f := int(Esya.silah_hasari(e)) - int(Esya.silah_hasari(Oyun.silah()))
		ic.add_child(Kit.etiket(Dil.c("%+d damage compared to the one in hand") % f, 25, Color("9fe07a") if f >= 0 else Kit.KIZIL))
	if not islem: return
	if yuva_modu:
		_sag.add_child(Kit.etiket(Dil.c("Pick a talisman from the bag to set in the slot."), 26, Kit.ALTIN, false, 390))
		_sag.add_child(Kit.dugme(Dil.c("Cancel"), func():
			yuva_modu = false
			tazele(), 390))
		return
	if sec_i >= 0:
		if e.t == "silah":
			var iki := Kit.kutu(false, 8)
			for h in 2: iki.add_child(Kit.dugme((Dil.c("Hand %d") if Kit.mobil else Dil.c("Equip in hand %d")) % (h + 1), func(): _yap(func(): Oyun.kusan(sec_i, h)), 191, true, 26))
			_sag.add_child(iki)
		else: _sag.add_child(Kit.dugme(Dil.c("Equip"), func(): _yap(func(): Oyun.kusan(sec_i)), 390, true, 26))
		_sag.add_child(Kit.dugme(Dil.c("Break down  (+%d ash)") % Esya.kul_degeri(e), func(): _yap(func(): Oyun.parcala(sec_i)), 390, true, 26))
	else:
		_sag.add_child(Kit.dugme(Dil.c("Take off"), func(): _yap(func(): if not Oyun.cikar(sec_yer, sec_n): Ses.cal("red")), 390, not Oyun.canta_dolu(), 26))
	if e.t == "silah" and not e.yuva.is_empty():
		_sag.add_child(Kit.dugme(Dil.c("Set a talisman in a slot"), func():
			yuva_modu = true
			tazele(), 390, null in e.yuva, 26))
		_sag.add_child(Kit.dugme(Dil.c("Empty the slots"), func():
			for q in e.yuva.size():
				if e.yuva[q] != null and not Oyun.canta_dolu():
					Oyun.canta.append(e.yuva[q])
					e.yuva[q] = null
			Oyun.hesapla()
			tazele(), 390, e.yuva.any(func(q): return q != null) and not Oyun.canta_dolu(), 26))

func _yap(is_: Callable) -> void:
	is_.call()
	sec_i = -1
	sec_yer = ""
	tazele()

func _yuvaya(i: int) -> void:
	var t: Dictionary = Oyun.canta[i]
	var hedef: Variant = _secili()
	if t.t != "tilsim" or Esya.etkin_mi(t) or hedef == null:
		Ses.cal("red")
		return
	hedef.yuva[hedef.yuva.find(null)] = t
	Oyun.canta.remove_at(i)
	if sec_i > i: sec_i -= 1
	yuva_modu = false
	Ses.cal("me", -10)
	Oyun.hesapla()
	tazele()
