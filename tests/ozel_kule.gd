extends RefCounted

func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	var merkez: Vector2 = w.boss_alani.get_center()
	b.global_position = merkez + Vector2(0, -20)
	w.oyuncu.position = merkez + Vector2(0, 65)
	Oyun.can = Oyun.can_max()
	b.sersem = 0.0
	b.can = b.can_en * 0.49
	var bas_can: float = b.can
	b.plan = []
	b.pt = 0.0
	o.sec("cokus")
	await t.sn(1.0)
	var golge: Node = b.get_node_or_null("Golge")
	var golge_gizli: bool = (not golge.visible) if golge and golge is CanvasItem else true
	b.vurul(50.0, Vector2.ZERO, 0.0)
	t.bak("yikilinca 6 parca cikar, govde ve golge gizlenir, hasar almaz", o.parcalar.size() == 6 and b.govde.modulate.a == 0.0 and golge_gizli and b.can == bas_can)
	await t.sn(0.6)
	var ilk_uz: float = 0.0
	for p in o.parcalar: ilk_uz += p.n.position.distance_to(w.oyuncu.position)
	await t.sn(0.8)
	var son_uz: float = 0.0
	for p in o.parcalar: son_uz += p.n.position.distance_to(w.oyuncu.position)
	t.bak("parcalar oyuncuya dogru surunur", son_uz < ilk_uz)
	# 4 parcayi oyuncu saldirisiyla ez
	for _i in 4:
		if o.parcalar.is_empty(): break
		var hedef: Vector2 = o.parcalar[0].n.position
		w.oyuncu.position = hedef + Vector2(-18, 0)
		w.oyuncu.bakis = Vector2.RIGHT
		w.oyuncu.durum = Oyuncu.D.SALDIRI
		w.oyuncu.vurdu = true
		await t.sn(0.1)
		w.oyuncu.durum = Oyuncu.D.NORMAL
		w.oyuncu.vurdu = false
	t.bak("oyuncu saldirisiyla 4 parca ezilir", o.ezilen >= 4 and o.parcalar.size() <= 2)
	await t.sn(2.8)
	var uzak_ok: bool = b.global_position.distance_to(w.oyuncu.position) >= 90.0 and w.boss_alani.grow(-39.0).has_point(b.global_position)
	t.bak("dikilince hasar alir, 4+ ezmede sersemler ve temizlenir", b.can < bas_can and b.sersem > 0.5 and o.temiz() and b.govde.visible and b.govde.modulate.a == 1.0 and uzak_ok)
