class_name Basarimlar
extends Ekran
## Başarım listesi: hedef, ödülü ve ödülün üstünde nasıl durduğu.

var _geri: Callable

func kur(geri_: Callable) -> Basarimlar:
	_geri = geri_
	return self

func geri() -> void: _geri.call()

func kur_ekran() -> void:
	get_child(0).color.a = 0.95
	baslik(Dil.c("DEEDS"), Dil.c("%d / %d   ·   Each one opens a new look at the mirror. None of them makes you stronger.") % [Basarim.acik.size(), Basarim.LISTE.size()])
	var izgara := GridContainer.new()
	izgara.columns = 2
	for k in ["h_separation", "v_separation"]: izgara.add_theme_constant_override(k, 12)
	for b: Dictionary in Basarim.LISTE:
		var acik: bool = b.id in Basarim.acik
		var s := Kit.kutu(false, 14)
		var r := TextureRect.new()
		var a := AtlasTexture.new()
		a.atlas = Gorunus.doku(Basarim.odul_gorunus(b))
		a.region = Rect2(0, 0, 24, 28)
		r.texture = a
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.custom_minimum_size = Vector2(84, 98)
		if not acik: r.modulate = Color(0.32, 0.3, 0.38)
		s.add_child(r)
		var y := Kit.kutu(true, 2)
		y.add_child(Kit.etiket(Dil.c(b.ad), 30, Kit.ALTIN if acik else Kit.SOLUK))
		y.add_child(Kit.etiket(Dil.c(b.alt), 24, Kit.KEMIK if acik else Kit.SOLUK, false, 500))
		y.add_child(Kit.etiket(Basarim.odul_yazi(b), 22, Kit.BRONZ))
		s.add_child(y)
		var c := Kit.cerceve(s)
		c.custom_minimum_size = Vector2(646, 0)
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		c.focus_mode = Control.FOCUS_ALL                   # klavye ve kolla da kaydırılsın
		izgara.add_child(c)
	var sk := ScrollContainer.new()
	sk.custom_minimum_size = Vector2(1330, 640 if Kit.mobil else 590)
	sk.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sk.follow_focus = true
	sk.add_child(izgara)
	koy(sk, Vector2(55, 135))
	var g: Button = koy(Kit.dugme(Dil.c("Back"), geri, 200, true, 28), Vector2(1206, 40) if Kit.mobil else Vector2(55, 746))
	Kit.odakla(g)
