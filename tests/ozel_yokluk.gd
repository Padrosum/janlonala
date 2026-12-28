extends RefCounted

func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	# 1. Biçim değişimi (11 sn dolunca plan boşken)
	var eski_bicim: String = o.bicim
	var eski_doku: Texture2D = b.govde.texture
	b.plan = []
	b.bekle = 99.0
	o._bicim_t = 10.95
	await t.sn(0.25)
	t.bak("biçim değişti ve doku güncellendi", o.bicim != eski_bicim and b.govde.texture != eski_doku)

	# 2. Delikte merminin yok olması
	b.plan = [[99999.0, func(): pass]]
	o.iptal()
	var delik_p: Vector2 = w.boss_alani.get_center() + Vector2(40, 20)
	o._delik_ac(delik_p)
	await t.sn(0.9)
	var m: Mermi = w.mermi(delik_p, Vector2(20, 0), 10, "buyu", false)
	await t.sn(0.15)
	t.bak("deliğe giren mermi yok olur", not is_instance_valid(m) or m.is_queued_for_deletion())

	# 3. Gerçeğe vurunca kopyalar dağılır ve boss sersemler
	o.iptal()
	b.sersem = 0.0
	b.korun = 0.0
	b.pt = 0.0
	b.plan = []
	o.sec("hiclik")
	await t.sn(0.45)
	var kopya_say: int = o.kopyalar.size()
	var once_can: float = b.can
	b.vurul(25, Vector2.ZERO, 0)
	await t.sn(0.05)
	t.bak("gerçeğe vurunca kopyalar dağılır ve sersemler", kopya_say == 4 and o.kopyalar.is_empty() and o.temiz() and b.sersem > 1.0 and b.can < once_can)

	o.iptal()
	b.sersem = 0.0
	b.plan = [[99999.0, func(): pass]]
