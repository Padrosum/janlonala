extends Node
## Oyun akışı testi.  godot --headless --fixed-fps 60 -- --akis
## Eşik -> iniş -> ölüm -> kalıntı -> yeni zindan -> geri alma -> dinlenme -> zafer -> kayıt.

var ana: Node
var hata := 0

func _ready() -> void:
	ana = get_parent()
	_kos()

func bak(ne: String, dogru: bool) -> void:
	print(("  tamam  " if dogru else "  HATA   ") + ne)
	if not dogru: hata += 1

## s saniye bekler; ekran geçişi sürüyorsa bitmesini de bekler (yavaş makinede sabit süre yetmiyordu).
func sn(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout
	for i in 600:
		if not ana._gecis: return
		await get_tree().process_frame
func bul(tur: String) -> Nesne:
	for n in get_tree().get_nodes_in_group("etkilesim"):
		if n.tur == tur and not n.is_queued_for_deletion(): return n
	return null

func _kos() -> void:
	var ar = ana.arayuz
	# --- eski sürüm kaydının taşınması
	var f := FileAccess.open(Oyun.yol(2), FileAccess.WRITE)
	f.store_string('{"acik":["orak","gurz"],"dongu":0,"en_derin":1,"kalinti":{"kat":0,"ruh":164},"olum":3,"ruh":10,"seviye":{"can":1,"dayan":1,"guc":0},"silah":"gurz"}')
	f.close()
	bak("ana menü açık", ar.panel is AnaMenu)
	ar.panel.devam(2)
	bak("eski kayıt karakter yaratmaya götürdü", ar.panel is Yaratici and ar.panel.tasi)
	ar.panel.bitir()
	await sn(1.6)
	bak("eski ilerleme durdu, bedeller iade", Oyun.ruh == 10 + 60 + 70 + 350 and Oyun.kalinti == {kat = 0, ruh = 164} and Oyun.olum == 3)
	ana.menuye_don()
	await sn(1.6)
	# --- yeni karakter
	bak("ana menüye dönüldü", ar.panel is AnaMenu and not Oyun.yuklu)
	ar.panel.yarat(1)
	ar.panel._isim.text = "Deneme"
	ar.panel.koken_sec("melez")
	ar.panel.g = {bas = 3, pelerin = 6, atki = 0, ten = 2, sac = 1, goz = 1}
	ar.panel.bitir()
	await sn(1.6)
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	bak("önsöz açıldı", ar.panel is Onsoz)
	ar.panel.geri()
	bak("köken silahı ve tılsımı", Oyun.silah().ad == "tirpan" and Oyun.pasif[0].ad == "kan" and is_equal_approx(Oyun.can_max(), 90))
	bak("eşikteki nesneler", ["kapi", "yabanci", "semyaza", "agac", "ayna", "depo"].all(func(t): return bul(t) != null))
	bul("yabanci").kullan()
	ar.panel.find_children("*", "Button", true, false)[0].pressed.emit()
	bak("Yabancı tılsım verdi", Oyun.etkin != null and Oyun.etkin.ad == "a_sifa")
	# --- ağaç
	Oyun.ruh = 5000
	bak("kilitli dal alınmıyor", not Oyun.agac_al(1, 1))
	bul("agac").kullan()
	for i in 2: ar.panel.al(1, 0)
	bak("ağaç: can +20, bedel düştü", is_equal_approx(Oyun.can_max(), 110) and Oyun.ruh == 5000 - 50 - 77)
	bak("ağaç: üst düğüm açıldı", Oyun.agac_al(1, 1))
	Oyun.agac = {"3.0": 2, "3.1": 1, "3.2": 1, "3.3": 1, "3.4": 1}
	Oyun.hesapla()
	bak("üçüncü tılsım yuvası", Oyun.pasif_sayisi() == 3)
	Oyun.agac = {"1.0": 2, "1.1": 1}
	Oyun.ruh = 5000 - 50 - 77 - 90
	Oyun.agac_sifirla()
	bak("ağaç tam iade", Oyun.ruh == 5000 and is_equal_approx(Oyun.can_max(), 90))
	ar.kapat()
	# --- çanta
	Oyun.canta = [Esya.silah("michael"), Esya.tilsim("ates"), Esya.tilsim("elma", 2), Esya.tilsim("tuy"), Esya.tilsim("tuy")]
	ar.ekran_ac(Envanter.new())
	ar.panel._sec(0)
	ar.panel._yap(func(): Oyun.kusan(0, 0))
	bak("silah kuşanıldı, eskisi çantada", Oyun.silah().ad == "michael" and Oyun.canta.any(func(e): return e.ad == "tirpan"))
	var kr := Oyun.stat("kritik")
	ar.panel._sec(-1, "silah", 0)
	ar.panel.yuva_modu = true
	ar.panel._sec(1)
	bak("tılsım silah yuvasına takıldı", Oyun.silah().yuva[0] != null and Oyun.silah().yuva[0].ad == "elma" and is_equal_approx(Oyun.stat("kritik"), kr + 0.07 * 1.7))
	bak("son silah çıkarılamaz", not Oyun.cikar("silah", 0))
	var ku := Oyun.kul
	var ti: int = Oyun.canta.find_custom(func(e): return e.ad == "tirpan")
	Oyun.parcala(ti)
	bak("parçalama kül verdi", Oyun.kul > ku)
	ar.kapat()
	# --- eşikteki sandık
	bul("depo").kullan()
	bak("sandık açıldı", ar.panel is DepoEkrani)
	var once: int = Oyun.canta.size()
	var yedek: Array = Oyun.canta.duplicate(true)
	ar.panel._bas("canta", 0)
	bak("ilk basış yalnız seçer", Oyun.sandik.is_empty())
	ar.panel._bas("canta", 0)
	bak("ikinci basış sandığa koyar", Oyun.sandik == [yedek[0]] and Oyun.canta.size() == once - 1)
	bak("tek silah bırakılamaz", not Oyun.sandiga_koy("silah", 0) and Oyun.silahlar[0] != null)
	var pas: Dictionary = Oyun.pasif[0]
	bak("kuşanılan tılsım sandığa girer", Oyun.sandiga_koy("pasif", 0) and Oyun.pasif[0] == null and Oyun.sandik[-1] == pas)
	bak("boş göz bir şey koymaz", not Oyun.sandiga_koy("pasif", 0) and not Oyun.sandiga_koy("canta", 99) and Oyun.sandik.size() == 2)
	ar.panel.geri()
	Oyun.sandik = []
	bak("sandık kayıttan döndü", Oyun.yukle(1) and Oyun.sandik.size() == 2 and Oyun.sandik[1].ad == pas.ad)
	var dolu_: Array = Oyun.canta
	Oyun.canta = range(Esya.CANTA).map(func(_i): return Esya.tilsim("kan"))
	bak("çanta doluyken sandıktan alınmaz", not Oyun.sandiktan_al(0) and Oyun.sandik.size() == 2)
	Oyun.canta = dolu_
	Oyun.sandiktan_al(1)
	Oyun.sandiktan_al(0)
	bak("eşyalar geri alındı", Oyun.sandik.is_empty() and Oyun.canta.size() == once + 1)
	Oyun.kusan(Oyun.canta.find_custom(func(e): return e.ad == pas.ad))
	# --- örs
	Oyun.kul = 500
	bul("semyaza").kullan()
	var h := Esya.silah_hasari(Oyun.silah())
	var yv: int = Oyun.silah().yuva.size()
	for i in 6: ar.panel.dov(Oyun.silah())
	bak("örs: +5, yuva açıldı, sınırda durdu", Oyun.silah().sv == 5 and Oyun.silah().yuva.size() == yv + 1 and Esya.silah_hasari(Oyun.silah()) > h * 1.6)
	Oyun.canta = [Esya.tilsim("tuy"), Esya.tilsim("tuy"), Esya.tilsim("elma"), Esya.tilsim("goz")]
	ar.panel._kip(1)
	ar.panel._sec(0)
	ar.panel._sec(1)
	ar.panel.birlestir(8)
	bak("iki aynı tılsım: rütbe II", Oyun.canta.any(func(e): return e.ad == "tuy" and e.rutbe == 2))
	ar.panel._sec(0)
	ar.panel._sec(2)
	ar.panel.birlestir(18)
	bak("tarif: Yasak Elma + Gözcü Tüyü = Gözcünün Yemini", Oyun.canta.any(func(e): return e.ad == "gozcu"))
	bak("bilinmeyen birleşim reddedilir", Esya.birlestir(Esya.tilsim("goz"), Esya.tilsim("kok")).is_empty())
	for t: String in Esya.TARIF:
		var p := t.split("+")
		if Esya.birlestir(Esya.tilsim(p[1]), Esya.tilsim(p[0])).get("ad", "") != Esya.TARIF[t]: bak("tarif bozuk " + t, false)
	ar.kapat()
	var oniz := Onizleme.new()
	var eksik := Esya.TILSIM.keys().filter(func(t): return not oniz.has_method("_t_" + t))
	oniz.free()
	bak("her tılsımın önizlemesi var %s" % [eksik], eksik.is_empty())
	# --- iniş, tılsımlar, her silah
	var ruh0 := Oyun.ruh
	bul("kapi").kullan()
	await sn(1.6)
	bak("zindana inildi", Oyun.iniste and not ana.dunya.esik)
	var ky: Oyuncu = ana.dunya.oyuncu
	for y: Array in [["sol", Vector2.LEFT], ["asagi", Vector2.DOWN], ["sag", Vector2.RIGHT]]:
		ky.fareyle = false
		Input.action_press(y[0])
		await sn(0.12)
		bak("kumanda: düşman yokken bakış yürünen yöne döner (%s)" % y[0], ky.bakis.dot(y[1]) > 0.97)
		Input.action_release(y[0])
	# fare tekerleği: bir kaydırma (birçok çentik) silahı bir kez değiştirir, ikinci kaydırma geri alır
	Oyun.silahlar = [Esya.silah("kilic"), Esya.silah("gurz")]
	Oyun.el = 0
	Oyun.hesapla()
	for tur in 2:
		for i in 4:
			for bas in [true, false]:
				var te := InputEventMouseButton.new()
				te.button_index = MOUSE_BUTTON_WHEEL_DOWN if tur == 0 else MOUSE_BUTTON_WHEEL_UP
				te.pressed = bas
				te.position = Vector2(700, 400)
				Input.parse_input_event(te)
			await sn(0.04)
		await sn(0.3)
		bak("fare tekerleği silahı bir kez değiştirir (%d)" % (tur + 1), Oyun.el == 1 - tur)
	Oyun.silahlar[1] = null
	ky.fareyle = false                         # kumandadan fareye dönüş
	var hr := InputEventMouseMotion.new()
	hr.position = Vector2(720, 400)
	hr.relative = Vector2(20, 0)
	Input.parse_input_event(hr)
	await sn(0.1)
	bak("fare oynayınca nişan fareye döner", ky.fareyle)
	ky.fareyle = true
	var o: Oyuncu = ana.dunya.oyuncu
	var d: Dusman = ana.dunya.dusman_ekle("galla", o.position + Vector2(28, 0), false)
	for ad: String in Esya.SILAH:
		Oyun.silahlar[0] = Esya.silah(ad)
		Oyun.hesapla()
		for a in Esya.SILAH[ad].kombo + [Esya.SILAH[ad].agir]:
			d.can = 9999
			d.donuk = 3                          # mermi beklenirken karşılık vermesin
			d.position = o.position + Vector2(24, 0)
			o.bakis = Vector2.RIGHT
			o.adim = a
			o._vur(Esya.SILAH[ad])
			if a[0] in Oyuncu.UZAKTAN: await sn(0.25)
			if d.can >= 9999: bak("%s / %s isabet etmedi" % [ad, a[0]], false)
	bak("%d silahın bütün hamleleri isabet etti" % Esya.SILAH.size(), true)
	Oyun.can = Oyun.can_max()
	await _yeni_silahlar(o)
	for ad in ["a_ay", "a_yagmur", "a_kanat", "a_bebek", "a_sifa", "a_korkma"]:
		d.can = 9999
		d.donuk = 0
		d.position = o.position + Vector2(24, 0)
		Oyun.can = 20
		Oyun.etkin = Esya.tilsim(ad, 2)
		o.buyu_t = 0
		o._tilsim_kullan({nisan = Vector2.RIGHT * 50})
		await sn(0.5)
		var oldu_: bool = {a_bebek = ana.dunya.yem_var(), a_sifa = Oyun.can > 21, a_korkma = d.donuk > 0}.get(ad, d.can < 9999)
		bak("tılsım " + Esya.TILSIM[ad].ad, oldu_ and o.buyu_t > 0)
	ana.dunya.ganimet(o.position, Esya.tilsim("kok"))
	await sn(0.1)
	var n0 := Oyun.canta.size()
	bul("ganimet").kullan()
	bak("yerden eşya alındı", Oyun.canta.size() == n0 + 1)
	bak("zindanda sandık var ya da yok (hatasız)", true)
	Oyun.silahlar[0] = Esya.silah("michael")
	Oyun.hesapla()
	# --- ölüm ve kayıt
	var t1 := Oyun.tohum
	Oyun.ruh = 500
	var sayi: int = Oyun.canta.size()
	o.yenilmez = 0
	o.hasar_al(9999, Vector2.ZERO)
	await sn(6.5)
	bak("ölünce eşiğe dönüldü, ruhlar katta", ana.dunya.esik and Oyun.ruh == 0 and Oyun.kalinti == {kat = 0, ruh = 500})
	Oyun.isim = "bozuldu"
	Oyun.canta = []
	bak("kayıt tam geri yüklendi", Oyun.yukle(1) and Oyun.isim == "Deneme" and Oyun.canta.size() == sayi and Oyun.silah().ad == "michael" and Oyun.gorunus.bas == 3 and Oyun.kalinti == {kat = 0, ruh = 500} and Oyun.kul > 0)
	bul("kapi").kullan()
	await sn(1.6)
	bak("zindan değişti", Oyun.tohum != t1)
	bul("kalinti").kullan()
	bak("ruhlar geri alındı", Oyun.ruh == 500 and Oyun.kalinti.is_empty())
	Oyun.can = 20
	Oyun.testi = 0
	bul("ocak").kullan()
	bak("ocak can ve testi doldurdu", Oyun.can == Oyun.can_max() and Oyun.testi == Oyun.testi_max())
	bak("ocakta beden ekranı açıldı", ar.panel is BedenEkrani)
	var c0 := Oyun.can_max()
	var d0 := Oyun.dayan_max()
	ar.panel.al("can")
	ar.panel.al("dayan")
	bak("ruhla can ve dayanıklılık arttı", Oyun.can_max() == c0 + 8 and Oyun.dayan_max() == d0 + 6 and Oyun.ruh == 380)
	Oyun.ruh = 0
	ar.panel.al("can")
	bak("ruhsuz alınmaz", Oyun.can_max() == c0 + 8)
	Oyun.ruh = 99999
	for _i in 30: ar.panel.al("dayan")
	bak("en çok 10 seviye", Oyun.beden == {can = 1, dayan = 10})
	Oyun.ruh = 500
	Oyun.kaydet()
	Oyun.yukle(1)
	bak("beden kayıttan döndü", Oyun.beden == {can = 1, dayan = 10} and Oyun.dayan_max() == d0 + 60)
	Oyun.iniste = true
	Oyun.ruh = 500
	Oyun.ilkeler = []
	Oyun.ilkeler = ["ofke", "ofke", "bebek", "kan"]
	bak("dolu ilke bir daha önerilmez", range(30).all(func(_i): return Oyun.ilke_onerileri().all(func(m): return m not in ["ofke", "bebek"])))
	var bitti := [0]
	var bas := func(i: int): ar.panel.find_children("*", "Button", true, false)[i].pressed.emit()
	ar.ilke_paneli(func(): bitti[0] += 1)
	bas.call(3)
	bak("sınır doluyken almamak mümkün", bitti[0] == 1 and Oyun.ilkeler == ["ofke", "ofke", "bebek", "kan"] and not get_tree().paused)
	ar.ilke_paneli(func(): bitti[0] += 1)
	bas.call(0)
	bak("sınır doluyken önce biri bırakılır", bitti[0] == 1 and Oyun.ilkeler.size() == 4 and get_tree().paused)
	bas.call(2)
	bak("yeni ilke bırakılanın yerine geçti", bitti[0] == 2 and Oyun.ilkeler.size() == 4 and "bebek" not in Oyun.ilkeler and not get_tree().paused and not Oyun.var_mi("kalkan"))
	bak("eski kaydın fazla ilkeleri kırpılır", Oyun._ilke_kirp(["ofke", "ofke", "ofke", "yok", "bebek", "bebek", "kan", "ay"]) == ["ofke", "ofke", "bebek", "kan"])
	Oyun.ilkeler = []
	Oyun.ruh = 500
	Oyun.hesapla()
	bul("sunak").kullan()
	ar.panel.find_children("*", "Button", true, false)[0].pressed.emit()
	bak("ilk ilke alındı", Oyun.ilkeler.size() == 1 and not get_tree().paused)
	bak("kitap metni bölümlere ayrıldı", Kitap.bolumler().filter(func(x): return x[1].length() > 100).size() >= 7)
	# 3 katlı sürümün kaydı
	var e := FileAccess.open(Oyun.yol(3), FileAccess.WRITE)
	e.store_string('{"surum":2,"isim":"Eski","koken":"tas","ruh":966,"kalinti":{"kat":2,"ruh":50},"devam":{"kat":2,"ilkeler":["ofke"],"dirildi":false},"dongu":0,"yenilen":["nephilim"],"silahlar":[{"t":"silah","ad":"gurz","nadir":0,"sv":2,"oz":[],"yuva":[]},null]}')
	e.close()
	bak("3 katlı kayıt taşındı", Oyun.yukle(3) and Oyun.ruh == 966 and Oyun.devam.kat == 16 and Oyun.en_derin == 16 and Oyun.kat_bilgi(16).boss == "lucifer" and Oyun.kalinti == {kat = 0, ruh = 50} and Oyun.silah().sv == 2)
	# 8 katlı sürümün kaydı: 2. katta bırakılan ruh, yeni düzende 3. kat (İlk Tarla)
	e = FileAccess.open(Oyun.yol(3), FileAccess.WRITE)
	e.store_string('{"surum":3,"isim":"Eski","koken":"tas","ruh":0,"kalinti":{"kat":1,"ruh":1741},"devam":{},"sira":[0,1,2,3,4,5,6,7],"dongu":0,"en_derin":1,"yenilen":["nephilim","fisilti"],"silahlar":[{"t":"silah","ad":"gurz","nadir":0,"sv":2,"oz":[],"yuva":[]},null]}')
	e.close()
	bak("8 katlı kayıt taşındı", Oyun.yukle(3) and Oyun.kalinti == {kat = 2, ruh = 1741} and Oyun.en_derin == 2 and Oyun.kat_bilgi(2).boss == "kayin" and Oyun.okunan == [0, 1])
	# mit parçaları kaynak metinle aynı
	var metin := FileAccess.get_file_as_string("res://lore/new-creation.md")
	bak("18 mit parçası kaynakla harfi harfine aynı", Lore.PARCA.size() == 18 and Lore.PARCA.all(func(p): return p in metin and Lore.bolum_adi(Lore.PARCA.find(p)) != ""))
	bak("bütün bölümler sonunda açılıyor", Kitap.bolumler().filter(func(b): return b[1] != "").all(func(b): return Lore.bolum_acik(b[1], range(18))))
	bak("okunmadan kapalı", not Lore.bolum_acik(metin, []))
	await _lanet_ve_gecit()
	print("AKIŞ: %d hata" % hata)
	get_tree().quit(1 if hata else 0)

## Yay, zincir, asa ve fırlatma baltası söylendiği gibi mi davranıyor.
func _yeni_silahlar(o: Oyuncu) -> void:
	var w: Dunya = ana.dunya
	var yer := w._p(w.z.odalar[0].alan.get_center()) if "alan" in w.z.odalar[0] else o.position
	o.position = yer
	o.kilit = true
	for x in get_tree().get_nodes_in_group("dusman"):
		x.set_physics_process(false)
		if x.position.distance_to(yer) < 120: x.position = yer + Vector2(0, 900)          # okun önünde durmasın
	await sn(0.8)                        # önceki silahların havadaki dalgaları bitsin
	var d := w.dusman_ekle("asker", yer + Vector2(24, 0), false)
	var yakin: float = await _vur_olc(o, d, "yay", false, 20.0)
	var uzak: float = await _vur_olc(o, d, "yay", false, 48.0)
	bak("yay uzaktan vurur, yakında zayıf (%.1f / %.1f)" % [yakin, uzak], uzak > 9 and yakin > 0 and yakin < uzak * 0.85)
	bak("asanın küresi patlar", await _vur_olc(o, d, "asa", true, 48.0) > 15)
	await _vur_olc(o, d, "zincir", true, 58.0)
	bak("zincir düşmanı çeker (%.0f)" % d.position.distance_to(o.position), d.position.distance_to(o.position) < 40)
	var balta: float = await _vur_olc(o, d, "firlatma", true, 48.0)
	bak("balta gidip dönerken iki kez keser, ele döner (%.0f)" % balta, balta > 30 and not is_instance_valid(o.ucan))
	d.free()
	for x in get_tree().get_nodes_in_group("dusman"): x.set_physics_process(true)
	o.kilit = false

## Bir hamleyi verilen uzaklıktan vurur, verdiği hasarı döndürür.
func _vur_olc(o: Oyuncu, d: Dusman, ad: String, agir: bool, uz: float) -> float:
	await sn(0.05)
	Oyun.silahlar[0] = {t = "silah", ad = ad, nadir = 0, sv = 0, oz = [], yuva = []}
	Oyun.hesapla()
	o.pusu_t = 0
	seed(3)
	d.can = 9999
	d.denge = 0
	d.durum = Dusman.D.TAKIP
	d.donuk = 5
	d.itilme = Vector2.ZERO
	d.position = o.position + Vector2(uz, 0)
	o.bakis = Vector2.RIGHT
	o.agir = agir
	o.adim = Esya.SILAH[ad].agir if agir else Esya.SILAH[ad].kombo[0]
	o._vur(Esya.SILAH[ad])
	await sn(0.9)
	return 9999.0 - d.can

## Yeni Oyun+ lanetleri ve Boss Geçidi: seçim, etki, kayıt, derece; ruhlara ve inişe dokunmama.
func _lanet_ve_gecit() -> void:
	var ar = ana.arayuz
	Oyun.yeni_oyun(1, "Geçit", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.lanet_sec = ["hava"]
	Oyun.inise_basla()
	bak("ilk oyunda lanet işlemez", Oyun.lanetler.is_empty())
	Oyun.inisi_bitir()
	Oyun.dongu = 1
	Oyun.lanet_sec = []
	var r0 := Oyun.stat("ruh")
	ar.ekran_ac(LanetEkrani.new())
	for l in ["evre", "patla", "ocak", "av"]: ar.panel.sec(l)
	bak("en çok üç lanet", Oyun.lanet_sec == ["evre", "patla", "ocak"])
	ar.panel.sec("patla")
	ar.panel.sec("hava")
	Oyun.kaydet()
	Oyun.lanet_sec = []
	bak("lanet seçimi kayıttan döndü", Oyun.yukle(1) and Oyun.lanet_sec == ["evre", "ocak", "hava"])
	ar.kapat()
	Oyun.en_derin = 5
	Oyun.inise_basla(false, 1)
	ana._kur(false)
	await sn(0.2)
	bak("lanetler ruhu ve ganimeti artırdı", is_equal_approx(Oyun.stat("ruh"), r0 + 0.6) and Oyun.stat("bulma") > 1.0 and Oyun.stat("yenile") < -0.3)
	Oyun.can = 10
	ana.dunya.dinlen(bul("ocak"))
	bak("sönük ocak iyileştirmez", Oyun.can == 10)
	ana.dunya.boss.uyan()
	bak("boss ikinci evrede başlar", ana.dunya.boss.evre == 2)
	Oyun.lanetler = ["patla"]
	var d: Dusman = ana.dunya.dusman_ekle("asker", ana.dunya.oyuncu.position + Vector2(8, 0), false)
	await sn(0.1)
	ana.dunya.oyuncu.yenilmez = 0
	Oyun.can = 100
	d.vurul(9999, Vector2.ZERO, 0)
	await sn(1.2)
	bak("huzursuz ölü patladı", Oyun.can < 100)
	Oyun.esige_don(true)
	bak("yarım iniş lanetini hatırlar", Oyun.devam.lanetler == ["patla"] and Oyun.lanetler.is_empty())
	# geçit
	bak("geçit başta kapalı", not Oyun.gecit_acik())
	Oyun.yenilen = Oyun.KATLAR.map(func(k): return k.boss)
	bak("sekiz boss düşünce açılır", Oyun.gecit_acik())
	Oyun.ruh = 777
	Oyun.sira = [8, 7, 6, 5, 4, 3, 2, 1, 0]
	var onceki := [Oyun.devam.duplicate(true), Oyun.en_derin, Oyun.olum, Oyun.kul, Oyun.sira.duplicate()]
	ana._kur(true)
	await sn(0.2)
	var dugme := func(yazi: String):
		var b: Array = ar.panel.find_children("*", "Button", true, false).filter(func(x): return x.text.begins_with(yazi))
		if b.is_empty(): bak("düğme yok: " + yazi, false)
		else: b[0].pressed.emit()
	bul("kapi").kullan()
	dugme.call("Curses")
	await sn(0.1)
	dugme.call("Back to the gate")
	await sn(0.1)
	bak("lanet ekranı kapıya döner", ar.panel is KatSec)
	dugme.call("Boss Gauntlet")
	await sn(0.1)
	dugme.call("Back to the gate")
	await sn(0.1)
	bak("geçit açıklamasından kapıya dönülür", ar.panel is KatSec)
	dugme.call("Boss Gauntlet")
	await sn(0.1)
	dugme.call("Begin")
	await sn(1.6)
	bak("Başla düğmesi geçidi açar", Oyun.gecit and Oyun.kat == 1 and not ana.dunya.esik and ar.panel == null)
	for i in 9:
		if i: ana._kur(false)
		await sn(0.3)
		var w: Dunya = ana.dunya
		if w.boss.tur != Oyun.KATLAR[Oyun.SIRA[i]].boss or w.z.odalar.size() != 2 or bul("cikis"): bak("geçit %d. boss" % (i + 1), false)
		Oyun.can = 50
		Oyun.testi = 1
		w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 60)
		await sn(0.3)
		w.oyuncu.yenilmez = 99
		w.boss.vurul(99999, Vector2.ZERO, 0)
		w.boss.vurul(9999999, Vector2.ZERO, 0)
		await sn(3.4)
		if not w.kat_bitti or Oyun.testi != 2 or Oyun.can > 60 or bul("merdiven") == null: bak("geçit arası %d (testi %d, can %d)" % [i + 1, Oyun.testi, Oyun.can], false)
		if i < 8: Oyun.kat += 2
	bak("dokuz arena sırayla oynandı", Oyun.son_kat() and Oyun.gecit_dur)
	bul("merdiven").kullan()
	await sn(1.6)
	bak("derece yazıldı, eşiğe dönüldü", Oyun.gecit_en.get("boss", 0) == 9 and Oyun.gecit_en.sure > 5 and not Oyun.gecit and ana.dunya.esik and ar.panel != null)
	bak("geçit kayda dokunmadı", Oyun.ruh == 777 and onceki == [Oyun.devam, Oyun.en_derin, Oyun.olum, Oyun.kul, Oyun.sira])
	dugme.call("Again")
	await sn(1.6)
	bak("Yeniden düğmesi geçidi açar", Oyun.gecit and Oyun.kat == 1 and ar.panel == null)
	Oyun.kaydet()
	Oyun.oldu()
	bak("geçitte ölüm bedelsiz", Oyun.ruh == 777 and Oyun.olum == onceki[2] and Oyun.kalinti.is_empty() and not Oyun.gecit)
	Oyun.gecit_sure = 1
	bak("az boss rekoru bozmaz, kısa süre bozar", not Oyun.gecit_yaz(5) and Oyun.gecit_yaz(9) and Oyun.gecit_en.sure == 1.0)
	Oyun.kaydet()
	bak("derece ve ruhlar kayıttan döndü", Oyun.yukle(1) and Oyun.gecit_en == {boss = 9, sure = 1.0} and Oyun.ruh == 777)
	ana._kur(true)
	await sn(0.2)
