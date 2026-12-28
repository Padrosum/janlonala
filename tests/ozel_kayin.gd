extends RefCounted
func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o := b.ozel
	var orta: Vector2 = w.boss_alani.get_center()
	b.global_position = orta
	var eski_yer: Vector2 = orta + Vector2(85, 55)
	w.oyuncu.position = eski_yer
	# 1. golge yukselir: Kayin'in dokusu, soguk mavi, alfa ~0.55 ve 40-70 px ayri
	o._golge_kaldir()
	await t.sn(0.55)
	var uz: float = o.golge.position.distance_to(b.global_position) if is_instance_valid(o.golge) else 0.0
	t.bak("golge Kayin'in dokusuyla 40-70 px uzakta yukselir", is_instance_valid(o.golge) and o.golge_sprite.texture == b.govde.texture and o.golge_sprite.hframes == b.govde.hframes and absf(o.golge_sprite.modulate.a - 0.55) < 0.05 and uz >= 40.0 and uz <= 70.0)
	# 2. yanki 0,5 sn bekler ve oyuncunun yeni yerine yonelir
	o._yanki_planla()
	await t.sn(0.25)
	var erken_bos: bool = o.aktif_vurus.is_empty()
	var yeni_yer: Vector2 = orta + Vector2(-85, 65)
	w.oyuncu.position = yeni_yer
	await t.sn(0.35)
	var yonelim: float = -1.0
	if not o.aktif_vurus.is_empty():
		var gm: Vector2 = Vector2(o.aktif_vurus.bas) + Vector2(0, -16)
		var hedef_yon: Vector2 = (w.oyuncu.merkez() - gm).normalized()
		yonelim = (Vector2(o.aktif_vurus.p) - gm).normalized().dot(hedef_yon)
	t.bak("yanki 0,5 sn sonra oyuncunun yeni yerine doner", erken_bos and yonelim > 0.95)
	await t.sn(0.6)
	t.bak("oyuncu uzaktayken golge Kayin'i sersemletmez", b.sersem <= 0.0)
	# 3. karsi hamle: oyuncu Kayin'in dibine girer, golgenin cekici Kayin'e deger ve 1,6 sn sersemletir
	o.iptal()
	b.global_position = orta
	b.sersem = 0.0
	w.oyuncu.position = orta + Vector2(6, 4)
	Oyun.can = Oyun.can_max()
	w.oyuncu.yenilmez = 0.0
	o._golge_kaldir()
	await t.sn(0.5)
	o._yanki_baslat()
	await t.sn(0.65)
	t.bak("golge cekici Kayin'e degince 1,6 sn sersemletir ve dagilir", b.sersem > 1.2 and o.temiz())
