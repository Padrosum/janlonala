extends BossOzel
## Işığın Sönüşü: arena kararır, yalnız birkaç ışık halkası güvenli kalır. Işığa giren Lucifer daha ağır yaralanır.

const R: float = 34.0
const KARARMA_SURE: float = 1.0
const HASAR_GECIKME: float = 1.3
const HASAR_ARALIK: float = 0.7
const HASAR_MIKTAR: float = 9.0
const SONUS_SURE: float = 5.0
const SON_TEK_SURE: float = 1.5
const TOPLAM_SURE: float = KARARMA_SURE + SONUS_SURE
const TITRE_SURE: float = 0.8
const YENI_UZAK: float = 110.0
const KENAR_PAY: float = 60.0
const ORTU_ALFA: float = 0.8
const HUCRE: float = 8.0
const MERMI_ARALIK: float = 1.0

var aktif: bool = false
var ortu: Node2D = null
var halkalar: Array = []          # {p: Vector2, omur: float, azami: float, isik: Isik, faz: float}
var kararma: float = 0.0
var t: float = 0.0
var _hasar_t: float = 0.0
var _mermi_t: float = 0.0
var _son_tek: bool = false
var _yuksel: float = 0.0

func kur() -> void:
	hamle = {sonus = {evre = 2, bekle = 24.0}}

func basla(_ad: String) -> void:
	iptal()
	boss._hazirlan()
	aktif = true
	t = 0.0
	kararma = 0.0
	_hasar_t = 0.0
	_mermi_t = 0.6
	_son_tek = false
	_yuksel = 0.0
	_ortu_kur()
	_halka_ekle(_yeni_yer(false, true), 2.4)
	_halka_ekle(_yeni_yer(true, false), 3.5)
	_halka_ekle(_yeni_yer(false, false), 4.6)
	dunya.sars(5.0)
	Ses.cal("kukre", -6)
	boss._bitir(7.8, 1.3)

func _ortu_kur() -> void:
	var n: Node2D = Node2D.new()
	n.z_index = 5
	n.material = dunya.parlak
	n.draw.connect(_ortu_ciz)
	dunya.ust.add_child(n)
	ortu = n

func _ortu_ciz() -> void:
	if kararma <= 0.01 or ortu == null: return
	var alan: Rect2 = dunya.boss_alani
	var koyu: Color = Color(0.03, 0.02, 0.06, 1.0)
	var y: float = alan.position.y
	while y < alan.end.y:
		var hh: float = minf(HUCRE, alan.end.y - y)
		var x: float = alan.position.x
		while x < alan.end.x:
			var gg: float = minf(HUCRE, alan.end.x - x)
			var m: Vector2 = Vector2(x + gg * 0.5, y + hh * 0.5)
			var en_yakin: float = 9999.0
			for h in halkalar:
				var hd: Dictionary = h
				var hp: Vector2 = hd.p
				var d: float = m.distance_to(hp)
				if d < en_yakin: en_yakin = d
			if en_yakin > R - 6.0:
				var kenar: float = 1.0 if en_yakin >= R + 10.0 else clampf((en_yakin - (R - 6.0)) / 16.0, 0.0, 1.0)
				var alfa: float = kararma * ORTU_ALFA * kenar
				if alfa > 0.02:
					koyu.a = alfa
					ortu.draw_rect(Rect2(x, y, gg, hh), koyu)
			x += HUCRE
		y += HUCRE

func _yeni_yer(boss_dibinde: bool, oyuncu_yakin: bool) -> Vector2:
	var o: Vector2 = dunya.oyuncu.position
	if boss_dibinde:
		var bp: Vector2 = icerde(boss.position + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 16.0), KENAR_PAY)
		if bp.distance_to(o) <= YENI_UZAK and _ayri_mi(bp, 34.0): return bp
	if oyuncu_yakin:
		for _i in 12:
			var op: Vector2 = icerde(o + Vector2.from_angle(randf() * TAU) * randf_range(16.0, 56.0), KENAR_PAY)
			if _ayri_mi(op, 44.0): return op
	for _i in 24:
		var aday: Vector2 = icerde(o + Vector2.from_angle(randf() * TAU) * randf_range(22.0, YENI_UZAK), KENAR_PAY)
		if aday.distance_to(o) <= YENI_UZAK and _ayri_mi(aday, 48.0): return aday
	return icerde(o + Vector2.from_angle(randf() * TAU) * 32.0, KENAR_PAY)

func _ayri_mi(p: Vector2, min_uzak: float) -> bool:
	for h in halkalar:
		var hd: Dictionary = h
		var hp: Vector2 = hd.p
		if hp.distance_to(p) < min_uzak: return false
	return true

func _halka_ekle(p: Vector2, omur: float) -> void:
	var isik: Isik = dunya.isik_ekle(dunya.alt, p, Color("ffe29a"), 0.85, 0.9)
	dunya.parca(p, Color("ffe29a"), 8, -18)
	halkalar.append({p = p, omur = omur, azami = omur, isik = isik, faz = randf() * TAU})

func _halka_sil(h: Dictionary) -> void:
	var hp: Vector2 = h.p
	var isik: Isik = h.isik
	halkalar.erase(h)
	if is_instance_valid(isik): isik.queue_free()
	dunya.parca(hp, Color("ffe29a"), 6, -12)

func isikta_mi(p: Vector2) -> bool:
	for h in halkalar:
		var hd: Dictionary = h
		var hp: Vector2 = hd.p
		if hp.distance_to(p) <= R: return true
	return false

