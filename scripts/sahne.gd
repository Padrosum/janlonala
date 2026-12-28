class_name Sahne
extends SubViewportContainer
## Ara sahnelerin piksel tiyatrosu: 135 satırlık küçük bir görüntüye çizer, altı kat büyütür.
## Her sahnenin `_c_<ad>` işlevi vardır; x ortadan ölçülür, ayak çizgisi y = 96'dır. `b` kaçıncı söz, `bt` o sözün, `t` sahnenin süresi.
## Mekânlar tools/sahne_uret.py ile çizilir.

const KAT := 6
const YER := 96.0
const UST := 8.0                 # üst ve alt sinema bandı
const ALT := 107.0
const ISIK := Color("fff0a0")

## Sahne -> [[söz, saniye, ses, desibel], ...]
const SESLER := {
	savas = [[0, 0.7, "kritik", -14], [0, 1.9, "isabet", -16], [0, 3.0, "kritik", -16], [1, 0.2, "sarsinti", -14], [1, 2.2, "buyu", -14]],
	ev = [[0, 0.9, "sec", -16], [0, 1.8, "sec", -16], [0, 2.7, "sec", -16], [0, 1.5, "kapi", -16]],
	kuyu = [[0, 0.3, "me", -10], [0, 3.6, "yuvarlan", -12], [1, 1.3, "yuvarlan", -8], [1, 2.3, "kapi", -14]],
	yabanci = [[0, 0.5, "me", -14]],
	michael = [[0, 0.8, "buyu", -10], [1, 0.8, "ruh", -6], [2, 0.0, "zafer", -12]],
	geri_ver = [[0, 0.8, "ruh", -6], [1, 0.4, "me", -14]],
	veda = [[1, 1.0, "savur", -12]],
	sabah = [[0, 0.8, "testi", -14], [1, 0.9, "sec", -16], [1, 1.8, "sec", -16]],
	dusus = [[0, 0.4, "sarsinti", -8], [0, 1.6, "buyu", -10], [1, 0.5, "uyari", -16], [2, 0.6, "ocak", -10]],
	fisilti = [[0, 0.6, "yuvarlan", -16], [0, 2.2, "uyari", -10]],
	kayin = [[0, 0.9, "uyari", -14], [0, 1.95, "sarsinti", -4], [0, 2.1, "yara", -10]],
	canavar = [[0, 0.7, "uyari", -18], [0, 1.2, "uyari", -16], [0, 2.3, "kukre", -8]],
	nephilim = [[0, 0.9, "sarsinti", -10], [0, 2.2, "kritik", -6]],
	kule = [[0, 0.8, "sarsinti", -10], [0, 1.5, "sarsinti", -6], [0, 2.2, "kukre", -8]],
	azazel = [[0, 0.6, "sec", -12], [0, 1.0, "sec", -12], [0, 1.4, "sec", -12], [0, 2.1, "buyu", -6]],
	baal = [[0, 1.0, "sarsinti", -12], [0, 2.0, "ocak", -2]],
	baba = [[0, 1.0, "uyari", -12], [0, 2.9, "savur", -6], [0, 4.3, "sarsinti", -4]],
	lucifer = [[0, 0.6, "me", -8], [0, 2.2, "kritik", -8]],
	semyaza = [[0, 0.8, "kapi", -14], [0, 1.5, "kapi", -10], [0, 2.2, "kritik", -4]],
	tufan = [[0, 0.5, "sarsinti", -10], [0, 2.0, "sarsinti", -4]],
	yokluk = [[0, 1.2, "yara", -16], [0, 2.3, "red", -8]],
}

class Tahta extends Node2D:
	var s: Sahne
	func _draw() -> void: s._ciz()

var ad := ""
var b := 0
var bt := 0.0
var t := 0.0
var hizli := 1.0                 # test ve görüntü alma için
var c: Tahta
var w := 240.0
var _biz_doku: Texture2D
var _perde := 1.0                # 1 kapkara, 0 açık
var _doku := {}

func _init() -> void:
	stretch = true
	stretch_shrink = KAT
	texture_filter = TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_IGNORE
	var v := SubViewport.new()
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	v.snap_2d_transforms_to_pixel = true
	v.disable_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	c = Tahta.new()
	c.s = self
	v.add_child(c)
	add_child(v)

func _ready() -> void:
	_biz_doku = Gorunus.doku(Oyun.gorunus)
	_boyut()
	get_viewport().size_changed.connect(_boyut)

func _boyut() -> void:                       # Ekran geniş telefonda ortada durur, sahne bütün ekranı kaplar
	size = Vector2(get_viewport_rect().size.x, 810)
	position.x = -roundf((size.x - 1440) / 2)
	w = floorf(size.x / KAT)

## Yeni sahne ya da aynı sahnenin sonraki sözü.
func oyna(yeni: String, soz := 0) -> void:
	if yeni != ad:
		ad = yeni
		t = 0.0
		_perde = 1.0
	b = soz
	bt = 0.0

func _process(d: float) -> void:
	d *= hizli
	for s: Array in SESLER.get(ad, []):
		if s[0] == b and bt <= s[1] and bt + d > s[1]: Ses.cal(s[2], s[3])
	t += d
	bt += d
	_perde = move_toward(_perde, 0.0, d * 1.6)
	c.queue_redraw()

func _ciz() -> void:
	if ad == "": return
	c.draw_set_transform(Vector2(floorf(w / 2), 0))
	call("_c_" + ad)
	_yer()
	if _perde > 0: _kapla(Color(0, 0, 0, _perde))
	c.draw_rect(Rect2(-w, 0, w * 2, UST), Color.BLACK)
	c.draw_rect(Rect2(-w, ALT, w * 2, 60), Color.BLACK)

# --- araçlar ---
func _k(a: float, z: float, s := -1.0) -> float: return smoothstep(a, z, bt if s < 0 else s)
func _r(i: float) -> float: return fposmod(sin(i * 127.1 + 3.7) * 43758.5453, 1.0)
func _yer(p := Vector2.ZERO) -> void: c.draw_set_transform(Vector2(floorf(w / 2), 0) + p.round())
func _kapla(renk: Color) -> void: c.draw_rect(Rect2(-w, -140, w * 2, 420), renk)
func _sars(guc: float) -> void:
	var g: float = guc * Oyun.ayar.sarsinti
	_yer(Vector2(_r(floorf(t * 30)) - 0.5, _r(floorf(t * 30) + 9) - 0.5) * 2 * g)

