extends RefCounted

func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	var merkez: Vector2 = w.boss_alani.get_center()
	# --- 1) yakalama, can cekme, %50 iyilesme siniri ve firlatma ---
	b.global_position = merkez + Vector2(0, -20)
	b.can = b.can_en * 0.49
	b.sersem = 0.0
	b.atilma_h = 0.0
	b.pt = 0.0
	b.plan = []
	w.oyuncu.position = b.global_position + Vector2(0, 42)
	w.oyuncu.yenilmez = 0.0
	w.oyuncu.itilme = Vector2.ZERO
	Oyun.can = Oyun.can_max()
	var bcan0: float = b.can
	var ocan0: float = Oyun.can
	o.sec("kan")
	await t.sn(1.05)
	t.bak("kan icme oyuncuyu yakalar, yavaslatir ve kilit koymaz", o._durum == 3 and w.oyuncu.yavas > 0.0 and not w.oyuncu.kilit)
	for _i in 20:
		if o._durum != 3: break
		await t.sn(0.1)
	t.bak("tutus can ceker, bossu en cok %50'ye iyilestirir ve firlatir", Oyun.can < ocan0 and b.can > bcan0 and b.can <= b.can_en * 0.5 + 0.01 and w.oyuncu.itilme.length() > 20.0 and o.temiz())
	# --- 2) karsi hamle: sessiz vurus kirmaz, normal vurus kirar ve 2 sn sersemletir ---
	o.iptal()
	b.global_position = merkez + Vector2(0, -20)
	b.can = b.can_en * 0.4
	b.sersem = 0.0
	b.atilma_h = 0.0
	b.pt = 0.0
	b.plan = []
	w.oyuncu.position = b.global_position + Vector2(0, 42)
	w.oyuncu.yenilmez = 0.0
	Oyun.can = Oyun.can_max()
	o.sec("kan")
	await t.sn(1.05)
	b.vurul(5.0, Vector2.ZERO, 0.0, false, true)
	await t.sn(0.08)
	var sessiz_tutmaya_devam: bool = o._durum == 3 and b.sersem <= 0.0
	b.vurul(10.0, Vector2.ZERO, 0.0, false, false)
	await t.sn(0.08)
	t.bak("sessiz vurus kirmaz, oyuncu vurusu tutusu kirar ve 2 sn sersemletir", sessiz_tutmaya_devam and b.sersem > 1.5 and o.temiz())
	# --- 3) iskalarsa 1 sn yorgun/acikta kalir ---
	o.iptal()
	b.global_position = merkez + Vector2(0, -20)
	b.can = b.can_en * 0.4
	b.sersem = 0.0
	b.atilma_h = 0.0
	b.pt = 0.0
	b.plan = []
	w.oyuncu.position = merkez + Vector2(120, 0)
	w.oyuncu.yenilmez = 0.0
	o.sec("kan")
	await t.sn(1.25)
	t.bak("iskalarsa yorgun ve acikta kalir", o._durum == 4 and b.poz == 0 and not b.plan.is_empty())
	await t.sn(1.0)
