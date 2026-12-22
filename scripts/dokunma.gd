class_name Dokunma
extends Control
## Dokunmatik kontroller. Hareket: Virtual-Joystick-Godot (addons/virtual_joystick), parmağın değdiği yerde belirir ve onu izler.
## Öbür yarıda eylem düğmeleri: yeri, boyu, saydamlığı ve eli ayarlanır (DugmeDuzeni).
##   saldırı düğmesinden sürükle = elle nişan,  boş yerde kaydır = o yöne yuvarlan
## Saldırılar basınca, panel açan düğmeler bırakınca çalışır (yoksa aynı dokunuş açılan paneldeki düğmeye de basar).

## ad -> [köşeden uzaklık x, y, yarıçap]; başparmağın yayı boyunca, en sık kullanılan en yakında
const YER := {hafif = [150, 165, 98], yuvarlan = [345, 105, 76], agir = [325, 290, 72], ic = [130, 365, 62], tilsim = [490, 215, 60], degistir = [500, 70, 52]}
const CUBUK := 105.0
const NISAN_ESIK := 34.0             # saldırı düğmesinden bu kadar uzaklaşınca nişan elle alınır
const KAYDIR := 60.0                 # yuvarlanma kaydırması: en az yol
const KAYDIR_SURE := 0.28
var arayuz: CanvasLayer
var cubuk: TouchStick
var yon := Vector2.ZERO
var nisan := Vector2.ZERO            # elle nişan; ZERO = kendiliğinden
var kaydir := Vector2.ZERO           # son yuvarlanma kaydırmasının yönü
var hedef: Canli                     # oyuncunun o an nişan aldığı düşman
var kumanda := false                # kumanda bağlanıp kullanılınca gizlenir
var _eylem := ""
var _basili := {}                   # parmak -> düğme
var _ilk := {}                      # parmak -> [ilk nokta, an]
var _tekrar := 0.0
var _simge := {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for ad in ["yuvarlan", "agir", "canta", "duraklat"]: _simge[ad] = load("res://assets/simgeler/%s.svg" % ad)

## Çubuk bu düğümden önce eklenir: dokunuşu önce düğmeler görür, kalanı çubuk alır.
func cubuk_kur() -> TouchStick:
	cubuk = TouchStick.new()
	cubuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cubuk.joystick_mode = TouchStick.Joystick_mode.FOLLOWING
	cubuk.use_input_actions = false
	cubuk.deadzone_size = 12
	cubuk.clampzone_size = CUBUK
	cubuk.pressed_color = Kit.ALTIN
	var taban := _daire("Base", CUBUK, Color(0, 0, 0, 0.3), Color(Kit.BRONZ, 0.85))
	var uc := _daire("Tip", 46, Color(Kit.KEMIK, 0.6), Color(Kit.KEMIK, 0.9))
	uc.position = taban.size / 2 - uc.size / 2
	taban.add_child(uc)
	cubuk.add_child(taban)
	cubuk.visible = false
	cubuk.set_process_input(false)
	return cubuk

func _daire(ad: String, r: float, ic: Color, kenar: Color) -> Control:
	var c := Control.new()
	c.name = ad
	c.size = Vector2(r, r) * 2
	c.pivot_offset = Vector2(r, r)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		c.draw_circle(Vector2(r, r), r, ic)
		c.draw_arc(Vector2(r, r), r - 2, 0, TAU, 48, kenar, 4))
	return c

func acik() -> bool:
	var d: Dunya = arayuz.dunya
	return Kit.mobil and is_instance_valid(d) and not arayuz.panel and is_instance_valid(d.oyuncu) and not d.oyuncu.oldu and not arayuz.ana._gecis

## Kaydedilmiş yer bozuksa varsayılan.
static func yeri(ad: String) -> Vector2:
	var y = Oyun.ayar.yer.get(ad) if Oyun.ayar.yer is Dictionary else null
	return Vector2(float(y[0]), float(y[1])) if y is Array and y.size() == 2 else Vector2(YER[ad][0], YER[ad][1])

func koseden(v: Vector2) -> Vector2:
	var k: float = Oyun.ayar.dugme
	return Vector2(arayuz.sol + v.x * k if Oyun.ayar.solak else arayuz.sag - v.x * k, 810 - v.y * k)

func koseye(p: Vector2) -> Vector2:
	return Vector2(p.x - arayuz.sol if Oyun.ayar.solak else arayuz.sag - p.x, 810 - p.y) / Oyun.ayar.dugme

## ad -> [merkez, yarıçap]
func dugmeler(hepsi := false) -> Dictionary:
	var d := {}
	for ad: String in YER:
		if not hepsi and ((ad == "tilsim" and Oyun.etkin == null) or (ad == "degistir" and Oyun.silahlar[1 - Oyun.el] == null)): continue
		d[ad] = [koseden(yeri(ad)), YER[ad][2] * Oyun.ayar.dugme]
	if not hepsi:
		d.canta = [Vector2(arayuz.harita_sol() - 158, 60), 48]
		d.duraklat = [Vector2(arayuz.harita_sol() - 52, 60), 48]
	return d

