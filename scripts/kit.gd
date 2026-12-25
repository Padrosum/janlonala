class_name Kit
extends RefCounted
## Ortak arayüz parçaları: yazı, düğme, çerçeve, eşya kutusu. Bütün ekranlar aynı dili konuşur.

const YAZI := preload("res://assets/font/Jersey10.ttf")
const KEMIK := Color("f0e4c3")
const SOLUK := Color("a8977c")
const ALTIN := Color("f3cf72")
const BRONZ := Color("c98a3c")
const KIZIL := Color("d1503f")

const SILAH_KARE := 21             # silahlar.png ve silah_ikon.png kaç kare
static var mobil := false          # telefon/tablet ya da --dokunmatik

## Telefonda küçük yazılar büyür.
static func boyu(b: int) -> int: return b if not mobil or b >= 34 else roundi(b * (1.2 if b <= 26 else 1.1))

static func titre(ms: int) -> void: if mobil and Oyun.ayar.titresim: Input.vibrate_handheld(ms)

static func stil(zemin: Color, kenar: Color, bosluk := 12, kalin := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = zemin
	s.border_color = kenar
	s.set_border_width_all(kalin)
	s.set_content_margin_all(bosluk)
	return s

static func etiket(yazi: String, boy := 28, renk := KEMIK, orta := false, genis := 0) -> Label:
	var l := Label.new()
	l.text = yazi
	l.add_theme_font_override("font", YAZI)
	l.add_theme_font_size_override("font_size", boyu(boy))
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 6)
	if orta: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if genis:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = genis
	return l

static func dugme(yazi: String, is_: Callable, genis := 300, etkin := true, boy := 32) -> Button:
	var b := Button.new()
	b.text = yazi
	b.disabled = not etkin
	b.custom_minimum_size = Vector2(genis, 72 if mobil else 0)
	if mobil: b.mouse_filter = Control.MOUSE_FILTER_PASS          # liste düğmeden tutup da kaydırılabilsin
	b.add_theme_font_override("font", YAZI)
	b.add_theme_font_size_override("font_size", boyu(boy))
	for r in [["font_color", KEMIK], ["font_hover_color", Color.WHITE], ["font_focus_color", Color.WHITE], ["font_disabled_color", Color("6d6a7a")]]: b.add_theme_color_override(r[0], r[1])
	b.add_theme_stylebox_override("normal", stil(Color("221c2ae0"), Color("4a2a1c")))
	b.add_theme_stylebox_override("disabled", stil(Color("18141ce0"), Color("2b2936")))
	b.add_theme_stylebox_override("hover", stil(Color("3a2a38"), BRONZ))
	b.add_theme_stylebox_override("pressed", stil(Color("4a3440"), ALTIN))
	b.add_theme_stylebox_override("focus", stil(Color(0, 0, 0, 0), ALTIN))
	b.pressed.connect(func():
		Ses.cal("sec")
		is_.call())
	b.mouse_entered.connect(func(): if not b.disabled: b.grab_focus())
	return b

static func kutu(dikey := true, ara := 10) -> BoxContainer:
	var k: BoxContainer = VBoxContainer.new() if dikey else HBoxContainer.new()
	k.add_theme_constant_override("separation", ara)
	return k

static func cerceve(icerik: Control, boy := Vector2.ZERO) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", stil(Color("15111be8"), Color("4a2a1c"), 18))
	p.custom_minimum_size = boy
	p.add_child(icerik)
	return p

static var _dokular := {}       # çizim karesi bitene dek yaşamaları gerekir, o yüzden saklanır
static func kare_doku(yol: String, n: int, i: int) -> AtlasTexture:
	var k := "%s%d" % [yol, i]
	if _dokular.has(k): return _dokular[k]
	var a := AtlasTexture.new()
	_dokular[k] = a
	a.atlas = load("res://assets/sprites/%s.png" % yol)
	var g := a.atlas.get_width() / float(n)
	a.region = Rect2(i * g, 0, g, a.atlas.get_height())
	return a

static func ikon(e: Dictionary) -> Texture2D:
	return kare_doku("silah_ikon", SILAH_KARE, Esya.kare(e)) if e.t == "silah" else kare_doku("tilsimlar", 22, Esya.kare(e))

## Eşya kutusu. e null ise boş yuva; üstüne gelince/odaklanınca `bak` çağrılır.
static func yuva(e: Variant, boy: int, bas: Callable, bak: Callable, secili := false, bos_yazi := "") -> Button:
	var b := dugme("", bas, boy)
	b.custom_minimum_size = Vector2(boy, boy)
	var kenar: Color = Esya.renk(e).darkened(0.15) if e != null else Color("3a3238")
	b.add_theme_stylebox_override("normal", stil(Color("3a2a38") if secili else Color("1c1722"), ALTIN if secili else kenar, 4))
	b.add_theme_stylebox_override("hover", stil(Color("3a2a38"), ALTIN if secili else kenar.lightened(0.2), 4))
	if e != null:
		var t := TextureRect.new()
		t.texture = ikon(e)
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.offset_left = 6; t.offset_top = 6; t.offset_right = -6; t.offset_bottom = -6
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
		var ek: String = ("+%d" % e.sv if e.sv > 0 else "") if e.t == "silah" else ["", "II", "III"][e.rutbe - 1]
		if ek != "":
			var l := etiket(ek, 22, ALTIN)
			l.position = Vector2(boy - 30, boy - 30)
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(l)
	elif bos_yazi != "":
		b.text = bos_yazi
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", Color("6d6a7a"))
	b.focus_entered.connect(func(): bak.call(e))
	return b

## Eşyanın adı, tılsımsa önizlemesi ve kayan açıklaması. Açıklama kutusunu döndürür; altına ek satır konabilir.
static func ayrinti(sag: Container, e: Dictionary) -> BoxContainer:
	sag.add_child(etiket(Esya.ad(e), 38, Esya.renk(e), false, 390))
	if e.t == "tilsim": sag.add_child(Onizleme.new().kur(e, Vector2(390, 156)))
	var kay := ScrollContainer.new()
	kay.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kay.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var ic := kutu(true, 6)
	ic.add_child(etiket(Esya.aciklama(e), 24, KEMIK, false, 375))
	kay.add_child(ic)
	sag.add_child(kay)
	return ic

static func odakla(b: Control) -> void:
	if b: _odak.call_deferred(b.get_instance_id())

static func _odak(no: int) -> void:                    # bu arada ekran değişmiş olabilir
	var b := instance_from_id(no) as Control
	if b and b.is_inside_tree(): b.grab_focus()

static func bosalt(k: Node) -> void:
	for c in k.get_children():
		k.remove_child(c)
		c.queue_free()
