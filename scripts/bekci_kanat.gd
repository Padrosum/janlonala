extends BekciHamle
## Kırık Kanat'ın ikinci hamlesi: tek kanatla yükselir, 6 tüy yağdırır, dengesini yitirip yere çakılır.

const YUKSEL_SURE: float = 0.5
const TEPE: float = 34.0
const TUY_SAYI: int = 6
const TUY_ARA: float = 0.16
const TUY_R: float = 14.0
const TUY_UYARI: float = 0.7
const CAKIL_BAS: float = 1.45
const CAKIL_UYARI: float = 0.55
const CAKIL_R: float = 30.0
const SERSEM_SURE: float = 0.9
const CAKIL_AN: float = CAKIL_BAS + CAKIL_UYARI
const BITIS: float = CAKIL_AN + SERSEM_SURE

var _atilan: int = 0
var _tuy_sonra: float = 0.0
var _cakil_basladi: bool = false
var _cakildi: bool = false
var _cakil_yer: Vector2 = Vector2.ZERO
var _tehlikeler: Array[Tehlike] = []
var _tuyler: Array[Dictionary] = []

func _init() -> void:
	bekle = 8.5

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak < 135.0

func basla() -> void:
	material = dunya.parlak
	_atilan = 0
	_tuy_sonra = YUKSEL_SURE
	_cakil_basladi = false
	_cakildi = false
	_cakil_yer = d.position
	_tehlikeler.clear()
	_tuyler.clear()
	d.dev.yuksek = 0.0
	d.dev.vur(-0.18, 0.25)
	Ses.cal("savur", -8)
	dunya.parca(d.merkez(), Color("f0e4c3"), 10, -20)

func isle(delta: float) -> bool:
	d.yuru(Vector2.ZERO, delta)
	_temizle_eski()
	if t < YUKSEL_SURE:
		var k: float = t / YUKSEL_SURE
		d.dev.yuksek = TEPE * (1.0 - (1.0 - k) * (1.0 - k))
		_yuz_don()
	elif not _cakil_basladi:
		d.dev.yuksek = TEPE + sin((t - YUKSEL_SURE) * 10.0) * 3.0
		_yuz_don()
		while _atilan < TUY_SAYI and t >= _tuy_sonra:
			_tuy_at()
			_atilan += 1
			_tuy_sonra += TUY_ARA
		if t >= CAKIL_BAS:
			_cakil_basla()
	elif not _cakildi:
		var k: float = clampf((t - CAKIL_BAS) / CAKIL_UYARI, 0.0, 1.0)
		d.dev.yuksek = TEPE * (1.0 - k * k * k)
		if t >= CAKIL_AN:
			_cakil()
	else:
		d.dev.yuksek = 0.0
		if t >= BITIS:
			return false
	return true

func _yuz_don() -> void:
	var fark: Vector2 = dunya.hedef() - d.merkez()
	if fark.length() > 1.0:
		d.bakis = fark.normalized()

func _tuy_at() -> void:
	var hedef: Vector2 = dunya.hedef()
	var yer: Vector2 = hedef
	if _atilan > 0:
		var temel_aci: float = TAU * float(_atilan - 1) / float(TUY_SAYI - 1) + randf_range(-0.22, 0.22)
		var sapma: Vector2 = Vector2.from_angle(temel_aci) * randf_range(26.0, 50.0)
		yer = _guvenli_yer(hedef, sapma)
	var th: Tehlike = dunya.tehlike(yer, TUY_R, TUY_UYARI, d.hasar * 0.7)
	_tehlikeler.append(th)
	_tuyler.append({yer = yer, bas = t, sure = TUY_UYARI, yan = randf_range(-10.0, 10.0)})
	Ses.cal("ok", -15)
	dunya.parca(d.merkez() + Vector2(0, -d.dev.yuksek), Color("f0e4c3"), 3, -10)
	d.dev.vur(0.08, -0.18 if _atilan % 2 == 0 else 0.18)

func _guvenli_yer(hedef: Vector2, sapma: Vector2) -> Vector2:
	var adaylar: Array[Vector2] = [hedef + sapma, hedef - sapma, hedef + sapma * 0.5]
	for p: Vector2 in adaylar:
		if not dunya.duvar_mi(p):
			return p
	return hedef

func _cakil_basla() -> void:
	_cakil_basladi = true
	_cakil_yer = d.position
	var th: Tehlike = dunya.tehlike(_cakil_yer, CAKIL_R, CAKIL_UYARI, d.hasar)
	_tehlikeler.append(th)
	Ses.cal("uyari", -10)
	d.dev.vur(0.14, 0.45)

