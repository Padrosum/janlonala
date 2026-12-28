extends BekciHamle
## Ayna hamlesi: önde parlak ayna tutar, dost mermileri geri yansıtır, sonunda 5 cam parçasıyla kırılır.

const ACILIS: float = 0.35
const TUTUS: float = 1.8
const UYARI: float = 0.5
const DONUS_HIZI: float = 1.2
const AYNA_UZAK: float = 14.0
const AYNA_YARI_EN: float = 19.0
const YANSIT_CARPAN: float = 0.8
const PARCA_SAYI: int = 5
const PARCA_ADIM: float = 0.24
const PARCA_HIZ: float = 135.0
const PARCA_CARPAN: float = 0.75
const PARCA_OMUR: float = 2.0

var _parlama: float = 0.0
var _kiril_aci: float = 0.0
var _uyari_basladi: bool = false

func _init() -> void:
	bekle = 8.0

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak < 130.0

func basla() -> void:
	material = dunya.parlak
	_parlama = 0.4
	_uyari_basladi = false
	var f: Vector2 = dunya.hedef() - d.merkez()
	if f.length() > 1.0:
		d.bakis = f.normalized()
	_kiril_aci = d.bakis.angle()
	d.dev.vur(-0.12)
	Ses.cal("uyari", -10)

func isle(delta: float) -> bool:
	d.yuru(Vector2.ZERO, delta)
	_parlama = maxf(0.0, _parlama - delta * 3.5)
	if t < ACILIS + TUTUS:
		var f: Vector2 = dunya.hedef() - d.merkez()
		if f.length() > 1.0:
			d.bakis = d.bakis.rotated(clampf(d.bakis.angle_to(f), -DONUS_HIZI * delta, DONUS_HIZI * delta)).normalized()
	elif not _uyari_basladi:
		_uyari_basladi = true
		_kiril_aci = d.bakis.angle()
		Ses.cal("uyari", -12)
	if t >= ACILIS and t < ACILIS + TUTUS + UYARI:
		_yansit()
	if t >= ACILIS + TUTUS + UYARI:
		_kiril()
		return false
	return true

func _yansit() -> void:
	var n: Vector2 = Vector2.from_angle(_kiril_aci) if _uyari_basladi else d.bakis.normalized()
	var yan: Vector2 = n.orthogonal()
	var ayna_p: Vector2 = d.merkez() + n * AYNA_UZAK
	for c in dunya.ust.get_children():
		if not (c is Mermi):
			continue
		var m: Mermi = c
		if not m.dost or m.gorsel:
			continue
		if m.hiz.dot(n) >= 0.0:
			continue
		var f: Vector2 = m.position - ayna_p
		var ileri: float = f.dot(n)
		var kenar: float = absf(f.dot(yan))
		if ileri >= -8.0 and ileri <= 10.0 + m.genis * 0.25 and kenar <= AYNA_YARI_EN + m.genis * 0.5:
			if m.ne == "balta":                      # balta seker, sahibinin eline döner
				if m.donus: continue
				m.donus = true
				_parlama = 1.0
				Ses.cal("red", -8)
				continue
			m.dost = false
			m.hiz = -m.hiz
			m.hasar = d.hasar * YANSIT_CARPAN
			m.vurus = Callable()
			m.bitis = Callable()
			m.omur = maxf(m.omur, 2.0)
			_parlama = 1.0
			dunya.parca(m.position, Color("d8f4ff"), 10, -10)
			dunya.halka(m.position, 10.0, Color("c5f5dc"))
			dunya.cakis(m.position, Color("9cc4dc"), 1.6, 0.45, 0.18)
			Ses.cal("red", -8)

func _kiril() -> void:
	var yon: Vector2 = Vector2.from_angle(_kiril_aci)
	var ayna_p: Vector2 = d.merkez() + yon * AYNA_UZAK
	var cikis: Vector2 = d.merkez() if dunya.duvar_mi(ayna_p) else ayna_p
	for i in PARCA_SAYI:
		var aci: float = _kiril_aci + (i - 2) * PARCA_ADIM
		var y: Vector2 = Vector2.from_angle(aci)
		var m: Mermi = dunya.mermi(cikis + y * 4.0, y * PARCA_HIZ, d.hasar * PARCA_CARPAN, "buyu", false)
		m.omur = PARCA_OMUR
	dunya.parca(cikis, Color("9cc4dc"), 22, -10)
	dunya.parca(cikis, Color("e8faff"), 12, 0)
	dunya.halka(cikis, 28.0, Color("c5f5dc"))
	dunya.cakis(cikis, Color("9cc4dc"), 2.0, 0.7, 0.25)
	dunya.sars(3.0)
	Ses.cal("testi", -6)

