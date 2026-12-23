class_name Onizleme
extends Control
## Tılsımın ne yaptığını gösteren, kendini tekrarlayan küçük sahne. Her tılsımın `_t_<ad>` işlevi vardır.
## Sahne ölçüsü oyun pikselidir: x ortadan -60..60, y zeminden yukarı eksi.

const SURE := 2.8
const OLCEK := 3.0
const CAN := Color("d1503f")
const DAYAN := Color("77b05a")
const IYI := Color("9fe07a")
var e: Dictionary
var t := 0.0
var _v: Dictionary               # tılsımın bu rütbedeki değerleri
var _guc := 1.0
var _oyuncu: Texture2D

func kur(esya: Dictionary, boy: Vector2) -> Onizleme:
	e = esya
	_v = Esya.statlar(e)
	_guc = Esya.RUTBE[e.rutbe - 1]
	_oyuncu = Gorunus.doku(Oyun.gorunus)
	custom_minimum_size = boy
	clip_contents = true
	texture_filter = TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_IGNORE
	return self

func _process(d: float) -> void:
	t = fmod(t + d, SURE)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("1a1522"))
	_yer()
	draw_rect(Rect2(-100, 0, 200, 30), Color("2b2936"))
	for i in 9: draw_rect(Rect2(i * 24 - 100, 3, 14, 1), Color("3a3446"))
	call("_t_" + e.ad)
	draw_set_transform_matrix(Transform2D())
	draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), Color("4a2a1c"), false, 2.0)

# --- parçalar ---
func _yer(p := Vector2.ZERO, aci := 0.0) -> void: draw_set_transform(Vector2(size.x / 2, size.y - 24) + p * OLCEK, aci, Vector2.ONE * OLCEK)
func _k(a: float, b: float) -> float: return clampf((t - a) / (b - a), 0, 1)
func _ara(a: float, b: float) -> bool: return t >= a and t < b

func _kare(d: Texture2D, n: int, i: int, orta: Vector2, renk := Color.WHITE, ters := false) -> void:
	var b := Vector2(d.get_width() / float(n), d.get_height())
	draw_texture_rect_region(d, Rect2(orta - b / 2, Vector2(-b.x if ters else b.x, b.y)), Rect2(Vector2(i * b.x, 0), b), renk)

func _yazi(p: Vector2, s: String, renk: Color, bas := 0.0, sure := 0.9, boy := 28) -> void:
	if not _ara(bas, bas + sure): return
	var k := (t - bas) / sure
	draw_set_transform_matrix(Transform2D())
	var y := Vector2(size.x / 2, size.y - 24) + (p - Vector2(0, 7 * k)) * OLCEK
	y.x = clampf(y.x, 42, size.x - 42) - 80
	draw_string_outline(Kit.YAZI, y, s, HORIZONTAL_ALIGNMENT_CENTER, 160, boy, 6, Color(0, 0, 0, minf(1, (1 - k) * 4)))
	draw_string(Kit.YAZI, y, s, HORIZONTAL_ALIGNMENT_CENTER, 160, boy, Color(renk, minf(1, (1 - k) * 4)))
	_yer()

func _cubuk(p: Vector2, en: float, oran: float, renk: Color) -> void:
	draw_rect(Rect2(p - Vector2(1, 1), Vector2(en + 2, 5)), Color("120c14"))
	draw_rect(Rect2(p, Vector2(en * clampf(oran, 0, 1), 3)), renk)

func _halka(p: Vector2, r: float, renk: Color, kalin := 2.0) -> void: draw_arc(p, r, 0, TAU, 28, renk, kalin)

## Kahraman; `vurus` anlarında silahını savurur.
func _biz(x: float, vurus := [], poz := "") -> void:
	var i := int(t * 4.5) % 4
	match poz:
		"kos": i = 4 + int(t * 13) % 6
		"yuvarlan": i = 10 + int(t * 16) % 4
		"yara": i = 14
	draw_circle(Vector2(x, 0), 5, Color(0, 0, 0, 0.3))
	_kare(_oyuncu, 16, i, Vector2(x, -12))
	if poz == "yuvarlan": return
	var a := 0.15
	for v: float in vurus:
		if _ara(v - 0.16, v): a = lerpf(0.15, -1.7, _k(v - 0.16, v - 0.03))
		elif _ara(v, v + 0.3):
			a = lerpf(-1.7, 0.9, _k(v, v + 0.1))
			draw_arc(Vector2(x + 2, -8), 23, -1.3, lerpf(-1.3, 1.1, _k(v, v + 0.1)), 12, Color(1, 0.94, 0.75, 0.8 * (1 - _k(v + 0.05, v + 0.3))), 4.0)
	_yer(Vector2(x, -8), a)
	_kare(preload("res://assets/sprites/silahlar.png"), Kit.SILAH_KARE, Esya.kare(Oyun.silah()), Vector2(17, 0))
	_yer()

