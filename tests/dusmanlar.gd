extends "res://tests/akis.gd"
## Her düşman türü oyuncuya ulaşıp saldırabiliyor mu.  godot --headless --fixed-fps 60 -- --dusmanlar

func _kos() -> void:
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(16)
	Oyun.inise_basla()
	ana.arayuz.kapat()
	ana._kur(false)
	await sn(0.2)
	var w: Dunya = ana.dunya
	for x in get_tree().get_nodes_in_group("dusman"): x.free()
	var hepsi := []
	for h in Zindan.HAVUZ: hepsi += h
	bak("her tür bir bölgede geçiyor", Dusman.TUR.keys().all(func(t): return t in hepsi or t in Zindan.ELIT))
	# silah şeridine kare eklenince düşman ve oyuncu sahneleri de aynı sayıyla kesmeli
	var kes := w.dusman_ekle("asker", w.oyuncu.position, false)
	bak("silah şeridi her sahnede aynı kesiliyor", kes.silah_s.hframes == Kit.SILAH_KARE and w.oyuncu.silah_s.hframes == Kit.SILAH_KARE and kes.silah_s.texture.get_width() == Kit.SILAH_KARE * 40)
	kes.free()
	for t: String in Dusman.TUR:
		var o: Oyuncu = w.oyuncu
		o.position = w._p(w.z.odalar[0].orta)
		var d := w.dusman_ekle(t, o.position + Vector2(50, 0), false)
		d.uyandir()
		var vurdu := -1.0
		var g := 0.0
		while g < 14 and vurdu < 0:
			Oyun.can = 80
			o.zehir = 0
			await get_tree().physics_frame
			g += 1 / 60.0
			if Oyun.can < 80: vurdu = g
		bak("%s: %s" % [t, "%.1f sn sonra vurdu" % vurdu if vurdu > 0 else "HİÇ VURAMADI"], vurdu > 0)
		if is_instance_valid(d) and not d.oldu: d.vurul(9999, Vector2.ZERO, 0)
		await sn(0.8)
		for m in w.ust.get_children() + w.alt.get_children():
			if m is Mermi or m is Tehlike: m.free()
		for x in get_tree().get_nodes_in_group("dusman"): x.free()
	print("DÜŞMANLAR: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
