extends BekciHamle
## Ağ Ören'in ikinci hareketi: oyuncunun iki yanına ağ ipi gerer.
## İpe değen yavaşlar ve örümcek bir kez kayıp uyarılı ısırık atar; yakından saldırıyla kopar.

const UYARI_SURE: float = 0.7
const IP_SURE: float = 3.0
const ISIRIK_UYARI: float = 0.5
const ISIRIK_BITIS: float = 0.72
const YARI_EN: float = 42.0
const DEGME_R: float = 9.0
const KES_R: float = 24.0
const KAY_HIZ: float = 230.0
const ISIRIK_R: float = 22.0

var uc_a: Vector2 = Vector2.ZERO
var uc_b: Vector2 = Vector2.ZERO
var uyari_aktif: bool = false
var ip_aktif: bool = false
var ip_t: float = 0.0
var kaydi: bool = false
var kayma: bool = false
var kayma_t: float = 0.0
var kay_hedef: Vector2 = Vector2.ZERO
var isir_hazir: bool = false
var isir_vurdu: bool = false
var isir_t: float = 0.0
var isir_nokta: Vector2 = Vector2.ZERO
var titreme: float = 0.0

func _init() -> void:
	bekle = 8.0

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak < 130.0

func basla() -> void:
	var h: Vector2 = dunya.hedef()
	var fark: Vector2 = h - d.merkez()
	var yon: Vector2 = fark.normalized() if fark.length() > 1.0 else d.bakis
	var yan: Vector2 = yon.orthogonal()
	d.bakis = yon
	uc_a = _uc_bul(h, -yan, YARI_EN)
	uc_b = _uc_bul(h, yan, YARI_EN)
	if uc_a.distance_to(uc_b) < 20.0:
		uc_a = h - yan * 10.0
		uc_b = h + yan * 10.0
	uyari_aktif = true
	ip_aktif = false
	ip_t = 0.0
	kaydi = false
	kayma = false
	kayma_t = 0.0
	isir_hazir = false
	isir_vurdu = false
	isir_t = 0.0
	titreme = 0.0
	material = dunya.parlak
	Ses.cal("uyari", -14)

func _uc_bul(bas: Vector2, yon: Vector2, uzunluk: float) -> Vector2:
	var son: Vector2 = bas
	var adim_sayisi: int = int(uzunluk / 4.0)
	for i in range(1, adim_sayisi + 1):
		var aday: Vector2 = bas + yon * (4.0 * float(i))
		if dunya.duvar_mi(aday):
			break
		son = aday
	return son

func isle(delta: float) -> bool:
	titreme = maxf(0.0, titreme - delta * 3.0)
	if t < UYARI_SURE:
		d.yuru(Vector2.ZERO, delta)
		return true
	if uyari_aktif:
		uyari_aktif = false
		ip_aktif = true
		ip_t = 0.0
		Ses.cal("ok", -10)
		dunya.parca(uc_a, Color("d8ded0"), 6, 0)
		dunya.parca(uc_b, Color("d8ded0"), 6, 0)
	ip_t += delta
	var o: Oyuncu = dunya.oyuncu
	var om: Vector2 = o.merkez()
	var yakin: Vector2 = Geometry2D.get_closest_point_to_segment(om, uc_a, uc_b)
	var ip_mesafe: float = om.distance_to(yakin)
	if ip_aktif and not o.oldu and o.durum == Oyuncu.D.SALDIRI and o.vurdu and ip_mesafe <= KES_R:
		_ip_kopar(yakin)
		return false
	var degiyor: bool = ip_aktif and not o.oldu and ip_mesafe <= DEGME_R
	if degiyor:
		o.yavas = 0.15
		titreme = 1.0
		if not kaydi:
			kaydi = true
			kayma = true
			kayma_t = 0.0
			kay_hedef = om
			Ses.cal("savur", -12)
	if kayma:
		kayma_t += delta
		var fark: Vector2 = kay_hedef - d.merkez()
		if fark.length() > 1.0:
			d.bakis = fark.normalized()
		var ileri: Vector2 = d.position + d.bakis * 8.0
		if fark.length() > 15.0 and kayma_t < 0.55 and not dunya.duvar_mi(ileri):
			d.yuru(d.bakis * KAY_HIZ, delta)
			if int(kayma_t * 30.0) != int((kayma_t - delta) * 30.0):
				dunya.golge_iz(d.govde, d.position)
		else:
			d.yuru(Vector2.ZERO, delta)
			kayma = false
			_isir_basla()
		return true
	if isir_hazir:
		d.yuru(Vector2.ZERO, delta)
		isir_t += delta
		if isir_t >= ISIRIK_UYARI and not isir_vurdu:
			isir_vurdu = true
			_isir_vur()
		if isir_t >= ISIRIK_BITIS:
			isir_hazir = false
		return true
	d.yuru(Vector2.ZERO, delta)
	if not o.oldu:
		var bak: Vector2 = om - d.merkez()
		if bak.length() > 1.0:
			d.bakis = bak.normalized()
	return ip_t < IP_SURE