func ipucu_kutusu() -> Rect2:
	var n: Nesne = arayuz.dunya.yakin_nesne()
	if not n: return Rect2()
	var g := maxf(260, Kit.YAZI.get_string_size(n.ipucu(), HORIZONTAL_ALIGNMENT_LEFT, -1, 42).x + 70)
	var x: float = arayuz.W / 2 - g / 2
	var l := dugmeler()
	for ad: String in YER:                       # düğmelerin üstüne binmesin
		if l.has(ad) and absf(l[ad][0].y - 620) < 48 + l[ad][1]: x = maxf(x, l[ad][0].x + l[ad][1] + 14) if Oyun.ayar.solak else minf(x, l[ad][0].x - l[ad][1] - 14 - g)
	return Rect2(Vector2(x, 572), Vector2(g, 96))

func al() -> String:                # oyuncu her fizik karesinde sorar
	var e := _eylem
	_eylem = ""
	return e

func birak() -> void:
	yon = Vector2.ZERO
	nisan = Vector2.ZERO
	kaydir = Vector2.ZERO
	hedef = null
	_basili.clear()
	_ilk.clear()
	_eylem = ""
	if cubuk.is_touched() or cubuk.output != Vector2.ZERO: cubuk._reset()

func _cubuk_yerles() -> void:
	var g: float = arayuz.W * 0.46
	cubuk.position = Vector2(arayuz.W - g if Oyun.ayar.solak else 0.0, 170)
	cubuk.size = Vector2(g, 640)
	cubuk.rest(Vector2(arayuz.sag - 200 if Oyun.ayar.solak else arayuz.sol + 200, 610))
	cubuk.modulate.a = Oyun.ayar.saydam * (1.0 if cubuk.is_touched() else 0.55)

func _process(d: float) -> void:
	var ac := acik()
	if cubuk.is_touched(): kumanda = false
	visible = ac and not kumanda
	cubuk.visible = visible
	cubuk.set_process_input(ac)
	if not ac:
		birak()
		return
	_cubuk_yerles()
	yon = (cubuk.output * 1.4).limit_length(1.0)
	_tekrar -= d
	if "hafif" in _basili.values() and _tekrar <= 0 and arayuz.dunya.oyuncu.dayan > 0:      # basılı tutunca kombo sürer
		_eylem = "hafif"
		_tekrar = 0.12
	queue_redraw()

## En yakın düğme; parmak kenarı ıskalasa da sayılır.
func _bul(p: Vector2) -> String:
	if ipucu_kutusu().grow(14).has_point(p): return "etkiles"
	var en := ""
	var uz := 1.3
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
	elif o is InputEventScreenDrag and _ilk.has(o.index) and acik():
		_surukle(o.index, o.position)

func _bas(i: int, p: Vector2) -> void:
	var ad := _bul(p)
	if ad == "":
		if (p.x > arayuz.W * 0.46) != bool(Oyun.ayar.solak) or (Oyun.ayar.solak and p.x < arayuz.W * 0.54): _ilk[i] = [p, Time.get_ticks_msec()]
		return
	get_viewport().set_input_as_handled()          # çubuk bu dokunuşu almasın
	_basili[i] = ad
	_ilk[i] = [p, Time.get_ticks_msec()]
	Kit.titre(12)
	if ad not in ["canta", "duraklat", "etkiles"]:
		_eylem = ad
		kaydir = Vector2.ZERO
	_tekrar = 0.25

func _surukle(i: int, p: Vector2) -> void:
	var f: Vector2 = p - _ilk[i][0]
	if _basili.get(i, "") == "hafif": nisan = f.normalized() if f.length() > NISAN_ESIK else Vector2.ZERO
	elif not _basili.has(i) and f.length() > KAYDIR:
		if Time.get_ticks_msec() - _ilk[i][1] < KAYDIR_SURE * 1000:
			_eylem = "yuvarlan"
			kaydir = f.normalized()
			Kit.titre(12)
		_ilk.erase(i)

func _kaldir(i: int, p: Vector2) -> void:
	_ilk.erase(i)
	if not _basili.has(i): return
	get_viewport().set_input_as_handled()
	var ad: String = _basili[i]
	_basili.erase(i)
	if ad == "hafif": nisan = Vector2.ZERO
	if _bul(p) != ad: return
	match ad:
		"etkiles": _eylem = ad
		"canta": arayuz.ekran_ac(Envanter.new())
		"duraklat": arayuz.duraklat_paneli()

static func _yazi(c: CanvasItem, p: Vector2, s: String, boy: int, renk: Color) -> void:
	p.x -= Kit.YAZI.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x / 2
	p = (p + Vector2(0, boy * 0.3)).round()
	c.draw_string_outline(Kit.YAZI, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, 8, Color(0, 0, 0, renk.a * 0.8))
	c.draw_string(Kit.YAZI, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)