func _al(yol: String) -> Texture2D:
	if not _doku.has(yol): _doku[yol] = load("res://assets/sprites/%s.png" % yol)
	return _doku[yol]

func _bg(yol: String, renk := Color.WHITE, x := 0.0, y := 0.0) -> void: c.draw_texture(_al("sahne/" + yol), Vector2(-160 + x, y).round(), renk)

## Ayağı `p` noktasında duran kare. `alt` sıfırdan büyükse resim o satırın altında çizilmez (kuyuya inen).
func _kare(d: Texture2D, n: int, i: int, p: Vector2, renk := Color.WHITE, ters := false, alt := 0.0) -> void:
	var o := Vector2(d.get_width() / float(n), d.get_height())
	p = p.round()
	var y: float = o.y if alt <= 0 else clampf(alt - (p.y - o.y), 0, o.y)
	if y > 0: c.draw_texture_rect_region(d, Rect2(p.x - o.x / 2, p.y - o.y, -o.x if ters else o.x, y), Rect2(i * o.x, 0, o.x, y), renk)

func _golge(x: float, r := 6.0, a := 0.35, y := YER) -> void:
	for k in 3: c.draw_rect(Rect2(roundf(x) - r + absf(k - 1) * 2, y - 2 + k, r * 2 - absf(k - 1) * 4, 1), Color(0, 0, 0, a))

func _kisi(d: Texture2D, n: int, x: float, kos := false, ters := false, renk := Color.WHITE, y := YER, alt := 0.0) -> void:
	if alt <= 0 and y >= YER - 1: _golge(x)
	_kare(d, n, 4 + int(t * 11) % 6 if kos else posmod(int(t * 4 + x), 4), Vector2(x, y), renk, ters, alt)

func _biz(x: float, kos := false, ters := false, renk := Color.WHITE, y := YER, alt := 0.0) -> void: _kisi(_biz_doku, 16, x, kos, ters, renk, y, alt)
func _halk(kim: String, x: float, kos := false, ters := false, renk := Color.WHITE, y := YER, alt := 0.0) -> void: _kisi(_al("sahne/" + kim), 10, x, kos, ters, renk, y, alt)

func _boss(tur: String, i: int, p: Vector2, renk := Color.WHITE, ters := false) -> void:
	_kare(_al("boss_" + tur), 6, i, p, renk, ters)

## Basamaklı ışık: piksel sanata uyan üç iç içe daire.
func _isik(p: Vector2, r: float, renk: Color, a := 0.3) -> void:
	for i in 4: c.draw_circle(p.round(), roundf(r * (1.0 - i * 0.24)), Color(renk, a * (0.4 + i * 0.2)))

func _halka(p: Vector2, r: float, renk: Color, kalin := 1.0) -> void:
	if r > 0.5: c.draw_arc(p.round(), r, 0, TAU, maxi(12, int(r * 1.5)), renk, kalin)

func _nokta(p: Vector2, renk: Color, r := 1.0) -> void: c.draw_rect(Rect2(p.round(), Vector2(r, r)), renk)

func _alev(p: Vector2, g: float, y: float, n := 14) -> void:
	for i in n:
		var k: float = fposmod(t * (0.9 + _r(i)) + _r(i + 40), 1.0)
		var r: float = maxf(1, roundf((1 - k) * g * 0.2))
		_nokta(p + Vector2((_r(i + 7) - 0.5) * g * (1 - k * 0.6) - r / 2, -k * y), Color("fff0a0").lerp(Color("f7a52b"), minf(1, k * 2)).lerp(Color("8a1f1c"), maxf(0, k * 2 - 1)), r)

## Yağan ya da yükselen tanecikler (hiz eksiyse yukarı).
func _tane(n: int, renk: Color, hiz: float, sal := 4.0, r := 1.0) -> void:
	for i in n:
		var y: float = fposmod(_r(i) * 110 + t * hiz * (0.6 + _r(i + 3) * 0.8), 110.0)
		_nokta(Vector2((_r(i + 11) - 0.5) * w + sin(t + i) * sal, y), Color(renk, renk.a * (0.4 + 0.6 * _r(i + 5))), r)

func _yagmur(n: int, renk: Color) -> void:
	for i in n:
		var y: float = fposmod(_r(i) * 120 + t * (170 + 60 * _r(i + 2)), 120.0)
		var x: float = (_r(i + 11) - 0.5) * (w + 40) - y * 0.15
		c.draw_line(Vector2(x, y).round(), Vector2(x - 1, y + 6).round(), renk, 1)

## Işıktan kanatlar; `ac` 0 kapalı, 1 açık.
func _kanat(p: Vector2, ac: float, boy: float, a := 1.0) -> void:
	if ac <= 0: return
	for s: float in [-1.0, 1.0]:
		for i in 11:
			var q: float = i / 10.0
			var aci: float = lerpf(1.35, lerpf(-1.25, 0.9, q), ac) + sin(t * 1.6 + q * 2) * 0.05
			var u: float = boy * lerpf(1.0, 0.42, q) * (0.35 + 0.65 * ac)
			var uc := p + Vector2(cos(aci) * s, sin(aci)) * u
			c.draw_line(p.round(), uc.round(), Color(Color("f0a848") if i % 2 else Color("ffd870"), a), 4 if q < 0.6 else 3)
			c.draw_line(p.lerp(uc, 0.25).round(), uc.round(), Color(Color("fffbe0"), a), 1)

func _kuyu_arka(x: float, renk := Color.WHITE) -> void:
	_golge(x, 24, 0.3, YER + 1)
	_kare(_al("sahne/kuyu_arka"), 1, 0, Vector2(x, 98), renk)
func _kuyu_on(x: float, renk := Color.WHITE) -> void: _kare(_al("sahne/kuyu_on"), 1, 0, Vector2(x, 98), renk)

func _kova(p: Vector2) -> void:
	c.draw_rect(Rect2(p.round() + Vector2(-5, -8), Vector2(10, 8)), Color("120c14"))
	c.draw_rect(Rect2(p.round() + Vector2(-4, -7), Vector2(8, 6)), Color("7c5230"))
	c.draw_rect(Rect2(p.round() + Vector2(-4, -7), Vector2(8, 1)), Color("6a8fe0"))
	c.draw_rect(Rect2(p.round() + Vector2(-4, -4), Vector2(8, 1)), Color("6d6a7a"))

