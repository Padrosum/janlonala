extends BossOzel
## Yokluk: biçim değiştirir, taklit eder, mermi yutan delikler açar, yankı ve kopya bırakır.

const BICIMLER: Array[String] = ["fisilti", "kayin", "canavar", "nephilim", "kule", "azazel", "baal", "lucifer"]
const BICIM_SURE: float = 11.0
const GECIS_SURE: float = 0.5
const DELIK_R: float = 24.0
const DELIK_UYARI: float = 0.8
const DELIK_SURE: float = 5.0
const DELIK_ARALIK: float = 0.8
const IZ_BOY: int = 40
const IZ_ARALIK: float = 0.05
const YANKI_SURE: float = 1.4
const YANKI_PAT_ARALIK: float = 0.3
const HICLIK_KOPYA: int = 4
const HICLIK_ATIL_SURE: float = 0.45

var bicim: String = ""
var kendi: bool = false
var _sira: Array[String] = []
var _bicim_t: float = 0.0
var _gecis_t: float = 0.0
var delikler: Array[Dictionary] = []    # {p: Vector2, t: float, hasar_t: float}
var _iz: Array[Dictionary] = []         # halka tampon: {p: Vector2, flip: bool}
var _iz_t: float = 0.0
var _iz_yaz: int = 0
var _iz_say: int = 0
var yankilar: Array[Dictionary] = []    # {s: Sprite2D, yol: Array[Dictionary], t: float, pat_t: float}
var kopyalar: Array[Dictionary] = []    # {n: Node2D, s: Sprite2D, gercek: bool, hiz: Vector2, iz_t: float, vurdu: bool}
var _hiclik_durum: int = 0              # 0 kapalı, 1 uyarı (vurulan), 2 gizli/atılma (hasarsız)
var _hiclik_atil: bool = false
var _kararti: Polygon2D

func kur() -> void:
	hamle = {
		taklit = {evre = 1, bekle = 5.0},
		bosluk = {evre = 1, bekle = 12.0},
		yanki = {evre = 2, bekle = 13.0},
		hiclik = {evre = 2, bekle = 20.0},
	}
	_iz.resize(IZ_BOY)
	for i in IZ_BOY:
		_iz[i] = {p = Vector2.ZERO, flip = false}
	bicim_degistir(false)
	_giy("yokluk")

## Kendi hareketlerinde kendi bedeni, taklit ederken başkasınınki.
func _giy(ad: String) -> void:
	kendi = ad == "yokluk"
	if is_instance_valid(boss) and is_instance_valid(boss.govde):
		boss.govde.texture = load("res://assets/sprites/boss_%s.png" % ad)

func basla(ad: String) -> void:
	_giy(bicim if ad == "taklit" else "yokluk")
	match ad:
		"taklit": _basla_taklit()
		"bosluk": _basla_bosluk()
		"yanki": _basla_yanki()
		"hiclik": _basla_hiclik()

func bicim_degistir(efektli: bool = true) -> void:
	if _sira.is_empty():
		_sira.assign(BICIMLER)
		_sira.shuffle()
		if _sira[0] == bicim and _sira.size() > 1:
			var gecici: String = _sira[0]
			_sira[0] = _sira[1]
			_sira[1] = gecici
	var yeni: String = _sira.pop_front()
	if yeni == bicim and not _sira.is_empty():
		yeni = _sira.pop_front()
	bicim = yeni
	_bicim_t = 0.0
	_giy(bicim)
	if efektli:
		_gecis_t = GECIS_SURE
		var m: Vector2 = boss.merkez()
		dunya.parca(m, Color("4a4a7a"), 22, -15)
		dunya.halka(m, 26.0, Color("6868aa"))
		Ses.cal("buyu", -10)

func _bos_nokta(hedef: Vector2, pay: float = 34.0) -> Vector2:
	var p: Vector2 = icerde(hedef, pay)
	if _acik_mi(p): return p
	var merkez: Vector2 = dunya.boss_alani.get_center()
	for i in 12:
		var q: Vector2 = icerde(p.lerp(merkez, float(i + 1) / 12.0), pay)
		if _acik_mi(q): return q
	return merkez

