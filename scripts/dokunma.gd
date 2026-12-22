class_name Dokunma
extends Control
## Dokunmatik kontroller: solda parmağın değdiği yerde beliren çubuk, sağda eylem düğmeleri.
## Saldırılar basınca, panel açan düğmeler bırakınca çalışır (yoksa aynı dokunuş açılan paneldeki düğmeye de basar).

const YARICAP := 95.0
var arayuz: CanvasLayer
var yon := Vector2.ZERO
var kumanda := false                # kumanda bağlanıp kullanılınca gizlenir
var _eylem := ""
var _cubuk := -1
var _taban := Vector2.ZERO
var _uc := Vector2.ZERO
var _basili := {}                   # parmak -> düğme
var _tekrar := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func acik() -> bool:
	var d: Dunya = arayuz.dunya
	return Kit.mobil and is_instance_valid(d) and not arayuz.panel and is_instance_valid(d.oyuncu) and not d.oyuncu.oldu and not arayuz.ana._gecis

## ad -> [merkez, yarıçap]
func dugmeler() -> Dictionary:
	var s: float = arayuz.sag
	var k: float = Oyun.ayar.dugme
	var y := func(x: float, y_: float) -> Vector2: return Vector2(s - x * k, 810 - y_ * k)
	var d := {hafif = [y.call(125, 150), 82 * k], yuvarlan = [y.call(300, 100), 62 * k], agir = [y.call(285, 250), 58 * k], ic = [y.call(130, 325), 52 * k],
		canta = [Vector2(arayuz.harita_sol() - 130, 56), 40], duraklat = [Vector2(arayuz.harita_sol() - 45, 56), 40]}
	if Oyun.etkin != null: d.tilsim = [y.call(425, 190), 50 * k]
	if Oyun.silahlar[1 - Oyun.el] != null: d.degistir = [y.call(430, 70), 46 * k]
	return d