func _cicek(x: float, y: float, ac: float, i: int) -> void:
	if ac <= 0: return
	var p := Vector2(x, y).round()
	var u: float = ceilf(4 * ac)
	c.draw_rect(Rect2(p.x, p.y - u, 1, u), Color("64803a"))
	if ac < 0.7: return
	var renk: Color = [Color("d1503f"), Color("f3cf72"), Color("6a8fe0"), Color("f0e4c3"), Color("a368b4")][i % 5]
	for k: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]: _nokta(p + Vector2(0, -u - 1) + k, renk)
	_nokta(p + Vector2(0, -u - 1), Color("fff0a0"))

func _damla(x: float, ust: float, alt: float) -> void:          # tavandan kovaya
	var k: float = fmod(t, 0.9) / 0.9
	if k < 0.35: _nokta(Vector2(x, ust), Color("6a8fe0"), 1 if k < 0.2 else 2)
	elif k < 0.75: c.draw_rect(Rect2(roundf(x), roundf(lerpf(ust, alt, pow((k - 0.35) / 0.4, 2))), 1, 3), Color("9fc4f0"))
	else:
		var q: float = (k - 0.75) / 0.25
		for s in [-1, 1]: _nokta(Vector2(x + s * q * 6, alt - sin(q * PI) * 5), Color("9fc4f0"))

# --- önsöz ---
## Gökler savaşıyor; sonra görüntü yerin altına iner, orada biri kendine beden dokur.
func _c_savas() -> void:
	var k: float = _k(0, 2.0) if b else 0.0
	if k < 1:
		var y: float = -135.0 * k
		_bg("savas", Color.WHITE, sin(t * 0.2) * 6, y)
		var d: Texture2D = _al("dusmus")
		for i in 7:                                                  # ışıktakiler soldan, karanlıktakiler sağdan
			var o := Vector2(-88 + i * 29, 44 + sin(i * 2.4) * 17)
			var s: float = fposmod(t * 0.8 + i * 0.37, 1.7) / 1.7
			var u: float = 34.0 * pow(absf(cos(s * PI)), 0.7) + 7.0
			_kare(d, 10, int(t * 9 + i) % 4, o + Vector2(-u, 14 + sin(t * 3 + i) * 2 + y), Color(1.0, 0.95, 0.8))
			_kare(d, 10, int(t * 9 + i * 2) % 4, o + Vector2(u, 14 + cos(t * 3 + i) * 2 + y), Color(0.32, 0.2, 0.42), true)
			if u < 13:
				for j in 4: c.draw_line(o + Vector2(0, y), o + Vector2(0, y) + Vector2.from_angle(j * PI / 2 + i) * (13 - u) * 2, Color("fffbe0"), 1)
		for i in 5:                                                  # düşenler
			var q: float = fposmod(t * 0.45 + _r(i), 1.0)
			var p := Vector2((_r(i + 4) - 0.5) * 200 + q * 26, 10 + q * 96 + y)
			c.draw_line(p, p - Vector2(5, 18), Color("ffd870", 0.7 * (1 - q)), 1)
			_nokta(p, Color("fffbe0"), 2)
	if k <= 0: return
	var a: float = 135.0 * (1 - k)
	_bg("dokuma", Color.WHITE, 0, a)
	var dolu: float = clampf((bt - 1.6) / 4.5, 0.04, 0.8) if b else 0.0
	var m := Vector2(0, 52 + a)
	for i in 26:                                                     # iplikler
		var bas := Vector2.from_angle(PI + PI * i / 25.0) * Vector2(110, 60) + Vector2(0, 66 + a)
		var son := m + Vector2((_r(i) - 0.5) * 36, 38 - 74 * dolu * _r(i + 8))
		c.draw_line(bas, son, Color("46307a") if i % 3 else Color("8a2426"), 1)
		var q: float = fposmod(t * 0.7 + _r(i + 2), 1.0)
		_nokta(bas.lerp(son, q), Color("ffb0a0") if i % 3 == 0 else Color("b8a0ff"))
	var l := _al("boss_lucifer")
	_kare(l, 6, 0, Vector2(0, 94 + a), Color(0.02, 0.01, 0.05, 0.75))
	var h := roundf(80 * dolu)                                       # aşağıdan yukarı dokunan beden
	c.draw_texture_rect_region(l, Rect2(-36, 94 + a - h, 72, h), Rect2(0, 80 - h, 72, h), Color(0.62, 0.45, 0.75))
	c.draw_rect(Rect2(-20, 94 + a - h, 40, 1), Color("ffb0a0", 0.5 + 0.5 * sin(t * 12)))
	if fmod(t, 3.1) > 0.15: for x in [-4, 3]: _nokta(Vector2(x, 16 + a + sin(t) * 1.5), Color("ff5040"), 2)

func _c_ev() -> void:
	_bg("ev")
	c.draw_rect(Rect2(28, 42, 26, 22), Color(0.7, 0.1, 0.1, 0.35 * _k(1, 5)))          # penceredeki ay kızarıyor
	_alev(Vector2(75, 92), 16, 18, 20)
	_isik(Vector2(75, 86), 34 + sin(t * 9), Color("f7a52b"), 0.12)
	_kova(Vector2(-3, YER))
	_damla(-4, 21, 88)
	var k: float = _k(1.4, 3.0)
	_halk("komsu", lerpf(-150, -68, k), k > 0 and k < 1)
	_biz(-36, false, k > 0.4)
	if bt > 3.2:                                                     # komşu parasını ister
		var z: float = absf(sin(t * 3)) * 3
		c.draw_circle(Vector2(-54, 78 - z).round(), 3, Color("87502a"))
		c.draw_circle(Vector2(-54, 78 - z).round(), 2, Color("f3cf72"))
	_kapla(Color(0.02, 0.01, 0.06, 0.12))

func _koy_gece() -> void:
	_bg("koy_gece_gok")
	c.draw_texture(_al("sahne/ay"), Vector2(-2, roundf(lerpf(74, 9, _k(0, 5, t)))))
	_bg("koy_gece")
	var n: float = 0.5 + 0.5 * sin(t * 5)
	_kuyu_arka(0)
	for i in 4: _halka(Vector2(0, 84), fposmod(t * 14 + i * 9, 36), Color("62bfae", 0.55 * (1 - fposmod(t * 14 + i * 9, 36) / 36)))      # kuyunun sesi
	_isik(Vector2(0, 84), 13 + n * 3, Color("62bfae"), 0.28)

