extends BekciHamle
## Ceset Yığını ikinci hareketi: şişer, önündeki 100 derecelik koniye 7 yavaş kan mermisi kusar ve 3 kan gölcüğü bırakır.

const SIS_SURE := 0.8
const TOPAR_SURE := 0.5
const KONI_DERECE := 100.0
const MERMI_SAYI := 7
const MERMI_HIZ := 68.0
const MERMI_OMUR := 1.6
const MERMI_HASAR_ORAN := 0.7
const GOLCUK_SAYI := 3
const GOLCUK_SURE := 4.0
const GOLCUK_YARICAP := 16.0
const GOLCUK_ACILAR := [-32.0, 0.0, 32.0]
const GOLCUK_MESAFELER := [34.0, 44.0, 34.0]
const YAVAS_SURE := 0.15
const YAVAS_OLCEK := 0.78

var _ev := 0
var _bitti_normal := false
var _golcukler: Array[Dictionary] = []

func _init() -> void:
	bekle = 8.5

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak < 130.0

func basla() -> void:
	_ev = 1
	_bitti_normal = false
	Ses.cal("uyari", -14)

func isle(delta: float) -> bool:
	d.yuru(Vector2.ZERO, delta)
	if _ev == 1:
		if t < SIS_SURE * 0.625:
			var fark: Vector2 = dunya.hedef() - d.merkez()
			if fark.length() > 1.0:
				var hedef_aci: float = fark.angle()
				d.bakis = d.bakis.rotated(clampf(d.bakis.angle_to(Vector2.from_angle(hedef_aci)), -2.6 * delta, 2.6 * delta)).normalized()
		if t >= SIS_SURE:
			_ev = 2
			_kus()
		return true
	if t >= SIS_SURE + TOPAR_SURE:
		_bitti_normal = true
		return false
	return true

func _kus() -> void:
	var cikis: Vector2 = d.merkez() + d.bakis * 8.0
	var orta_aci: float = d.bakis.angle()
	var yari_rad: float = deg_to_rad(KONI_DERECE * 0.5)
	for i: int in MERMI_SAYI:
		var k: float = float(i) / float(MERMI_SAYI - 1)
		var aci: float = orta_aci + lerpf(-yari_rad, yari_rad, k)
		var m: Mermi = dunya.mermi(cikis, Vector2.from_angle(aci) * MERMI_HIZ, d.hasar * MERMI_HASAR_ORAN, "kan", false)
		m.omur = MERMI_OMUR
	for i: int in GOLCUK_SAYI:
		var aci_g: float = orta_aci + deg_to_rad(GOLCUK_ACILAR[i])
		var yer: Vector2 = _acik_yer(d.position, aci_g, GOLCUK_MESAFELER[i])
		_golcukler.append({p = yer, r = GOLCUK_YARICAP, kalan = GOLCUK_SURE, faz = randf() * TAU})
		dunya.gorsel.leke.ekle(yer, 8, Leke.KAN)
	d.dev.vur(0.28, signf(d.bakis.x + 0.01) * 0.22, -d.bakis * 4.0)
	dunya.parca(cikis, Color("a32c33"), 16, -15)
	dunya.sars(2.5)
	Ses.cal("kukre", -12)
	queue_redraw()

func _acik_yer(bas: Vector2, aci: float, mesafe: float) -> Vector2:
	var yon: Vector2 = Vector2.from_angle(aci)
	for oran: float in [1.0, 0.72, 0.45]:
		var aday: Vector2 = bas + yon * (mesafe * oran)
		if not dunya.duvar_mi(aday):
			return aday
	return bas

func _golcukleri_sil() -> void:
	if _golcukler.is_empty():
		return
	_golcukler.clear()
	queue_redraw()

func iptal() -> void:
	if not _bitti_normal or not is_instance_valid(d) or d.oldu or d.durum == Dusman.D.SERSEM:
		_golcukleri_sil()
	_ev = 0
	_bitti_normal = false
	if is_instance_valid(d):
		d.govde.visible = true
		d.govde.modulate = Color.WHITE
		d.dev.hedef()
		d.dev.boy = 1.0

func temiz() -> bool:
	return _ev == 0 and _golcukler.is_empty()

