extends "res://tests/akis.gd"
## Menü "Back" düğmeleri ve zindandan dönüş.  godot --headless -- --donus [--foto=/klasor]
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
	for e in ["Book", "Settings"]:
		for yol in ["düğme", "Esc"]:
			bas(e)
			await sn(0.1)
			var acildi: bool = not ar.panel is AnaMenu
			if yol == "Esc": esc()
			else: bas("Back")
			await sn(0.1)
			bak("%s açılıp %s ile geri döndü" % [e, yol], acildi and ar.panel is AnaMenu)
	bas("New Game")
	bas("Back")
	bak("Yeni Oyun > Geri", bas("New Game"))
	bas("1.")
	await sn(0.1)
	bas("Cancel")
	await sn(0.1)
	bak("Karakter yaratma > Vazgeç", ar.panel is AnaMenu)
	bas("New Game")
	bas("1.")
	await sn(0.1)
	bas("Awaken")
	await sn(1.6)
	bas("Skip")
	for e in ["Book", "Settings", "How"]:
		esc()
		await sn(0.1)
		bas(e)
		await sn(0.1)
		bas("Got it" if e == "How" else "Back")
		await sn(0.1)
		bak("Duraklat > %s > geri" % e, bas("Resume"))
	# girişten dönüş
	bul("kapi").kullan()
	await sn(1.7)
	bak("ilk inişte mit parçası okundu", ar.panel is Lore and Oyun.okunan == [0])
	await sn(2.3)
	foto("mit")
	bas("Walk on")
	Oyun.ruh = 300
	Oyun.ilke_sec("ofke")
	await sn(3.0)
	foto("giris")
	bul("cikis").kullan()
	bak("Kal deyince kalındı", bas("Stay") and Oyun.iniste)
	bul("cikis").kullan()
	bas("Return")
	await sn(1.7)
	bak("girişten dönüş: ruhlar seninle, iniş bitti", ana.dunya.esik and Oyun.ruh == 300 and Oyun.devam.is_empty() and Oyun.ilkeler.is_empty() and Oyun.olum == 0)
	# bekçi, sonraki kat, dönüş ve kat seçimi
	bul("kapi").kullan()
	await sn(1.7)
	bak("aynı parça ikinci kez çıkmadı", ar.panel == null and Oyun.iniste)
	Oyun.ilke_sec("ofke")
	var w: Dunya = ana.dunya
	for x in get_tree().get_nodes_in_group("dusman"):
		if x.elit and w.boss_alani.has_point(x.position): x.vurul(99999, Vector2.ZERO, 0)
		else: x.free()
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 40)
	await sn(1.2)
	var c := get_tree().get_nodes_in_group("etkilesim").filter(func(n): return n.tur in ["cikis", "merdiven"])
	bak("bekçi sonrası: iki çıkış, bir iniş, yürünür zeminde", c.filter(func(n): return n.tur == "cikis").size() == 2 and c.size() == 3 and c.all(func(n): return w.z.gecilir(w.hucre(n.position)) and n.z_index > w._karo.z_index))
	foto("bekci")
	bul("merdiven").kullan()
	await sn(1.7)
	bas("Walk on")
	bak("2. katta boss var", Oyun.kat == 1 and ana.dunya.boss != null and Oyun.okunan == [0, 1])
	w = ana.dunya
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 50)
	await sn(0.3)
	w.boss.vurul(99999, Vector2.ZERO, 0)
	await sn(3.4)
	foto("boss")
	var r := Oyun.ruh
	get_tree().get_nodes_in_group("etkilesim").filter(func(n): return n.tur == "cikis" and w.boss_alani.has_point(n.position))[0].kullan()
	bas("Return")
	await sn(1.7)
	bak("boss sonrası dönüş", ana.dunya.esik and Oyun.ruh == r)
	bak("devam ve kat kaydı kayıttan döndü", Oyun.yukle(1) and Oyun.devam == {kat = 2, ilkeler = ["ofke"], dirildi = false, lanetler = []} and Oyun.en_derin == 2 and Oyun.ruh == r)
	bul("kapi").kullan()
	bak("kapı kat seçtiriyor: üçü açık, dördüncüsü kapalı", ar.panel is KatSec and not bas("Floor 4"))
	await sn(0.2)
	foto("kapi")
	bas("Where you")
	await sn(1.7)
	bas("Walk on")
	bak("3. kattan ilkelerle devam", Oyun.iniste and Oyun.kat == 2 and Oyun.ilkeler == ["ofke"] and Oyun.devam.is_empty())
	ana.vazgec()
	await sn(1.7)
	bul("kapi").kullan()
	bas("Floor 2")
	await sn(1.7)
	bak("seçilen kata inildi", Oyun.iniste and Oyun.kat == 1 and Oyun.ilkeler.is_empty() and ana.dunya.boss.tur == "fisilti")
	print("DÖNÜŞ: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
