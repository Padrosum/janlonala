extends "res://tests/akis.gd"
## Zindan eşyası: kırılanlar işliyor mu, gizli oda açılıyor mu, düşman eşyanın arasından oyuncuya varıyor mu.  godot --headless --fixed-fps 60 -- --doseme

var w: Dunya
var o: Oyuncu

func _kur(kat: int, tohum: int) -> void:
	Oyun.kat = kat
	Oyun.tohum = tohum
	ana._kur(false)
	ana.arayuz.kapat()
	await sn(0.1)
	w = ana.dunya
	o = w.oyuncu
	o.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	for x in get_tree().get_nodes_in_group("dusman"): if x is Dusman: x.free()

func _kirilan(tur: String) -> Nesne:
	for n in get_tree().get_nodes_in_group("kirilan"): if n.tur == tur: return n
	return null

func _dusman(p: Vector2) -> Dusman:
	var d := w.dusman_ekle("galla", p, false)
	d.set_physics_process(false)
	return d

func _kos() -> void:
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.inise_basla()
	var im: Texture2D = load("res://assets/sprites/esya.png")
	bak("eşya resmi listeyle aynı boyda", im.get_width() == Doseme.SUTUN * 32 and im.get_height() == ceili(Doseme.AD.size() / float(Doseme.SUTUN)) * 40)
	var adlar := []
	for b in Doseme.BOLGE: adlar += b[0] + b[1]
	for t in Doseme.TEMA.values(): adlar += t.duvar + t.yassi + t.kose.map(func(e): return e[0])
	bak("adı geçen her eşyanın resmi var", adlar.all(func(a): return a in Doseme.AD) and Doseme.BOLGE.all(func(b): return b[2].all(func(t): return Doseme.TEMA.has(t))))
	await _kur(4, 5)
	var orta := w._p(w.z.odalar[0].orta)
	# yağ küpü: uyuyanı ve yakındaki oyuncuyu yakar, ikinci küpü de patlatır
	o.position = orta
	o.yenilmez = 0
	Oyun.can = Oyun.can_max()
	var kup := w.nesne("kup", orta + Vector2(20, 0))
	var kup2 := w.nesne("kup", orta + Vector2(48, 0))
	var d := _dusman(orta + Vector2(34, 6))
	kup.kiril()
	bak("küp hemen patlamaz", d.can == d.can_en)
	await sn(0.8)
	bak("küp düşmanı ve oyuncuyu yakar", d.can < d.can_en and Oyun.can < Oyun.can_max())
	bak("ikinci küp de tutuşur", kup2.kullanildi)
	await sn(0.8)
	d.free()
	# sütun: vuranın karşısına devrilir, yeri açılır; arkadaki zarar görmez
	var yer := {}
	for k in 30:
		await _kur(k % Oyun.KAT_SAYISI, 900 + k)
		for t in ["devrik", "barikat", "halat"]:
			if not yer.has(t) and _kirilan(t):
				yer[t] = true
				await _dene(t, _kirilan(t))
		if yer.size() == 3: break
	bak("üç kırılan da zindanda çıktı", yer.size() == 3)
	# gizli oda: gerçek kılıç darbesiyle
	await _kur(4, 31)
	var c := _kirilan("catlak")
	var g: Dictionary = w.z.gizli
	o.position = c.position + Vector2(0, 14)
	bak("çatlak duvar geçirmez", w.duvar_mi(c.position + Vector2(0, -8)))
	o.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.UP, eylem = "hafif"}
	await sn(1.0)
	bak("kılıç duvarı kırdı, oda açıldı", g.acik and not is_instance_valid(c))
	bak("içeride sandık var", get_tree().get_nodes_in_group("etkilesim").any(func(n): return n.tur == "sandik" and g.alan.has_point(w.hucre(n.position))))
	o.bot = func(_o): return {yon = Vector2.UP, nisan = Vector2.UP, eylem = ""}
	await sn(1.6)
	bak("içeri yürünüyor", g.alan.has_point(w.hucre(o.position)))
	# düşman eşyanın arasından yolunu bulur
	var varan := 0
	var toplam := 0
	for b in 8:
		await _kur(b * 2, 70 + b)
		o.yenilmez = 9999
		for i in w.z.odalar.size():
			var oda: Dictionary = w.z.odalar[i]
			if oda.tur != "savas" or i == w.z.pusu_oda: continue
			o.position = w._p(oda.orta)
			w._akis_hesapla()
			var es := []
			for k: Vector2i in [oda.alan.position, oda.alan.end - Vector2i.ONE, Vector2i(oda.alan.position.x, oda.alan.end.y - 1), Vector2i(oda.alan.end.x - 1, oda.alan.position.y)]:
				var h := k
				for _j in 9: if not (w.z.gecilir(h) and w._akis[h.y * w.z.g + h.x] > 0): h += (Vector2i(oda.orta) - h).sign()
				if not w.z.gecilir(h): continue
				var e := w.dusman_ekle("galla", w._p(h), false)          # en iri sıradan düşman
				e.uyandir()
				es.append(e)
			toplam += es.size()
			var varanlar := {}
			for _j in 48:                                   # kan gölcüğünde yarı hızla yürür
				await sn(0.25)
				for e in es: if e.position.distance_to(o.position) < 62: varanlar[e] = true
				if varanlar.size() == es.size(): break
			varan += varanlar.size()
			if varanlar.size() < es.size(): print("  varamayan: kat %d oda %d %s" % [b * 2 + 1, i, es.filter(func(e): return not varanlar.has(e)).map(func(e): return w.hucre(e.position) - Vector2i(oda.orta))])
			for e in es: e.free()
			break
	bak("iri düşman oyuncuya varıyor (%d/%d)" % [varan, toplam], varan == toplam)
	print("HATA %d" % hata if hata else "DÖŞEME: 0 hata")
	get_tree().quit(1 if hata else 0)

func _dene(tur: String, n: Nesne) -> void:
	var h := w.hucre(n.position)
	if tur == "halat":
		var p: Vector2 = n.avize.position
		var d := _dusman(p)
		n.kiril()
		await sn(0.8)
		bak("avize düşüp vurdu", d.can < d.can_en)
		return
	bak(tur + " geçirmez", w.duvar_mi(n.position + Vector2(0, -6)))
	if tur == "devrik":
		o.position = n.position + Vector2(-20, 0)
		var on := _dusman(n.position + Vector2(34, 7))
		var arka := _dusman(n.position + Vector2(-40, 7))
		n.kiril()
		await sn(0.8)
		bak("sütun öne devrildi", on.can < on.can_en and arka.can == arka.can_en)
	else: n.kiril()
	await sn(0.1)
	bak(tur + " yeri açıldı", w.z.gecilir(h) and not n.get_children().any(func(c): return c is StaticBody2D))
