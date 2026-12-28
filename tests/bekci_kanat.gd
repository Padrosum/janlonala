extends RefCounted

func dene(t: Node, w: Dunya) -> void:
	var d: Dusman = t._koy("kanat", 70.0)
	t.bak("kanat: hamle başlıyor", await t.bekle_hamle(d))
	var hedef_an: Vector2 = w.oyuncu.merkez()
	var gorulen_tuy: Array[Tehlike] = []
	var oyuncuya_tuy: bool = false
	var cakil_uyari: bool = false
	var tepe: float = 0.0
	var en_az_alfa: float = 1.0
	var indi_t: float = -1.0
	var kare: int = 0
	while d.durum == Dusman.D.HAMLE and kare < 60 * 5:
		await t.get_tree().physics_frame
		Oyun.can = Oyun.can_max()
		kare += 1
		tepe = maxf(tepe, d.dev.yuksek)
		en_az_alfa = minf(en_az_alfa, d.govde.modulate.a)
		if tepe > 20.0 and d.dev.yuksek == 0.0 and indi_t < 0.0:
			indi_t = kare / 60.0
		for n in w.alt.get_children():
			if n is Tehlike:
				if is_equal_approx(n.r, 14.0) and n not in gorulen_tuy:
					gorulen_tuy.append(n)
					if n.global_position.distance_to(hedef_an) < 4.0:
						oyuncuya_tuy = true
				elif is_equal_approx(n.r, 30.0):
					cakil_uyari = true
	var acik_sure: float = (kare / 60.0 - indi_t) if indi_t >= 0.0 else 0.0
	t.bak("kanat: tek kanatla yükseldi ve görünür kaldı", tepe > 25.0 and en_az_alfa >= 0.5)
	t.bak("kanat: 6 tüy ve biri oyuncunun yerine", gorulen_tuy.size() == 6 and oyuncuya_tuy)
	t.bak("kanat: 30 px çakılma ve açıkta kalma", cakil_uyari and acik_sure >= 0.75)
