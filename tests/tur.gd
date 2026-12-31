extends Node
## Ekran turu: her ekranın karesini kaydeder ve taşan parçaları bildirir.  godot -- --tur=/klasor [--dokunmatik]
var ana: Node
var n := 0
var hata := 0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ana = get_parent()
	_kos.call_deferred()
func sn(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func kare(ad: String) -> void:
	await sn(0.45)
	if ana.arayuz.panel: tasma(ad, ana.arayuz.panel)
	if DisplayServer.get_name() != "headless": get_viewport().get_texture().get_image().save_png("%s/%02d-%s.png" % [Oyun.arg.tur, n, ad])
	n += 1
func tasma(ad: String, p: Control) -> void:
	if Dil.turkce:                             # Türkçe turda İngilizce kalmış metin
		for c: Control in p.find_children("*", "Control", true, false):
			if not (c is Label or c is Button): continue
			for k: String in DilTr.M:
				if k.length() > 7 and DilTr.M[k] != k and k in c.text:
					hata += 1
					print("  HATA   %s çevrilmemiş: '%s'" % [ad, c.text.left(50)])
	for c: Control in p.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or not (c is Label or c is Button or c is PanelContainer): continue
		var kay := c.get_parent()
		while kay != p and not kay is ScrollContainer: kay = kay.get_parent()
		if kay is ScrollContainer: continue
		var r := Rect2(c.global_position - p.global_position, c.size)
		if r.position.x < -1 or r.position.y < -1 or r.end.x > 1441 or r.end.y > 811:
			hata += 1
			print("  HATA   %s taşıyor: %s '%s' %s" % [ad, c.get_class(), str(c.get("text")).left(24), r])
	var d := p.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree())
	for i in d.size():
		if Kit.mobil and (d[i].size.y < 66 or d[i].size.x < 66):
			hata += 1
			print("  HATA   %s küçük düğme: '%s' %s" % [ad, d[i].text.left(20), d[i].size])
		for j in i:
			if d[i].get_global_rect().grow(-2).intersects(d[j].get_global_rect().grow(-2)) and d[i].get_parent() == d[j].get_parent():
				hata += 1
				print("  HATA   %s üst üste: '%s' / '%s'" % [ad, d[i].text.left(20), d[j].text.left(20)])
