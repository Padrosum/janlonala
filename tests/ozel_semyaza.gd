extends RefCounted

func _temizle(w: Dunya, b: Boss) -> void:
	b.ozel.iptal()
	for m in w.alt.get_children(): if m is Tehlike: m.free()      # önceki denemenin ışını yaralamasın
	b.sersem = 0.0
	b.atilma_h = 0.0
	b.pt = 0.0
	b.plan = []
	b.bekle = 99.0
	b.velocity = Vector2.ZERO
	w.oyuncu.velocity = Vector2.ZERO
	w.oyuncu.itilme = Vector2.ZERO
	w.oyuncu.yenilmez = 0.0
	w.oyuncu.bot = Callable()
	Oyun.can = Oyun.can_max()

func dene(t: Node, w: Dunya, b: Boss) -> void:
	# 1. Zincirin sütuna dolanması (karşı hamle: sersemleme)
	_temizle(w, b)
	var sutun_h: Vector2i = w.z.sutunlar.filter(func(h): return w.boss_alani.has_point(Vector2(h) * 16.0))[0]      # arenanınki; başka odalarda da sütun var
	var sm: Vector2 = Vector2(sutun_h) * 16.0 + Vector2(8.0, 8.0)
	b.global_position = sm + Vector2(56.0, 16.0)
	w.oyuncu.position = sm + Vector2(-44.0, 6.0)
	b.ozel.sec("zincir")
	await t.sn(1.0)
	t.bak("zincir sütuna dolanır ve bossu sersemletir", b.sersem > 0.5 and Oyun.can == Oyun.can_max())

	# 2. Zincirin oyuncuyu çekmesi
	_temizle(w, b)
	var orta: Vector2 = w.boss_alani.get_center()
	b.global_position = orta + Vector2(0.0, -30.0)
	w.oyuncu.position = orta + Vector2(0.0, 90.0)
	var eski_uz: float = w.oyuncu.global_position.distance_to(b.global_position)
	b.ozel.sec("zincir")
	await t.sn(1.2)
	var yeni_uz: float = w.oyuncu.global_position.distance_to(b.global_position)
	t.bak("zincir oyuncuyu yaralar ve çeker", Oyun.can < Oyun.can_max() and yeni_uz < eski_uz - 40.0)

	# 3. Savurmanın iç boşluğu güvenli
	_temizle(w, b)
	b.global_position = orta
	w.oyuncu.position = b.global_position + Vector2(20.0, -10.0)
	b.ozel.sec("savurma")
	await t.sn(3.2)
	t.bak("savurmanın iç boşluğu güvenli", Oyun.can == Oyun.can_max())

	# 4. Savurma orta mesafede vurur
	_temizle(w, b)
	b.global_position = orta
	w.oyuncu.position = b.global_position + Vector2(60.0, -10.0)
	b.ozel.sec("savurma")
	await t.sn(2.4)
	t.bak("savurma orta mesafede yaralar", Oyun.can < Oyun.can_max())