## Düşman; `vurus` anlarında parlar ve sarsılır, `olum` anında dağılır.
func _dusman(x: float, vurus := [], olum := 99.0, renk := Color.WHITE, yuru := false) -> void:
	for v: float in vurus:
		if _ara(v, v + 0.16):
			renk = Color("ff8a70")
			x += 3
	var a := 1.0 - _k(olum, olum + 0.4)
	if a <= 0: return
	draw_circle(Vector2(x, 0), 5, Color(0, 0, 0, 0.3 * a))
	_kare(preload("res://assets/sprites/asker.png"), 10, 4 + int(t * 11) % 6 if yuru else int(t * 4) % 4, Vector2(x, -12 - 6 * (1 - a)), Color(renk, a), true)

## Düşmandan bize uçan damla, ruh ya da testi.
func _uc(bas: float, nere: float, nereye: float, renk: Color, n := 3) -> void:
	for i in n:
		var k := _k(bas + i * 0.09, bas + i * 0.09 + 0.55)
		if k > 0 and k < 1: draw_circle(Vector2(lerpf(nere, nereye, k * k), -10 - sin(k * PI) * (8 + 5 * i)), 1.8, renk)

func _alev(x: float) -> void:
	for i in 7:
		var k := fmod(t * 1.8 + i * 0.29, 1.0)
		draw_circle(Vector2(x - 6 + 12 * fmod(i * 0.618, 1.0), -2 - k * 24), 2.6 * (1 - k) + 0.5, Color("fff0a0").lerp(Color("d9541e"), k))

func _patla(x: float, bas: float, r: float, renk: Color) -> void:
	if not _ara(bas, bas + 0.45): return
	var k := _k(bas, bas + 0.45)
	draw_circle(Vector2(x, -10), r * k, Color(renk, 0.35 * (1 - k)))
	_halka(Vector2(x, -10), r * sqrt(k), Color(renk, 1 - k), 3.0)

func _yildiz(x: float) -> void:
	for i in 3: draw_circle(Vector2(x, -30) + Vector2(cos(t * 6 + i * TAU / 3) * 8, sin(t * 6 + i * TAU / 3) * 2.5), 1.5, Kit.ALTIN)

# --- edilgen tılsımlar ---
func _t_elma() -> void:                      # kritik
	_dusman(12, [0.5, 1.1, 1.7])
	_biz(-12, [0.5, 1.1, 1.7])
	for v in [0.5, 1.1]: _yazi(Vector2(16, -28), "15", Kit.KEMIK, v, 0.5)
	_patla(12, 1.7, 14, Kit.ALTIN)
	_yazi(Vector2(16, -28), "27!", Kit.ALTIN, 1.7, 1.0, 44)

func _t_kan() -> void:                       # öldürünce can
	_dusman(14, [0.6], 0.6)
	_biz(-12, [0.6])
	_uc(0.75, 14, -12, CAN, 4)
	_cubuk(Vector2(-27, -36), 30, 0.45 + 0.25 * _k(1.3, 1.6), CAN)
	_yazi(Vector2(14, -31), "+%d" % roundi(_v.calma), IYI, 1.35, 1.2)

func _t_ates() -> void:                      # yanma
	_dusman(12, [0.5, 1.1, 1.6, 2.1])
	_biz(-14, [0.5])
	if t > 0.5: _alev(12)
	for v in [1.1, 1.6, 2.1]: _yazi(Vector2(16, -28), "4", Color("f7a52b"), v, 0.5)

func _t_kabuk() -> void:                     # az hasar
	var ileri := 8 * sin(PI * _k(0.7, 1.1))
	_dusman(14 - ileri, [], 99.0, Color.WHITE, _ara(0.7, 1.1))
	_biz(-12, [], "yara" if _ara(0.9, 1.15) else "")
	if _ara(0.9, 1.4): draw_arc(Vector2(-10, -11), 14, -1.2, 1.2, 12, Color("d09058", 1 - _k(1.0, 1.4)), 4.0)
	_yazi(Vector2(-30, -26), "-20", Kit.SOLUK, 0.9, 1.6, 24)
	if _ara(1.1, 2.2): draw_line(Vector2(-37, -29.5), Vector2(-24, -29.5), CAN, 1.2)
	_yazi(Vector2(-10, -30), "-%d" % roundi(20 * (1 - _v.zirh)), IYI, 1.15, 1.4, 36)