## Tek düğme çizer; düzen ekranı da bunu kullanır.
func ciz_dugme(c: CanvasItem, ad: String, m: Vector2, r: float, bas := false, vurgu := Color.TRANSPARENT) -> void:
	var s: float = Oyun.ayar.saydam
	var o: Oyuncu = arayuz.dunya.oyuncu if is_instance_valid(arayuz.dunya) else null
	var yorgun: bool = o != null and o.dayan <= 0 and ad in ["hafif", "agir", "yuvarlan"]
	var kapali: bool = yorgun or (ad == "ic" and Oyun.testi == 0) or (ad == "tilsim" and o != null and o.buyu_t > 0)
	if bas: r *= 0.94
	c.draw_circle(m, r, Color(Color("4a3440"), 0.9 * s) if bas else Color(0.06, 0.04, 0.08, 0.55 * s))
	c.draw_arc(m, r, 0, TAU, 48, vurgu if vurgu.a > 0 else Color(Kit.ALTIN if bas else Kit.BRONZ, (0.35 if kapali else 0.9) * s), 4)
	var ik := Rect2(m - Vector2(r, r) * 0.62, Vector2(r, r) * 1.24)
	var a := (0.35 if kapali else 0.95) * s
	match ad:
		"hafif":
			c.draw_texture_rect(Kit.ikon(Oyun.silah()), ik, false, Color(1, 1, 1, a))
			if o:                       # dayanıklılık başparmağın altında da görünsün
				c.draw_arc(m, r - 8, PI * 0.75, PI * 0.75 + PI * 1.5 * clampf(o.dayan / Oyun.dayan_max(), 0, 1), 40, Color(Color("7fc46a") if o.dayan > 25 else Kit.KIZIL, s), 7)
		"ic":
			c.draw_texture_rect_region(arayuz._testi_doku, ik, Rect2(0 if Oyun.testi else 16, 0, 16, 16), Color(1, 1, 1, a))
			_yazi(c, m + Vector2(r, r) * 0.62, str(Oyun.testi), 38, Color(Kit.ALTIN, s))
		"tilsim":
			if Oyun.etkin != null: c.draw_texture_rect(Kit.ikon(Oyun.etkin), ik, false, Color(1, 1, 1, a))
			else: _yazi(c, m, Dil.c("TALISMAN"), int(r * 0.42), Color(Kit.KEMIK, s))
			if o and o.buyu_t > 0:
				c.draw_arc(m, r - 5, -PI / 2, -PI / 2 + TAU * o.buyu_t / o.buyu_top, 40, Color(Kit.KEMIK, 0.7 * s), 7)
				_yazi(c, m, str(ceili(o.buyu_t)), 40, Color(Kit.KEMIK, s))
		"degistir":
			var e = Oyun.silahlar[1 - Oyun.el]
			if e != null: c.draw_texture_rect(Kit.ikon(e), ik, false, Color(0.75, 0.75, 0.75, a))
			else: _yazi(c, m, Dil.c("SWAP"), int(r * 0.5), Color(Kit.KEMIK, s))
		_: c.draw_texture_rect(_simge[ad], ik, false, Color(Kit.KEMIK, a))

func _draw() -> void:
	if not acik(): return
	_nisan_ciz()
	var l := dugmeler()
	for ad: String in l: ciz_dugme(self, ad, l[ad][0], l[ad][1], ad in _basili.values())
	if nisan != Vector2.ZERO:
		var m: Vector2 = l.hafif[0] + nisan * l.hafif[1] * 1.25
		draw_colored_polygon(PackedVector2Array([m + nisan * 26, m + nisan.orthogonal() * 20, m - nisan.orthogonal() * 20]), Kit.ALTIN)
	var k := ipucu_kutusu()
	if k.has_area():
		draw_rect(k, Color("3a2a38", 0.95) if "etkiles" in _basili.values() else Color("221c2a", 0.88))
		draw_rect(k, Kit.ALTIN, false, 4)
		_yazi(self, k.get_center(), arayuz.dunya.yakin_nesne().ipucu(), 42, Kit.KEMIK)

## Vuruşun kime gideceği: nişan alınan düşmanın çevresinde köşeler; elle nişanda yön çizgisi.
func _nisan_ciz() -> void:
	var o: Oyuncu = arayuz.dunya.oyuncu
	if nisan != Vector2.ZERO:
		var b: Vector2 = arayuz.dunya.ekrana(o.merkez())
		draw_line(b + nisan * 40, b + nisan * (40 + o.menzil() * 3), Color(Kit.ALTIN, 0.55), 5)
	elif is_instance_valid(hedef) and not hedef.oldu:
		var m: Vector2 = arayuz.dunya.ekrana(hedef.merkez())
		var r: float = hedef.yaricap * 3 + 14
		for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			draw_polyline(PackedVector2Array([m + k * r - Vector2(k.x * 14, 0), m + k * r, m + k * r - Vector2(0, k.y * 14)]), Color(Kit.ALTIN, 0.8), 4)
