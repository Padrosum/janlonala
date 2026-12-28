class_name DepoEkrani
extends Ekran
## Eşikteki sandık: solda üstündekiler ve çanta, ortada sandık, sağda ayrıntı. Seçili eşyaya bir daha basınca öbür tarafa geçer.

var yer := ""                    # seçili eşyanın yeri: silah/etkin/pasif/canta/sandik
var no := 0
var _sol: VBoxContainer
var _orta: VBoxContainer
var _sag: VBoxContainer

func kur_ekran() -> void:
	var H := 650 if Kit.mobil else 610
	baslik(Dil.c("YOUR CHEST"), Dil.c("What you leave here waits for you. Tap an item, tap it again to move it."))
	var x := 34
	for g in [460, 460, 430]:
		var v := Kit.kutu(true, 6)
		koy(Kit.cerceve(v, Vector2(g, H)), Vector2(x, 140))
		x += g + 11
		if g == 430: _sag = v
		elif _sol == null: _sol = v
		else: _orta = v
	if Kit.mobil: koy(Kit.dugme(Dil.c("Close"), geri, 170, true, 30), Vector2(1222, 40))
	else: koy(Kit.dugme(Dil.c("Close"), geri, 170, true, 26), Vector2(1222, 56))
	tazele()

func geri() -> void:
	Oyun.kaydet()
	arayuz.kapat()

func _esya(y: String, i: int) -> Variant:
	match y:
		"silah": return Oyun.silahlar[i]
		"etkin": return Oyun.etkin
		"pasif": return Oyun.pasif[i]
		"canta": return Oyun.canta[i] if i < Oyun.canta.size() else null
		"sandik": return Oyun.sandik[i] if i < Oyun.sandik.size() else null
	return null

func _goz(kap: Container, y: String, i: int) -> void:
	var e: Variant = _esya(y, i)
	var b := Kit.yuva(e, 66 if Kit.mobil else 62, func(): _bas(y, i), func(_e): pass, e != null and y == yer and i == no)
	if e != null and not Kit.mobil:
		b.mouse_entered.connect(func(): _goster(y, i), CONNECT_DEFERRED)
		b.mouse_exited.connect(func(): _goster(yer, no), CONNECT_DEFERRED)
	kap.add_child(b)
	if y == yer and i == no: Kit.odakla(b)

func _bas(y: String, i: int) -> void:
	if _esya(y, i) == null: return
	if y == yer and i == no:
		tasi()
		return
	yer = y
	no = i
	tazele()

func tasi() -> void:
	if Oyun.sandiktan_al(no) if yer == "sandik" else Oyun.sandiga_koy(yer, no):
		Ses.cal("me", -10)
		if _esya(yer, no) == null: no = maxi(0, no - 1) if yer in ["canta", "sandik"] else no
		if _esya(yer, no) == null: yer = ""
	else: Ses.cal("red")
	tazele()

func _izgara(n: int, y: String) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 6
	for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 5)
	for i in n: _goz(g, y, i)
	return g

func tazele() -> void:
	for k in [_sol, _orta]: Kit.bosalt(k)
	_sol.add_child(Kit.etiket(Dil.c("ON YOU"), 24, Kit.SOLUK))
	var s := Kit.kutu(false, 5)
	for i in 2: _goz(s, "silah", i)
	_goz(s, "etkin", 0)
	for i in Oyun.pasif_sayisi(): _goz(s, "pasif", i)
	_sol.add_child(s)
	_sol.add_child(Kit.etiket(Dil.c("BAG   %d / %d") % [Oyun.canta.size(), Esya.CANTA], 24, Kit.SOLUK))
	_sol.add_child(_izgara(Esya.CANTA, "canta"))
	_orta.add_child(Kit.etiket(Dil.c("CHEST   %d / %d") % [Oyun.sandik.size(), Esya.SANDIK], 24, Kit.SOLUK))
	_orta.add_child(_izgara(Esya.SANDIK, "sandik"))
	_goster(yer, no)

func _goster(y: String, i: int) -> void:
	Kit.bosalt(_sag)
	var e: Variant = _esya(y, i)
	if e == null: return
	Kit.ayrinti(_sag, e)
	if y != yer or i != no: return             # yalnız üstüne gelindi
	var neden := ""
	if y == "sandik": neden = Dil.c("Your bag is full.") if Oyun.canta_dolu() else ""
	elif Oyun.sandik_dolu(): neden = Dil.c("The chest is full.")
	elif y == "silah" and Oyun.silahlar[1 - i] == null: neden = Dil.c("You cannot put away your only weapon.")
	if neden != "": _sag.add_child(Kit.etiket(neden, 25, Kit.KIZIL, false, 390))
	_sag.add_child(Kit.dugme(Dil.c("Take into the bag") if y == "sandik" else Dil.c("Put in the chest"), tasi, 390, neden == "", 28))