func _isir_basla() -> void:
	isir_hazir = true
	isir_vurdu = false
	isir_t = 0.0
	var f: Vector2 = dunya.oyuncu.merkez() - d.merkez()
	if f.length() > 1.0:
		d.bakis = f.normalized()
	isir_nokta = d.merkez() + d.bakis * minf(14.0, f.length())
	Ses.cal("uyari", -14)

func _isir_vur() -> void:
	Ses.cal("savur", -8)
	d.dev.vur(0.16, signf(d.bakis.x + 0.01) * 0.4, d.bakis * 5.0)
	dunya.kesik(d, d.bakis.angle(), 22.0, 90.0, 1.0, Color("c8f0b0"), Vector2(0, -6))
	if not dunya.oyuncu.oldu and dunya.oyuncu.merkez().distance_to(isir_nokta) <= ISIRIK_R + 3.0:
		dunya.oyuncu.hasar_al(d.hasar, d.merkez(), 120.0)

func _ip_kopar(p: Vector2) -> void:
	ip_aktif = false
	uyari_aktif = false
	kayma = false
	isir_hazir = false
	Ses.cal("savur", -10)
	dunya.parca(p, Color("e8ece0"), 14, 0)
	dunya.parca(uc_a.lerp(uc_b, 0.5), Color("c8d0be"), 8, 0)
	queue_redraw()

func gorunum() -> void:
	if not is_instance_valid(d):
		return
	var s: float = signf(d.bakis.x + 0.01)
	if uyari_aktif:
		d.dev.hedef(-0.12, -s * 0.14, -d.bakis * 1.5)
		d.govde.modulate = Color(1.2, 1.3, 1.1)
	elif kayma:
		d.dev.hedef(-0.2, s * 0.35, d.bakis * 2.5)
		d.govde.modulate = Color(1.25, 1.35, 1.1)
	elif isir_hazir and not isir_vurdu:
		var k: float = clampf(isir_t / ISIRIK_UYARI, 0.0, 1.0)
		d.dev.hedef(-0.18 * k, -s * 0.2 * k, -d.bakis * 3.0 * k)
		d.govde.modulate = Color(1.5, 1.15, 1.0)
	else:
		d.dev.hedef(-0.04, 0.0, Vector2.ZERO)
		d.govde.modulate = Color.WHITE

func iptal() -> void:
	uyari_aktif = false
	ip_aktif = false
	ip_t = 0.0
	kaydi = false
	kayma = false
	kayma_t = 0.0
	isir_hazir = false
	isir_vurdu = false
	isir_t = 0.0
	titreme = 0.0
	uc_a = Vector2.ZERO
	uc_b = Vector2.ZERO
	material = null
	if is_instance_valid(d):
		d.govde.visible = true
		d.govde.modulate = Color.WHITE
		d.dev.hedef()

func temiz() -> bool:
	return not uyari_aktif and not ip_aktif and not kayma and not isir_hazir

