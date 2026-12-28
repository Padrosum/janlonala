extends RefCounted

func dene(t: Node, w: Dunya) -> void:
	# 1) Üç vuruş yapılır, her dalga oyuncuya sabit hasarı bir kez vurur ve hamle temiz biter.
	var d: Dusman = t._koy("davulcu")
	for x in t.get_tree().get_nodes_in_group("dusman"):
		if x != d: x.free()
	if not await t.bekle_hamle(d):
		t.bak("davulcu: yer davulu başladı", false)
		return
	var h: BekciHamle = d.hamle
	Oyun.can = Oyun.can_max()
	var can0: float = Oyun.can
	w.oyuncu.yenilmez = 0.0
	var beklenen: float = 10.0 * (1.0 + 0.2 * Oyun.derinlik()) * (1.0 - Oyun.zirh())
	var en_vurus := 0
	var ilk_can := -1.0
	for _i in 240:
		await t.get_tree().physics_frame
		if d.durum != Dusman.D.HAMLE: break
		if h._vurus > en_vurus: en_vurus = h._vurus
		if ilk_can < 0.0 and Oyun.can < can0: ilk_can = Oyun.can
	t.bak("davulcu: 3 dalga vurdu ve söndü (%d)" % en_vurus, en_vurus == 3 and h.temiz() and not h.surer)
	t.bak("davulcu: ilk dalga tek kez vurdu, sonraki dalgalar da işledi (%.1f / %.1f)" % [ilk_can, Oyun.can], is_equal_approx(ilk_can, can0 - beklenen) and Oyun.can < ilk_can)

	# 2) Yuvarlanan (yenilmez > 0) oyuncu dalgadan hasar almadan geçer.
	d = t._koy("davulcu")
	for x in t.get_tree().get_nodes_in_group("dusman"):
		if x != d: x.free()
	if not await t.bekle_hamle(d):
		t.bak("davulcu: yuvarlanma denemesi başladı", false)
		return
	h = d.hamle
	Oyun.can = Oyun.can_max()
	var hasarsiz := true
	var gecti := false
	for _i in 105:
		w.oyuncu.yenilmez = 0.28
		await t.get_tree().physics_frame
		if Oyun.can < Oyun.can_max(): hasarsiz = false
		for dw in h._dalgalar:
			if dw.r > w.oyuncu.merkez().distance_to(dw.merkez) + 10.0: gecti = true
	t.bak("davulcu: yuvarlanan oyuncu dalgadan geçer", hasarsiz and gecti)