func _t_tuy() -> void:                       # ucuz yuvarlanma
	var k := _k(0.7, 1.3)
	_biz(lerpf(-36, 26, k), [], "yuvarlan" if k > 0 and k < 1 else "")
	var g := 1.0 - 0.45 * k
	_cubuk(Vector2(-30, -40), 60, g, Kit.SOLUK)
	_cubuk(Vector2(-30, -33), 60, 1.0 - 0.45 * maxf(0.3, 1.0 - _v.yuvarlan) * k, DAYAN)

func _t_goz() -> void:                       # çok ruh
	_dusman(14, [0.6], 0.6)
	_biz(-12, [0.6])
	_uc(0.7, 14, -12, Color("c5f5dc"), 6)
	_yazi(Vector2(-22, -30), "+100", Kit.SOLUK, 1.3, 1.4, 26)
	_yazi(Vector2(6, -30), "+%d" % roundi(100 * _v.ruh), Kit.ALTIN, 1.45, 1.3, 36)

func _t_ah() -> void:                        # az canda çok hasar
	_cubuk(Vector2(-27, -36), 30, 0.18, CAN if int(t * 5) % 2 else Color("ff8a70"))
	draw_circle(Vector2(-12, -10), 15, Color(0.8, 0.1, 0.1, 0.15 + 0.1 * sin(t * 8)))
	_dusman(12, [0.6, 1.5])
	_biz(-12, [0.6, 1.5])
	for v in [0.6, 1.5]: _yazi(Vector2(16, -28), str(roundi(15 * (1 + _v.hinc))), CAN, v, 0.8, 40)

func _t_kok() -> void:                       # can çubuğu uzar
	_biz(0)
	var k := _k(0.6, 1.2)
	_cubuk(Vector2(-25, -34), 50 + _v.can * 0.5 * k, 1, IYI if _ara(0.6, 1.5) else CAN)
	_cubuk(Vector2(-25, -34), 50, 1, CAN)
	_yazi(Vector2(30, -20), "+%d" % roundi(_v.can), IYI, 0.7, 1.5, 34)

func _t_nehir() -> void:                     # dayanıklılık çabuk dolar
	_biz(0)
	_cubuk(Vector2(-30, -40), 60, 0.1 + t / 2.6, Kit.SOLUK)
	_cubuk(Vector2(-30, -33), 60, 0.1 + t / 2.6 * (1 + _v.yenile), DAYAN)

func _t_zincir() -> void:                    # gard kırma
	_gard([0.5, 1.0, 1.5])
	_yazi(Vector2(14, -34), "!", Kit.ALTIN, 1.5, 0.6, 44)

func _gard(v: Array) -> void:
	var n := v.filter(func(x): return t >= x).size()
	_dusman(12, v, 99.0, Color(0.75, 0.75, 0.9) if n == 3 else Color.WHITE)
	_biz(-12, v)
	_cubuk(Vector2(0, -36), 26, 1.0 - n / 3.0, Kit.ALTIN)
	if n == 3: _yildiz(12)

func _t_ay() -> void:                        # etkin tılsım güçlenir, çabuk dolar
	_dusman(28, [0.7])
	_biz(-6)
	_patla(-6, 0.6, 46, CAN)
	_yazi(Vector2(28, -28), str(roundi(26 * (1 + _v.buyu))), CAN, 0.7, 1.1, 38)
	var k := _k(0.7, 2.5)
	_kare(preload("res://assets/sprites/tilsimlar.png"), 22, 16, Vector2(-44, -30), Color.WHITE if k == 0 or k == 1 else Color(0.45, 0.45, 0.5))
	if k > 0 and k < 1: draw_arc(Vector2(-44, -29), 9, -PI / 2, -PI / 2 + TAU * k, 20, Kit.ALTIN, 2.0)

# --- birleşimden doğanlar ---
func _t_nephilim() -> void:                  # ölen patlar
	_dusman(8, [0.6], 0.6)
	_dusman(32, [0.85], 0.9)
	_biz(-18, [0.6])
	_patla(8, 0.75, 34, Color("f7a52b"))
	_yazi(Vector2(32, -28), "!", Color("f7a52b"), 0.85, 0.6, 40)

func _t_ilktas() -> void:                    # kalkan
	_dusman(14 - 8 * sin(PI * _k(0.7, 1.1)), [], 99.0, Color.WHITE, _ara(0.7, 1.1))
	_biz(-12)
	var k := _k(0.95, 1.5)
	_halka(Vector2(-12, -11), 15 + 8 * k, Color(Color("d09058"), 1 - k), 3.0)
	_yazi(Vector2(-12, -30), Dil.c("SHIELD"), Color("d09058"), 0.95, 1.3, 32)

func _t_gozcu() -> void:                     # yuvarlanma sonrası kesin kritik
	var k := _k(0.5, 1.0)
	_dusman(20, [1.4])
	_biz(lerpf(-46, -6, k), [1.4], "yuvarlan" if k > 0 and k < 1 else "")
	_patla(20, 1.4, 14, Kit.ALTIN)
	_yazi(Vector2(22, -28), "30!", Kit.ALTIN, 1.4, 1.1, 44)

