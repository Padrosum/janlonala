extends BekciHamle
## Yer davulu: üç kez ağır vurur; her vuruş dışarı doğru genişleyen ince bir halka dalgası gönderir.

const VURUS_ADET := 3
const UYARI := 0.5
const VURUS_ARALIK := 0.7
const DALGA_HIZ := 110.0
const DALGA_EN_R := 130.0
const ESIT_PAY := 3.5

var _vurus := 0
var _uyari_k := 0.0
var _uyari_ses := -1
var _hasar := 10.0
var _dalgalar: Array = []          # {merkez: Vector2, r: float, r_once: float, vurdu: bool}

func _init() -> void:
	bekle = 8.0

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak < 130.0

func basla() -> void:
	_vurus = 0
	_uyari_k = 0.0
	_uyari_ses = -1
	_hasar = 10.0 * (1.0 + 0.2 * Oyun.derinlik())
	_dalgalar.clear()
	var fark: Vector2 = dunya.hedef() - d.merkez()
	if fark.length() > 1.0: d.bakis = fark.normalized()

func _vurus_ani(i: int) -> float:
	return UYARI + float(i) * VURUS_ARALIK

func _vur() -> void:
	var m: Vector2 = d.merkez()
	_dalgalar.append({merkez = m, r = 0.0, r_once = 0.0, vurdu = false})
	Ses.cal("sarsinti", -6)
	dunya.sars(4.0)
	dunya.parca(m, Color("f7a52b"), 10, -25)
	dunya.gorsel.dalga(m, 34.0)
	d.dev.vur(-0.34, 0.0, Vector2(0, 3.0))

func isle(delta: float) -> bool:
	d.yuru(Vector2.ZERO, delta)
	_uyari_k = 0.0
	if _vurus < VURUS_ADET:
		var an: float = _vurus_ani(_vurus)
		if t >= an:
			_vur()
			_vurus += 1
		elif t >= an - UYARI:
			_uyari_k = clampf((t - (an - UYARI)) / UYARI, 0.0, 1.0)
			if _uyari_ses != _vurus:
				_uyari_ses = _vurus
				Ses.cal("uyari", -16)
	var oy: Vector2 = dunya.oyuncu.merkez()
	var kalan_d: Array = []
	for w in _dalgalar:
		var r_once: float = w.r
		var r: float = r_once + DALGA_HIZ * delta
		w.r_once = r_once
		w.r = r
		if not w.vurdu:
			var uzak: float = oy.distance_to(w.merkez)
			if uzak >= r_once - ESIT_PAY and uzak <= r + ESIT_PAY and dunya.gorus(w.merkez, oy):
				if dunya.oyuncu.hasar_al(_hasar, w.merkez, 120.0):
					w.vurdu = true
		if r <= DALGA_EN_R:
			kalan_d.append(w)
	_dalgalar = kalan_d
	return t < 3.5 and (_vurus < VURUS_ADET or not _dalgalar.is_empty())

func gorunum() -> void:
	if _uyari_k > 0.0:
		d.dev.hedef(-0.18 * _uyari_k, 0.0, Vector2(0, -3.5 * _uyari_k))
		if _uyari_k > 0.7: d.dev.kay_h.x += 1.4 * signf(sin(t * 70.0))
		d.govde.modulate = Color(1.0 + 0.55 * _uyari_k, 1.0 + 0.25 * _uyari_k, 1.0 - 0.1 * _uyari_k)
	else:
		d.dev.hedef()
		d.govde.modulate = Color.WHITE

func iptal() -> void:
	_dalgalar.clear()
	_vurus = 0
	_uyari_k = 0.0
	_uyari_ses = -1
	if is_instance_valid(d):
		d.govde.visible = true
		d.govde.modulate = Color.WHITE
		d.dev.hedef()

func temiz() -> bool:
	return _dalgalar.is_empty()

func _draw() -> void:
	if _uyari_k > 0.0 and is_instance_valid(d) and not d.oldu:
		var m: Vector2 = d.merkez()
		draw_arc(m, 22.0, 0.0, TAU, 28, Color(1.0, 0.45, 0.15, 0.35), 1.0)
		draw_circle(m, 6.0 + 16.0 * _uyari_k, Color(1.0, 0.55, 0.18, 0.18 + 0.15 * _uyari_k))
		draw_arc(m, 6.0 + 16.0 * _uyari_k, 0.0, TAU, 28, Color(1.0, 0.72, 0.22, 0.85), 1.5)
	for w in _dalgalar:
		var m: Vector2 = w.merkez
		var r: float = w.r
		var alfa: float = clampf((DALGA_EN_R - r) / 30.0, 0.0, 1.0)
		draw_arc(m, r, 0.0, TAU, 48, Color(0.97, 0.45, 0.15, 0.32 * alfa), 4.5)
		draw_arc(m, r, 0.0, TAU, 48, Color(0.97, 0.65, 0.17, 0.92 * alfa), 2.0)
		if r > 1.5:
			draw_arc(m, r - 1.2, 0.0, TAU, 48, Color(1.0, 0.92, 0.65, 0.7 * alfa), 1.0)