func ipucu_kutusu() -> Rect2:
	var n: Nesne = arayuz.dunya.yakin_nesne()
	if not n: return Rect2()
	var g := maxf(220, Kit.YAZI.get_string_size(n.ipucu(), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + 60)
	return Rect2(Vector2(arayuz.W / 2 - g / 2, 560), Vector2(g, 88))

func al() -> String:                # oyuncu her fizik karesinde sorar
	var e := _eylem
	_eylem = ""
	return e

func birak() -> void:
	yon = Vector2.ZERO
	_cubuk = -1
	_basili.clear()
	_eylem = ""

func _process(d: float) -> void:
	visible = acik() and not kumanda
	if not acik():
		birak()
		return
	_tekrar -= d
	if "hafif" in _basili.values() and _tekrar <= 0 and arayuz.dunya.oyuncu.dayan > 0:      # basılı tutunca kombo sürer
		_eylem = "hafif"
		_tekrar = 0.12
	queue_redraw()

func _bul(p: Vector2) -> String:
	if ipucu_kutusu().grow(12).has_point(p): return "etkiles"
	var en := ""
	var uz := 1.2
	var l := dugmeler()
	for ad: String in l:
		var u: float = p.distance_to(l[ad][0]) / l[ad][1]
		if u < uz:
			uz = u
			en = ad
	return en

func _input(o: InputEvent) -> void:
	if not Kit.mobil: return
	if o is InputEventJoypadButton or (o is InputEventJoypadMotion and absf(o.axis_value) > 0.4): kumanda = true
	if o is InputEventScreenTouch:
		kumanda = false
		if not acik(): return
		if o.pressed: _bas(o.index, o.position)
		else: _kaldir(o.index, o.position)
	elif o is InputEventScreenDrag and o.index == _cubuk and acik():
		_uc = o.position
		var f := _uc - _taban
		if f.length() > YARICAP: _taban = _uc - f.normalized() * YARICAP          # taban parmağı izler
		f = (_uc - _taban) / YARICAP
		yon = Vector2.ZERO if f.length() < 0.16 else f.normalized() * minf(1.0, f.length() * 1.4)

func _bas(i: int, p: Vector2) -> void:
	var ad := _bul(p)
	if ad != "":
		_basili[i] = ad
		if ad not in ["canta", "duraklat", "etkiles"]: _eylem = ad
		_tekrar = 0.25
	elif p.x < arayuz.W * 0.5 and _cubuk < 0:
		_cubuk = i
		_taban = p
		_uc = p
		yon = Vector2.ZERO

func _kaldir(i: int, p: Vector2) -> void:
	if i == _cubuk:
		_cubuk = -1
		yon = Vector2.ZERO
	if not _basili.has(i): return
	var ad: String = _basili[i]
	_basili.erase(i)
	if _bul(p) != ad: return
	match ad:
		"etkiles": _eylem = ad
		"canta": arayuz.ekran_ac(Envanter.new())
		"duraklat": arayuz.duraklat_paneli()

func _yazi(p: Vector2, s: String, boy: int, renk: Color) -> void:
	p.x -= Kit.YAZI.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x / 2
	p = (p + Vector2(0, boy * 0.3)).round()
	draw_string_outline(Kit.YAZI, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, 8, Color(0, 0, 0, renk.a * 0.8))
	draw_string(Kit.YAZI, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)

func _draw() -> void:
	if not acik(): return
	var t := _taban if _cubuk >= 0 else Vector2(arayuz.sol + 190, 620)
	var a := 1.0 if _cubuk >= 0 else 0.45
	draw_circle(t, YARICAP, Color(0, 0, 0, 0.28 * a))
	draw_arc(t, YARICAP, 0, TAU, 48, Color(Kit.BRONZ, 0.8 * a), 4)
	draw_circle(t + (_uc - _taban if _cubuk >= 0 else Vector2.ZERO), 40, Color(Kit.KEMIK, 0.55 * a))
	var o: Oyuncu = arayuz.dunya.oyuncu
	var l := dugmeler()
	for ad: String in l:
		var m: Vector2 = l[ad][0]
		var r: float = l[ad][1]
		var bas: bool = ad in _basili.values()
		var kapali: bool = (ad == "ic" and Oyun.testi == 0) or (ad == "tilsim" and o.buyu_t > 0)
		draw_circle(m, r, Color("4a3440", 0.85) if bas else Color(0.06, 0.04, 0.08, 0.5))
		draw_arc(m, r, 0, TAU, 48, Color(Kit.ALTIN if bas else Kit.BRONZ, 0.35 if kapali else 0.9), 4)
		var ik := Rect2(m - Vector2(r, r) * 0.62, Vector2(r, r) * 1.24)
		match ad:
			"hafif": draw_texture_rect(Kit.ikon(Oyun.silah()), ik, false, Color(1, 1, 1, 0.95))
			"agir": _yazi(m, "HEAVY", int(r * 0.6), Kit.KEMIK)
			"yuvarlan": _yazi(m, "ROLL", int(r * 0.66), Kit.KEMIK)
			"ic":
				draw_texture_rect_region(arayuz._testi_doku, ik, Rect2(0 if Oyun.testi else 16, 0, 16, 16))
				_yazi(m + Vector2(r, r) * 0.62, str(Oyun.testi), 34, Kit.ALTIN)
			"tilsim":
				draw_texture_rect(Kit.ikon(Oyun.etkin), ik, false, Color(1, 1, 1, 0.3 if kapali else 0.95))
				if kapali:
					draw_arc(m, r - 5, -PI / 2, -PI / 2 + TAU * o.buyu_t / o.buyu_top, 40, Color(Kit.KEMIK, 0.7), 7)
					_yazi(m, str(ceili(o.buyu_t)), 38, Kit.KEMIK)
			"degistir": draw_texture_rect(Kit.ikon(Oyun.silahlar[1 - Oyun.el]), ik, false, Color(0.75, 0.75, 0.75, 0.95))
			"canta": _yazi(m, "BAG", 30, Kit.KEMIK)
			"duraklat":
				for x in [-11, 4]: draw_rect(Rect2(m + Vector2(x, -13), Vector2(7, 26)), Kit.KEMIK)
	var k := ipucu_kutusu()
	if k.has_area():
		draw_rect(k, Color("3a2a38", 0.95) if "etkiles" in _basili.values() else Color("221c2a", 0.85))
		draw_rect(k, Kit.ALTIN, false, 4)
		_yazi(k.get_center(), arayuz.dunya.yakin_nesne().ipucu(), 40, Kit.KEMIK)
