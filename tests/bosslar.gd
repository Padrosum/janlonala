extends "res://tests/akis.gd"
## Sekiz boss, her saldırı iki evrede, zafer ve Yeni Oyun+.  godot --headless --fixed-fps 60 -- --bosslar

## Her arenanın kendi kuralı gerçekten işliyor mu.
func _arena(w: Dunya, b: Boss) -> void:
	var a := w.arena
	var o := w.oyuncu
	var yer := func(h: Vector2i): return a.position + a._o(h)
	b.plan = [[9999.0, func(): pass]]             # boss beklesin
	b.atilma_h = 0
	b.sersem = 0
	b.evre = 1
	b.position = yer.call(Vector2i(10, 5))
	for m in w.ust.get_children(): if m is Mermi: m.free()
	for m in w.alt.get_children(): if m is Tehlike: m.free()
	Oyun.can = Oyun.can_max()
	o.yenilmez = 0
	match b.tur:
		"fisilti":
			Oyun.can = 10
			o.position = yer.call(Vector2i(3, 9))
			await sn(0.1)
			bak("meyve iyileştirir, bir kez", Oyun.can > 25 and a.meyveler.size() == 1)
		"kayin":
			b.position = yer.call(Vector2i(8, 4))
			b.atilma = Vector2(-290, 0)
			b.atilma_h = 0.55
			await sn(0.3)
			bak("kayaya çarpan Kayin sersemler", b.sersem > 1 and a.kayalar.size() == 3 and w.z.gecilir(a.bas + Vector2i(5, 4)))
		"canavar":
			o.position = yer.call(Vector2i(17, 8))
			await sn(0.2)
			bak("diken yaralar", Oyun.can < Oyun.can_max())
		"nephilim":
			b.evre = 2
			a._moloz = 0.1
			await sn(0.4)
			bak("2. evrede kule dökülür", w.alt.get_children().any(func(m): return m is Tehlike))
		"kule":
			o.position = yer.call(Vector2i(4, 3))
			var y1 := a.yuruyus()
			o.position = yer.call(Vector2i(4, 7))
			bak("kanda yavaş, köprüde değil", y1 < 0.6 and a.yuruyus() == 1.0)
		"azazel":
			a.muhur = 1
			a.muhur_t = 0
			a.durus = 0
			b.denge = 0
			o.position = yer.call(Arena.MUHUR[1])
			var c := b.can
			await sn(1.4)
			bak("mühür kırılınca gard sarsılır", a.muhur == -1 and b.can < c and b.denge > b.denge_esik * 0.2)
			a.muhur = 2
			a.muhur_t = 4.9
			a.durus = 0
			await sn(0.3)
			bak("kırılmayan mühür patlar", w.ust.get_children().any(func(m): return m is Mermi))
		"baal":
			a.t = 1.4
			o.position = yer.call(Vector2i(4, 3))
			await sn(0.2)
			var c1 := Oyun.can
			Oyun.can = Oyun.can_max()
			o.yenilmez = 0
			o.position = yer.call(Vector2i(15, 3))
			await sn(0.2)
			bak("yanan ızgara yaralar, sönük olan yaralamaz", c1 < Oyun.can_max() and is_equal_approx(Oyun.can, Oyun.can_max()))
		"baba":
			a._moloz = 0.05
			await sn(0.2)
			var yagan: Array = w.alt.get_children().filter(func(m): return m is Tehlike and m.tas)
			await sn(1.6)
			bak("kalabalık taş yağdırır, taş yerde kalır", yagan.size() >= 2 and not get_tree().get_nodes_in_group("atiltas").is_empty())
		"lucifer":
			b.evre = 2
			await sn(3.4)
			o.yenilmez = 0
			o.position = yer.call(Vector2i(1, 7))
			await sn(0.2)
			bak("gölge kenardan daralır", a.golge == 2.0 and Oyun.can < Oyun.can_max() and not a._golgede(Vector2i(3, 7)))
	o.position = w.boss_alani.get_center() + Vector2(0, 60)
	Oyun.can = Oyun.can_max()
	b.position = w.boss_alani.get_center()
	b.plan = []

func _kos() -> void:
	Oyun.yeni_oyun(1, "Boss", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.inise_basla()
	ana.arayuz.kapat()
	ana._kur(false)
	var gorulen := []
	for i in Oyun.KAT_SAYISI:
		await sn(0.2)
		var w: Dunya = ana.dunya
		if i % 2 == 0:
			var bk: Array = w.z.dusmanlar.filter(func(x): return x.get("bekci", false))
			bak("%d. kat bosssuz, bekçi %s, bölge %s" % [i + 1, bk[0].tur, Oyun.kat_bilgi().ad], w.boss == null and bul("merdiven") == null and w.z.dusmanlar.all(func(x): return x.tur in Zindan.HAVUZ[Oyun.SIRA[i / 2]] + [Zindan.ELIT[Oyun.SIRA[i / 2]]]))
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
		await _arena(w, b)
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
	bak("ilk oyun sırası mitin sırası", gorulen == Oyun.SIRA.map(func(k): return Oyun.KATLAR[k].boss))
	bak("zafer: Yeni Oyun+1, kat kaydı sıfırlandı", ana.dunya.esik and Oyun.dongu == 1 and Oyun.en_derin == 0 and Oyun.yenilen.size() == 9)
	var d: Button = ana.arayuz.panel.find_children("*", "Button", true, false)[0]
	bak("panelde Yeni Oyun+ düğmesi", d.text.begins_with("New Game+1"))
	d.pressed.emit()
	await sn(0.2)
	bak("Yeni Oyun+ kapıyı açar", ana.arayuz.panel is KatSec)
	ana.arayuz.panel.in_(false, 0)
	await sn(1.7)
	bak("Yeni Oyun+ başladı", Oyun.iniste and Oyun.kat == 0 and ana.dunya.z.bolge == Oyun.sira[0])
	var s1 := Oyun.sira.duplicate()
	s1.sort()
	bak("sıra karışık, her boss bir kez", Oyun.sira != Oyun.SIRA and s1 == range(9))
	var ilk := {}
	for i in 200:
		Oyun._sirala()
		ilk[Oyun.sira[0]] = true
	bak("ilk kata her boss gelebiliyor", ilk.size() == 9)
	var s2 := Oyun.sira.duplicate()
	Oyun.devam = {kat = 5, ilkeler = [], dirildi = false}
	Oyun.kaydet()
	Oyun.sira = Oyun.SIRA.duplicate()
	bak("karışık sıra ve devam kayıttan döndü", Oyun.yukle(1) and Oyun.sira == s2 and Oyun.devam.kat == 5 and Oyun.dongu == 1)
	Oyun.inise_basla(true)
	bak("devam edince sıra değişmedi", Oyun.sira == s2 and Oyun.kat == 5)
	# "Sabah" sonu: ana menüye döner, kayıt silinmez
	Oyun.inisi_bitir()
	ana._kur(true)
	ana.arayuz.zafer_paneli()
	ana.arayuz.panel.find_children("*", "Button", true, false)[2].pressed.emit()
	bak("Sabah sonu açıldı", ana.arayuz.panel is SonEkrani)
	for i in ana.arayuz.panel.sayfa.size(): ana.arayuz.panel.ileri()
	await sn(1.7)
	bak("Sabah sonu ana menüye döner, kayıt durur", ana.arayuz.panel is AnaMenu and Oyun.yukle(1) and Oyun.dongu == 1)
	print("BOSSLAR: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
