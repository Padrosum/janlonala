class_name Acilis
extends Ekran
## Açılış: Padros Gaming işareti. Herhangi bir tuş, tıklama ya da dokunma geçer; sonra ana menü gelir.
## İşaret padrosum.uk/icon.svg ile aynıdır; iki noktası sırayla düşsün diye ayrı çizilir.

const SURE := 3.0
const BOY := 256.0

var _bitti := false
var _tas: Control
var _yazi: Label

func kur_ekran() -> void:
	kapanir = false
	get_child(0).color = Color("0e0d0c")
	_tas = Control.new()
	_tas.size = Vector2(BOY, BOY)
	_tas.pivot_offset = _tas.size / 2
	koy(_tas, Vector2((1440 - BOY) / 2, 210))
	var r := TextureRect.new()
	r.texture = preload("res://assets/padros.svg")
	_tas.add_child(r)
	var n1 := _nokta(20, 0.42)
	var n2 := _nokta(31, 1.0)
	_yazi = Kit.etiket("Padros Gaming", 84, Kit.KEMIK, true)
	_yazi.size.x = 1440
	koy(_yazi, Vector2(0, 505))
	_tas.modulate.a = 0
	_tas.scale = Vector2(0.8, 0.8)
	_yazi.modulate.a = 0
	Ses.muzik("")
	var t := create_tween()
	t.tween_interval(0.25)
	t.tween_callback(Ses.cal.bind("acilis", -6.0, 0.0))
	t.tween_property(_tas, "modulate:a", 1.0, 0.25)
	t.parallel().tween_property(_tas, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for n: Panel in [n1, n2]:
		t.tween_property(n, "position:y", n.position.y, 0.16).from(n.position.y - 60).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(n, "modulate:a", n.get_meta("a"), 0.1)
	t.tween_property(_yazi, "modulate:a", 1.0, 0.35)
	t.tween_interval(SURE - 1.8)
	t.tween_callback(geri)

func _nokta(y: float, a: float) -> Panel:
	var p := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color("0e0d0c")
	s.set_corner_radius_all(4)
	p.add_theme_stylebox_override("panel", s)
	p.position = Vector2(51, y) * BOY / 64
	p.size = Vector2(5, 5) * BOY / 64
	p.modulate.a = 0
	p.set_meta("a", a)
	_tas.add_child(p)
	return p

func _input(o: InputEvent) -> void:
	if (o is InputEventKey or o is InputEventMouseButton or o is InputEventJoypadButton or o is InputEventScreenTouch) and o.is_pressed():
		get_viewport().set_input_as_handled()
		geri()

func geri() -> void:
	if _bitti: return
	_bitti = true
	var t := create_tween()
	t.tween_property(_tas, "modulate:a", 0.0, 0.25)
	t.parallel().tween_property(_yazi, "modulate:a", 0.0, 0.25)
	t.tween_callback(arayuz.ana.ana_menu)
