extends RefCounted

func _kopya_sil(d: Dusman) -> void:
	for k in d.kopyalar:
		if is_instance_valid(k):
			k.free()
	d.kopyalar.clear()

func dene(t: Node, w: Dunya) -> void:
	# 1) Önden gelen dost mermi geri yansır, özellikleri sıfırlanıp düşman mermisi olur
	var d: Dusman = t._koy("yansi", 60.0)
	t.bak("yansi: hamle başlıyor", await t.bekle_hamle(d))
	_kopya_sil(d)
	await t.sn(0.45)
	var n: Vector2 = d.bakis.normalized()
	var m: Mermi = w.mermi(d.merkez() + n * 38.0, -n * 200.0, 10.0, "ok", true)
	m.vurus = func(_a, _b): pass
	m.bitis = func(_p): pass
	w.oyuncu.yenilmez = 5.0                       # seken ok yakındaki oyuncuya aynı karede çarpıp silinmesin
	var yansidi: bool = false
	for _i in 30:
		await t.get_tree().physics_frame
		if is_instance_valid(m) and not m.dost:
			yansidi = true
			break
	var ozellik_ok: bool = yansidi and is_instance_valid(m) and m.hiz.dot(n) > 0.0 and is_equal_approx(m.hasar, d.hasar * 0.8) and not m.vurus.is_valid() and not m.bitis.is_valid()
	t.bak("yansi: önden gelen dost mermi geri dönüyor", ozellik_ok)

	w.oyuncu.yenilmez = 0.0
	# 2) Arkadan gelen dost mermi yansımaz, aynaya hasar verir
	d = t._koy("yansi", 60.0)
	await t.bekle_hamle(d)
	_kopya_sil(d)
	await t.sn(0.45)
	var n2: Vector2 = d.bakis.normalized()
	var onceki_can: float = d.can
	var arka: Mermi = w.mermi(d.merkez() - n2 * 20.0, n2 * 160.0, 25.0, "ok", true)
	var arkadan_yansidi: bool = false
	for _i in 24:
		await t.get_tree().physics_frame
		if is_instance_valid(arka) and not arka.dost:
			arkadan_yansidi = true
	t.bak("yansi: arkadan gelen mermi yansımıyor", not arkadan_yansidi and d.can < onceki_can)

	# 3) Yakındaki oyuncuya önden hasar vermez; süre sonunda 5 buyu parçası fırlatır
	d = t._koy("yansi", 60.0)
	await t.bekle_hamle(d)
	_kopya_sil(d)
	var n3: Vector2 = d.bakis.normalized()
	w.oyuncu.position = d.position + n3 * 20.0
	Oyun.can = Oyun.can_max()
	await t.sn(1.2)
	var onde_hasar_yok: bool = is_equal_approx(Oyun.can, Oyun.can_max())
	w.oyuncu.position = t.orta
	var kare: int = 0
	while d.durum == Dusman.D.HAMLE and kare < 60 * 5:
		await t.get_tree().physics_frame
		kare += 1
	var parca_sayisi: int = 0
	for c in w.ust.get_children():
		if c is Mermi and not c.dost and c.ne == "buyu":
			parca_sayisi += 1
	t.bak("yansi: önden temas hasarı yok, sonunda 5 buyu parçası", onde_hasar_yok and parca_sayisi == 5)