func _c_kuyu() -> void:
	if b and bt > 2.3: return _saft()
	_koy_gece()
	for i in 3: _halk(["koylu", "komsu", "koylu"][i], [58, 74, 91][i] + (roundf(sin(t * 22 + i)) * 0.5), false, true, Color(0.75, 0.62, 0.7))
	var ton := Color(0.95, 0.8, 0.85)
	if b == 0:
		var x: float = lerpf(-105, -23, clampf(bt / 3.3, 0, 1))
		var q: float = clampf((bt - 3.5) / 0.9, 0, 1)
		if q < 1: _halk("cocuk", lerpf(x, 0, minf(1, q * 1.6)), bt < 3.3, false, ton, YER - sin(minf(1, q * 1.6) * PI * 0.62) * 20 + 38 * q * q, 90.0 if q > 0.5 else 0.0)
	else:
		var x: float = lerpf(-130, -23, clampf(bt / 1.2, 0, 1))
		var q: float = clampf((bt - 1.25) / 0.8, 0, 1)
		if q < 1: _biz(lerpf(x, 0, minf(1, q * 1.6)), true, false, ton, YER - sin(minf(1, q * 1.6) * PI * 0.62) * 22 + 38 * q * q, 90.0 if q > 0.5 else 0.0)
	_kuyu_on(0)
	_kapla(Color(0, 0, 0, _k(2.0, 2.3) if b else 0.0))

func _saft() -> void:
	var u: float = bt - 2.3
	var y: float = fposmod(-u * 34, 64)
	for i in 4: _bg("saft", Color(0.8, 0.85, 1.0), 0, y - 64 + i * 64)
	c.draw_rect(Rect2(0, 0, 1, 135), Color("a87440"))
	for i in 24: _nokta(Vector2(0, fposmod(i * 6 - u * 34, 140)), Color("50341f"))
	var s: float = sin(t * 2.2) * 2
	_isik(Vector2(0, 118), 52 + sin(t * 3) * 4, Color("62bfae"), 0.2)
	_kare(_biz_doku, 16, int(t * 4) % 2, Vector2(s, 70 + sin(t * 5) * 1.5), Color(0.85, 0.9, 0.95))
	for i in 5:                                                      # karanlıkta bakan gözler
		var x: float = (-1 if i % 2 else 1) * (62 + _r(i) * 40)
		if fposmod(t + i * 0.8, 2.6) > 0.3: for k in [0, 4]: _nokta(Vector2(x + k, fposmod(_r(i + 5) * 120 - u * 34, 130)), Color("f3cf72"))
	_isik(Vector2(0, 4 - u * 8), 26 - u * 3, Color("d4503a"), 0.3)
	_kapla(Color(0, 0, 0, maxf(0, 1 - u * 2)))

func _c_yabanci() -> void:
	_bg("koy_safak")
	_tane(26, Color("ffe0a0", 0.8), -7)
	_kuyu_arka(0)
	_kuyu_on(0)
	for i in 22:
		var x: float = 84 - i * 3.1
		_cicek(x, YER + 1 + _r(i) * 8, clampf(bt * 1.6 - i * 0.12, 0, 1) if b == 0 else 1.0, i)
	_isik(Vector2(34, 82), 26 + sin(t * 2) * 2, Color("ffd870"), 0.12)
	_golge(34, 9)
	_kare(_al("yabanci"), 4, int(t * 3) % 4, Vector2(34, YER), Color.WHITE, true)
	_halk("cocuk", -58)
	_biz(-36)
	if b:                                                            # kim konuşuyorsa üstünde söz noktaları
		var sag := bt < 2.0
		for i in 3: if fmod(t * 3, 4) > i: _nokta(Vector2((30 if sag else -40) + i * 4, 56 if sag else 62), Color("fffbe0"), 2)

func _nur(a: float) -> void:                                        # Michael'ın ışığı ortalığı kaplar
	_bg("koy_safak", Color(1, 0.94, 0.85).lerp(Color(0.5, 0.36, 0.42), a))
	for i in 12:
		var q: float = i * TAU / 12 + t * 0.08
		var p := Vector2(30, 66)
		c.draw_colored_polygon(PackedVector2Array([p, p + Vector2.from_angle(q) * 220, p + Vector2.from_angle(q + 0.2) * 220]), Color("ffd870", 0.13 * a))
	_isik(Vector2(30, 66), 58 * a + sin(t * 2) * 2, Color("ffe8a0"), 0.2 * a)

func _c_michael() -> void:
	var a: float = _k(0, 1.6, t)
	_nur(a)
	var y: float = YER - 6 * a - sin(t * 1.8) * 1.5
	_kanat(Vector2(30, y - 19), _k(0.6, 2.4, t), 62)
	_kare(_al("yabanci"), 4, int(t * 3) % 4, Vector2(30, y), Color.WHITE, true)
	_halka(Vector2(29, y - 37), 7, Color(ISIK, a), 1)
	var gogus := Vector2(-22, 85)
	var k: float = 0.0 if b == 0 else (_k(0.3, 1.3) if b == 1 else 1.0)
	if k >= 1:
		var vur: float = pow(maxf(0, sin(t * 5)), 8)                      # göğüste ikinci bir kalp
		_isik(gogus, 13 + vur * 5, ISIK, 0.35)
		for i in 3: _halka(gogus, fposmod(t * 20 + i * 14, 42), Color(ISIK, 0.7 * (1 - fposmod(t * 20 + i * 14, 42) / 42)))
	_biz(-22)
	if b == 1 and k < 1:
		var p := Vector2(20, y - 18).lerp(gogus, k) - Vector2(0, sin(k * PI) * 10)
		_isik(p, 6, ISIK, 0.6)
		for i in 5: _nokta(p + Vector2(4 + i * 3, sin(t * 9 + i) * 2), Color(ISIK, 1 - i * 0.18))
	if k >= 1: _nokta(gogus + Vector2(-1, -1), Color("fffbe0"), 3)
	_tane(34, Color("fff0a0"), -16)
	if b == 2: _kapla(Color(1, 0.97, 0.85, 1 - _k(0, 1.4)))

