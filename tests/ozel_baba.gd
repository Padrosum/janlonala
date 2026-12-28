extends RefCounted
func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	var orta: Vector2 = w.boss_alani.get_center()
	# 1. kalabalık yürünür yerlerde durur
	o.iptal()
	o._toplan()
	t.bak("kalabalık duvarda değil", o._kisiler.size() == o.KISI and o._kisiler.all(func(p): return not w.duvar_mi(p)))
	# 2. araya alınan Baba'ya taş değer
	b.global_position = orta
	b.denge = 0.0
	w.oyuncu.position = orta + Vector2(0, 40)
	var c := b.can
	o._atis.append({p = orta + Vector2(0, -80), yon = Vector2.DOWN, t = 0.0})
	await t.sn(1.3)
	t.bak("taş Baba'ya da değer, gardını sarsar", b.can < c and b.denge > 0.0 and o._taslar.is_empty())
	# 3. sunu bozulunca sersemler
	o.iptal()
	b.sersem = 0.0
	o._sunak = b.global_position
	o._sunu = 0.0
	o._alinan = 0.0
	w.oyuncu.yenilmez = 9.0
	b.vurul(b.can_en * 0.03, Vector2.ZERO, 0)
	await t.sn(0.2)
	t.bak("kundağın içini görünce sersemler", b.sersem > 2.0 and o.temiz())
	# 4. bozulmazsa ateş yayılır
	b.sersem = 0.0
	b.plan = [[99999.0, func(): pass]]
	for h in w.alt.get_children(): if h is Tehlike: h.free()
	o._sunu = o.SUNU_SURE - 0.05
	o._alinan = 0.0
	o._kor_t = 9.0
	await t.sn(0.2)
	t.bak("bozulmayan sunu ateş yayar", o._sunu < 0.0 and w.alt.get_children().filter(func(h): return h is Tehlike and h.alev).size() > 10)
	# 5. yerdeki taş geri vurulur
	for h in w.alt.get_children(): if h is Tehlike: h.free()
	for n in t.get_tree().get_nodes_in_group("atiltas"): n.free()
	b.global_position = orta
	b.denge = 0.0
	w.oyuncu.position = orta + Vector2(0, 70)
	w.oyuncu.bakis = Vector2.UP
	w.geri_tas = 0
	w.tas_birak(orta + Vector2(0, 55))
	c = b.can
	t.get_tree().get_nodes_in_group("atiltas")[0].kiril()
	await t.sn(0.5)
	t.bak("geri vurulan taş gardını sarsar", b.can < c and b.denge > b.denge_esik * 0.15 and w.geri_tas == 1)
	b.plan = []
	o.iptal()