func _acik_mi(p: Vector2) -> bool:
	if dunya.duvar_mi(p): return false
	for d: Vector2 in [Vector2(10, 0), Vector2(-10, 0), Vector2(0, 10), Vector2(0, -10)]:
		if dunya.duvar_mi(p + d): return false
	return true

# --- taklit ---
func _basla_taklit() -> void:
	var bilgi: Dictionary = Boss.BILGI[bicim]
	var liste: Array = bilgi.saldirilar
	var aday: Array = liste.filter(func(a: String) -> bool: return a != "cagir" and a != "isinlan")
	if aday.is_empty():
		boss._hazirlan()
		boss._bitir(2.0, 1.0)
		return
	var secilen: String = aday.pick_random()
	boss.call("_s_" + secilen)

# --- bosluk ---
func _basla_bosluk() -> void:
	boss._hazirlan()
	boss._adim(0.25, func():
		var merkez: Vector2 = dunya.boss_alani.get_center()
		var kay: float = randf() * TAU
		for i in 4:
			var aci: float = kay + TAU * float(i) / 4.0 + randf_range(-0.25, 0.25)
			var uz: float = randf_range(58.0, 92.0)
			var p: Vector2 = _bos_nokta(merkez + Vector2.from_angle(aci) * uz, 34.0)
			if p.distance_to(dunya.oyuncu.position) < 34.0:
				p = _bos_nokta(p + (p - dunya.oyuncu.position).normalized() * 38.0, 34.0)
			_delik_ac(p))
	boss._adim(0.8, func(): boss.poz = 2)
	boss._bitir(2.2, 1.0)

func _delik_ac(p: Vector2) -> void:
	delikler.append({p = p, t = 0.0, hasar_t = 0.0})
	Ses.cal("uyari", -10)
	dunya.parca(p, Color("3c3472"), 10, -10)

# --- yanki ---
func _basla_yanki() -> void:
	boss._hazirlan()
	for i in 3:
		boss._adim(0.3 + float(i) * 0.8, func():
			boss.poz = 2
			_yanki_sal())
	boss._bitir(2.6, 1.2)

func _yol_kopya() -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	if _iz_say < 2:
		var p: Vector2 = dunya.oyuncu.position
		sonuc.append({p = p, flip = dunya.oyuncu.govde.flip_h})
		sonuc.append({p = p + Vector2(2, 0), flip = dunya.oyuncu.govde.flip_h})
		return sonuc
	var bas: int = (_iz_yaz - _iz_say + IZ_BOY) % IZ_BOY
	for i in _iz_say:
		var k: int = (bas + i) % IZ_BOY
		var nokta: Dictionary = _iz[k]
		sonuc.append({p = nokta.p, flip = nokta.flip})
	return sonuc

func _yanki_sal() -> void:
	var yol: Array[Dictionary] = _yol_kopya()
	var og: Sprite2D = dunya.oyuncu.govde
	var s: Sprite2D = Sprite2D.new()
	s.texture = og.texture
	s.hframes = og.hframes
	s.vframes = og.vframes
	s.offset = og.offset
	s.frame = 4
	s.flip_h = yol[0].flip
	s.modulate = Color(0.18, 0.14, 0.3, 0.85)
	s.position = yol[0].p
	dunya.varlik.add_child(s)
	dunya.parca(s.position + Vector2(0, -8), Color("463a78"), 8, -15)
	Ses.cal("buyu", -12)
	yankilar.append({s = s, yol = yol, t = 0.0, pat_t = 0.05})

# --- hiclik ---
func _basla_hiclik() -> void:
	boss._hazirlan()
	boss._adim(0.0, func(): _hiclik_gizle())
	boss._adim(0.25, func(): _hiclik_kopyalar())
	boss._adim(1.35, func(): _hiclik_atil_basla())
	boss._adim(1.85, func(): _hiclik_bitir())
	boss._bitir(2.25, 1.2)

func _hiclik_gizle() -> void:
	_hiclik_durum = 2
	_hiclik_atil = false
	boss.govde.visible = false
	dunya.parca(boss.merkez(), Color("3a3a6a"), 24, -20)
	Ses.cal("buyu", -14)
	_kararti_ac()

