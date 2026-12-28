extends "res://tests/akis.gd"
## Beden dili: yaylar durulur, sınırda kalır, vuruş donmasında durur; ölen her düşman temizlenir.  godot --headless --fixed-fps 60 -- --devinim

func _kare(n: int) -> void: for i in n: await get_tree().physics_frame

func _kos() -> void:
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.inise_basla()
	ana.arayuz.kapat()
	ana._kur(false)
	await sn(0.2)
	var w: Dunya = ana.dunya
	var o: Oyuncu = w.oyuncu
	for x in get_tree().get_nodes_in_group("dusman"): x.free()
	var orta := w._p(w.z.odalar[0].orta)
	o.position = orta
	# yay: en sert darbeden sonra yarım saniyede durulur, sınırı aşmaz
	var s := Sprite2D.new()
	add_child(s)
	var y := Devinim.new(s)
	var en := 0.0
	for k in 40:
		y.vur(-1.0 if k % 2 else 1.0, 2.0, Vector2(90, -40))
		y.ilerle(1 / 30.0)
		en = maxf(en, maxf(absf(y.esne) / Devinim.ESNE_EN, maxf(absf(y.egim) / Devinim.EGIM_EN, y.kay.length() / Devinim.KAY_EN)))
	bak("yay sınırda kalır", en <= 1.001 and is_finite(s.scale.x))
	for k in 30: y.ilerle(1 / 60.0)
	bak("yay durulur", s.scale.is_equal_approx(Vector2.ONE) and s.skew == 0 and s.position.length() < 0.1)
	s.free()
	# yürüyüş karesi gidilen yolla ilerler; donunca beden de durur
	var a := w.dusman_ekle("asker", orta + Vector2(60, 0), false)
	var b := w.dusman_ekle("asker", orta + Vector2(-60, 0), false)
	bak("iki asker aynı anda adım atmaz", absf(a.dev.adim - b.dev.adim) > 0.001 and absf(a.dev.saat - b.dev.saat) > 0.001)
	b.free()
	a.uyandir()
	a.donuk = 1.0
	await _kare(2)
	var saat := a.dev.saat
	await _kare(5)
	bak("donan düşmanın bedeni de durur", a.dev.saat == saat)
	a.free()
	# her tür: bütün durumlarda ölçek makul, görünüş oynasa da düğümün yeri oynamaz, ölünce temizlenir
	o.yenilmez = 9999
	for t: String in Dusman.TUR:
		var d := w.dusman_ekle(t, orta + Vector2(50, 0), false)
		d.uyandir()
		var az := 9.0
		var cok := 0.0
		for durum in [Dusman.D.TAKIP, Dusman.D.HAZIR, Dusman.D.SALDIRI, Dusman.D.TOPARLAN, Dusman.D.SERSEM]:
			d._gec(durum)
			if durum == Dusman.D.SALDIRI: d._vurus_pozu()
			for i in 12:
				d.t = i / 12.0 * (d.v.hazir if durum == Dusman.D.HAZIR else 0.3)
				var yer := d.position
				d._gorunum(1 / 60.0)
				if d.position != yer: bak("%s: beden dili düğümü oynattı" % t, false)
				if d.dev.bat == 0:
					az = minf(az, minf(d.govde.scale.x, d.govde.scale.y))
					cok = maxf(cok, maxf(d.govde.scale.x, d.govde.scale.y))
		if az < 0.5 or cok > 1.9: bak("%s: ölçek %.2f - %.2f" % [t, az, cok], false)
		d._gec(Dusman.D.TAKIP)
		d.vurul(99999, Vector2(80, 0), 0)
		await _kare(50)
		if is_instance_valid(d): bak("%s: ölünce silinmedi" % t, false)
		for x in get_tree().get_nodes_in_group("dusman"): x.free()
		for m in w.ust.get_children() + w.alt.get_children():
			if m is Mermi or m is Tehlike: m.free()
	bak("%d tür bütün durumlardan geçti" % Dusman.TUR.size(), true)
	# yuvarlanma: süre ve yol değişmedi, sonunda ayakta
	o.yenilmez = 0
	o.position = orta
	o.bakis = Vector2.RIGHT
	o.bot = func(_o): return {yon = Vector2.RIGHT, nisan = Vector2.ZERO, eylem = "yuvarlan" if o.durum == Oyuncu.D.NORMAL and o.position == orta else ""}
	await _kare(1)
	var n := 0
	while o.durum != Oyuncu.D.YUVARLAN and n < 10:
		n += 1
		await _kare(1)
	n = 0
	var bas := o.position
	while o.durum == Oyuncu.D.YUVARLAN and n < 60:
		n += 1
		await _kare(1)
	bak("yuvarlanma %d kare, %.0f piksel" % [n, o.position.x - bas.x], absi(n - 22) <= 2 and o.position.x - bas.x > 40)
	o.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	await _kare(45)
	bak("durunca gövde düzgün", o.govde.scale.is_equal_approx(Vector2.ONE) and o.govde.skew == 0 and o.govde.position.length() < 0.2)
	# kesik: her kare geçerli bir çokgen
	for derece: float in [60.0, 110.0, 150.0, 340.0, 360.0]:
		for i in 11:
			var k := i / 10.0
			if Geometry2D.triangulate_polygon(Dunya._hilal(40, deg_to_rad(minf(derece, 356)) / 2, 0.48, clampf((k - 0.4) / 0.6, 0, 1) * 0.8, minf(1, 0.5 + k * 1.6))).is_empty(): bak("kesik %d derece, k %.1f bozuk" % [derece, k], false)
	# ölüm: oyuncu yerde kalır, el görünmez
	Oyun.can = 1
	o.yenilmez = 0
	o.hasar_al(50, o.merkez() + Vector2(20, 0))
	await sn(0.8)
	bak("ölen oyuncu yerde", o.durum == Oyuncu.D.OLU and o.govde.frame == 15 and o.govde.position.x < 0 and o.govde.scale.is_equal_approx(Vector2.ONE))
	print("DEVİNİM: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
