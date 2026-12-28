extends "res://tests/akis.gd"
## Sonsuz İniş (ikiz bosslar, ruh hesabı, rekor), başarımlar ve dokuzuncu bölgenin kayıt göçü.  godot --headless --fixed-fps 60 -- --sonsuz

func _dugme(ad: String) -> Button:
	for d in ana.arayuz.panel.find_children("*", "Button", true, false): if d.text.begins_with(ad): return d
	return null

func _gir() -> void:
	ana.arayuz.kapi_paneli()
	_dugme("Endless").pressed.emit()
	await sn(0.1)
	_dugme("Begin").pressed.emit()
	await sn(1.7)

func _devir(b: Boss) -> void:
	for i in 3:
		if not is_instance_valid(b) or b.oldu: return
		b.korun = 0
		b.vurul(9999999, Vector2.ZERO, 0)

func _kos() -> void:
	# --- eski kayıtlar: sekiz bölgeden dokuza
	var yaz := func(m: String):
		var f := FileAccess.open(Oyun.yol(3), FileAccess.WRITE)
		f.store_string(m)
		f.close()
	yaz.call('{"surum":4,"isim":"Eski","koken":"tas","ruh":5,"kalinti":{"kat":15,"ruh":40},"devam":{"kat":14,"ilkeler":[],"dirildi":false},"sira":[3,1,2,0,4,5,6,7],"dongu":1,"en_derin":15,"yenilen":["fisilti","kayin","canavar","nephilim","kule","azazel","baal","lucifer"],"okunan":[0,15],"silahlar":[{"t":"silah","ad":"gurz","nadir":0,"sv":0,"oz":[],"yuva":[]},null]}')
	bak("sekiz bölgeli kayıt açıldı", Oyun.yukle(3) and Oyun.sira == [3, 1, 2, 0, 4, 5, 6, 8, 7])
	bak("Lucifer'in önündeki yer Lucifer'in önünde kaldı", Oyun.en_derin == 17 and Oyun.devam.kat == 16 and Oyun.kalinti.kat == 17)
	bak("açılmış geçit kapanmadı", Oyun.gecit_acik() and Oyun.sonsuz_acik())
	Basarim.acik = []
	Basarim.yukle()
	bak("eski zafer başarımı verdi, eksikler kapalı", "lucifer" in Basarim.acik and "dokuz" not in Basarim.acik and "baba" not in Basarim.acik)
	Basarim.acik = []
	Basarim.tara({surum = 4, gecit_en = {boss = 8, sure = 1000.0}}, true)
	bak("eski sürümün tam geçidi sayılır", "gecit" in Basarim.acik and "gecit_hizli" in Basarim.acik)
	Basarim.acik = []
	Basarim.tara({surum = 5, gecit_en = {boss = 8, sure = 1000.0}}, true)
	bak("yeni sürümde sekiz boss yetmez", "gecit" not in Basarim.acik)
	Oyun.sil(3)
	# --- ödül tablosu
	for p in Gorunus.PARCALAR:
		for i in Gorunus.secenek_sayisi(p[0]):
			var ilk: int = {bas = 5, pelerin = 8, atki = 8, ten = 99, sac = 6, goz = 6}[p[0]]
			if (Basarim.kilit(p[0], i) != "") != (i >= ilk): bak("kilit tablosu %s %d" % [p[0], i], false)
	var oduller := Basarim.LISTE.map(func(b): return str(b.odul))
	bak("her başarımın ödülü ayrı", oduller.all(func(x): return oduller.count(x) == 1))
	Basarim.acik = []
	var temiz := true
	for i in 200:
		var g := Gorunus.rastgele()
		for p: String in g: temiz = temiz and Basarim.acik_mi(p, g[p])
	bak("rastgele görünüş kilitli parça seçmez", temiz)
	# --- yeni oyun, ayna
	Oyun.yeni_oyun(1, "Sonsuz", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.en_derin = Oyun.KAT_SAYISI - 1
	ana.arayuz.kapat()
	ana._kur(true)
	ana.arayuz.kapi_paneli()
	bak("Lucifer düşmeden kapıda Sonsuz yok", _dugme("Endless") == null)
	var y: Yaratici = Yaratici.new().kur(1, true)
	ana.arayuz.ekran_ac(y)
	y.g.bas = 5
	y.tazele()
	bak("kilitli taç görünür ama kaydedilemez", y._tamam.disabled and "Lucifer" in y._kilit.text)
	Basarim.ver("lucifer")
	y.tazele()
	bak("başarım açınca giyilir", not y._tamam.disabled and y._kilit.text == "")
	y.bitir()
	bak("taç kayda geçti", Oyun.gorunus.bas == 5)
	bak("dosyaya yazıldı", FileAccess.get_file_as_string(Basarim.yol()).contains("lucifer"))
	ana.arayuz.ekran_ac(Basarimlar.new().kur(ana.arayuz.kapat))
	await sn(0.2)
	ana.arayuz.kapat()
	# --- iniş
	Oyun.yenilen = ["lucifer"]
	Oyun.ruh = 1000
	Oyun.kalinti = {kat = 0, ruh = 50}
	var eski := [Oyun.en_derin, Oyun.devam.duplicate(), Oyun.sira.duplicate(), Oyun.olum, Oyun.dongu]
	await _gir()
	bak("sonsuz iniş başladı", Oyun.sonsuz and Oyun.kat == 0 and not ana.dunya.esik and ana.dunya.z.bolge == Oyun.bolge() and not Oyun.son_kat())
	bak("eski ruhların yeri burada çıkmaz", bul("kalinti") == null)
	bak("zorluk Lucifer'in üstünden başlar", Oyun.derinlik() >= 2.2)
	var turler := {}
	for i in 10:
		var w: Dunya = ana.dunya
		if Oyun.kat != i or ana.arayuz.panel != null: bak("sonsuz %d. kat (kat %d, panel %s)" % [i + 1, Oyun.kat, ana.arayuz.panel], false)
		turler[Oyun.bolge()] = true
		w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 60)
		w.oyuncu.yenilmez = 999
		await sn(0.4)
		if i % 2 == 0:
			for x in get_tree().get_nodes_in_group("dusman"): if x.elit and w.boss_alani.has_point(x.position): x.vurul(9999999, Vector2.ZERO, 0)
			await sn(0.8)
		else:
			bak("%d. kat: %s%s" % [i + 1, w.boss.tur, " + " + w.ikiz.tur if w.ikiz else ""], (w.ikiz != null) == (i >= 7) and w.boss.uyanik)
			if w.ikiz:
				var bir := w.boss
				var iki := w.ikiz
				if iki.tur == bir.tur or not iki.uyanik or iki.ozel != null or iki.global_position.distance_to(bir.global_position) < 20: bak("ikiz kurulumu", false)
				var once := [bir.global_position, iki.global_position]
				await sn(3.0)
				bak("ikizler dövüşüyor, odadan çıkmıyor", w.boss_alani.grow(14).has_point(bir.global_position) and w.boss_alani.grow(14).has_point(iki.global_position) and once != [bir.global_position, iki.global_position])
				_devir(bir if i == 7 else iki)
				await sn(0.5)
				bak("biri düşünce kat bitmez", not w.kat_bitti and w.ikiz == null and w.boss == (iki if i == 7 else bir) and ana.arayuz.boss == w.boss and w.arena.boss == w.boss and bul("merdiven") == null)
			_devir(w.boss)
			await sn(3.4)
		if not w.kat_bitti or bul("merdiven") == null: bak("%d. katın yolu açıldı" % (i + 1), false)
		if i < 9:
			bul("merdiven").kullan()
			await sn(1.8)
	bak("bölgeler değişiyor", turler.size() >= 5)
	bak("ikiz başarımı", "ikiz" in Basarim.acik and "sonsuz10" in Basarim.acik and "sonsuz20" not in Basarim.acik)
	bak("rekor 10", Oyun.sonsuz_en == 10)
	bak("asıl iniş kaydına dokunmadı", eski == [Oyun.en_derin, Oyun.devam, Oyun.sira, Oyun.olum, Oyun.dongu] and Oyun.kalinti == {kat = 0, ruh = 50})
	# --- çıkıştan dönmek hepsini, ölmek yarısını bırakır
	Oyun.ruh = 5000
	bul("cikis").kullan()
	await sn(0.3)
	if ana.arayuz.panel: ana.arayuz.panel.find_children("*", "Button", true, false)[0].pressed.emit()
	await sn(1.8)
	bak("çıkıştan dönünce ruhlar tam", ana.dunya.esik and not Oyun.sonsuz and Oyun.ruh == 5000 and _dugme("Again") != null)
	_dugme("Again").pressed.emit()
	await sn(1.8)
	bak("Yeniden baştan başlatır", Oyun.sonsuz and Oyun.kat == 0)
	Oyun.ruh = 6000
	Oyun.kaydet()
	bak("yarıda kapatılan kayıt da yarısını tutar", int(Oyun.ozet(1).ruh) == 5500 and int(Oyun.ozet(1).sonsuz_en) == 10)
	Oyun.can = 0.5
	ana.dunya.oyuncu.yenilmez = 0
	ana.dunya.oyuncu.hasar_al(50, Vector2.ZERO)
	await sn(6.4)
	bak("ölünce yarısı kalır", ana.dunya.esik and Oyun.ruh == 5500 and not Oyun.sonsuz and Oyun.sonsuz_en == 10 and Oyun.olum == eski[3] and Oyun.kalinti == {kat = 0, ruh = 50})
	bak("kayıttan rekor döner", Oyun.yukle(1) and Oyun.sonsuz_en == 10 and Oyun.gorunus.bas == 5)
	print("SONSUZ BİTTİ: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