func _kararti_ac() -> void:
	if is_instance_valid(_kararti): return
	var a: Rect2 = dunya.boss_alani.grow(160.0)
	_kararti = Polygon2D.new()
	_kararti.polygon = PackedVector2Array([a.position, Vector2(a.end.x, a.position.y), a.end, Vector2(a.position.x, a.end.y)])
	_kararti.color = Color(0.03, 0.03, 0.09, 0.48)
	dunya.alt.add_child(_kararti)

func _hiclik_kopyalar() -> void:
	_kopyalari_sil()
	_hiclik_durum = 1
	var o: Vector2 = dunya.oyuncu.position
	var kay: float = randf() * TAU
	var gercek_i: int = randi() % HICLIK_KOPYA
	var konumlar: Array[Vector2] = []
	for i in HICLIK_KOPYA:
		var p: Vector2 = _bos_nokta(o + Vector2.from_angle(kay + TAU * float(i) / float(HICLIK_KOPYA)) * 78.0, 34.0)
		konumlar.append(p)
	boss.global_position = konumlar[gercek_i]
	for i in HICLIK_KOPYA:
		var gercek: bool = i == gercek_i
		var n: Node2D = Node2D.new()
		n.position = konumlar[i]
		dunya.varlik.add_child(n)
		var s: Sprite2D = Sprite2D.new()
		s.texture = boss.govde.texture
		s.hframes = boss.govde.hframes
		s.offset = boss.govde.offset
		s.frame = 4
		s.modulate = Color(0.9, 0.9, 1.0, 0.92)
		n.add_child(s)
		if gercek:
			dunya.isik_ekle(n, Vector2(0, -24), Color("90b8ff"), 1.6, 0.9)
		dunya.cizgi_uyari(konumlar[i] + Vector2(0, -16), dunya.hedef(), 18.0, 0.9)
		dunya.parca(konumlar[i] + Vector2(0, -16), Color("4a4a7a"), 12, -15)
		kopyalar.append({n = n, s = s, gercek = gercek, hiz = Vector2.ZERO, iz_t = 0.0, vurdu = false})
	Ses.cal("uyari", -8)

func _hiclik_atil_basla() -> void:
	_hiclik_durum = 2
	_hiclik_atil = true
	var hedef: Vector2 = dunya.hedef()
	for k: Dictionary in kopyalar:
		if not is_instance_valid(k.n): continue
		var yon: Vector2 = (hedef - (k.n.position + Vector2(0, -16))).normalized()
		if yon == Vector2.ZERO: yon = Vector2.DOWN
		k.hiz = yon * 235.0
		k.s.frame = 5
	Ses.cal("agir", -4)

func _hiclik_bitir() -> void:
	_kopyalari_sil()
	_kararti_sil()
	_hiclik_durum = 0
	_hiclik_atil = false
	boss.govde.visible = true
	boss.govde.modulate.a = 1.0
	boss.poz = 2
	dunya.parca(boss.merkez(), Color("6f55c8"), 18, -20)

func _kopyalari_sil() -> void:
	for k: Dictionary in kopyalar:
		if is_instance_valid(k.n):
			k.n.queue_free()
	kopyalar.clear()

func _kararti_sil() -> void:
	if is_instance_valid(_kararti):
		_kararti.queue_free()
	_kararti = null

# --- döngü ---
func isle(delta: float) -> void:
	if _gecis_t > 0.0:
		_gecis_t = maxf(0.0, _gecis_t - delta)
	_bicim_t += delta
	if _bicim_t >= BICIM_SURE and boss.plan.is_empty():
		bicim_degistir(true)
	_iz_kaydet(delta)
	_delik_isle(delta)
	_yanki_isle(delta)
	_hiclik_isle(delta)

