extends "res://tests/akis.gd"
## Her düşman türü oyuncuya ulaşıp saldırabiliyor mu.  godot --headless --fixed-fps 60 -- --dusmanlar

func _kos() -> void:
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.inise_basla()
	ana.arayuz.kapat()
	Oyun.tohum = 4242                                # rasgele odada eşya araya girince test ara sıra düşüyordu
	seed(7)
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
		if t == "davulcu": continue                         # dövüşmez; aşağıda ayrıca sınanır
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
	await _yeniler(w)
	await _pusu(w)
	print("DÜŞMANLAR: %d hata" % hata)
	get_tree().quit(1 if hata else 0)

func _temizle(w: Dunya) -> void:
	for x in get_tree().get_nodes_in_group("dusman"): x.free()
	for m in w.ust.get_children() + w.alt.get_children():
		if m is Mermi or m is Tehlike: m.free()
	await get_tree().physics_frame

func _yeniler(w: Dunya) -> void:
	var o: Oyuncu = w.oyuncu
	var orta := w._p(w.z.odalar[0].orta)
	o.position = orta
	o.yenilmez = 9999
	Oyun.tanidik = []
	# taş taşıyan: önden az, arkadan tam; gardı kırılınca taş işe yaramaz
	var d := w.dusman_ekle("tasci", orta + Vector2(40, 0), false)
	d.set_physics_process(false)
	d.uyandir()
	bak("ilk karşılaşmada ad kaydedilir", Oyun.tanidik == ["tasci"] and not Oyun.tani("tasci"))
	d.bakis = Vector2.LEFT
	var c := d.can
	d.vurul(10, Vector2.RIGHT * 50, 5)
	var onden := c - d.can
	c = d.can
	d.vurul(10, Vector2.LEFT * 50, 5)
	bak("taş önden korur: %.0f, arkadan %.0f" % [onden, c - d.can], onden < 3 and is_equal_approx(c - d.can, 10))
	d.vurul(1, Vector2.RIGHT * 50, 99)
	c = d.can
	d.vurul(10, Vector2.RIGHT * 50, 5)
	bak("gard kırılınca taş korumaz", c - d.can >= 20)
	await _temizle(w)
	# kök: toprağın altında az hasar
	d = w.dusman_ekle("kok", orta + Vector2(60, 0), false)
	c = d.can
	d.vurul(10, Vector2.RIGHT, 5)
	bak("kök toprağın altında zor vurulur", c - d.can < 4 and d.gomulu())
	await _temizle(w)
	# kan emici yaralıyı iyileştirir
	d = w.dusman_ekle("emici", orta + Vector2(50, 0), false)
	var e := w.dusman_ekle("galla", orta + Vector2(50, 30), false)
	e.uyandir()
	e.set_physics_process(false)
	e.can = e.can_en * 0.3
	d.uyandir()
	await sn(3.0)
	bak("kan emici iyileştirir (%.0f%%)" % (100 * e.can / e.can_en), e.can > e.can_en * 0.45)
	await _temizle(w)
	# davulcu ötekileri hızlandırır, tek başına çalmaz
	d = w.dusman_ekle("davulcu", orta + Vector2(50, 0), false)
	if d.hamle: d.hamle.kalan = 99.0                 # ikinci hareketi rasgele araya girmesin (kendi testi: bekci.gd)
	d.uyandir()
	await sn(2.0)
	bak("tek başına davul çalmaz", d.durum == Dusman.D.TAKIP)
	e = w.dusman_ekle("asker", orta + Vector2(40, 20), false)
	e.uyandir()
	await sn(1.6)
	bak("davul hızlandırır", e.cosku > 0)
	await _temizle(w)
	# yığın ikiye bölünür, parçalar bölünmez
	d = w.dusman_ekle("yigin", orta + Vector2(50, 0), false)
	d.vurul(9999, Vector2.ZERO, 0)
	await sn(0.1)
	var p := get_tree().get_nodes_in_group("dusman")
	bak("yığın ikiye bölünür", p.size() == 2 and p.all(func(x): return x.kucuk))
	for x in p: x.vurul(9999, Vector2.ZERO, 0)
	await sn(0.1)
	bak("parçalar bölünmez", get_tree().get_nodes_in_group("dusman").is_empty())
	# ayna: iki sahte, sahte ruh vermez, gerçek ölünce dağılır
	d = w.dusman_ekle("yansi", orta + Vector2(50, 0), false)
	d.uyandir()
	await sn(0.3)
	p = get_tree().get_nodes_in_group("dusman").filter(func(x): return x.sahte)
	bak("ayna iki sahte çıkarır", p.size() == 2 and p.all(func(x): return not x.get_node("Golge").visible) and d.get_node("Golge").visible)
	var ruh := Oyun.ruh
	if p.size(): p[0].vurul(1, Vector2.ZERO, 0)
	bak("sahte tek vuruşta dağılır, ruh vermez", p.size() == 2 and p[0].oldu and Oyun.ruh == ruh)
	d.vurul(9999, Vector2.ZERO, 0)
	bak("gerçek ölünce sahteler dağılır", get_tree().get_nodes_in_group("dusman").is_empty() and Oyun.ruh > ruh)
	await _temizle(w)
	# ağ yürüyüşü yavaşlatır, sonra kalkar
	var hz := o.hiz()
	w.tehlike(o.merkez(), 22, 0.1, 0).ag = true
	await sn(0.4)
	bak("ağ yavaşlatır", o.hiz() < hz * 0.6)
	await sn(5.4)
	bak("ağ kalkar", is_equal_approx(o.hiz(), hz))
	o.yenilmez = 0