func _kos() -> void:
	var ar = ana.arayuz
	Engine.time_scale = 1.0
	ar.ekran_ac(Acilis.new())
	await sn(1.0)
	await kare("acilis")
	for i in 40:
		if ar.panel is AnaMenu: break
		await sn(0.1)
	if not ar.panel is AnaMenu:
		hata += 1
		print("  HATA   açılış menüye geçmedi")
	ar.ekran_ac(Acilis.new())                       # bir tuş hemen geçirir
	await sn(0.1)
	var tus := InputEventKey.new()
	tus.keycode = KEY_SPACE
	tus.pressed = true
	Input.parse_input_event(tus)
	await sn(0.6)
	if not ar.panel is AnaMenu:
		hata += 1
		print("  HATA   açılış tuşla geçilmiyor")
	await kare("menu")
	ar.ekran_ac(DuelloEkrani.new())
	await kare("duello")
	ar.panel._bekle("K7XQ2")
	await kare("duello-oda")
	ar.panel._giris(Dil.c("The server could not be reached."))
	await kare("duello-hata")
	ar.panel._yz_sec()
	await kare("duello-yz")
	ar.panel.geri()
	await sn(0.3)
	ar.panel.yuvalar(true)
	await kare("yuvalar")
	ar.panel.yarat(1)
	ar.panel.koken_sec("melez")
	await kare("yarat")
	ar.panel.bitir()
	await sn(1.4)
	await kare("onsoz")
	ar.kapat()
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.ruh = 1840
	Oyun.kul = 196
	Oyun.canta.clear()
	seed(4)
	for i in 13: Oyun.canta.append(Esya.rastgele(2.0, 1.0, i % 3 == 0))
	Oyun.canta += [Esya.silah("michael"), Esya.silah("surgun"), Esya.tilsim("ates", 2), Esya.tilsim("kan", 2)]
	Oyun.silahlar[1] = Esya.silah("ana_kemigi")
	Oyun.etkin = Esya.tilsim("a_korkma")
	Oyun.agac = {"0.0": 5, "0.1": 2, "1.0": 3, "1.1": 1, "2.0": 2, "3.0": 2, "3.1": 1}
	Oyun.yenilen = ["fisilti", "kayin", "canavar", "nephilim"]
	Oyun.hesapla()
	ana.dunya.oyuncu.position = get_tree().get_nodes_in_group("etkilesim")[1].position + Vector2(0, 14)
	await kare("esik")
	ar.ekran_ac(Envanter.new())
	await kare("canta")
	ar.panel._sec(13)
	await kare("canta-silah")
	ar.panel._sec(Oyun.canta.size() - 1)
	await kare("canta-tilsim")
	if not Kit.mobil:
		ar.panel._goster(Oyun.etkin, false)
		await kare("canta-ustune")
	Oyun.sandik = Oyun.canta.slice(3, 9).duplicate(true)
	ar.ekran_ac(DepoEkrani.new())
	await kare("depo")
	ar.panel._bas("sandik", 2)
	await kare("depo-secili")
	ar.ekran_ac(Ors.new())
	await kare("ors")
	ar.panel._kip(1)
	await kare("ors-tarif")
	ar.panel._birlesme(Oyun.canta[-1])
	await kare("ors-ustune")
	ar.panel._sec(Oyun.canta.size() - 2)
	await kare("ors-secili")
	ar.panel._sec(Oyun.canta.size() - 1)
	await kare("ors-birlestir")
	ar.ekran_ac(AgacEkrani.new())
	await kare("agac")
	Oyun.beden = {can = 10, dayan = 3}
	Oyun.hesapla()
	ar.ekran_ac(BedenEkrani.new())
	await kare("beden")
	Oyun.en_derin = Oyun.KAT_SAYISI - 1
	Oyun.kalinti = {kat = 9, ruh = 1234}
	Oyun.devam = {kat = 4, ilkeler = [], ruh = 0}
	ar.ekran_ac(KatSec.new())
	await kare("kapi")
	Oyun.devam = {}
	Oyun.dongu = 1
	Oyun.yenilen = Oyun.KATLAR.map(func(k): return k.boss)
	Oyun.gecit_en = {boss = 8, sure = 754.0}
	Oyun.sonsuz_en = 14
	Oyun.lanet_sec = ["evre", "ocak"]
	ar.ekran_ac(KatSec.new())
	await kare("kapi-yeni-oyun")
	ar.ekran_ac(LanetEkrani.new())
	await kare("lanetler")
	ar.gecit_sor()
	await kare("gecit-aciklama")
	ar.sonsuz_sor()
	await kare("sonsuz-aciklama")
	ar.sonsuz_paneli(14, true, true)
	await kare("sonsuz-sonuc")
	Basarim.acik = ["lucifer", "yarasiz", "kayin", "izler", "ikiz"]
	ar.ekran_ac(Basarimlar.new().kur(ar.kapat))
	await kare("basarimlar")
	ar.ekran_ac(Yaratici.new().kur(1, true))
	ar.panel.g.bas = 7
	ar.panel.tazele()
	await kare("ayna-kilitli")
	ar.gecit_paneli(5, 401.0, false)
	await kare("gecit-sonuc")
	Oyun.dongu = 0
	ar.ekran_ac(Ayarlar.new().kur(ar.kapat))
	await kare("ayarlar")
	if Kit.mobil:
		ar.ekran_ac(DugmeDuzeni.new().kur(ar.kapat))
		await kare("dugme-duzeni")
	ar.ekran_ac(Kitap.new().kur(ar.kapat))
	await kare("kitap")
	Oyun.tanidik = ["yilan", "sarmasik", "asker", "kok", "korkuluk", "karga", "kural0", "kural1", "kurt"]
	Oyun.oldurulen = {"yilan": 12, "kok": 2}
	ar.panel.find_children("*", "Button", true, false).filter(func(b): return "/ %d" % Dusman.TUR.size() in b.text and "/ 18" not in b.text)[0].pressed.emit()
	await kare("defter")
	ar.panel.ac("kok")
	await kare("defter-yarim")
	ar.panel.ac_bolge(1)
	await kare("defter-bolge")
	ar.panel.geri()
	if not ar.panel is Kitap:
		hata += 1
		print("  HATA   defterden Kitap'a dönülmedi")
	ar.yabanci()
	await kare("yabanci")
	ar.yardim(ar.kapat)
	await kare("yardim")
	ar.zafer_paneli()
	await kare("zafer")
	Oyun.kaydet()
	ar.ekran_ac(AnaMenu.new())
	await kare("menu-kayitli")
	ar.kapat()
	for e: Onsoz in [Onsoz.new(), SonEkrani.new(), DususEkrani.new()]:
		ar.ekran_ac(e)
		for k in e.sayfa.size():
			await sn(0.9)
			await kare("%s-%d" % ["son" if e is SonEkrani else "dusus" if e is DususEkrani else "onsoz", k + 1])
			if k < e.sayfa.size() - 1: e.ileri()
		ar.kapat()
	Oyun.inise_basla()
	Oyun.okunan = []
	ana._kur(false)
	await sn(2.2)
	await kare("lore")
	ar.kapat()
	await sn(1.5)
	ana.dunya.oyuncu.kilit = true
	Oyun.ilkeler = ["kan", "kan", "ofke", "bereket"]
	await kare("zindan")
	ar.duraklat_paneli()
	await kare("durdu")
	ar.ilke_paneli(func(): pass)
	await kare("ilke")
	ar._ilke_birak("varlik", func(): pass)
	await kare("ilke-birak")
	ar.kapat()
	Oyun.kat = 1
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	ana._kur(false)
	await sn(0.3)
	ana.dunya.oyuncu.position = ana.dunya.boss_alani.get_center() + Vector2(0, 60)
	await sn(3.0)
	await kare("boss")
	ana.dunya.boss.vurul(99999, Vector2.ZERO, 0)
	await sn(4.5)
	if ar.panel: ar.kapat()
	await kare("kat-bitti")
	Oyun.gecide_basla()
	Oyun.lanetler = ["evre", "hava"]
	ana._kur(false)
	await sn(1.0)
	await kare("gecit")
	print("TUR %s: %d hata" % ["TAMAM" if hata == 0 else "BİTTİ", hata])
	get_tree().quit(1 if hata else 0)
