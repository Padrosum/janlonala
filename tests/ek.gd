extends "res://tests/akis.gd"
## Yan dövüşler (Oyun.EK) ve telefonun ışık emniyeti.  godot --headless --fixed-fps 60 -- --ek

func _gir(i: int) -> Boss:
	ana.arayuz.ek_sor()
	ana.arayuz.panel.find_children("*", "Button", true, false)[i].pressed.emit()
	await sn(1.7)
	return ana.dunya.boss

func _uyandir() -> void:
	var w: Dunya = ana.dunya
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 60)
	await sn(0.4)

func _dugme(ad: String) -> Button:
	for d in ana.arayuz.panel.find_children("*", "Button", true, false): if d.text.begins_with(ad): return d
	return null

func _kos() -> void:
	Oyun.yeni_oyun(1, "Ek", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.en_derin = Oyun.KAT_SAYISI - 1
	ana.arayuz.kapat()
	ana._kur(true)
	bak("sekiz boss düşmeden kapalı", not Oyun.ek_acik(0) and not Oyun.ek_acik(1) and not Oyun.ek_acik(2))
	ana.arayuz.kapi_paneli()
	bak("kapıda Yankılar düğmesi yok", _dugme("Echoes") == null)
	Oyun.yenilen = Oyun.KATLAR.map(func(k): return k.boss)
	Oyun.ruh = 777
	ana.arayuz.kapi_paneli()
	bak("sekiz bosstan sonra açık, Yokluk gizli", _dugme("Echoes") != null and Oyun.ek_acik(1) and not Oyun.ek_acik(2))
	for i in 2:
		var b := await _gir(i)
		var ad: String = Oyun.EK[i].boss
		bak("%s: arenası kuruldu" % ad, b.tur == ad and ana.dunya.arena.tur == ad and Oyun.ek == i and b.ozel != null)
		await _uyandir()
		Oyun.can = 0.5
		ana.dunya.oyuncu.yenilmez = 0
		ana.dunya.oyuncu.hasar_al(50, Vector2.ZERO)
		await sn(6.2)
		bak("%s: ölünce bir şey gitmez" % ad, ana.dunya.esik and Oyun.ruh == 777 and Oyun.kalinti.is_empty() and Oyun.olum == 0 and Oyun.ek == -1 and _dugme("Again") != null)
		for kez in 2:
			b = await _gir(i)
			await _uyandir()
			var kul := Oyun.kul
			b.can = 1
			b.evre = 2
			b.korun = 0
			b.vurul(999999, Vector2.ZERO, 0)
			await sn(3.2)
			var g := get_tree().get_nodes_in_group("etkilesim").filter(func(x): return x.tur == "ganimet").size()
			bak("%s: %d. zaferde ödül %s" % [ad, kez + 1, "var" if kez == 0 else "yok"], (g == 2 and Oyun.kul == kul + 120) if kez == 0 else (g == 0 and Oyun.kul == kul))
			bul("merdiven").kullan()
			await sn(1.7)
			bak("%s: eşiğe dönüldü" % ad, ana.dunya.esik and ad in Oyun.yenilen and Oyun.ruh == 777 and _dugme("Back to the Threshold") != null)
	# Yeni Oyun+: Lucifer'in altında Yokluk
	for kazan: bool in [false, true]:
		Oyun.dongu = 1
		Oyun.en_derin = Oyun.KAT_SAYISI - 1
		Oyun.sira = Oyun.SIRA.duplicate()
		ana.arayuz.kapat()
		Oyun.inise_basla(false, Oyun.KAT_SAYISI - 1)
		Oyun.ilke_sec("ofke")
		ana._kur(false)
		ana.arayuz.kapat()
		await _uyandir()
		var l: Boss = ana.dunya.boss
		for i in 3:
			l.korun = 0
			l.vurul(999999, Vector2.ZERO, 0)
		await sn(3.2)
		bul("merdiven").kullan()
		await sn(1.7)
		bak("Lucifer'den sonra Yokluk geldi, ilkeler sürüyor", ana.dunya.boss != null and ana.dunya.boss.tur == "yokluk" and Oyun.ilkeler == ["ofke"] and Oyun.dongu == 2)
		await _uyandir()
		if kazan:
			ana.dunya.boss.vurul(999999, Vector2.ZERO, 0)
			await sn(3.2)
			bul("merdiven").kullan()
			await sn(1.7)
		else:
			ana.vazgec()
			await sn(1.7)
		bak("Yokluk %s: zafer ekranı yine açılır" % ("devrildi" if kazan else "kaldı"), ana.dunya.esik and Oyun.ek == -1 and Oyun.ilkeler.is_empty() and _dugme("New Game+2") != null and ("yokluk" in Oyun.yenilen) == kazan)
	bak("Yokluk artık kapıdan seçilir", Oyun.ek_acik(2))
	bak("kayıt yan dövüşleri hatırlıyor", Oyun.yukle(1) and "tufan" in Oyun.yenilen and Oyun.ek_acik(2))
	# telefonda düşük kare hızı
	Oyun.ayar.isik_secildi = false
	for i in 4: ana.isik_gozle(25, 1.0)
	for i in 3: ana.isik_gozle(60, 1.0)
	bak("kısa takılma ışığı kapatmaz", Oyun.ayar.isik)
	for i in 6: ana.isik_gozle(25, 1.0)
	bak("süren yavaşlık kapatır", not Oyun.ayar.isik and Oyun.ayar.isik_secildi)
	print("EK: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