## Pusu odası gerçek akışıyla: gir, kapılar kapansın, iki dalga, sandık, kapılar açılsın.
func _pusu(w: Dunya) -> void:
	var o: Oyuncu = w.oyuncu
	var kapi := w.z.pusu_kapilari()
	var oda: Dictionary = w.z.odalar[w.z.pusu_oda]
	bak("pusu odasının kapısı var (%d kare)" % kapi.size(), kapi.size() >= 3)
	o.yenilmez = 9999
	o.position = w._p(oda.orta)
	await sn(0.3)
	bak("kapılar kapandı, ilk dalga geldi", w.pusu_durum == 1 and w._pusu_d.size() == w.z.pusu_dalga[0].size() and kapi.all(func(h): return w.duvar_mi(w._p(h))))
	# oyuncu kapıdan yürüyüp çıkamaz
	var k := w._p(kapi[1])
	o.position = k + (w._p(oda.orta) - k).normalized() * 26
	o.bot = func(_o): return {yon = (k - o.position).normalized(), nisan = Vector2.ZERO, eylem = "yuvarlan"}
	await sn(1.5)
	bak("kapıdan geçilemiyor", Rect2(Vector2(oda.alan.position) * 16, Vector2(oda.alan.size) * 16).grow(6).has_point(o.position))
	o.bot = Callable()
	o.position = w._p(oda.orta)
	for tur in 3:                                    # yığın bölünürse parçalar da sayılır
		for d in get_tree().get_nodes_in_group("dusman"): if w.pusu_durum == 1: d.vurul(9999, Vector2.ZERO, 0)
		await sn(0.2)
	await sn(1.0)
	bak("ikinci dalga", w.pusu_durum == 2 and not w._pusu_d.is_empty())
	for tur in 3:
		for d in get_tree().get_nodes_in_group("dusman"): d.vurul(9999, Vector2.ZERO, 0)
		await sn(0.2)
	await sn(1.0)
	bak("bitti: kapılar açık, sandık var", w.pusu_durum == 3 and kapi.all(func(h): return not w.duvar_mi(w._p(h))) and get_tree().get_nodes_in_group("etkilesim").any(func(n): return n.tur == "sandik" and n.position.distance_to(w._p(oda.orta)) < 45))
	o.yenilmez = 0
