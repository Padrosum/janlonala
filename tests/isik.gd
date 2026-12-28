extends "res://tests/akis.gd"
## Işık: duvar ışığı kesiyor mu, gölge gizleneni ele veriyor mu, ayar oyun sürerken işliyor mu.  godot --headless --fixed-fps 60 -- --isik

var w: Dunya

func _kur(kat: int) -> void:
	Oyun.kat = kat
	Oyun.tohum = 700 + kat
	ana._kur(false)
	ana.arayuz.kapat()
	await sn(0.1)
	w = ana.dunya
	w.oyuncu.yenilmez = 9999
	w.oyuncu.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	for x in get_tree().get_nodes_in_group("dusman"): if x is Dusman: x.free()

func _parcalar() -> Array: return w._duvar_golge.get_children().filter(func(c): return not c.is_queued_for_deletion())

## Işık ile nokta arasında, noktanın bulunduğu yerden önce biten bir duvar parçası var mı.
func _keser(a: Vector2, b: Vector2) -> bool:
	for c in _parcalar():
		var p: PackedVector2Array = c.occluder.polygon
		for i in 4: if Geometry2D.segment_intersects_segment(a, b, p[i], p[(i + 1) % 4]) != null: return true
	return false

func _golgelik(n: Node) -> LightOccluder2D:
	for c in n.get_children(): if c is LightOccluder2D: return c
	return null

func _kos() -> void:
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.inise_basla()
	var sizan := 0
	var kapali := 0
	for kat in 16:
		await _kur(kat)
		for a in w.z.odalar: for b in w.z.odalar:
			var p := w._p(a.orta)
			var q := w._p(b.orta)
			if a.orta == b.orta or p.distance_to(q) > 520: continue
			var duvar := 0                           # aradaki çizgide art arda en az üç duvar hücresi
			var en := 0
			for i in 200:
				duvar = 0 if w.z.yurunur(w.hucre(p.lerp(q, i / 200.0))) else duvar + 1
				en = maxi(en, duvar)
			if en * p.distance_to(q) / 200.0 < 64: continue
			kapali += 1
			if not _keser(p, q):
				sizan += 1
				print("  sızıyor: kat %d, %s -> %s" % [kat, a.orta, b.orta])
		if _parcalar().any(func(c): return w.z.yurunur(w.hucre((c.occluder.polygon[0] + c.occluder.polygon[2]) / 2))):
			sizan += 1
			print("  zeminde gölgelik: kat %d" % kat)
	bak("duvar arkasına ışık geçmiyor (%d çift)" % kapali, kapali > 30 and sizan == 0)
	bak("gömülü ve sahte düşman ele verilmiyor", await _gizli())
	var o := w.oyuncu.get_node("Isik") as Isik
	bak("gölgeli ışık iki katmanlı", o.shadow_enabled and o._zemin != null and o.range_item_cull_mask == 1)
	var ortam := w._ortam.color
	Oyun.ayar.isik = false
	Oyun.ayar_uygula()
	await sn(0.1)
	bak("ayar kapanınca eski düz ışık", not o.shadow_enabled and o._zemin == null and o.range_item_cull_mask == 3 and w._ortam.color.v > ortam.v and ana.kap.material == null)
	Oyun.ayar.isik = true
	Oyun.ayar_uygula()
	await sn(0.1)
	bak("yeniden açılıyor", o.shadow_enabled and o._zemin != null and ana.kap.material != null)
	for i in 30: w.mermi(w.oyuncu.position, Vector2.RIGHT, 0, "buyu", false)
	bak("mermi ışığı sınırlı", get_tree().get_node_count_in_group("mermi_isik") == Mermi.ISIK_EN)
	var n := w.ust.get_child_count()
	w.cakis(w.oyuncu.position, Color.WHITE, 1, 1)
	await sn(0.6)
	bak("çakan ışık siliniyor", w.ust.get_children().all(func(c): return not c is Isik) and w.ust.get_child_count() <= n)
	await _gorseller()
	print("HATA %d" % hata if hata else "IŞIK: 0 hata")
	get_tree().quit(1 if hata else 0)

func _gizli() -> bool:
	var kok := w.dusman_ekle("kok", w.oyuncu.position + Vector2(300, 0), false)
	var sahte := w.dusman_ekle("yansi", w.oyuncu.position + Vector2(40, 0), false, {sahte = true})
	var acik := w.dusman_ekle("asker", w.oyuncu.position + Vector2(50, 0), false)
	await sn(0.2)
	var s := kok.gomulu() and not _golgelik(kok).visible and _golgelik(sahte) == null and _golgelik(acik).visible
	for d in [kok, sahte, acik]: d.free()
	return s