# --- "Sabah" sonu ---
func _iki(x_m := 34.0) -> void:
	_bg("koy_safak")
	_tane(18, Color("ffe0a0", 0.8), -6)
	_kuyu_arka(0)
	_kuyu_on(0)
	for i in 14: _cicek(74 - i * 4, YER + 2 + _r(i) * 7, 1, i)
	_golge(x_m, 9)

func _c_geri_ver() -> void:
	_iki()
	_kare(_al("yabanci"), 4, int(t * 3) % 4, Vector2(34, YER), Color.WHITE, true)
	_biz(-36)
	var k: float = _k(0.8, 3.0) if b == 0 else 1.0
	var p := Vector2(-35, 85).lerp(Vector2(24, 78), k) - Vector2(0, sin(k * PI) * 26)
	var a: float = 1.0 if b == 0 else 1 - 0.75 * _k(0.5, 3.5)
	_isik(p, 9 + sin(t * 5), ISIK, 0.45 * a)
	_nokta(p - Vector2(1, 1), Color(Color("fffbe0"), a), 3)
	for i in 9: _nokta(p.lerp(Vector2(-35, 85), i * 0.05 * (1 - k) * 3) + Vector2(0, sin(t * 6 + i) * 2), Color(ISIK, a * (1 - i * 0.1)))
	if b == 0: _kapla(Color(1, 0.95, 0.8, 0.35 * (1 - _k(0.8, 1.4)) * _k(0.5, 0.8)))

func _c_veda() -> void:
	var k: float = _k(1.0, 4.5) if b else 0.0                              # selam verip göğe çekilir
	_iki(34.0)
	var y: float = YER - 120 * k * k
	if b: _kanat(Vector2(34, y - 19), _k(0.4, 1.4), 48)
	_kare(_al("yabanci"), 4, int(t * 3) % 4, Vector2(34, y), Color.WHITE, true)
	_biz(-36)
	_halk("cocuk", -56)
	if b:
		for i in 7:                                                  # ardından inen tüyler
			var q: float = clampf((bt - 1.8 - i * 0.35) / 4.0, 0, 1)
			if q > 0: c.draw_rect(Rect2(Vector2(34 + (_r(i) - 0.5) * 80 + sin(t * 2 + i) * 7, lerpf(6, YER + _r(i + 3) * 6, q)).round(), Vector2(3, 1)), Color("fffbe0"))
	elif fmod(t * 3, 4) > 1: for i in 3: _nokta(Vector2(30 + i * 4, 56), Color("fffbe0"), 2)

func _c_sabah() -> void:
	if b: return _evde()
	_bg("koy_sabah")
	for i in 5:                                                      # kuşlar
		var p := Vector2(fposmod(t * 13 + i * 11, w + 40) - w / 2 - 20, 24 + absf(i - 2) * 4 + sin(t + i) * 2)
		var u: float = roundf(sin(t * 9 + i) * 2)
		for s in [-1, 1]: c.draw_line(p, p + Vector2(s * 3, -u), Color("3a4a5a"), 1)
	_kuyu_arka(0)
	var k: float = absf(fmod(t * 0.22 + 0.25, 1.0) * 2 - 1)                # kova iner, çıkar
	var y: float = lerpf(80, 104, k)
	c.draw_line(Vector2(0, 60), Vector2(0, minf(y - 8, 88)), Color("a87440"), 1)
	if y < 90: _kova(Vector2(0, y))
	_kuyu_on(0)
	c.draw_line(Vector2(0, 61), Vector2(-26, 83), Color("a87440"), 1)
	_halk("cocuk", -30 + roundf(sin(t * 5)))
	for i in 16: _cicek(-100 + i * 14 + _r(i) * 8, YER + 3 + _r(i + 2) * 7, 1, i)
	_halk("komsu", lerpf(140, 66, _k(1, 5)), bt > 1 and bt < 5, true)

func _evde() -> void:
	_bg("ev_gunduz")
	c.draw_colored_polygon(PackedVector2Array([Vector2(-10, 19), Vector2(2, 19), Vector2(22, 95), Vector2(-20, 95)]), Color("fff4c8", 0.2 + 0.03 * sin(t)))
	for i in 12: _nokta(Vector2(-6 + (_r(i) - 0.5) * 24, fposmod(_r(i + 3) * 74 + t * 4, 74) + 20), Color("fffbe0", 0.8))
	_kova(Vector2(-3, YER))
	_damla(-4, 21, 88)
	_biz(lerpf(-96, -30, _k(0, 1.8)), bt < 1.7)
	_kapla(Color(0, 0, 0, 0.0))

# --- Lucifer devrildi ---
func _c_dusus() -> void:
	if b == 2: return _yukari()
	if b == 0: _sars(1.6 * (1 - _k(1.5, 3.5)))
	_bg("tahtodasi", Color.WHITE.lerp(Color(0.55, 0.5, 0.7), _k(0, 3, t)))
	var k: float = _k(0.6, 4.2) if b == 0 else 1.0                         # beden baştan aşağı iplik iplik çözülür
	var ust := roundf(80 * k)
	if k < 1:
		var l := _al("boss_lucifer")
		c.draw_texture_rect_region(l, Rect2(-36, YER - 80 + ust, 72, 80 - ust), Rect2(3 * 72, ust, 72, 80 - ust))
		c.draw_rect(Rect2(-24, YER - 80 + ust, 48, 1), Color("ffb0a0"))
		for i in 30:
			var q: float = fposmod(t * 0.7 + _r(i), 1.0)
			var p := Vector2((_r(i + 5) - 0.5) * 48, YER - 80 + ust)
			var r: Vector2 = p + Vector2(sin(i + t) * 20 * q + (_r(i + 2) - 0.5) * 60 * q, -q * 60)
			c.draw_line(r.round(), (r + Vector2(sin(i + t * 2) * 4, 6)).round(), Color(Color("d4503a") if i % 3 else Color("b8a0ff"), 1 - q), 1)
	var g: float = _k(2, 4) if b == 0 else 1.0                             # gölge yerde kalır
	var kipir := sin(t * 2) * 3 if b else 0.0
	for i in 7: c.draw_rect(Rect2(roundf(-40 * g + i * 2.5 + kipir * (i % 2)) - 1, YER - 4 + i, roundf(80 * g - i * 5) + 2, 3), Color("6a3f9a"))
	for i in 7: c.draw_rect(Rect2(roundf(-40 * g + i * 2.5 + kipir * (i % 2)), YER - 3 + i, roundf(80 * g - i * 5), 1), Color("05040b"))
	if b:
		for s: float in [-1.0, 1.0]:                                 # sürünmeye çalışır, yürüyemez
			var u: float = 16 + 8 * sin(t * 2.4 + s)
			c.draw_line(Vector2(s * 36, YER), Vector2(s * (36 + u), YER - 2), Color("6a3f9a"), 5)
			c.draw_line(Vector2(s * 36, YER), Vector2(s * (36 + u), YER - 2), Color("05040b"), 3)
			for j in 3: c.draw_line(Vector2(s * (36 + u), YER - 2), Vector2(s * (40 + u), YER - 5 + j * 3), Color("6a3f9a"), 1)
		if fmod(t, 2.7) > 0.2: for x in [-8, 5]: c.draw_rect(Rect2(x + roundf(kipir), YER - 1, 4, 2), Color("ff5040"))
	_biz(-74)