func _iz_kaydet(delta: float) -> void:
	if not is_instance_valid(dunya.oyuncu): return
	_iz_t += delta
	if _iz_t < IZ_ARALIK: return
	_iz_t -= IZ_ARALIK
	_iz[_iz_yaz] = {p = dunya.oyuncu.position, flip = dunya.oyuncu.govde.flip_h}
	_iz_yaz = (_iz_yaz + 1) % IZ_BOY
	if _iz_say < IZ_BOY:
		_iz_say += 1

func _delik_isle(delta: float) -> void:
	for d: Dictionary in delikler.duplicate():
		d.t = float(d.t) + delta
		var p: Vector2 = d.p
		if float(d.t) >= DELIK_UYARI and float(d.t) < DELIK_UYARI + DELIK_SURE:
			d.hasar_t = float(d.hasar_t) - delta
			if float(d.hasar_t) <= 0.0 and is_instance_valid(dunya.oyuncu) and dunya.oyuncu.position.distance_to(p) < DELIK_R:
				if dunya.oyuncu.hasar_al(12.0 * boss.guc, p, 60.0):
					d.hasar_t = DELIK_ARALIK
			for c: Node in dunya.ust.get_children():
				if c is Mermi and not c.is_queued_for_deletion():
					if (c as Node2D).position.distance_to(p) < DELIK_R:
						dunya.parca((c as Node2D).position, Color("3a3a6a"), 5, 0)
						c.queue_free()
		elif float(d.t) >= DELIK_UYARI + DELIK_SURE:
			dunya.parca(p, Color("2a2a4a"), 10, -10)
			delikler.erase(d)

func _yanki_isle(delta: float) -> void:
	for y: Dictionary in yankilar.duplicate():
		y.t = float(y.t) + delta
		y.pat_t = float(y.pat_t) - delta
		var yol: Array = y.yol
		var k: float = clampf(float(y.t) / YANKI_SURE, 0.0, 1.0)
		var f: float = k * float(yol.size() - 1)
		var i0: int = mini(int(f), yol.size() - 1)
		var i1: int = mini(i0 + 1, yol.size() - 1)
		var frac: float = f - float(i0)
		var n0: Dictionary = yol[i0]
		var n1: Dictionary = yol[i1]
		var s: Sprite2D = y.s
		if not is_instance_valid(s):
			yankilar.erase(y)
			continue
		s.position = (n0.p as Vector2).lerp(n1.p as Vector2, frac)
		s.flip_h = n0.flip
		s.frame = 4 + int(float(y.t) * 10.0) % 6
		if float(y.pat_t) <= 0.0:
			y.pat_t = YANKI_PAT_ARALIK
			dunya.tehlike(s.position, 18.0, 0.6, 14.0 * boss.guc)
		if float(y.t) >= YANKI_SURE:
			dunya.parca(s.position + Vector2(0, -8), Color("463a78"), 8, -10)
			s.queue_free()
			yankilar.erase(y)

func _hiclik_isle(delta: float) -> void:
	if not _hiclik_atil: return
	var o: Vector2 = dunya.oyuncu.merkez()
	for k: Dictionary in kopyalar:
		if not is_instance_valid(k.n): continue
		var n: Node2D = k.n
		var yeni_p: Vector2 = icerde(n.position + (k.hiz as Vector2) * delta, 24.0)
		if not dunya.duvar_mi(yeni_p):
			n.position = yeni_p
		if k.gercek:
			boss.global_position = n.position
		k.iz_t = float(k.iz_t) - delta
		if float(k.iz_t) <= 0.0:
			k.iz_t = 0.07
			dunya.golge_iz(k.s, n.position)
		if not k.vurdu and (n.position + Vector2(0, -16)).distance_to(o) < 22.0:
			var hasar_m: float = 18.0 * boss.guc if k.gercek else 9.0 * boss.guc
			if dunya.oyuncu.hasar_al(hasar_m, n.position + Vector2(0, -16), 170.0):
				k.vurdu = true

func hasar(n: float, sessiz: bool) -> float:
	if _hiclik_durum == 2:
		return 0.0
	if _hiclik_durum == 1 and not sessiz:
		for k: Dictionary in kopyalar:
			if is_instance_valid(k.n):
				var p: Vector2 = k.n.position + Vector2(0, -16)
				dunya.parca(p, Color("6868aa"), 14, -20)
				dunya.halka(p, 24.0, Color("88a8ff"))
		Ses.cal("kritik", -6)
		dunya.sars(6.0)
		boss.sersemle(1.8)
		return n
	return n