## Işığın üstüne binenler: Gorsel, Hava, Leke, yatan ot, normal haritalar.
func _gorseller() -> void:
	var eksik := 0
	for f in ["karolar"] + Arena.BILGI.keys().map(func(k): return "arena/zemin_" + k):
		var y: String = "res://assets/sprites/" + f
		if not ResourceLoader.exists(y + "_n.png") or load(y + "_n.png").get_size() != load(y + ".png").get_size(): eksik += 1
	bak("her zeminin normal haritası var", eksik == 0)
	# kan: maske kuralla aynı, içindeki gövde yansıyor
	await _kur(8)
	var g := w.gorsel
	var m := g.maske
	var ayni := w.kural.kanlar.size() > 10
	for y in w.z.y: for x in w.z.g: if (m.get_pixel(x, y).r > 0.5) != w.kural.kanlar.has(Vector2i(x, y)): ayni = false
	bak("sıvı maskesi kan gölleriyle aynı", ayni)
	w.oyuncu.position = w._p(w.kural.kanlar.keys()[0])
	await sn(0.3)
	bak("kanda yansıma var", g._yansi.any(func(s): return s.visible))
	Oyun.ayar.isik = false
	Oyun.ayar_uygula()
	await sn(0.1)
	bak("ayar kapanınca yansıma ve kabartma yok", g._yansi.all(func(s): return not s.visible) and not g._sivi.visible and w.zemin_malzeme.get_shader_parameter("kabart") == 0.0)
	Oyun.ayar.isik = true
	Oyun.ayar_uygula()
	for i in 80: g.leke.ekle(w.oyuncu.position, 5, Leke.KAN)
	bak("leke sayısı sınırlı", g.leke.izler.size() == Leke.EN_COK)
	for i in 9: g.dalga(w.oyuncu.position, 30)
	await sn(0.6)
	bak("patlama dalgası bitiyor", g._dalga.is_empty() and g.hava.tane.size() <= Hava.EN_COK)
	# ot: yürüyen yatırır, gömülü düşman yatırmaz
	await _kur(0)
	var ot: Dictionary = w.kural.otlar
	var h: Vector2i = ot.keys().filter(func(k): return ot.has(k + Vector2i.RIGHT))[0]
	w.oyuncu.position = w._p(h) + Vector2(4, 0)
	await sn(0.4)
	bak("otlar iki yana yatıyor", absf(ot[h].skew) > 0.1 and absf(ot[h + Vector2i.RIGHT].skew) > 0.1 and ot[h].skew * ot[h + Vector2i.RIGHT].skew < 0)
	w.oyuncu.position = w._p(w.z.odalar[0].orta)
	await sn(2.5)
	bak("ot doğruluyor", ot[h].skew == 0.0 and w.kural._egik.is_empty())
	var o2: Array = ot.keys().filter(func(k): return w._p(k).distance_to(w.oyuncu.position) < 5000)
	w.oyuncu.position = w._p(o2[0]) + Vector2(0, -90)
	var kok := w.dusman_ekle("kok", w._p(o2[0]), false)
	kok.set_physics_process(false)
	await sn(0.4)
	bak("gömülü düşman otu kıpırdatmıyor", kok.gomulu() and ot[o2[0]].skew == 0.0)
	# boss evresi rengi değiştirir, ölünce geri döner
	await _kur(13)
	var mal: ShaderMaterial = ana.isilti
	var ton: Vector3 = mal.get_shader_parameter("golge_ton")
	var ort := w._ortam.color
	w.gorsel.evre("baal", w.boss.merkez())
	await sn(1.6)
	bak("evre geçişi rengi kaydırıyor", ton != mal.get_shader_parameter("golge_ton") and ort != w._ortam.color)
	w.gorsel.evre("")
	await sn(1.6)
	bak("boss düşünce renk dönüyor", ton.is_equal_approx(mal.get_shader_parameter("golge_ton")) and ort.is_equal_approx(w._ortam.color))
	# gizli oda açılınca maske yenilenir
	var kat := 0
	while kat < 16:
		await _kur(kat)
		if not w.z.gizli.is_empty(): break
		kat += 1
	var c: Vector2i = w.z.gizli.hucre[0]
	var once: float = w.gorsel.maske.get_pixelv(c).g
	w.gizli_ac()
	bak("gizli oda maskeye giriyor", once == 0.0 and w.gorsel.maske.get_pixelv(c).g > 0.5)