func _yukari() -> void:
	_kapla(Color("030207"))
	_bg("tahtodasi", Color(0.45, 0.4, 0.6), 0, 70 * _k(1.5, 6))
	for i in 3: c.draw_colored_polygon(PackedVector2Array([Vector2(-12 - i * 3, -2), Vector2(12 + i * 3, -2), Vector2(26 + i * 6, 110), Vector2(-26 - i * 6, 110)]), Color("fff0c0", 0.14))
	_tane(40, Color("fff0a0"), -26, 2)
	var x: float = lerpf(-74, 0, _k(0, 1.5))
	_biz(x, bt < 1.4, false, Color.WHITE, YER - 72 * _k(1.5, 6.5) if bt > 1.5 else YER)
	_kapla(Color(1, 0.96, 0.85, 0.75 * _k(3.5, 6.5)))

# --- bosslar: yaklaşık beş saniye, 2.2'de kendini gösterir ---
func _biz_gir(son: float = -84.0, renk := Color.WHITE) -> void: _biz(lerpf(-140, son, _k(0, 1.6)), bt < 1.5, false, renk)

func _c_fisilti() -> void:
	_bg("bahce")
	var d: float = clampf((bt - 0.5) / 0.9, 0, 1)                          # yasak meyve düşer
	var g: float = _k(1.7, 2.6)
	var x: float = 52 + sin(t * 2) * 2
	for i in 9:                                                      # otların arasında kıvrılan gövde
		var q: float = fposmod(bt * 0.45, 1.0) if g <= 0 else 1.0
		var p := Vector2(lerpf(112, 52, q) + i * 6, YER - 2 + sin(bt * 8 + i * 0.9) * 2)
		if g < 0.5: c.draw_circle(p.round(), 4 - i * 0.3, Color("28482c") if i % 2 else Color("42713c"))
	if g > 0: _kare(_al("boss_fisilti"), 6, 4 if bt < 3.0 else int(t * 4) % 4, Vector2(x, YER + 80 * (1 - g)), Color.WHITE, false, YER + 2)
	_nokta(Vector2(-6, lerpf(34, YER - 4, d * d)), Color("120c14"), 5)
	_nokta(Vector2(-5, lerpf(34, YER - 4, d * d) + 1), Color("d1503f"), 3)
	_biz_gir(-58)
	_tane(16, Color("a3e060", 0.7), -4, 8)

func _c_kayin() -> void:
	var vur: bool = bt > 1.9
	if vur: _sars(3 * (1 - _k(1.9, 2.7)))
	_bg("tarla")
	for i in 14: _nokta(Vector2(66 + sin(t + i) * 4, 78 - fposmod(t * 12 + i * 5, 60)), Color(0.55, 0.45, 0.45, 0.5), 3)       # kabul edilen sunağın dumanı
	_golge(20, 22)
	if vur:                                                          # toprağa karışan kan çığlık atar
		for i in 8:
			var q: float = fposmod(t * 1.1 + i * 0.13, 1.0)
			c.draw_arc(Vector2(-14, YER), q * 46, PI, TAU, 24, Color("d1503f", 0.8 * (1 - q)), 1)
		c.draw_rect(Rect2(-14 - 14 * _k(1.9, 3), YER - 1, 28 * _k(1.9, 3), 2), Color("a32c33"))
	_boss("kayin", 0 if bt < 0.9 else 4 if not vur else 5 if bt < 2.6 else int(t * 4) % 4, Vector2(20, YER + 1), Color(0.55, 0.35, 0.35).lerp(Color.WHITE, _k(1.8, 2.3)))
	if vur: _kapla(Color(0.7, 0.05, 0.05, 0.6 * (1 - _k(1.9, 2.4))))
	_biz_gir(-88)

func _c_canavar() -> void:
	var g: float = _k(2.2, 2.5)
	if g > 0: _sars(3 * (1 - _k(2.4, 3.4)))
	_bg("orman", Color(0.8, 0.9, 0.9))
	for i in 9:                                                      # ağaçların arasından bakan gözler
		if bt < 0.6 + i * 0.16 or bt > 2.3: continue
		var p := Vector2(-20 + _r(i) * 120, 46 + _r(i + 4) * 34)
		if fmod(t + i, 1.7) > 0.12: for k in [0, 4]: _nokta(p + Vector2(k, 0), Color("f3cf72"), 2)
	if g > 0:
		var x: float = lerpf(96, 30, g)
		_golge(x, 26)
		_boss("canavar", 4 if bt < 3.1 else int(t * 5) % 4, Vector2(x, YER + 1 - sin(g * PI) * 26))
		for i in 18: _nokta(Vector2(x + (_r(i) - 0.5) * 100 * _k(2.4, 3.4), YER - sin(_k(2.4, 3.4) * PI) * 30 * _r(i + 3)), Color("34503a"), 2)
	_biz_gir(-76)

