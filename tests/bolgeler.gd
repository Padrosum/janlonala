extends "res://tests/akis.gd"
## Bölge kuralları işliyor mu, defter açılıyor mu.  godot --headless --fixed-fps 60 -- --bolgeler[=/resim-klasoru]

var w: Dunya
var o: Oyuncu
var foto := ""

func kare_bekle(n: int) -> void: for i in n: await get_tree().physics_frame

func kat_kur(b: int) -> void:
	Oyun.kat = Oyun.SIRA.find(b) * 2
	Oyun.tohum = 4242 + b
	ana._kur(false)
	ana.arayuz.kapat()
	await kare_bekle(2)
	w = ana.dunya
	o = w.oyuncu
	o.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	for x in get_tree().get_nodes_in_group("dusman"): if x is Dusman: x.free()

func cek(b: int, p: Vector2) -> void:
	if foto == "": return
	await sn(3.2)                                      # bölge başlığı silinsin
	o.position = p
	w.kamera.position = p
	if b == Bolge.RUZGAR: w.kural._ruzgar_t = 0.01
	if b == Bolge.IZGARA: w.kural.t = 20 * Bolge.IZGARA_SURE + 2.2 - w.kural.izgaralar[0].faz
	for i in 3: w.dusman_ekle(Zindan.HAVUZ[b][i * 2 % Zindan.HAVUZ[b].size()], p + Vector2(60 + i * 26, -20 + i * 22), false)
	Oyun.can = 90
	await sn(1.6 if b == Bolge.RUZGAR else 0.7)
	get_viewport().get_texture().get_image().save_png("%s/bolge%d.png" % [foto, b])
	for x in get_tree().get_nodes_in_group("dusman"): if x is Dusman: x.free()

## Çevresi açık bir savaş odası ortası.
func meydan() -> Vector2:
	for x in w.z.odalar: if x.tur == "savas" and x.alan.size.x > 19: return w._p(x.orta)
	return w._p(w.z.odalar[1].orta)

