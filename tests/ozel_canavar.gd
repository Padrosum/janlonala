extends RefCounted
func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	# 1. gorunmezken hasar almaz ve govde gizlenir
	w.oyuncu.position = w.boss_alani.get_center()
	w.oyuncu.bakis = Vector2.RIGHT
	b.global_position = w.boss_alani.get_center() + Vector2(60, 0)
	b.evre = 2
	b.bekle = 99.0
	b.pt = 0.0
	b.plan = []
	o.sec("pusu")
	await t.sn(0.75)
	var once: float = b.can
	b.vurul(30.0, Vector2.ZERO, 0.0)
	t.bak("gorunmezken hasar almaz", b.govde.modulate.a < 0.05 and b.can == once and o.durum == o.D.DOLAN)
	# 2. gozler parlarken vurulursa hasar alir ve 1,4 sn sersemler
	await t.sn(1.1)
	var parla_can: float = b.can
	var parladi: bool = o.durum == o.D.PARLA
	b.vurul(25.0, Vector2.ZERO, 0.0)
	t.bak("gozler parlarken karsi hamle sersemletir", parladi and b.can < parla_can and b.sersem > 1.0 and o.temiz() and b.govde.modulate.a > 0.9)
	# 3. ikinci pusu oyuncunun arkasindan gelir
	b.sersem = 0.0
	b.denge = 0.0
	b.atilma_h = 0.0
	b.korun = 0.0
	w.oyuncu.position = w.boss_alani.get_center()
	w.oyuncu.bakis = Vector2.RIGHT
	b.global_position = w.boss_alani.get_center() + Vector2(70, 0)
	b.bekle = 99.0
	b.pt = 0.0
	b.plan = []
	o.sec("pusu")
	var iki_gordu := false
	var arkadan := false
	for _i in 60 * 6:
		await t.get_tree().physics_frame
		Oyun.can = Oyun.can_max()
		if o.sira == 1 and o.durum == o.D.PARLA:
			iki_gordu = true
			var yon: Vector2 = (b.global_position - w.oyuncu.position).normalized()
			arkadan = yon.dot(w.oyuncu.bakis) < -0.2
			break
		if b.plan.is_empty(): break
	t.bak("2. evrede ikinci pusu arkadan gelir", iki_gordu and arkadan)
	o.iptal()
	b.plan = []