func _c_nephilim() -> void:
	_bg("kuleler")
	var sim := bt > 2.2 and bt < 2.36 or bt > 2.46 and bt < 2.56
	var g: float = _k(2.5, 3.1)
	# annesinin mezarı: devrik bir taş, solmuş çiçekler
	c.draw_rect(Rect2(-22, YER - 13, 11, 14), Color("120c14"))
	c.draw_rect(Rect2(-21, YER - 12, 9, 12), Color("6d6a7a"))
	c.draw_rect(Rect2(-21, YER - 12, 9, 1), Color("9a97a3"))
	for i in 5: _cicek(-30 + i * 7, YER + 3, 1, 0)
	_golge(28, 24)
	_boss("nephilim", int(t * 3) % 4 if bt < 2.4 or bt > 3.4 else 4, Vector2(28, YER + 1), Color.WHITE if sim else Color(0.1, 0.03, 0.08).lerp(Color.WHITE, g))
	if g < 1: for x in [22, 31]: _nokta(Vector2(x, 42), Color("ff5040", _k(1.0, 1.4)), 2)
	if sim:
		var p := Vector2(74, 8)
		for i in 7:
			var q: Vector2 = p + Vector2((_r(i + 2) - 0.5) * 26, 12)
			c.draw_line(p, q, Color("ffe0e0"), 2)
			p = q
		_kapla(Color(1, 0.8, 0.8, 0.3))
	_biz_gir(-84)

func _c_kule() -> void:
	_sars(1.6 * _k(0.7, 1.4) * (1 - _k(3.0, 4.0)))
	_bg("irmak")
	var g: float = _k(0.8, 2.6)                                            # ırmağın içinden ayağa kalkar
	_kare(_al("boss_kule"), 6, 4 if bt > 2.2 and bt < 3.2 else int(t * 4) % 4, Vector2(30, YER + 1 + 78 * (1 - g)), Color(0.45, 0.25, 0.3).lerp(Color.WHITE, _k(1.8, 2.8)), false, YER + 1)
	for i in 26:
		var q: float = fposmod(t * 1.5 + _r(i), 1.0)
		if g > 0 and g < 1: _nokta(Vector2(30 + (_r(i + 2) - 0.5) * 84, YER - sin(q * PI) * 22), Color("d1503f") if i % 2 else Color("8a3030"), 2)
	if bt > 2.2: for i in 3: _halka(Vector2(30, 62), fposmod(t * 60 + i * 34, 102), Color("f0e4c3", 0.5 * (1 - fposmod(t * 60 + i * 34, 102) / 102)))
	_biz_gir(-88)

func _c_azazel() -> void:
	var g: float = _k(2.0, 2.6)
	_bg("kitaplik", Color(0.45, 0.45, 0.6).lerp(Color.WHITE, _k(0.5, 1.8)))
	for i in 6:                                                      # mumlar sırayla yanar
		var x: float = [-104, 104, -66, 88, -50, 70][i] as float
		c.draw_rect(Rect2(x - 1, YER - 10, 3, 10), Color("c9b795"))
		if bt > 0.5 + i * 0.2:
			_isik(Vector2(x, YER - 13), 9 + sin(t * 9 + i), Color("62bfae"), 0.16)
			_alev(Vector2(x + 0.5, YER - 10), 4, 7, 5)
	for i in 8:                                                      # raflardan çıkıp dönen kitaplar
		var k: float = _k(1.0 + i * 0.08, 2.2 + i * 0.08)
		var aci: float = t * 0.9 + i * TAU / 8
		var p := Vector2(-90 + i * 26, 30 + _r(i) * 40).lerp(Vector2(24 + cos(aci) * 52, 52 + sin(aci) * 20), k)
		if k > 0: c.draw_rect(Rect2(p.round(), Vector2(6, 4 + (int(t * 6 + i) % 2))), [Color("a32c33"), Color("3452b4"), Color("2f7f80")][i % 3])
		if k > 0: c.draw_rect(Rect2(p.round() + Vector2(1, 1), Vector2(4, 1)), Color("f0e4c3"))
	if g > 0:
		_isik(Vector2(24, 60), 46 * g, Color("62bfae"), 0.16)
		_boss("azazel", 4 if bt < 3.2 else int(t * 4) % 4, Vector2(24, YER - 1 - sin(t * 2) * 2), Color(1, 1, 1, g))
		for i in 6: _nokta(Vector2(24, 58) + Vector2.from_angle(i * TAU / 6 - t) * 40, Color("c5f5dc"), 2)
	_biz_gir(-84)

func _c_baal() -> void:
	var g: float = _k(1.9, 2.3)
	if g > 0: _sars(2 * (1 - _k(2.2, 3.6)))
	_bg("tapinak", Color(0.5, 0.45, 0.5).lerp(Color(1.0, 0.95, 0.9), g))
	_boss("baal", 0 if bt < 2.0 else 4 if bt < 3.2 else int(t * 4) % 4, Vector2(0, 91), Color(0.22, 0.16, 0.18).lerp(Color.WHITE, g))
	for i in 3: _halk("koylu", [58, 78, 97][i], false, true, Color(0.16, 0.1, 0.12), YER + 5 + absf(sin(t * 2 + i)) * 2)      # önünde eğilenler
	if g > 0:
		_isik(Vector2(0, 68), 44 + sin(t * 11) * 3, Color("f7a52b"), 0.16 * g)
		_alev(Vector2(0, 76), 18, 26, 22)
		for x in [-40, 40]: _alev(Vector2(x, 90), 9, 18, 12)
	else: _nokta(Vector2(-1, 70), Color("d9541e", 0.5 + 0.5 * sin(t * 6)), 3)
	_tane(26, Color("f7a52b", g), -24)
	_biz_gir(-86)

func _c_baba() -> void:
	var at: float = _k(2.9, 4.4)
	_bg("vadi")
	for i in 11: _kare(_al("taslayan"), 10, int(t * 3 + i) % 4, Vector2(-104 + i * 21, 74 + absf(i - 5) * -2.4 + absf(sin(t * 2 + i))), Color(0.2, 0.13, 0.18))      # yamaçta kalabalık
	_golge(26, 22)
	_boss("baba", int(t * 3) % 4 if bt < 1.0 else 4 if bt < 2.9 else 5, Vector2(26, YER + 1))
	_biz_gir(-84)
	if bt > 2.9 and at < 1:                                          # ilk taş üstümüze gelir
		var p := Vector2(26, 22).lerp(Vector2(-14, 58), at)
		var r: float = 5 + 70 * pow(at, 3)
		c.draw_circle(p, r + 1, Color("120c14"))
		c.draw_circle(p, r, Color("474556"))
		c.draw_circle(p - Vector2(r, r) * 0.18, r * 0.78, Color("6d6a7a"))
		c.draw_circle(p - Vector2(r, r) * 0.3, r * 0.45, Color("9a97a3"))
	_kapla(Color(0, 0, 0, _k(4.25, 4.4)))