func gorunum() -> void:
	if _ev == 1:
		var sis: float = clampf(t / SIS_SURE, 0.0, 1.0)
		var tit: float = sin(t * 58.0) * 1.4 * sis if sis > 0.55 else 0.0
		var ezil: float = -0.30 * sis
		d.dev.hedef(ezil, 0.0, Vector2(tit, -2.0 * sis))
		d.dev.boy = 1.0 + 0.26 * sis
		d.govde.scale = Vector2(1.0 / (1.0 + ezil), 1.0 + ezil) * d.dev.boy
		d.govde.position = Vector2(tit, -2.0 * sis)
		d.govde.modulate = Color(1.0 + 0.45 * sis, 1.0 - 0.18 * sis, 1.0 - 0.18 * sis)
	elif _ev == 2:
		var k: float = 1.0 - clampf((t - SIS_SURE) / TOPAR_SURE, 0.0, 1.0)
		d.dev.hedef(0.10 * k, signf(d.bakis.x + 0.01) * 0.12 * k, Vector2.ZERO)
		d.govde.modulate = Color.WHITE.lerp(Color(1.2, 0.88, 0.88), k)

func _physics_process(delta: float) -> void:
	if _golcukler.is_empty():
		return
	if not is_instance_valid(d) or d.oldu or d.durum == Dusman.D.SERSEM:
		_golcukleri_sil()
		return
	var o: Oyuncu = dunya.oyuncu
	var i: int = _golcukler.size() - 1
	while i >= 0:
		var g: Dictionary = _golcukler[i]
		var kalan_g: float = float(g.kalan) - delta
		if kalan_g <= 0.0:
			_golcukler.remove_at(i)
		else:
			g.kalan = kalan_g
			var gp: Vector2 = g.p
			var gr: float = g.r
			if not o.oldu:
				var f: Vector2 = o.position - gp
				if Vector2(f.x, f.y / YAVAS_OLCEK).length() <= gr:
					o.yavas = maxf(o.yavas, YAVAS_SURE)
		i -= 1
	queue_redraw()

func _draw() -> void:
	var saat: float = Time.get_ticks_msec() * 0.001
	for g: Dictionary in _golcukler:
		var gp: Vector2 = g.p
		var gr: float = g.r
		var kalan_g: float = g.kalan
		var alfa: float = clampf(kalan_g / 0.8, 0.0, 1.0)
		var nabiz: float = sin(saat * 4.5 + float(g.faz)) * 0.9
		draw_set_transform(gp, 0.0, Vector2(1.0, YAVAS_OLCEK))
		draw_circle(Vector2.ZERO, gr + 1.5, Color(0.24, 0.05, 0.09, 0.55 * alfa))
		draw_circle(Vector2.ZERO, gr, Color(0.48, 0.10, 0.16, 0.72 * alfa))
		draw_circle(Vector2(-3.0, -2.0), gr * 0.52 + nabiz * 0.4, Color(0.76, 0.22, 0.26, 0.48 * alfa))
		draw_circle(Vector2(5.0, 3.0), 2.5 + nabiz * 0.5, Color(0.92, 0.36, 0.34, 0.42 * alfa))
		draw_set_transform(Vector2.ZERO)
	if _ev == 1 and is_instance_valid(d) and not d.oldu:
		var k: float = clampf(t / SIS_SURE, 0.0, 1.0)
		var m: Vector2 = d.merkez()
		var aci: float = d.bakis.angle()
		draw_colored_polygon(Dunya.yay(m, aci, 58.0, KONI_DERECE), Color(0.85, 0.18, 0.18, 0.14))
		draw_colored_polygon(Dunya.yay(m, aci, 16.0 + 42.0 * k, KONI_DERECE), Color(0.95, 0.22, 0.18, 0.16 + 0.18 * k))
		for i: int in GOLCUK_SAYI:
			var yer: Vector2 = _acik_yer(d.position, aci + deg_to_rad(GOLCUK_ACILAR[i]), GOLCUK_MESAFELER[i])
			draw_set_transform(yer, 0.0, Vector2(1.0, YAVAS_OLCEK))
			draw_arc(Vector2.ZERO, GOLCUK_YARICAP * (0.5 + 0.5 * k), 0.0, TAU, 16, Color(0.95, 0.25, 0.2, 0.25 + 0.35 * k), 1.0)
			draw_set_transform(Vector2.ZERO)
