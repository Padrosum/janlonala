extends "res://tests/akis.gd"
## Lanetli sandık, tutsaklar, okunan izler: gerçek zindanda, nesnelerin kendisiyle.  godot --headless --fixed-fps 60 -- --karsilasma [--foto2=/klasör]

func _dugme(yazi: String) -> void:
	for b in ana.arayuz.panel.find_children("*", "Button", true, false): if b.text.begins_with(Dil.c(yazi)):
		b.pressed.emit()
		return
	bak("düğme yok: " + yazi, false)

func _kat(kat: int, tohum: int) -> void:
	Oyun.kat = kat
	Oyun.tohum = tohum
	ana._kur(false)
	ana.arayuz.kapat()
	await sn(0.2)
	ana.dunya.oyuncu.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}

func _yanina(n: Node2D) -> void:
	ana.dunya.oyuncu.position = n.position + Vector2(0, 18)
	ana.dunya.kamera.position = ana.dunya.oyuncu.position
	await sn(0.3)

func _foto(ad: String) -> void:
	if not Oyun.arg.has("foto2"): return
	ana.arayuz.cizim.visible = ana.arayuz.panel != null or ad == "harita"      # kat adı figürleri örtmesin
	await sn(0.4)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Oyun.arg.foto2, ad])

func _kos() -> void:
	var ar = ana.arayuz
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.en_derin = Oyun.KAT_SAYISI - 1
	Oyun.inise_basla(false, 0)
	# --- iz ve tutsak
	var yonlu := 0
	for i in 9:
		await _kat(i * 2, 300 + i)
		var iz := bul("iz")
		bak("%d. katta iz var" % (i * 2 + 1), iz != null)
		if iz == null: continue
		var g: Dictionary = ana.dunya.z.gizli
		if g.is_empty(): continue
		yonlu += 1
		var f := Vector2(g.kapi - ana.dunya.z.iz)
		var y: String = Karsilasma.yon(ana.dunya.z)
		if ("north" in y and f.y >= 0) or ("south" in y and f.y <= 0) or ("east" in y and f.x <= 0) or ("west" in y and f.x >= 0): bak("yön yanlış %s %s" % [y, f], false)
		if y in ["north", "south"] and absf(f.x) > absf(f.y): bak("ana yön yanlış", false)
	bak("izler gizli odayı gösteriyor (%d)" % yonlu, yonlu >= 5)
	for k: String in Karsilasma.TUTSAK:
		var t: Dictionary = Karsilasma.TUTSAK[k]
		await _kat(t.bolge * 2, 41 + t.bolge)
		var n := bul("tutsak")
		bak("%s bölgesinde bekliyor" % k, n != null and n.kim == k)
		if n == null: continue
		var ayakta := ana.dunya.odada_dusman(n.global_position) as bool
		if ayakta:
			n.kullan()
			bak("düşman varken kilit açılmaz", ar.panel == null and k not in Oyun.kurtarilan)
		for d in get_tree().get_nodes_in_group("dusman"): if d is Dusman: d.free()
		await _yanina(n)
		await _foto("tutsak-" + k)
		bak("etkileşim ona gidiyor", ana.dunya.yakin_nesne() == n)
		ana.dunya.etkiles()
		await _foto("kurtuldu-" + k)
		bak("kurtuldu, sözünü söyledi", k in Oyun.kurtarilan and ar.panel != null)
		_dugme("Go. The stairs are clear.")
		await sn(1.8)
		bak("gitti, yolu boş", not is_instance_valid(n) and not ana.dunya.z.kati.has(ana.dunya.z.tutsak))
		await _kat(t.bolge * 2, 77)
		bak("bir daha çıkmıyor", bul("tutsak") == null)
	bak("katkılar işliyor", is_equal_approx(Oyun.stat("testi_g"), 0.15) and Oyun.stat("hasar") >= 0.04 and Oyun.stat("ruh") >= 0.1)
	await _kat(0, 303)
	var iz := bul("iz")
	await _yanina(iz)
	await _foto("iz")
	iz.kullan()
	bak("iz okundu, haritaya geçti", 0 in Oyun.izler and ana.dunya.iz_okundu and ar.panel != null)
	await _foto("iz-okundu")
	ar.kapat()
	await _foto("harita")
	# --- lanetli sandık: her laneti dene
	var goruldu := {}
	for i in 60:
		if goruldu.size() == 6: break
		var z := Zindan.uret(500 + i, 3, Oyun.bolge(3))
		if z.lanetli.x < 0 or goruldu.has(Oyun.LANETLER.keys()[(500 + i) % 6]): continue
		await _kat(3, 500 + i)
		var s := bul("lanetli")
		var l := Karsilasma.lanet(ana.dunya)
		var uyuyan: Dusman = get_tree().get_nodes_in_group("dusman").filter(func(d): return d is Dusman)[0]
		var hiz: float = uyuyan.v.hiz
		await _yanina(s)
		ana.dunya.oyuncu.yenilmez = 99
		if goruldu.is_empty(): await _foto("lanetli")
		s.kullan()
		if goruldu.is_empty(): await _foto("lanetli-panel")
		_dugme("Leave it closed")
		bak("kapalı bırakınca bir şey olmaz", Oyun.lanetler.is_empty() and s.etkin())
		var kul := Oyun.kul
		s.kullan()
		_dugme("Open it")
		await sn(0.3)
		var gan := bul("ganimet")
		bak("%s: gösterilen lanet geldi" % l, Oyun.lanetler == [l] and Oyun.kat_laneti == l and not s.etkin())
		bak("ganimet güçlü, kül geldi", gan != null and (gan.esya.nadir if gan.esya.t == "silah" else gan.esya.rutbe) >= 2 and Oyun.kul > kul)
		if l == "av": bak("av uyuyan düşmana da işledi", uyuyan.v.hiz > hiz * 1.1)
		if l == "ocak": bak("ocak söndü", bul("ocak").s.modulate == Nesne.SOGUK)
		goruldu[l] = true
		if goruldu.size() % 2:
			ana.sonraki_kat()
			await sn(1.6)
			ar.kapat()
		else:
			Oyun.esige_don(true)
			bak("lanet devam kaydına geçmez", Oyun.devam.lanetler.is_empty())
			Oyun.inise_basla()
		bak("%s: kat bitince kalktı" % l, Oyun.lanetler.is_empty() and Oyun.kat_laneti == "" and is_equal_approx(Oyun.stat("ruh"), 0.1))
	bak("altı lanetin altısı çıktı", goruldu.size() == 6)
	# --- kayıt, eşik, Kitap
	Oyun.inisi_bitir()
	Oyun.kaydet()
	Oyun.kurtarilan = []
	Oyun.izler = []
	Oyun.yukle(1)
	bak("kayıttan döndü", Oyun.kurtarilan.size() == 4 and Oyun.izler == [0] and is_equal_approx(Oyun.stat("testi_g"), 0.15))
	ana._kur(true)
	await sn(0.4)
	var ev := get_tree().get_nodes_in_group("etkilesim").filter(func(x): return x.tur == "sakin")
	bak("dördü eşikte", ev.size() == 4)
	await _foto("esik")
	for n in ev:
		ana.dunya.oyuncu.position = n.position + Vector2(0, -16)
		await sn(0.1)
		bak("%s ile konuşulur, yeri açık" % n.kim, ana.dunya.yakin_nesne() == n and ana.dunya.z.gecilir(ana.dunya.hucre(n.position)))
		n.kullan()
		if n.kim == "ozan": await _foto("esik-soz")
		ar.kapat()
	ar.ekran_ac(Kitap.new().kur(ar.kapat))
	var iz_d: Button = ar.panel.find_children("*", "Button", true, false).filter(func(b): return "/ 18" in b.text)[0]
	bak("Kitap'ta izler sayfası", not iz_d.disabled)
	iz_d.pressed.emit()
	await _foto("kitap")
	ar.kapat()
	Oyun.gecide_basla()
	bak("geçitte tutsak aranmaz", Karsilasma.bekleyen() == "")
	print("HATA %d" % hata if hata else "KARŞILAŞMA: 0 hata")
	get_tree().quit(1 if hata else 0)