func _c_lucifer() -> void:
	_bg("tahtodasi")
	var k: float = _k(0.6, 2.4)                                            # tahtının üstünden iner
	for i in 3: c.draw_colored_polygon(PackedVector2Array([Vector2(-8 - i * 4, 0), Vector2(8 + i * 4, 0), Vector2(22 + i * 8, 100), Vector2(-22 - i * 8, 100)]), Color("b8a0ff", 0.09 * k))
	_isik(Vector2(0, 40 + 10 * k), 50 * k, Color("ffd870"), 0.1)
	_boss("lucifer", 4 if bt > 2.2 and bt < 3.4 else int(t * 4) % 4, Vector2(0, lerpf(8, YER - 2, k) - sin(t * 2) * 2 * k), Color(0.12, 0.08, 0.2).lerp(Color.WHITE, _k(1.8, 2.5)))
	for i in 9:                                                      # kara tüyler
		var q: float = fposmod(t * 0.3 + _r(i), 1.0)
		c.draw_rect(Rect2(Vector2((_r(i + 3) - 0.5) * 170 + sin(t * 2 + i) * 6, 8 + q * 90).round(), Vector2(3, 1)), Color("a368b4"))
	if bt > 2.2: for i in 2: _halka(Vector2(0, 56), (bt - 2.2) * 90 - i * 16, Color("ffd870", 0.7 * (1 - _k(2.2, 3.4))))
	_biz_gir(-84)

func _zincir(p: Vector2, q: Vector2, sark := 0.0) -> void:
	var n: int = maxi(2, int(p.distance_to(q) / 4))
	for i in n + 1:
		var r: Vector2 = p.lerp(q, i / float(n)) + Vector2(0, sin(PI * i / n) * sark)
		c.draw_rect(Rect2(r.round() - Vector2(1, 1), Vector2(3, 2) if i % 2 else Vector2(2, 3)), Color("6d6a7a") if i % 2 else Color("9a97a3"))

func _c_semyaza() -> void:
	var kop := bt > 2.2
	_sars(2.5 * (1 - _k(2.2, 3.2)) if kop else 1.0 if bt > 1.4 and bt < 1.7 or bt > 0.7 and bt < 0.9 else 0.0)
	_bg("zindan")
	c.draw_colored_polygon(PackedVector2Array([Vector2(16, 0), Vector2(32, 0), Vector2(60, 100), Vector2(-8, 100)]), Color("cfe6ff", 0.12))
	_golge(26, 20)
	_boss("semyaza", 0 if bt < 2.2 else 4 if bt < 3.2 else int(t * 4) % 4, Vector2(26, YER + 1), Color(0.5, 0.55, 0.7).lerp(Color.WHITE, _k(2.1, 2.5)))
	for i in 4:
		var s: float = -1.0 if i % 2 else 1.0
		var uc := Vector2(26 + s * 100, 10 + (i / 2) * 44)
		if kop: _zincir(uc, uc + Vector2(-s * 26, 34 + sin(t * 4 + i) * 3))
		else: _zincir(uc, Vector2(26 + s * 16, 56 + (i / 2) * 16), 8 - 6 * _k(0.6, 2.1))
	if kop: for i in 22: _nokta(Vector2(26, 60) + Vector2.from_angle(i * 2.4) * (bt - 2.2) * (40 + 60 * _r(i)) + Vector2(0, 60 * pow(bt - 2.2, 2)), Color("cfe6ff", 1 - _k(2.4, 3.4)), 2)
	_biz_gir(-86)

func _c_tufan() -> void:
	var g: float = _k(1.6, 2.8)
	_sars(1.5 * g * (1 - _k(3.2, 4.4)))
	_bg("deniz")
	_isik(Vector2(26, 60), 48 * g, Color("62bfae"), 0.12)
	_kare(_al("boss_tufan"), 6, 4 if bt > 2.4 and bt < 3.4 else int(t * 4) % 4, Vector2(26, 94 + 72 * (1 - g)), Color.WHITE, false, 95)
	for k in 2:                                                      # önde kabaran dalga
		for x in range(-int(w / 2) - 2, int(w / 2) + 2):
			var y: float = 91 + k * 6 + sin(x * 0.07 + t * (2.0 - k * 0.6)) * 2.5 - exp(-pow((x - 26) / 34.0, 2)) * 9 * g * (1 - k * 0.6)
			c.draw_rect(Rect2(x, roundf(y), 1, 40), Color("0e4048") if k == 0 else Color("0a2a34"))
			c.draw_rect(Rect2(x, roundf(y), 1, 1), Color("c5f5dc") if sin(x * 0.4 + t * 3) > 0.5 else Color("2f7f80"))
	c.draw_rect(Rect2(-104, YER - 2, 40, 5), Color("120c14"))        # batık bir sal
	c.draw_rect(Rect2(-103, YER - 1, 38, 3), Color("7c5230"))
	_biz(-84, false, false, Color(0.85, 0.95, 1), YER - 1)
	_yagmur(70, Color("9fc4e0", 0.5))

func _c_yokluk() -> void:
	_bg("bosluk")
	var g: float = _k(2.2, 3.0)
	_biz_gir(-46)
	if bt > 1.0 and g < 1: _biz(lerpf(140, 46, _k(0.4, 1.6)), bt < 1.5, true, Color(0.18, 0.12, 0.32, 1 - g))          # karşıdan gelen, sen
	if bt > 1.6 and g < 1: for x in [42, 45]: _nokta(Vector2(x, 79), Color("ffffff", 1 - g))
	if g > 0:
		var p := Vector2(46, YER + 1)
		_boss("yokluk", 5 if bt < 3.0 else int(t * 4) % 4, p + Vector2(roundf((_r(floorf(t * 12)) - 0.5) * 3), 0), Color(1, 1, 1, g))
		for i in 24:                                                 # ışığı içine çeker
			var q: float = fposmod(t * 0.6 + _r(i), 1.0)
			_nokta(Vector2(46, 58) + Vector2.from_angle(i * 2.4 + q) * (1 - q) * 90, Color("b8a0ff", q * g))