func _cakil() -> void:
	_cakildi = true
	d.dev.yuksek = 0.0
	d.dev.vur(-0.42, 0.2)
	dunya.sars(5.5)
	dunya.halka(_cakil_yer, CAKIL_R, Color("f0e4c3"))
	dunya.parca(_cakil_yer, Color("f0e4c3"), 20, 0)
	dunya.parca(_cakil_yer, Color("6f55c8"), 10, -20)
	dunya.gorsel.dalga(_cakil_yer, CAKIL_R)
	dunya.cakis(_cakil_yer, Color("b9a2ff"), 1.0, 0.7, 0.28)
	Ses.cal("sarsinti", -6)

func _temizle_eski() -> void:
	var kalan_t: Array[Tehlike] = []
	for h: Tehlike in _tehlikeler:
		if is_instance_valid(h):
			kalan_t.append(h)
	_tehlikeler = kalan_t
	var kalan_y: Array[Dictionary] = []
	for f: Dictionary in _tuyler:
		if t - float(f.bas) < float(f.sure):
			kalan_y.append(f)
	_tuyler = kalan_y

func gorunum() -> void:
	if t < YUKSEL_SURE:
		var k: float = t / YUKSEL_SURE
		d.govde.modulate = Color(1.0, 1.0, 1.0, lerpf(1.0, 0.65, k))
		d.dev.hedef(-0.18, sin(t * 20.0) * 0.25 + 0.12)
	elif not _cakil_basladi:
		d.govde.modulate = Color(1.1, 1.05, 1.25, 0.62)
		d.dev.hedef(-0.08, 0.18 + sin(t * 16.0) * 0.22)
	elif not _cakildi:
		var k: float = clampf((t - CAKIL_BAS) / CAKIL_UYARI, 0.0, 1.0)
		d.govde.modulate = Color(1.4, 1.05, 1.0, lerpf(0.65, 1.0, k))
		d.dev.hedef(0.22 * k, 0.48 * sin(t * 28.0) * (1.0 - 0.5 * k))
	else:
		d.govde.modulate = Color(0.72, 0.72, 0.92, 1.0)
		d.dev.hedef(-0.14, sin((t - CAKIL_AN) * 8.0) * 0.16)

func iptal() -> void:
	for h: Tehlike in _tehlikeler:
		if is_instance_valid(h):
			h.queue_free()
	_tehlikeler.clear()
	_tuyler.clear()
	if is_instance_valid(d):
		d.dev.yuksek = 0.0
		d.dev.hedef()
		d.govde.visible = true
		d.govde.modulate = Color.WHITE
	_atilan = 0
	_cakil_basladi = false
	_cakildi = false

func temiz() -> bool:
	for h: Tehlike in _tehlikeler:
		if is_instance_valid(h):
			return false
	return _tuyler.is_empty() and (not is_instance_valid(d) or d.dev.yuksek == 0.0)

func _draw() -> void:
	if not surer:
		return
	if is_instance_valid(d) and not _cakildi and d.dev.yuksek > 1.0:
		var oran: float = clampf(d.dev.yuksek / TEPE, 0.0, 1.0)
		draw_arc(d.position, 8.0 + 5.0 * (1.0 - oran), 0.0, TAU, 16, Color(0.73, 0.64, 1.0, 0.35), 1.0)
	for f: Dictionary in _tuyler:
		var k: float = clampf((t - float(f.bas)) / float(f.sure), 0.0, 1.0)
		if k >= 1.0:
			continue
		var yer: Vector2 = f.yer
		var dx: float = sin(k * PI * 3.0) * float(f.yan) * (1.0 - k)
		var dy: float = -95.0 * (1.0 - k * k)
		var p: Vector2 = yer + Vector2(dx, dy)
		var egim: float = cos(k * PI * 3.0) * 0.45
		var uc: Vector2 = Vector2.from_angle(PI * 0.5 + egim) * 5.0
		draw_line(p - uc, p + uc, Color("120c14"), 4.0)
		draw_line(p - uc, p + uc * 0.2, Color("6f55c8"), 2.0)
		draw_line(p + uc * 0.2, p + uc, Color("f0e4c3"), 2.0)
	if is_instance_valid(d) and _cakildi:
		for i in 3:
			var a: float = (t - CAKIL_AN) * 5.5 + TAU * float(i) / 3.0
			var p: Vector2 = (d.position + Vector2(cos(a) * 8.0, -30.0 + sin(a) * 2.4)).round()
			draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color("120c14"))
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color("ffe08a") if sin(a) > 0.0 else Color("c98a3c"))