func gorunum(govde: Sprite2D) -> void:
	if _hiclik_durum != 0:
		govde.visible = false
		return
	govde.visible = true
	var r: float = 0.35
	var g: float = 0.35
	var b: float = 0.55
	var a: float = 1.0
	if _gecis_t > 0.0:
		var k: float = absf(_gecis_t - GECIS_SURE * 0.5) / (GECIS_SURE * 0.5)
		a = 0.35 + 0.65 * k
		var olcek: float = 0.72 + 0.28 * k
		govde.scale = Vector2(olcek, 1.0 / maxf(olcek, 0.5))
	elif boss.sersem > 0.0:
		r = 0.45
		g = 0.45
		b = 0.75
	var titre: float = sin(saat * 47.0) * 0.04
	if kendi:
		r += 0.55
		g += 0.55
		b += 0.45
	govde.modulate = Color(r + titre, g + titre, b + titre, a)

func iptal() -> void:
	delikler.clear()
	for y: Dictionary in yankilar:
		if is_instance_valid(y.s):
			y.s.queue_free()
	yankilar.clear()
	_kopyalari_sil()
	_kararti_sil()
	_hiclik_durum = 0
	_hiclik_atil = false
	_gecis_t = 0.0
	if is_instance_valid(boss) and is_instance_valid(boss.govde):
		boss.govde.visible = true
		boss.govde.modulate = Color.WHITE if kendi else Color(0.35, 0.35, 0.55, 1.0)
	queue_redraw()

func temiz() -> bool:
	return delikler.is_empty() and yankilar.is_empty() and kopyalar.is_empty() and _hiclik_durum == 0 and not is_instance_valid(_kararti)

func _draw() -> void:
	for d: Dictionary in delikler:
		var p: Vector2 = d.p
		var t: float = d.t
		if t < DELIK_UYARI:
			var k: float = clampf(t / DELIK_UYARI, 0.0, 1.0)
			draw_circle(p, DELIK_R * k, Color(0.06, 0.05, 0.14, 0.35 + 0.3 * k))
			draw_arc(p, DELIK_R, 0.0, TAU, 28, Color(0.55, 0.45, 0.95, 0.85), 1.5)
		else:
			var kalan: float = (DELIK_UYARI + DELIK_SURE) - t
			var sol: float = clampf(kalan / 0.4, 0.0, 1.0)
			draw_circle(p, DELIK_R, Color(0.02, 0.01, 0.05, 0.96 * sol))
			var noktalar: PackedVector2Array = PackedVector2Array()
			for i in 24:
				var a: float = TAU * float(i) / 24.0
				var r_t: float = DELIK_R + sin(saat * 18.0 + float(i) * 2.1) * 2.2
				noktalar.append(p + Vector2.from_angle(a) * r_t)
			noktalar.append(noktalar[0])
			draw_polyline(noktalar, Color(0.45, 0.4, 0.9, 0.9 * sol), 2.0)
			draw_arc(p, DELIK_R - 4.0, 0.0, TAU, 24, Color(0.28, 0.22, 0.55, 0.55 * sol), 1.0)
	if _hiclik_durum == 1:
		for k: Dictionary in kopyalar:
			if k.gercek and is_instance_valid(k.n):
				var p: Vector2 = k.n.position + Vector2(0, -26)
				draw_circle(p + Vector2(-4, 0), 1.8, Color(0.75, 0.9, 1.0, 0.95))
				draw_circle(p + Vector2(4, 0), 1.8, Color(0.75, 0.9, 1.0, 0.95))
	elif _hiclik_durum == 0 and is_instance_valid(boss) and not boss.oldu:
		var m: Vector2 = boss.global_position
		var r_tit: float = 20.0 + sin(saat * 23.0) * 1.5
		draw_arc(m, r_tit, 0.0, TAU, 20, Color(0.22, 0.22, 0.48, 0.45), 1.2)
