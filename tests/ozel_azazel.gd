extends RefCounted

func _vurus_yap(t: Node, w: Dunya, bicim: String, agir: bool) -> void:
	w.oyuncu.durum = Oyuncu.D.NORMAL
	await t.sn(0.05)
	w.oyuncu.adim = [bicim, 1.0, 1.0]
	w.oyuncu.agir = agir
	w.oyuncu.t = 0.04
	w.oyuncu.vurdu = true
	w.oyuncu.durum = Oyuncu.D.SALDIRI
	await t.sn(0.06)
	w.oyuncu.durum = Oyuncu.D.NORMAL

func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	w.oyuncu.position = b.global_position + Vector2(0, 40)
	# 1. Son kullanilan saldiri bicimi saklanir ve derste kullanilir
	await _vurus_yap(t, w, "sapla", false)
	t.bak("son saldiri bicimi saklandi", o.son_bicim == "sapla")
	b.sersem = 0.0
	b.plan = []
	b.pt = 0.0
	o.sec("ders")
	await t.sn(0.2)
	t.bak("ders mor silahi belirtir ve bicimi kopyalar", o.aktif and is_instance_valid(o.el) and o.ders_bicim == "sapla")
	# 2. Ayni bicimle vurmak dersi bozmaz
	await _vurus_yap(t, w, "sapla", false)
	t.bak("ayni bicim dersi bozmaz", o.aktif and b.sersem <= 0.0)
	# 3. 70 px disindan farkli bicim dersi bozmaz
	w.oyuncu.position = b.global_position + Vector2(0, 90)
	await _vurus_yap(t, w, "ez", true)
	t.bak("uzaktan farkli bicim dersi bozmaz", o.aktif and b.sersem <= 0.0)
	# 4. 70 px icinden farkli bicim dersi bozar ve sersemletir
	w.oyuncu.position = b.global_position + Vector2(0, 40)
	await _vurus_yap(t, w, "savur", false)
	t.bak("yakindan farkli bicim dersi bozar ve sersemletir", b.sersem >= 1.2 and o.temiz())
