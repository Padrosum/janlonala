extends "res://tests/akis.gd"
## Sekiz boss, her saldırı iki evrede, zafer ve Yeni Oyun+.  godot --headless --fixed-fps 60 -- --bosslar

func _kos() -> void:
	Oyun.yeni_oyun(1, "Boss", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(16)
	Oyun.inise_basla()
	ana.arayuz.kapat()
	ana._kur(false)
	var gorulen := []
	for i in Oyun.KAT_SAYISI:
		await sn(0.2)
		var w: Dunya = ana.dunya
		if i % 2 == 0:
			var bk: Array = w.z.dusmanlar.filter(func(x): return x.get("bekci", false))
			bak("%d. kat bosssuz, bekçi %s, bölge %s" % [i + 1, bk[0].tur, Oyun.kat_bilgi().ad], w.boss == null and bul("merdiven") == null and w.z.dusmanlar.all(func(x): return x.tur in Zindan.HAVUZ[i / 2] + [Zindan.ELIT[i / 2]]))
			for x in get_tree().get_nodes_in_group("dusman"):
				if x.elit and w.boss_alani.has_point(x.position): x.vurul(99999, Vector2.ZERO, 0)
			await sn(0.8)
			bak("bekçi düşünce yol açıldı", bul("merdiven") != null and w.kat_bitti and Oyun.en_derin == i + 1)
			bul("merdiven").kullan()
			await sn(1.7)
			continue
		var b: Boss = w.boss
		gorulen.append(b.tur)
		w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 60)
		await sn(1.6)
		bak("%d. kat %s uyandı, can %d" % [i + 1, b.tur, b.can_en], b.uyanik and is_equal_approx(b.can_en, b.b.can))
		for p in b.b.saldirilar:
			for q in b.b.saldirilar:
				for uzak in [10.0, 200.0]:
					b.son_saldiri = p
					b.onceki = q
					if b._secenek(uzak).is_empty() or p in b._secenek(uzak): bak("%s: %s/%s sonrası %d uzakta saldırı seçemiyor" % [b.tur, q, p, uzak], false)
		for e in [1, 2]:
			b.evre = e
			for s: String in b.b.saldirilar:
				Oyun.can = Oyun.can_max()
				w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 60)
				b.sersem = 0
				b.atilma_h = 0
				b.pt = 0
				b.plan = []
				b.call("_s_" + s)
				var iz := 0
				var bekle := 0
				while not b.plan.is_empty() and bekle < 600:
					await get_tree().physics_frame
					Oyun.can = Oyun.can_max()
					bekle += 1
					iz = maxi(iz, w.ust.get_children().filter(func(m): return m is Mermi).size() + w.alt.get_children().filter(func(m): return m is Tehlike).size() + get_tree().get_nodes_in_group("dusman").size() - 1)
				if iz == 0 or not b.plan.is_empty() or not w.boss_alani.grow(12).has_point(b.position):
					bak("%s / %s evre %d: iz %d, kare %d, konum %s" % [b.tur, s, e, iz, bekle, b.position], false)
				for d in get_tree().get_nodes_in_group("dusman"):
					if d is Dusman: d.free()
		b.evre = 1
		b.sersem = 0
		b.can = b.can_en
		b.vurul(5000, Vector2.ZERO, 0)
		if b.evre != 2 or not is_equal_approx(b.can, b.can_en * 0.499): bak("%s tek vuruşta evre atlamaz" % b.tur, false)
		if b.tur == "lucifer":
			b.korun = 0
			b.vurul(5000, Vector2.ZERO, 0)
			bak("Lucifer son nefes", b.son_nefes and not b.oldu and is_equal_approx(b.can, b.can_en * 0.249))
		b.vurul(999999, Vector2.ZERO, 0)
		await sn(3.2)
		var g := get_tree().get_nodes_in_group("etkilesim").filter(func(x): return x.tur == "ganimet" and w.boss_alani.has_point(x.position)).map(func(x): return x.esya.ad)
		var ozel: String = Oyun.BOSS_SILAH.get(gorulen[-1], Oyun.BOSS_TILSIM.get(gorulen[-1], [""])[0])
		bak("%s devrildi, ganimeti %s" % [gorulen[-1], ozel], ozel in g)
		bul("merdiven").kullan()
		await sn(1.7)
	bak("ilk oyun sırası mitin sırası", gorulen == Oyun.KATLAR.map(func(k): return k.boss))
	bak("zafer: Yeni Oyun+1, kat kaydı sıfırlandı", ana.dunya.esik and Oyun.dongu == 1 and Oyun.en_derin == 0 and Oyun.yenilen.size() == 8)
	var d: Button = ana.arayuz.panel.find_children("*", "Button", true, false)[0]
	bak("panelde Yeni Oyun+ düğmesi", d.text.begins_with("New Game+1"))
	d.pressed.emit()
	await sn(1.7)
	bak("Yeni Oyun+ başladı", Oyun.iniste and Oyun.kat == 0 and ana.dunya.z.bolge == Oyun.sira[0])
	var s1 := Oyun.sira.duplicate()
	s1.sort()
	bak("sıra karışık, her boss bir kez", Oyun.sira != range(8) and s1 == range(8))
	var ilk := {}
	for i in 200:
		Oyun._sirala()
		ilk[Oyun.sira[0]] = true
	bak("ilk kata her boss gelebiliyor", ilk.size() == 8)
	var s2 := Oyun.sira.duplicate()
	Oyun.devam = {kat = 5, ilkeler = [], dirildi = false}
	Oyun.kaydet()
	Oyun.sira = range(8)
	bak("karışık sıra ve devam kayıttan döndü", Oyun.yukle(1) and Oyun.sira == s2 and Oyun.devam.kat == 5 and Oyun.dongu == 1)
	Oyun.inise_basla(true)
	bak("devam edince sıra değişmedi", Oyun.sira == s2 and Oyun.kat == 5)
	print("BOSSLAR: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