func _draw() -> void:
	if not is_instance_valid(d) or not is_instance_valid(dunya):
		return
	if uyari_aktif:
		var k: float = clampf(t / UYARI_SURE, 0.0, 1.0)
		var uz: float = minf(1.0, k / 0.35)
		var m: Vector2 = d.merkez()
		draw_line(m, m.lerp(uc_a, uz), Color(0.9, 0.94, 0.85, 0.45), 1.0)
		draw_line(m, m.lerp(uc_b, uz), Color(0.9, 0.94, 0.85, 0.45), 1.0)
		draw_line(uc_a, uc_b, Color(1.0, 0.28, 0.18, 0.22), 5.0)
		draw_line(uc_a, uc_b, Color(1.0, 0.45, 0.3, 0.45 + 0.45 * k), 1.0)
		var orta_ip: Vector2 = uc_a.lerp(uc_b, 0.5)
		draw_line(orta_ip, orta_ip.lerp(uc_a, k), Color(1.0, 0.8, 0.7, 0.8), 1.0)
		draw_line(orta_ip, orta_ip.lerp(uc_b, k), Color(1.0, 0.8, 0.7, 0.8), 1.0)
		for uc: Vector2 in [uc_a, uc_b]:
			draw_circle(uc, 3.0 + k * 1.5, Color("120c14"))
			draw_circle(uc, 2.0 + k, Color(0.9, 0.94, 0.86, 0.55 + 0.45 * k))
	elif ip_aktif:
		var a: float = clampf((IP_SURE - ip_t) / 0.35, 0.0, 1.0)
		var orta_s: Vector2 = uc_a.lerp(uc_b, 0.5)
		if titreme > 0.01:
			var dik: Vector2 = (uc_b - uc_a).normalized().orthogonal()
			orta_s += dik * sin(t * 55.0) * 2.5 * titreme
		draw_line(uc_a + Vector2(0, 5), uc_b + Vector2(0, 5), Color(0, 0, 0, 0.25 * a), 1.0)
		var ip_renk: Color = Color(0.94, 0.96, 0.88, 0.9 * a)
		draw_line(uc_a, orta_s, Color("120c14"), 3.0)
		draw_line(orta_s, uc_b, Color("120c14"), 3.0)
		draw_line(uc_a, orta_s, ip_renk, 1.0)
		draw_line(orta_s, uc_b, ip_renk, 1.0)
		var yon_ip: Vector2 = (uc_b - uc_a).normalized()
		var yan_ip: Vector2 = yon_ip.orthogonal()
		for u_i in [0, 1]:
			var uc: Vector2 = uc_a if u_i == 0 else uc_b
			var ic: Vector2 = yon_ip if u_i == 0 else -yon_ip
			draw_line(uc, uc + ic * 8.0 + yan_ip * 5.0, Color(0.88, 0.9, 0.84, 0.55 * a), 1.0)
			draw_line(uc, uc + ic * 8.0 - yan_ip * 5.0, Color(0.88, 0.9, 0.84, 0.55 * a), 1.0)
			draw_circle(uc, 4.0, Color("120c14"))
			draw_circle(uc, 2.5, ip_renk)
	if isir_hazir and not isir_vurdu:
		var bk: float = clampf(isir_t / ISIRIK_UYARI, 0.0, 1.0)
		draw_circle(isir_nokta, ISIRIK_R, Color(1.0, 0.2, 0.12, 0.16))
		draw_circle(isir_nokta, ISIRIK_R * bk, Color(1.0, 0.25, 0.15, 0.32))
		draw_arc(isir_nokta, ISIRIK_R, 0.0, TAU, 24, Color(1.0, 0.35, 0.2, 0.85), 1.0)
		var yan_b: Vector2 = d.bakis.orthogonal()
		var acik: float = lerpf(8.0, 2.0, bk)
		draw_line(isir_nokta + yan_b * acik, isir_nokta + d.bakis * 6.0, Color("fff0c0"), 1.0)
		draw_line(isir_nokta - yan_b * acik, isir_nokta + d.bakis * 6.0, Color("fff0c0"), 1.0)