func gorunum() -> void:
	var s: float = signf(d.bakis.x + 0.01)
	if _uyari_basladi:
		var u: float = clampf((t - ACILIS - TUTUS) / UYARI, 0.0, 1.0)
		d.dev.hedef(-0.14 * u, -s * 0.12 * u, -d.bakis * 2.0 * u)
		d.govde.modulate = Color(1.3, 1.45, 1.65).lerp(Color(1.8, 1.95, 2.2), u)
	else:
		var k: float = clampf(t / ACILIS, 0.0, 1.0)
		d.dev.hedef(0.08 * k, s * 0.1 * k)
		d.govde.modulate = Color.WHITE.lerp(Color(1.05, 1.25, 1.45), k)

func iptal() -> void:
	_parlama = 0.0
	_uyari_basladi = false
	if is_instance_valid(d) and is_instance_valid(d.govde):
		d.govde.modulate = Color.WHITE
		d.govde.visible = true
	queue_redraw()

func temiz() -> bool:
	return not surer and not _uyari_basladi

func _draw() -> void:
	if not surer or not is_instance_valid(d) or d.oldu:
		return
	var aci: float = _kiril_aci if _uyari_basladi else d.bakis.angle()
	var n: Vector2 = Vector2.from_angle(aci)
	var yan: Vector2 = n.orthogonal()
	var ayna_p: Vector2 = d.merkez() + n * AYNA_UZAK
	var k: float = ease(clampf(t / ACILIS, 0.0, 1.0), 0.35)
	var yari: float = AYNA_YARI_EN * k
	var uyari_u: float = clampf((t - ACILIS - TUTUS) / UYARI, 0.0, 1.0) if _uyari_basladi else 0.0
	if _uyari_basladi:
		var cikis: Vector2 = d.merkez() if dunya.duvar_mi(ayna_p) else ayna_p
		for i in PARCA_SAYI:
			var y: Vector2 = Vector2.from_angle(_kiril_aci + (i - 2) * PARCA_ADIM)
			draw_line(cikis + y * 4.0, cikis + y * 86.0, Color(0.6, 0.9, 1.0, 0.18 + 0.14 * uyari_u), 3.0)
			draw_line(cikis + y * 4.0, cikis + y * (24.0 + 62.0 * uyari_u), Color(0.88, 0.98, 1.0, 0.55 + 0.35 * uyari_u), 1.0)
	var on := PackedVector2Array()
	var arka := PackedVector2Array()
	var adim := 6
	for i in adim + 1:
		var s: float = lerpf(-1.0, 1.0, float(i) / adim)
		var egri: float = (1.0 - s * s) * 2.5
		on.append(ayna_p + yan * (s * yari) + n * (3.0 + egri))
	for i in range(adim, -1, -1):
		var s: float = lerpf(-1.0, 1.0, float(i) / adim)
		var egri: float = (1.0 - s * s) * 1.5
		arka.append(ayna_p + yan * (s * yari) + n * (-2.5 + egri))
	var govde := PackedVector2Array()
	govde.append_array(on)
	govde.append_array(arka)
	var dis := govde.duplicate()
	dis.append(govde[0])
	draw_polyline(dis, Color(0.08, 0.06, 0.12, 0.85), 3.0)
	var taban: Color = Color(0.45, 0.78, 0.96, 0.62).lerp(Color(0.95, 1.0, 1.0, 0.95), clampf(_parlama + uyari_u * 0.6, 0.0, 1.0))
	draw_colored_polygon(govde, taban)
	draw_polyline(on, Color(0.9, 0.98, 1.0, 0.9), 1.5)
	if k > 0.4:
		var par := PackedVector2Array([
			ayna_p + yan * (-yari * 0.45) - n * 1.0,
			ayna_p + yan * (-yari * 0.15) + n * 4.5,
			ayna_p + yan * (yari * 0.05) + n * 4.5,
			ayna_p + yan * (-yari * 0.25) - n * 1.0,
		])
		draw_colored_polygon(par, Color(1.0, 1.0, 1.0, 0.45 + 0.35 * _parlama))
	if _uyari_basladi:
		var tit: float = 0.7 + 0.3 * sin(t * 48.0)
		var catlak_renk := Color(1.0, 1.0, 1.0, tit)
		draw_line(ayna_p + n * 2.0, ayna_p + yan * (yari * 0.65) - n * 1.0, catlak_renk, 1.0)
		draw_line(ayna_p + n * 2.0, ayna_p - yan * (yari * 0.55) + n * 1.0, catlak_renk, 1.0)
		draw_line(ayna_p + n * 2.0, ayna_p + yan * (yari * 0.2) + n * 4.5, catlak_renk, 1.0)
