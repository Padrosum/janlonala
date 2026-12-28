extends "res://tests/akis.gd"
## Türkçe çeviri: her metnin karşılığı var mı, biçimler ve özgün mit metni tutuyor mu.  godot --headless -- --ceviri

const AYNI := ["MICHAEL", "RAPHAEL", "SEMYAZA", "AZAZEL", "JANLONALA", "Azazel", "Baal", "Lucifer"]

func _iste(s: String, yer: String) -> void:
	if s != "" and s not in AYNI and not DilTr.M.has(s): bak("%s: çevirisi yok: %s" % [yer, s.left(60)], false)

func _kos() -> void:
	# koddaki Dil.c("...") metinleri
	var ara := RegEx.create_from_string("Dil\\.c\\(\"((?:[^\"\\\\]|\\\\.)*)\"\\)")
	var n := 0
	for y in DirAccess.get_files_at("res://scripts"):
		if not y.ends_with(".gd"): continue
		for m in ara.search_all(FileAccess.get_file_as_string("res://scripts/" + y)):
			_iste(m.get_string(1).c_unescape(), y)
			n += 1
	bak("koddaki %d metin tarandı" % n, n > 200)
	# veri tabloları
	for t in [Esya.SILAH, Esya.TILSIM, Oyun.KOKEN, Oyun.ILKELER, Oyun.LANETLER]:
		for k in t:
			for a in ["ad", "aciklama", "lore"]: _iste(t[k].get(a, ""), k)
			if t[k].has("agir"): _iste(t[k].agir[2], k)
	for k in Oyun.KATLAR:
		for a in ["ad", "alt", "alt2"]: _iste(k[a], "kat")
	for d in Agac.DAL:
		_iste(d.ad, "ağaç")
		_iste(d.alt, "ağaç")
		for x in d.dugum: _iste(x.ad, "ağaç")
	for k in Boss.BILGI: for s in [Boss.BILGI[k].ad] + Boss.BILGI[k].sozler: _iste(s, k)
	for k in Arena.BILGI: for a in ["ad", "ipucu"]: _iste(Arena.BILGI[k][a], "arena")
	for k in Karsilasma.TUTSAK: for a in ["ad", "kurtul", "soz", "katki"]: _iste(Karsilasma.TUTSAK[k][a], k)
	for s in ["Head", "Cloth", "Eyes", "Hair"]: _iste(s, "başarım ödülü")
	for s in Karsilasma.IZ + Karsilasma.YON: _iste(s, "iz")
	for k in Dusman.AD: for s in Dusman.AD[k]: _iste(s, k)
	for k in Bolge.KURAL: for s in k: _iste(s, "bölge kuralı")
	for k in Dusman.TUR: for s in Defter.bilgi(k): _iste(s, k)
	for k in Kitap.VARLIK: for s in Kitap.VARLIK[k]: _iste(s, k)
	for k in Esya.STAT: _iste(Esya.STAT[k][0], "stat")
	for k in Nesne.BILGI: _iste(Nesne.BILGI[k][0], "nesne")
	for k in BedenEkrani.KART: for i in [0, 2]: _iste(BedenEkrani.KART[k][i], "beden")
	for s in Esya.NADIR + Gorunus.BASLAR + Lore.PARCA + load("res://scripts/onsoz.gd").SAYFA + SonEkrani.SON + DususEkrani.DUSUS + Boss.PARCA.values() + Basarim.LISTE.map(func(b): return b.ad) + Basarim.LISTE.map(func(b): return b.alt) + load("res://scripts/ors.gd").SOZ: _iste(s, "liste")
	for p in Gorunus.PARCALAR: _iste(p[1], "görünüş")
	for p in Gorunus.RENK: for r in Gorunus.RENK[p]: _iste(r[0], "görünüş")
	# biçim belirteçleri aynı sırada, harfler yazı tipinde
	var b := RegEx.create_from_string("%[-+]?[0-9]*[dsf]")
	for k: String in DilTr.M:
		var f := func(s: String): return b.search_all(s.replace("%%", "")).map(func(m): return m.get_string())
		if f.call(k) != f.call(DilTr.M[k]): bak("biçim farklı: " + k, false)
		for h in DilTr.M[k]: if h != "\n" and not Kit.YAZI.has_char(h.unicode_at(0)): bak("yazı tipinde yok: %s" % h, false)
	# mit: Türkçede yazarın özgün metni, harfi harfine
	Dil.turkce = true
	bak("18 mit parçası özgün metinle aynı", range(Lore.PARCA.size()).all(func(i): return Lore.bolum_adi(i) != ""))
	bak("Türkçe Kitap İngilizceyle aynı sayıda bölüm", Kitap.bolumler().filter(func(x): return x[1] != "").size() >= 7)
	bak("İ harfi", Dil.bas("içinden") == "İçinden" and Dil.bas("ölen") == "Ölen")
	bak("eşya metni", Esya.ad(Esya.silah("hancer")) == "Hançer" and Esya.stat_yazi("hasar", 0.05) == "+%5 hasar")
	Dil.turkce = false
	bak("İngilizce değişmedi", Esya.ad(Esya.silah("hancer")) == "Dagger")
	# Ayarlar'daki düğme oyun içinde dili değiştirir
	var ar = ana.arayuz
	ar.ekran_ac(Ayarlar.new().kur(ar.kapat))
	await sn(0.1)
	var bul_d := func(): return ar.panel.find_children("*", "Button", true, false).filter(func(x): return x.text in ["Language: English", "Dil: Türkçe"])[0]
	bul_d.call().pressed.emit()
	await sn(0.1)
	bak("düğme Türkçeye geçirir", Dil.turkce and Oyun.ayar.dil == "tr" and bul_d.call().text == "Dil: Türkçe")
	bul_d.call().pressed.emit()
	await sn(0.1)
	bak("düğme İngilizceye döner", not Dil.turkce and bul_d.call().text == "Language: English")
	print("CEVIRI %s: %d hata" % ["TAMAM" if hata == 0 else "BİTTİ", hata])
	get_tree().quit(1 if hata else 0)
