extends RefCounted

func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	# 1. Kurtarma: oyuncu kurbanin yaninda 0.7 sn kalirsa Baal hasar alir ve sersemler.
	b.can = b.can_en * 0.49
	b.sersem = 0.0
	b.bekle = 99.0
	b.plan = [[99999.0, func(): pass]]
	var can_once: float = b.can
	o._kurban_cagir()
	t.bak("kurban belirdi", o.kurbanlar.size() == 1)
	var kn: Node2D = o.kurbanlar[0].n
	w.oyuncu.position = kn.position
	await t.sn(0.95)
	t.bak("kurtarma baali sersemletir ve hasar verir", o.temiz() and b.sersem > 0.0 and b.can < can_once - b.can_en * 0.04)

	# 2. Ocaga varma: kurtarilmazsa 8-9 sn icinde varir, Baal %8 iyilesir (tavan %50) ve mermi atar.
	b.sersem = 0.0
	b.bekle = 99.0
	b.plan = [[99999.0, func(): pass]]
	b.can = b.can_en * 0.40
	var sifa_once: float = b.can
	w.oyuncu.position = w.boss_alani.position + Vector2(160, 120)
	Oyun.can = Oyun.can_max()
	w.oyuncu.yenilmez = 12.0
	o._kurban_cagir()
	await t.sn(5.0)
	t.bak("kurban 5 sn sonra hala yuruyor", o.kurbanlar.size() == 1)
	await t.sn(3.8)
	var mermi_say: int = w.ust.get_children().filter(func(m): return m is Mermi and not m.dost).size()
	t.bak("ocaga varinca baal iyilesir ve halka atar", o.temiz() and b.can > sifa_once + b.can_en * 0.07 and b.can <= b.can_en * 0.501 and mermi_say > 0)
