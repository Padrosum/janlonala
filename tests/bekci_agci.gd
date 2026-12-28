extends RefCounted
## Ağ Ören "Ağ hattı" denetimi: uyarı süresi, yavaşlama + tek kayma ısırığı, yakından saldırıyla koparma.

func dene(t: Node, w: Dunya) -> void:
	var d: Dusman = t._koy("agci")
	if not await t.bekle_hamle(d):
		t.bak("agci: hamle başlamadı", false)
		return
	var bas_mesafe: float = d.position.distance_to(w.oyuncu.position)
	w.oyuncu.yavas = 0.0
	await t.sn(0.3)
	t.bak("agci: uyarıda ip etkin değil ve yavaşlatmaz", not d.hamle.ip_aktif and w.oyuncu.yavas <= 0.0)
	w.oyuncu.yenilmez = 0.0
	Oyun.can = Oyun.can_max()
	await t.sn(0.55)
	t.bak("agci: ipe değen oyuncu yavaşlar", d.hamle.ip_aktif and w.oyuncu.yavas > 0.0)
	await t.sn(1.05)
	var yaklasti: bool = d.position.distance_to(w.oyuncu.position) < bas_mesafe - 15.0
	t.bak("agci: örümcek ipe basana kayıp ısırır", yaklasti and Oyun.can < Oyun.can_max())
	Oyun.can = Oyun.can_max()
	d = t._koy("agci")
	if not await t.bekle_hamle(d):
		t.bak("agci: kesme deneyi başlamadı", false)
		return
	w.oyuncu.position = t.orta + Vector2(0, 32)
	await t.sn(0.85)
	var aktif_mi: bool = d.hamle.ip_aktif
	var orta_ip: Vector2 = d.hamle.uc_a.lerp(d.hamle.uc_b, 0.5)
	w.oyuncu.position = orta_ip + Vector2(0, 6)
	w.oyuncu.durum = Oyuncu.D.SALDIRI
	w.oyuncu.vurdu = true
	w.oyuncu.t = 0.1
	await t.sn(0.1)
	t.bak("agci: yakından saldırıyla ip kopar", aktif_mi and not d.hamle.ip_aktif and d.hamle.temiz() and d.durum != Dusman.D.HAMLE)
	w.oyuncu.durum = Oyuncu.D.NORMAL
	w.oyuncu.vurdu = false
	w.oyuncu.yavas = 0.0
