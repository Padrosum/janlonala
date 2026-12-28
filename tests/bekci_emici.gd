extends RefCounted

func _yoldas(t: Node, d: Dusman) -> Dusman:
	for n: Node in t.get_tree().get_nodes_in_group("dusman"):
		if n is Dusman and n != d and not n.oldu:
			return n
	return null

func dene(t: Node, w: Dunya) -> void:
	# 1. Bağ oyuncudan can emer ve yaralı yoldaşa 3 katını verir
	var d: Dusman = t._koy("emici")
	var y: Dusman = _yoldas(t, d)
	y.donuk = 6.0
	var ok: bool = await t.bekle_hamle(d)
	var o_bas: float = Oyun.can
	var y_bas: float = y.can
	await t.sn(3.8)
	var kayip: float = o_bas - Oyun.can
	var kazanc: float = y.can - y_bas
	t.bak("emici: can emer ve yoldaşa 3 katını verir (%.1f -> %.1f)" % [kayip, kazanc], ok and kayip > d.hasar * 0.7 and kayip < d.hasar * 1.1 and absf(kazanc - kayip * 3.0) < 1.5 and d.hamle.temiz())

	# 2. Nişan sırasında yuvarlanılırsa bağ kurulmaz
	d = t._koy("emici")
	y = _yoldas(t, d)
	y.donuk = 6.0
	ok = await t.bekle_hamle(d)
	await t.sn(0.2)
	w.oyuncu.yenilmez = 0.35
	await t.sn(0.6)
	var c0: float = Oyun.can
	await t.sn(0.6)
	t.bak("emici: nişan sırasında yuvarlanınca bağ kurulmaz", ok and not d.hamle.surer and is_equal_approx(Oyun.can, c0))

	# 3. Oyuncu 120 px uzaklaşınca bağ kopar
	d = t._koy("emici")
	y = _yoldas(t, d)
	y.donuk = 6.0
	ok = await t.bekle_hamle(d)
	await t.sn(1.0)
	var bagliydi: bool = d.hamle.surer
	w.oyuncu.position = d.position + Vector2(-140.0, 0.0)
	await t.sn(0.15)
	t.bak("emici: 120 px uzaklaşınca bağ kopar", ok and bagliydi and not d.hamle.surer and d.durum != Dusman.D.HAMLE and d.hamle.temiz())
