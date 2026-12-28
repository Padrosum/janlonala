extends BekciHamle
## Kök çemberi: gömülü kök oyuncunun çevresinde 6 çatlak açar; 0,8 sn sonra saat yönünde dikenler fırlar.

const YARICAP := 42.0
const DIKEN_R := 13.0
const TOPLAM_YUVA := 7
const UYARI := 0.8
const ARALIK := 0.12
const DIKEN_SURE := 0.08
const BITIS := 1.85

var noktalar: Array[Vector2] = []
var merkez := Vector2.ZERO
var _sira := 0
var _patlama: Array[float] = []
var _tehlikeler: Array[Tehlike] = []

func _init() -> void:
	bekle = 8.0

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak < 130.0

func basla() -> void:
	_temizle_liste()
	merkez = dunya.hedef()
	var bas_aci: float = randf() * TAU
	var bos: int = randi() % TOPLAM_YUVA
	for i in range(1, TOPLAM_YUVA):
		var aci: float = bas_aci + (bos + i) * TAU / TOPLAM_YUVA
		var p: Vector2 = merkez + Vector2.from_angle(aci) * YARICAP
		if not dunya.duvar_mi(p):
			noktalar.append(p)
			_patlama.append(-1.0)
	_sira = 0
	Ses.cal("sarsinti", -12)
	Ses.cal("uyari", -14)
	dunya.parca(d.merkez(), Color("6d3e30"), 14, 0)

func isle(delta: float) -> bool:
	d.yuru(Vector2.ZERO, delta)
	while _sira < noktalar.size() and t >= UYARI + _sira * ARALIK:
		var p: Vector2 = noktalar[_sira]
		var h: Tehlike = dunya.tehlike(p, DIKEN_R, DIKEN_SURE, d.hasar * 0.8)
		_tehlikeler.append(h)
		_patlama[_sira] = t
		dunya.parca(p, Color("6d3e30"), 8, -35)
		_sira += 1
	return t < BITIS

func gorunum() -> void:
	d.dev.hedef(0.0)
	d.govde.visible = false
	d.govde.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var golge: CanvasItem = d.get_node_or_null("Golge") as CanvasItem
	if golge:
		golge.modulate.a = 0.0

func iptal() -> void:
	_temizle_liste()
	merkez = Vector2.ZERO
	_sira = 0
	if is_instance_valid(d):
		d.govde.visible = true
		d.govde.modulate = Color.WHITE
		var golge: CanvasItem = d.get_node_or_null("Golge") as CanvasItem
		if golge:
			golge.modulate.a = 1.0

func temiz() -> bool:
	if not noktalar.is_empty():
		return false
	for h in _tehlikeler:
		if is_instance_valid(h) and not h.is_queued_for_deletion():
			return false
	return true

func _temizle_liste() -> void:
	for h in _tehlikeler:
		if is_instance_valid(h):
			h.queue_free()
	_tehlikeler.clear()
	noktalar.clear()
	_patlama.clear()

func _draw() -> void:
	if not surer:
		return
	if is_instance_valid(d) and not d.oldu:
		_catlak_ciz(d.global_position, 1.0 + 0.1 * sin(t * 14.0), false)
	var k: float = clampf(t / UYARI, 0.0, 1.0)
	for i in noktalar.size():
		var p: Vector2 = noktalar[i]
		var pat: float = _patlama[i]
		if pat < 0.0:
			var nabiz: float = 0.85 + 0.2 * sin(t * 18.0 + i * 0.6)
			_catlak_ciz(p, nabiz, true)
			draw_arc(p, DIKEN_R, 0.0, TAU, 16, Color(1.0, 0.25, 0.14, 0.55), 1.0)
			draw_circle(p, DIKEN_R * k, Color(1.0, 0.25, 0.14, 0.18))
		else:
			var g: float = t - pat
			if g < 0.35:
				_diken_ciz(p, g / 0.35)
			else:
				_catlak_ciz(p, maxf(0.0, 1.0 - (g - 0.35) / 0.2), false)

func _catlak_ciz(p: Vector2, olcek: float, uyar: bool) -> void:
	if olcek <= 0.05:
		return
	draw_set_transform(p + Vector2(0, -1), 0.0, Vector2(olcek, olcek * 0.55))
	draw_circle(Vector2.ZERO, 7.0 if uyar else 8.0, Color("3d2322"))
	draw_circle(Vector2(0, -1.5), 4.5 if uyar else 5.5, Color("6d3e30"))
	draw_set_transform(Vector2.ZERO)
	for i in 5:
		var y: Vector2 = Vector2.from_angle(i * TAU / 5.0 + 0.4) * Vector2(1.0, 0.6) * olcek
		draw_polyline(PackedVector2Array([y * 4.5, y.rotated(0.25) * 8.0, y * 11.5]), Color("120c14"), 1.0)

func _diken_ciz(p: Vector2, k: float) -> void:
	var uz: float = sin(minf(1.0, k) * PI)
	var boy: float = 16.0 * uz + 3.0
	draw_set_transform(p + Vector2(0, -1), 0.0, Vector2(1.0, 0.55))
	draw_circle(Vector2.ZERO, 9.0, Color("3d2322"))
	draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(PackedVector2Array([
		p + Vector2(-5, 0),
		p + Vector2(-2, -boy * 0.6),
		p + Vector2(0, -boy),
		p + Vector2(2, -boy * 0.6),
		p + Vector2(5, 0),
	]), Color("6d3e30"))
	draw_colored_polygon(PackedVector2Array([
		p + Vector2(-1.5, -boy * 0.55),
		p + Vector2(0, -boy),
		p + Vector2(1.5, -boy * 0.55),
	]), Color("c9b795"))
	for s in [-1, 1]:
		var yan: float = boy * 0.55
		draw_colored_polygon(PackedVector2Array([
			p + Vector2(s * 2, 0),
			p + Vector2(s * 8, -yan),
			p + Vector2(s * 5, 0),
		]), Color("3d2322"))
