extends RefCounted
func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	b.evre = 2
	b.son_nefes = false
	b.korun = 0.0
	b.sersem = 0.0
	b.can = b.can_en * 0.45
	o.sec("sonus")
	await t.sn(1.1)
	t.bak("arena kararır ve üç ışık halkası açılır", o.aktif and o.ortu != null and o.kararma >= 0.95 and o.halkalar.size() == 3)
	var ilk: Dictionary = o.halkalar[0]
	var ip: Vector2 = ilk.p
	var guvenli: Rect2 = w.boss_alani.grow(-64.0)
	var uz: Vector2 = guvenli.get_center()
	for aday in [guvenli.position, Vector2(guvenli.end.x, guvenli.position.y), Vector2(guvenli.position.x, guvenli.end.y), guvenli.end]:
		if not o.isikta_mi(aday):
			uz = aday
			break
	b.global_position = uz
	var c0: float = b.can
	b.vurul(100.0, Vector2.ZERO, 0.0, false, true)
	var dis_hasar: float = c0 - b.can
	b.global_position = ip
	var c1: float = b.can
	b.vurul(100.0, Vector2.ZERO, 0.0, false, true)
	var ic_hasar: float = c1 - b.can
	t.bak("ışık içindeki Lucifer 1,5 kat hasar alır", dis_hasar > 0.0 and ic_hasar >= dis_hasar * 1.45)
	Oyun.can = Oyun.can_max()
	w.oyuncu.yenilmez = 0.0
	w.oyuncu.position = uz
	await t.sn(2.0)
	t.bak("ışık dışında duran oyuncu karanlık hasarı alır", Oyun.can < Oyun.can_max())
	Oyun.can = Oyun.can_max()
	w.oyuncu.yenilmez = 3.5
	await t.sn(1.7)
	t.bak("son 1,5 sn içinde yalnız bir halka kalır", o.halkalar.size() == 1)
	Oyun.can = Oyun.can_max()
	await t.sn(1.6)
	w.oyuncu.yenilmez = 0.0
	t.bak("karanlık bitince örtü ve ışıklar kalkar", o.temiz())
