extends BekciHamle
## Kan İçen: "Kan bağı". Nişan çizgisi sonrası oyuncudan can emer ve en yaralı yoldaşına (yoksa kendine) 3 katını verir.

const NISAN_SURE: float = 0.6
const BAG_SURE: float = 3.0
const BAG_MENZIL: float = 120.0
const EMME_ORAN: float = 0.3
const SIFA_CARPAN: float = 3.0
const RENK_IP: Color = Color(0.92, 0.14, 0.18, 0.95)
const RENK_ACIK: Color = Color(1.0, 0.55, 0.48, 0.95)
const RENK_SIFA: Color = Color(0.95, 0.3, 0.32, 0.85)

var _asama: int = 0
var _kacindi: bool = false
var _bag_t: float = 0.0
var _tik_t: float = 0.0
var _biriken_em: float = 0.0
var _biriken_sifa: float = 0.0
var _sifa_hedef: Dusman = null

func _init() -> void:
	bekle = 9.0

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak < 115.0 and not dunya.oyuncu.oldu

func basla() -> void:
	_asama = 1
	_kacindi = false
	_bag_t = 0.0
	_tik_t = 0.0
	_biriken_em = 0.0
	_biriken_sifa = 0.0
	_sifa_hedef = null
	material = dunya.parlak
	z_index = 2
	Ses.cal("uyari", -12)

func isle(delta: float) -> bool:
	d.yuru(Vector2.ZERO, delta)
	var o: Oyuncu = dunya.oyuncu
	if d.oldu or o.oldu or d.durum == Dusman.D.SERSEM:
		return false
	var bas: Vector2 = d.merkez()
	var son: Vector2 = o.merkez()
	var fark: Vector2 = son - bas
	if fark.length() > 1.0:
		d.bakis = fark.normalized()
	if _asama == 1:
		if o.yenilmez > 0.0:
			_kacindi = true
		if t >= NISAN_SURE:
			if _kacindi or o.yenilmez > 0.0 or fark.length() > BAG_MENZIL or not dunya.gorus(bas, son):
				Ses.cal("red", -14)
				dunya.parca(son, RENK_IP, 8, -20)
				return false
			_asama = 2
			_bag_t = 0.0
			_tik_t = 0.0
			_sifa_hedef = _sifa_hedefi()
			Ses.cal("buyu", -10)
			dunya.halka(son, 14.0, RENK_IP)
			dunya.parca(son, RENK_IP, 10, -20)
		return true
	# bağ sürerken kopma koşulları: mesafe, görüş ya da sersemleme
	if fark.length() > BAG_MENZIL or not dunya.gorus(bas, son):
		Ses.cal("red", -14)
		dunya.parca(bas.lerp(son, 0.5), RENK_IP, 10, -15)
		return false
	_bag_t += delta
	_tik_t += delta
	var emilen: float = d.hasar * EMME_ORAN * delta
	var onceki: float = Oyun.can
	Oyun.can = maxf(1.0, Oyun.can - emilen)
	var gercek: float = onceki - Oyun.can
	_sifa_hedef = _sifa_hedefi()
	var verilen: float = gercek * SIFA_CARPAN
	if is_instance_valid(_sifa_hedef) and not _sifa_hedef.oldu:
		_sifa_hedef.can = minf(_sifa_hedef.can_en, _sifa_hedef.can + verilen)
		_sifa_hedef._bar_t = 3.0
	_biriken_em += gercek
	_biriken_sifa += verilen
	if _tik_t >= 0.5:
		_tik_t -= 0.5
		if _biriken_em >= 0.5:
			dunya.sayi(son + Vector2(0, -8), "-%d" % int(round(_biriken_em)), Color("ff6a50"))
		if _biriken_sifa >= 0.5 and is_instance_valid(_sifa_hedef):
			dunya.sayi(_sifa_hedef.merkez() + Vector2(0, -8), "+%d" % int(round(_biriken_sifa)), Color("9fe07a"))
		dunya.parca(son, RENK_IP, 4, -20)
		if is_instance_valid(_sifa_hedef):
			dunya.parca(_sifa_hedef.merkez(), Color("d1503f"), 5, -25)
		Ses.cal("ic", -18)
		_biriken_em = 0.0
		_biriken_sifa = 0.0
	return _bag_t < BAG_SURE