func _kos() -> void:
	if Oyun.arg.bolgeler != "1": foto = Oyun.arg.bolgeler
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.inise_basla()
	bak("başta hiçbir yaratık bilinmiyor", Defter.gorulenler().is_empty())
	for b in 8:
		await kat_kur(b)
		var k: Bolge = w.kural
		bak("bölge %d: kural kuruldu" % b, k != null and k.no == b)
		match b:
			Bolge.OT:
				bak("ot var", k.otlar.size() > 25)
				var h: Vector2i = k.otlar.keys()[0]
				o.position = w._p(h)
				bak("otta gizli", k.gizli() and k.fark_etme() < 40)
				var d := w.dusman_ekle("asker", o.position + Vector2(48, 0), false)
				await kare_bekle(40)
				if w.gorus(d.merkez(), o.merkez()): bak("ottayken fark edilmedi", d.durum == Dusman.D.UYKU)
				var c := d.can
				d.vurul(5, Vector2.ZERO, 0)
				bak("ilk darbe iki kat", is_equal_approx(c - d.can, 10))
				c = d.can
				d.vurul(5, Vector2.ZERO, 0)
				bak("ikinci darbe olağan", is_equal_approx(c - d.can, 5))
				d.free()
				o.position = meydan()
				while k.gizli(): o.position.x += 16
				var e := w.dusman_ekle("asker", o.position + Vector2(48, 0), false)
				await kare_bekle(20)
				bak("ot dışında fark edildi", e.durum != Dusman.D.UYKU)
				e.free()
				await cek(b, w._p(h))
			Bolge.RUZGAR:
				o.position = meydan()
				var p := o.position
				k._ruzgar_t = 0.05
				var m := w.mermi(p + Vector2(0, -40), Vector2(0, 0.01), 1, "ok", true)
				m.omur = 9
				var mp := m.position
				await kare_bekle(40)
				bak("esmeden önce itmiyor", o.position.distance_to(p) < 3)
				await cek(b, p)
				await kare_bekle(60)
				if foto == "":
					bak("rüzgâr oyuncuyu iter: %.0f piksel" % o.position.distance_to(p), o.position.distance_to(p) > 15 and (o.position - p).dot(k.ruzgar_yon) > 0)
					bak("oku da saptırır", not is_instance_valid(m) or m.position.distance_to(mp) > 15)
				await kare_bekle(140)
				bak("sonra diner", k.ruzgar_guc == 0.0)
			Bolge.SIS:
				bak("sis çiziliyor, meşaleler biliniyor", k._sis.is_inside_tree() and k.isiklar.size() > 4)
				o.position = meydan()
				var d := w.dusman_ekle("kurt", o.position + Vector2(105, 0), false)
				await kare_bekle(20)
				bak("sisin ardındaki seni görmüyor", d.durum == Dusman.D.UYKU)
				d.position = o.position + Vector2(60, 0)
				await kare_bekle(20)
				bak("yakındaki görüyor", d.durum != Dusman.D.UYKU)
				d.free()
				await cek(b, meydan())
			Bolge.KEMIK:
				o.position = meydan()
				k._kemik_t = 0.01
				await kare_bekle(10)
				bak("dövüş yokken kemik düşmez", not w.alt.get_children().any(func(x): return x is Tehlike))
				var d := w.dusman_ekle("galla", o.position + Vector2(60, 0), false)
				d.uyandir()
				d.donuk = 99
				var dustu := false
				for i in 40:
					k._kemik_t = 0.01
					await kare_bekle(1)
					dustu = dustu or w.alt.get_children().any(func(x): return x is Tehlike and x.kemik)
				bak("dövüşte kemik düşer", dustu)
				var c := d.can
				var t := w.tehlike(d.merkez(), 17, 0.1, 1)
				t.dusmana = 20
				await kare_bekle(12)
				bak("kemik düşmanı da ezer", d.can < c)
				d.free()
				await cek(b, meydan())
			Bolge.KAN:
				bak("gölcük var", k.kanlar.size() > 25)
				var h: Vector2i = k.kanlar.keys()[0]
				o.position = w._p(h)
				await kare_bekle(3)
				bak("gölcükte yavaş", o.yavas > 0)
				var d := w.dusman_ekle("ceset", w._p(h), false)
				var y := w.dusman_ekle("etimmu", w._p(h), false)
				bak("düşman da yavaş, hayalet değil", k.zemin_hizi(d) < 1 and k.zemin_hizi(y) == 1.0)
				d.free()
				y.free()
				await cek(b, w._p(h))
			Bolge.MUHUR:
				bak("ikiz mühür var", k.muhurler.size() >= 2)
				var m: Array = k.muhurler[0]
				o.position = m[0]
				await kare_bekle(8)
				bak("üstünden geçmek ışınlamaz", o.position.distance_to(m[0]) < 12)
				var d := w.dusman_ekle("galla", m[0] + Vector2(18, 0), false)
				d.donuk = 99
				var c := d.can
				await kare_bekle(30)
				bak("durunca ikizinden çıkar", o.position.distance_to(m[1]) < 12)
				bak("arkada patlar", d.can < c)
				await kare_bekle(60)
				bak("inmeden geri göndermez", o.position.distance_to(m[1]) < 12)
				d.free()
				await cek(b, m[0] + Vector2(0, 24))
			Bolge.IZGARA:
				bak("ızgara var", k.izgaralar.size() >= 5)
				var g: Dictionary = k.izgaralar[0]
				o.position = w._p(g.h[0])
				o.yenilmez = 0
				Oyun.can = 90
				k.t = 10 * Bolge.IZGARA_SURE + 1.7 - g.faz
				await kare_bekle(40)
				bak("uyarı sırasında yakmaz", Oyun.can == 90)
				var d := w.dusman_ekle("galla", w._p(g.h[3]), false)
				d.uyandir()
				d.donuk = 99
				var c := d.can
				await kare_bekle(40)
				bak("alev oyuncuyu yakar", Oyun.can < 90)
				bak("alev düşmanı bir kez yakar", d.can < c and is_equal_approx(c - d.can, Bolge.dusman_hasari(16)))
				d.free()
				k.t = 20 * Bolge.IZGARA_SURE + 2.3 - g.faz
				Oyun.can = 90
				await cek(b, w._p(g.h[0]) + Vector2(-40, 10))
			Bolge.VADI:
				o.position = meydan()
				o.yenilmez = 99
				var d := w.dusman_ekle("galla", o.position + Vector2(70, 0), false)
				d.uyandir()
				d.donuk = 99
				k._kemik_t = 0.01
				await kare_bekle(140)
				var l := get_tree().get_nodes_in_group("atiltas")
				bak("yağan taş yerde kalır", not l.is_empty())
				for x in l: x.free()
				for i in 12: w.tas_birak(o.position + Vector2.from_angle(TAU * i / 12) * 60)
				bak("yerde en çok %d taş" % Dunya.TAS_EN_COK, get_tree().get_nodes_in_group("atiltas").size() <= Dunya.TAS_EN_COK)
				for x in get_tree().get_nodes_in_group("atiltas"): x.free()
				w.tas_birak(o.position + Vector2(16, 0))
				o.bakis = Vector2.RIGHT
				k._kemik_t = 99
				var c := d.can
				get_tree().get_nodes_in_group("atiltas")[0].kiril()
				await kare_bekle(30)
				bak("vurulan taş düşmana uçar", c - d.can >= Bolge.dusman_hasari(26) - 0.1)
				d.free()
				await cek(b, meydan())
			Bolge.KARANLIK:
				o.position = k.isiklar[0]
				bak("ışıkta hızlı dolar", k.dayan_hizi() > 1)
				var uzak := meydan()
				for x in w.z.odalar: if x.tur == "savas" and not k.aydinlik(w._p(x.orta)): uzak = w._p(x.orta)
				o.position = uzak
				bak("karanlıkta yavaş dolar", k.aydinlik(uzak) or k.dayan_hizi() < 1)
				await cek(b, k.isiklar[0] + Vector2(40, 30))
		# hiçbir kural yolu ya da kapıyı kapatmaz
		for h: Vector2i in k.otlar.keys() + k.kanlar.keys(): if not w.z.gecilir(h): bak("kural geçilmez hücrede %s" % h, false)
		bak("oyuncu duvarda değil", not w.duvar_mi(o.position))
	Oyun.can = Oyun.can_max()
	# boss odasında kural susar
	Oyun.kat = 3
	ana._kur(false)
	ana.arayuz.kapat()
	await kare_bekle(2)
	w = ana.dunya
	w.oyuncu.position = w.boss_alani.get_center()
	w.kural._ruzgar_t = 0.01
	for i in 110:
		await get_tree().physics_frame
		if w.kural.ruzgar_guc > 0: hata += 1
	bak("boss odasında rüzgâr yok", w.kural.bossta() and w.kural.ruzgar_guc == 0)
	# --- defter: her tür tam bir kez, görünce açılır, sayaç kayda gider
	var hepsi := []
	for x in Defter.bolge_turleri(): hepsi += x
	bak("30 tür, her biri bir kez", hepsi.size() == Dusman.TUR.size() and Dusman.TUR.keys().all(func(t): return t in hepsi and Defter.bilgi(t).size() == 3))
	Oyun.tanidik = []
	Oyun.oldurulen = {}
	Oyun.kat = 0
	ana._kur(false)
	ana.arayuz.kapat()
	await kare_bekle(2)
	w = ana.dunya
	for x in get_tree().get_nodes_in_group("dusman"): x.free()
	Oyun.tanidik = []
	var d := w.dusman_ekle("yilan", w.oyuncu.position + Vector2(30, 0), false)
	d.uyandir()
	bak("görülen deftere yazıldı %s" % [Defter.gorulenler()], Defter.gorulenler().size() == 1 and "yilan" in Defter.gorulenler())
	d.vurul(9999, Vector2.ZERO, 0)
	bak("devrilen sayıldı", Defter.sayi("yilan") == 1)
	Oyun.oldurulen.yilan = 5
	Oyun.kaydet()
	Oyun.oldurulen = {}
	Oyun.yukle(1)
	bak("sayaç kayıttan döndü", Defter.sayi("yilan") == 5 and "yilan" in Oyun.tanidik)
	ana.arayuz.ekran_ac(Defter.new().kur(ana.arayuz.kapat))
	await sn(0.1)
	var acik := func(): return ana.arayuz.panel.find_children("*", "Button", true, false).filter(func(x): return not x.disabled)
	var yazi := func(): return " ".join(ana.arayuz.panel._govde.get_children().filter(func(x): return x is Label).map(func(x): return x.text))
	bak("yalnız görülen açık (yaratık, bölge, geri)", acik.call().size() in [2, 3])
	bak("beş devirince hikâye", Defter.HIKAYE.yilan in yazi.call())
	Oyun.oldurulen.yilan = 2
	ana.arayuz.panel.ac("yilan")
	bak("azken hikâye kapalı", Defter.HIKAYE.yilan not in yazi.call() and "3 more" in yazi.call())
	print("BÖLGELER: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
