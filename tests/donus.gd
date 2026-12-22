extends "res://tests/akis.gd"
## Menü "Geri" düğmeleri ve zindandan dönüş.  godot --headless -- --donus [--foto=/klasor]
## Düğmelere gerçekten basar; ekranlara arka kapıdan girmez.

func bas(yazi: String) -> bool:
	for b in ana.arayuz.panel.find_children("*", "Button", true, false):
		if b.text.begins_with(yazi) and not b.disabled:
			b.pressed.emit()
			return true
	return false

func esc() -> void:
	var o := InputEventAction.new()
	o.action = "duraklat"
	o.pressed = true
	Input.parse_input_event(o)

func foto(ad: String) -> void:
	if Oyun.arg.has("foto"): get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Oyun.arg.foto, ad])

func _kos() -> void:
	var ar = ana.arayuz
	await sn(0.2)
	for e in ["Kitap", "Ayarlar"]:
		for yol in ["düğme", "Esc"]:
			bas(e)
			await sn(0.1)
			var acildi: bool = not ar.panel is AnaMenu
			if yol == "Esc": esc()
			else: bas("Geri")
			await sn(0.1)
			bak("%s açılıp %s ile geri döndü" % [e, yol], acildi and ar.panel is AnaMenu)
	bas("Yeni Oyun")
	bas("Geri")
	bak("Yeni Oyun > Geri", bas("Yeni Oyun"))
	bas("1.")
	await sn(0.1)
	bas("Vazgeç")
	await sn(0.1)
	bak("Karakter yaratma > Vazgeç", ar.panel is AnaMenu)
	bas("Yeni Oyun")
	bas("1.")
	await sn(0.1)
	bas("Uyan")
	await sn(1.6)
	bas("Geç")
	for e in ["Kitap", "Ayarlar", "Nasıl"]:
		esc()
		await sn(0.1)
		bas(e)
		await sn(0.1)
		bas("Tamam" if e == "Nasıl" else "Geri")
		await sn(0.1)
		bak("Duraklat > %s > geri" % e, bas("Devam et"))
	# girişten dönüş
	bul("kapi").kullan()
	await sn(1.7)
	Oyun.ruh = 300
	Oyun.ilke_sec("ofke")
	await sn(3.0)
	foto("giris")
	bul("cikis").kullan()
	bak("Kal deyince kalındı", bas("Kal") and Oyun.iniste)
	bul("cikis").kullan()
	bas("Dön")
	await sn(1.7)
	bak("girişten dönüş: ruhlar seninle, iniş bitti", ana.dunya.esik and Oyun.ruh == 300 and Oyun.devam.is_empty() and Oyun.ilkeler.is_empty() and Oyun.olum == 0)
	# boss sonrası dönüş ve devam
	bul("kapi").kullan()
	await sn(1.7)
	Oyun.ilke_sec("ofke")
	var w: Dunya = ana.dunya
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 50)
	await sn(0.3)
	w.boss.vurul(99999, Vector2.ZERO, 0)
	await sn(3.4)
	var c := get_tree().get_nodes_in_group("etkilesim").filter(func(n): return n.tur in ["cikis", "merdiven"])
	bak("boss sonrası: iki çıkış, bir iniş", c.filter(func(n): return n.tur == "cikis").size() == 2 and c.size() == 3)
	bak("çıkışlar yürünür zeminde", c.all(func(n): return w.z.gecilir(w.hucre(n.position))))
	bak("merdivenler zeminin üstünde çiziliyor", c.all(func(n): return n.z_index > w._karo.z_index))
	foto("boss")
	var r := Oyun.ruh
	c.filter(func(n): return n.tur == "cikis" and w.boss_alani.has_point(n.position))[0].kullan()
	bas("Dön")
	await sn(1.7)
	bak("boss sonrası dönüş", ana.dunya.esik and Oyun.ruh == r)
	bak("devam kaydedildi ve yüklendi", Oyun.yukle(1) and Oyun.devam == {kat = 1, ilkeler = ["ofke"], dirildi = false} and Oyun.ruh == r)
	bul("kapi").kullan()
	foto("kapi")
	bas("Devam et")
	await sn(1.7)
	bak("2. kattan ilkelerle devam", Oyun.iniste and Oyun.kat == 1 and Oyun.ilkeler == ["ofke"] and Oyun.devam.is_empty())
	print("DÖNÜŞ: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