func _sifa_hedefi() -> Dusman:
	var secilen: Dusman = null
	var oran: float = 1.0
	for n: Node in get_tree().get_nodes_in_group("dusman"):
		if n is Dusman:
			var y: Dusman = n
			if y == d or y.oldu or y.sahte or y.durum == Dusman.D.UYKU:
				continue
			if y.can >= y.can_en:
				continue
			if y.global_position.distance_to(d.global_position) >= Dusman.BUYU_MESAFE:
				continue
			if not dunya.gorus(d.merkez(), y.merkez()):
				continue
			var r: float = y.can / y.can_en
			if r < oran:
				oran = r
				secilen = y
	return secilen if secilen != null else d

func gorunum() -> void:
	if _asama == 1:
		d.dev.hedef(0.12 * sin(t * 8.0), 0.0, Vector2(0, -2.0))
		d.govde.modulate = Color(1.35, 0.85, 0.85)
	elif _asama == 2:
		d.dev.hedef(0.08 * sin(t * 14.0))
		d.govde.modulate = Color(1.45, 0.72, 0.72)

func iptal() -> void:
	_asama = 0
	_kacindi = false
	_bag_t = 0.0
	_tik_t = 0.0
	_biriken_em = 0.0
	_biriken_sifa = 0.0
	_sifa_hedef = null
	z_index = 0
	if is_instance_valid(d) and is_instance_valid(d.govde):
		d.govde.visible = true
		d.govde.modulate = Color.WHITE

func temiz() -> bool:
	return _asama == 0 and _sifa_hedef == null and not _kacindi and not surer

func _draw() -> void:
	if not surer or not is_instance_valid(d) or d.oldu:
		return
	if not is_instance_valid(dunya) or not is_instance_valid(dunya.oyuncu):
		return
	var bas: Vector2 = d.merkez()
	var son: Vector2 = dunya.oyuncu.merkez()
	if _asama == 1:
		var k: float = clampf(t / NISAN_SURE, 0.0, 1.0)
		var renk: Color = Color(0.65, 0.45, 0.45, 0.35) if _kacindi else Color(0.95, 0.2, 0.2, 0.28 + 0.35 * k)
		var ic_renk: Color = Color(0.8, 0.65, 0.65, 0.4) if _kacindi else Color(1.0, 0.5, 0.45, 0.55 + 0.4 * k)
		draw_line(bas, son, renk, 3.0)
		draw_line(bas, son, ic_renk, 1.0)
		draw_arc(son, 14.0 - 6.0 * k, 0.0, TAU, 20, ic_renk, 1.0)
	elif _asama == 2:
		_ip_ciz(son, bas, RENK_IP, 1.5, 2.8, 28.0)
		draw_arc(son, 8.0 + 1.5 * sin(t * 14.0), 0.0, TAU, 16, Color(RENK_IP.r, RENK_IP.g, RENK_IP.b, 0.65), 1.0)
		draw_arc(bas, 8.0 + 1.5 * sin(t * 14.0 + PI), 0.0, TAU, 16, Color(RENK_IP.r, RENK_IP.g, RENK_IP.b, 0.65), 1.0)
		if is_instance_valid(_sifa_hedef) and _sifa_hedef != d and not _sifa_hedef.oldu:
			_ip_ciz(bas, _sifa_hedef.merkez(), RENK_SIFA, 1.0, 2.0, 22.0)

func _ip_ciz(a: Vector2, b: Vector2, renk: Color, kalin: float, dalga: float, hiz: float) -> void:
	var fark: Vector2 = b - a
	var uz: float = fark.length()
	if uz < 1.0:
		return
	var dik: Vector2 = fark.orthogonal().normalized()
	var parca_sayisi: int = clampi(int(uz / 10.0), 4, 14)
	var noktalar: PackedVector2Array = PackedVector2Array()
	for i in parca_sayisi + 1:
		var k: float = float(i) / float(parca_sayisi)
		var p: Vector2 = a.lerp(b, k)
		if i > 0 and i < parca_sayisi:
			var sapma: float = sin(t * hiz + float(i) * 2.1) * dalga + sin(t * hiz * 1.7 + float(i) * 1.3) * (dalga * 0.4)
			p += dik * sapma
		noktalar.append(p)
	draw_polyline(noktalar, Color(renk.r, renk.g, renk.b, 0.32), kalin + 2.0)
	draw_polyline(noktalar, renk, kalin)
	for j in 3:
		var dk: float = fposmod(t * 1.4 + float(j) / 3.0, 1.0)
		var dp: Vector2 = a.lerp(b, dk) + dik * (sin(t * hiz + dk * float(parca_sayisi) * 2.1) * dalga * 0.5)
		draw_circle(dp, 1.8, RENK_ACIK)