func isle(delta: float) -> void:
	if not aktif: return
	t += delta
	kararma = clampf(t / KARARMA_SURE, 0.0, 1.0)
	_yuksel = clampf(t / 0.8, 0.0, 1.0)
	if t >= TOPLAM_SURE - SON_TEK_SURE and not _son_tek:
		_son_tek = true
		while halkalar.size() > 1:
			var silinecek: Dictionary = halkalar[0]
			var en_uzak: float = -1.0
			for h in halkalar:
				var hd: Dictionary = h
				var hp: Vector2 = hd.p
				var u: float = hp.distance_to(dunya.oyuncu.position)
				if u > en_uzak:
					en_uzak = u
					silinecek = hd
			_halka_sil(silinecek)
		if halkalar.is_empty():
			_halka_ekle(_yeni_yer(false, true), SON_TEK_SURE + 0.2)
		else:
			var son: Dictionary = halkalar[0]
			var kalan: float = maxf(0.8, TOPLAM_SURE - t + 0.1)
			son.omur = kalan
			son.azami = maxf(float(son.azami), kalan)
	for h in halkalar.duplicate():
		var hd: Dictionary = h
		var yeni_omur: float = float(hd.omur) - delta
		hd.omur = yeni_omur
		var isik: Isik = hd.isik
		if is_instance_valid(isik):
			var titre: float = 1.0
			if yeni_omur < TITRE_SURE:
				titre = 0.25 + 0.75 * absf(sin(t * 28.0 + float(hd.faz)))
			isik.energy = isik.guc * titre
		if yeni_omur <= 0.0:
			_halka_sil(hd)
			if not _son_tek and halkalar.size() < 3:
				_halka_ekle(_yeni_yer(randf() < 0.4, false), randf_range(2.0, 2.7))
	if t >= KARARMA_SURE + HASAR_GECIKME and not dunya.oyuncu.oldu:
		if not isikta_mi(dunya.oyuncu.position):
			_hasar_t -= delta
			if _hasar_t <= 0.0:
				if dunya.oyuncu.hasar_al(HASAR_MIKTAR * boss.guc, boss.merkez(), 25.0):
					_hasar_t = HASAR_ARALIK
					dunya.parca(dunya.oyuncu.merkez(), Color("9070d8"), 6, -15)
		else:
			_hasar_t = minf(_hasar_t, 0.2)
	if t >= KARARMA_SURE and t < TOPLAM_SURE - 0.3:
		_mermi_t -= delta
		if _mermi_t <= 0.0:
			_mermi_t = MERMI_ARALIK
			boss.poz = 2
			Ses.cal("buyu", -8)
			dunya.parca(boss.merkez(), Color("b8a8ff"), 6, -10)
			var aci: float = boss._yon().angle()
			for i: int in [-1, 0, 1]:
				boss._ates(aci + i * 0.28, 96.0, 14.0, "buyu")
	if is_instance_valid(ortu) and Engine.get_physics_frames() % 2 == 0: ortu.queue_redraw()      # 1200 kare; saniyede 30 kez yeter
	if t >= TOPLAM_SURE:
		_patlat_bitir()

func _patlat_bitir() -> void:
	var bm: Vector2 = boss.merkez()
	dunya.cakis(bm, Color("ffe6a0"), 2.6, 2.8, 0.45)
	dunya.halka(bm, 110.0, Color("ffe6a0"))
	for h in halkalar:
		var hd: Dictionary = h
		var hp: Vector2 = hd.p
		dunya.halka(hp, R + 8.0, Color("ffe6a0"))
	Ses.cal("buyu", -4)
	iptal()

func hasar(n: float, _sessiz: bool) -> float:
	if aktif and isikta_mi(boss.position): return n * 1.5
	return n

func gorunum(govde: Sprite2D) -> void:
	if not aktif: return
	govde.position.y -= _yuksel * 12.0
	if isikta_mi(boss.position):
		govde.modulate = govde.modulate.lerp(Color(1.45, 1.3, 0.78), 0.55)

func iptal() -> void:
	aktif = false
	kararma = 0.0
	t = 0.0
	_hasar_t = 0.0
	_mermi_t = 0.0
	_son_tek = false
	_yuksel = 0.0
	if is_instance_valid(ortu):
		ortu.queue_free()
	ortu = null
	for h in halkalar.duplicate():
		var hd: Dictionary = h
		var isik: Isik = hd.isik
		if is_instance_valid(isik): isik.queue_free()
	halkalar.clear()
	if is_instance_valid(boss) and is_instance_valid(boss.govde):
		boss.govde.visible = true
		boss.govde.modulate.a = 1.0
	queue_redraw()

func temiz() -> bool:
	return not aktif and ortu == null and halkalar.is_empty()

func _draw() -> void:
	if not aktif: return
	for h in halkalar:
		var hd: Dictionary = h
		var hp: Vector2 = hd.p
		var omur: float = float(hd.omur)
		var azami: float = maxf(0.1, float(hd.azami))
		var titre: float = 1.0
		if omur < TITRE_SURE:
			titre = 0.3 + 0.7 * absf(sin(t * 28.0 + float(hd.faz)))
		var boss_icinde: bool = hp.distance_to(boss.position) <= R
		draw_circle(hp, R, Color(1.0, 0.88, 0.55, (0.14 if boss_icinde else 0.08) * kararma * titre))
		var renk: Color = Color(1.0, 0.94, 0.68, 0.9 * titre) if boss_icinde else Color(1.0, 0.86, 0.5, 0.7 * titre)
		draw_arc(hp, R, 0.0, TAU, 32, renk, 2.0 if boss_icinde else 1.4)
		draw_arc(hp, R + 3.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(omur / azami, 0.0, 1.0), 28, Color(1.0, 0.86, 0.45, 0.4 * titre), 1.0)
