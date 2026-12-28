extends RefCounted
## Kök çemberi denetimi: 6 çatlak (tek boşluk), saat yönünde 0,12 sn arayla dikenler, gömülü kök.

func dene(t: Node, w: Dunya) -> void:
	var d: Dusman = t._koy("kok")
	if not await t.bekle_hamle(d):
		t.bak("kok: hamle başlamadı", false)
		return
	var h: Node2D = d.hamle
	var merkez: Vector2 = h.merkez
	var noktalar: Array = h.noktalar
	var r_ok: bool = noktalar.size() == 6
	var acilar: Array[float] = []
	for p: Vector2 in noktalar:
		if absf(p.distance_to(merkez) - 42.0) > 1.5:
			r_ok = false
		acilar.append((p - merkez).angle())
	var bosluk_ok: bool = false
	if noktalar.size() >= 2:
		var en_buyuk: float = 0.0
		for i in acilar.size():
			var fark: float = fposmod(acilar[(i + 1) % acilar.size()] - acilar[i], TAU)
			en_buyuk = maxf(en_buyuk, fark)
		bosluk_ok = en_buyuk > TAU / 7.0 * 1.6
	t.bak("kok: 6 çatlak yarıçap 42 ve tek eksik boşluk var", r_ok and bosluk_ok)

	var goruldu: Array[int] = []
	var zamanlar: Array[float] = []
	var t_acilar: Array[float] = []
	var yaricaplar: Array[float] = []
	var gomulu_ok: bool = d.govde.modulate.a < 0.05
	var bas: float = h.t
	var kare: int = 0
	while d.durum == Dusman.D.HAMLE and kare < 60 * 4:
		await t.get_tree().physics_frame
		Oyun.can = Oyun.can_max()
		if d.durum == Dusman.D.HAMLE and d.govde.modulate.a >= 0.05:
			gomulu_ok = false
		for n in w.alt.get_children():
			if n is Tehlike:
				var kimlik: int = n.get_instance_id()
				if kimlik not in goruldu:
					goruldu.append(kimlik)
					zamanlar.append(h.t - bas)
					t_acilar.append((n.global_position - merkez).angle())
					yaricaplar.append((n as Tehlike).r)
		kare += 1

	var diken_ok: bool = goruldu.size() == 6
	for r: float in yaricaplar:
		if not is_equal_approx(r, 13.0):
			diken_ok = false
	if zamanlar.size() == 6:
		if zamanlar[0] < 0.72:
			diken_ok = false
		for i in range(1, 6):
			var dt: float = zamanlar[i] - zamanlar[i - 1]
			var da: float = fposmod(t_acilar[i] - t_acilar[i - 1], TAU)
			if dt < 0.08 or dt > 0.2 or da < 0.5 or da > 1.3:
				diken_ok = false
	t.bak("kok: 0,8 sn sonra dikenler saat yönünde 0,12 sn arayla (r=13) fırlar", diken_ok)
	t.bak("kok: hamlede gömülü kalır, bitince görünür döner", gomulu_ok and d.govde.visible and d.govde.modulate.a > 0.9 and h.temiz())