func _t_bereket() -> void:                   # testi dolar
	_dusman(14, [0.6], 0.6)
	_biz(-12, [0.6])
	_uc(0.75, 14, -44, Color("f7a52b"), 4)
	_kare(preload("res://assets/sprites/testi_ikon.png"), 2, 0 if t > 1.4 else 1, Vector2(-44, -24))
	_yazi(Vector2(-44, -34), "+1", IYI, 1.4, 1.2)

func _t_ahit() -> void:                      # gardı kırılana ek hasar
	_dusman(12, [0.4, 1.5], 99.0, Color(0.75, 0.75, 0.9) if t > 0.4 else Color.WHITE)
	_biz(-12, [0.4, 1.5])
	_cubuk(Vector2(0, -36), 26, 0.0 if t > 0.4 else 0.2, Kit.ALTIN)
	if t > 0.4: _yildiz(12)
	_patla(12, 1.5, 16, CAN)
	_yazi(Vector2(16, -30), str(roundi(15 * (1 + _v.infaz))), CAN, 1.5, 1.0, 44)

# --- etkin tılsımlar ---
func _t_a_ay() -> void:
	for x in [-34, 30]: _dusman(x, [0.7, 1.2, 1.7])
	_biz(-2)
	_patla(-2, 0.6, 46, CAN)
	if t > 0.8: for x in [-34, 30]: _alev(x)
	_yazi(Vector2(32, -28), str(roundi(26 * _guc)), CAN, 0.7, 1.0, 36)

func _t_a_yagmur() -> void:
	var v := [0.6, 0.85, 1.1, 1.35, 1.6]
	_dusman(8, [0.6, 1.1, 1.6])
	_dusman(36, [0.85, 1.35])
	_biz(-32)
	for i in v.size():
		var x := 36.0 if i % 2 else 8.0
		if _ara(v[i], v[i] + 0.2): draw_line(Vector2(x + 7, -70), Vector2(x, -4), Color(Color("cfe6ff"), 1 - _k(v[i], v[i] + 0.2)), 4.0)
		_patla(x, v[i], 12, Color("cfe6ff"))
		_yazi(Vector2(x + 2, -28), str(roundi(13 * _guc)), Color("cfe6ff"), v[i], 0.45)

func _t_a_kanat() -> void:
	var git := t > 0.8
	_dusman(0, [0.8])
	if _ara(0.8, 1.2): draw_line(Vector2(-38, -9), Vector2(36, -9), Color(Color("e4e2e6"), 1 - _k(0.8, 1.2)), 5.0)
	for x in [-38, 36]: _patla(x, 0.8, 12, Color("e4e2e6"))
	_biz(36 if git else -38)
	_yazi(Vector2(0, -28), str(roundi(24 * _guc)), Kit.KEMIK, 0.8, 1.0, 36)

func _t_a_bebek() -> void:
	var x := lerpf(48, 16, _k(0.5, 1.1))
	_biz(-40)
	if _ara(0.5, 2.3): _kare(preload("res://assets/sprites/tilsimlar.png"), 22, 19, Vector2(0, -8))
	_dusman(x - 5 * absf(sin(maxf(0, t - 1.1) * 7)) * float(_ara(1.1, 2.3)), [2.3], 99.0, Color.WHITE, _ara(0.5, 1.1))
	_patla(0, 2.3, 26, Color("9ab0f0"))

func _t_a_sifa() -> void:
	_biz(0)
	var k := _k(0.6, 1.0)
	_cubuk(Vector2(-20, -36), 40, 0.3 + 0.22 * _guc * k, CAN)
	if _ara(0.6, 1.8):
		for i in 8: draw_circle(Vector2(sin(i * 2.1) * 13, -26 * fmod(t * 1.3 + i * 0.29, 1.0)), 1.6, IYI)
	_yazi(Vector2(32, -30), "+%d" % roundi(Oyun.can_max() * 0.22 * _guc), IYI, 0.7, 1.4, 36)

func _t_a_korkma() -> void:
	var don := t > 0.9
	var k := minf(t, 0.9)
	for x in [-1, 1]:
		_kare(preload("res://assets/sprites/asker.png"), 10, 4 + int(k * 11) % 6, Vector2(x * lerpf(56, 32, k / 0.9), -12), Color(0.55, 0.7, 1.0) if don else Color.WHITE, x > 0)
	_biz(0)
	_patla(0, 0.85, 50, Color("fff0a0"))
	_yazi(Vector2(0, -30), Dil.c("FEAR NOT!"), Color("fff0a0"), 0.9, 1.4, 34)
