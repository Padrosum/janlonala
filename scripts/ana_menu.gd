class_name AnaMenu
extends Ekran
## Ana menü: katmanlı Kızıl Ay manzarası, kan yağmuru ve kayıt yuvaları.

const DESTEK := "https://buymeacoffee.com/padrosum"

var _katman: Array = []
var _damla: Array[Vector3] = []
var _t := 0.0
var _yer: VBoxContainer
var _cizim: Control
var _arka: Control
var _kisi: Texture2D

func kur_ekran() -> void:
	kapanir = false
	get_child(0).color = Color("0d0a16")
	for k in [["menu_gok", 0.0], ["menu_uzak", 5.0], ["menu_orta", 11.0], ["menu_on", 0.0]]:
		if not _arka:                                 # geniş ekranda manzara büyüyüp kenarlara yayılır
			_arka = Control.new()
			_arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_arka)
			_arka_yerles()
			get_viewport().size_changed.connect(_arka_yerles)
		if k[0] == "menu_on":                         # yağmur ve karakter ön uçurumun arkasında/üstünde
			_cizim = Control.new()
			_cizim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_cizim.draw.connect(_ciz)
		var r := TextureRect.new()
		r.texture = load("res://assets/sprites/%s.png" % k[0])
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.scale = Vector2(3, 3)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_arka.add_child(r)
		_katman.append([r, k[1]])
	_cizim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_arka.add_child(_cizim)
	for i in 110: _damla.append(Vector3(randf() * 1500, randf() * 810, randf_range(0.5, 1.0)))
	var y := son_yuva()
	_kisi = Gorunus.doku(Gorunus.duzelt(Oyun.ozet(y).get("gorunus", {})) if y else Gorunus.varsayilan())
	var b := Kit.etiket("JANLONALA", 168, Color("f3cf72"))
	b.add_theme_constant_override("outline_size", 18)
	b.add_theme_color_override("font_outline_color", Color("14080f"))
	koy(b, Vector2(76, 56))
	koy(Kit.etiket(Dil.c("DESCENT INTO NOTHINGNESS"), 42, Color("e8a080")), Vector2(84, 214))
	_yer = Kit.kutu(true, 8 if Kit.mobil else 10)
	koy(_yer, Vector2(84, 292 if Kit.mobil else 318))
	var alt := Kit.etiket(Dil.c("From the myth of the New Creation   ·   %s") % ProjectSettings.get_setting("application/config/version"), 22, Color("8f6a6a"))
	koy(alt, Vector2(940 if Kit.mobil else 1010, 770))
	var d := Kit.dugme(Dil.c("Support the developer"), func(): OS.shell_open(DESTEK), 400, true, 34)
	d.icon = load("res://assets/sprites/kahve.png")
	d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	d.expand_icon = true
	d.add_theme_constant_override("icon_max_width", 48)
	d.add_theme_constant_override("h_separation", 14)
	for r in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]: d.add_theme_color_override(r, Color("1a1013"))
	d.add_theme_color_override("font_outline_color", Color.TRANSPARENT)
	d.add_theme_stylebox_override("normal", Kit.stil(Kit.ALTIN, Color("87502a")))
	d.add_theme_stylebox_override("hover", Kit.stil(Color("ffe39a"), Color("fff0c0")))
	d.add_theme_stylebox_override("pressed", Kit.stil(Kit.BRONZ, Color("fff0c0")))
	d.add_theme_stylebox_override("focus", Kit.stil(Color.TRANSPARENT, Color.WHITE))
	koy(d, Vector2(960, 676))
	ana_liste()

func _arka_yerles() -> void:
	var w := get_viewport_rect().size.x
	var o := w / 1440.0
	_arka.scale = Vector2(o, o)
	_arka.position = Vector2((1440 - w) / 2, (810 - 810 * o) / 2)

func son_yuva() -> int:                                  # en son yazılan kayıt
	var en := 0
	var z := 0
	for y in [1, 2, 3]:
		if Oyun.dolu(y) and FileAccess.get_modified_time(Oyun.yol(y)) >= z and not Oyun.ozet(y).is_empty():
			z = FileAccess.get_modified_time(Oyun.yol(y))
			en = y
	return en

func _liste(d: Array, genis := 380) -> void:
	Kit.bosalt(_yer)
	for s in d: _yer.add_child(Kit.dugme(s[0], s[1], genis, s[2] if s.size() > 2 else true, s[3] if s.size() > 3 else 34))
	for c in _yer.get_children():
		if c is Button and not c.disabled:
			Kit.odakla(c)
			break

func ana_liste() -> void:
	var y := son_yuva()
	var l: Array = []
	if y: l.append([Dil.c("Continue"), func(): devam(y)])
	l.append([Dil.c("New Game"), func(): yuvalar(true)])
	if y: l.append([Dil.c("Saves"), func(): yuvalar(false)])
	l.append([Dil.c("Duel"), func(): arayuz.ekran_ac(DuelloEkrani.new())])
	l += [[Dil.c("Book"), func(): arayuz.ekran_ac(Kitap.new().kur(arayuz.ana.ana_menu))], [Dil.c("Settings"), func(): arayuz.ekran_ac(Ayarlar.new().kur(arayuz.ana.ana_menu))]]
	if OS.has_feature("web"): l.append([Dil.c("Fullscreen"), Oyun.web_tam_ekran])
	if not OS.has_feature("web"): l.append([Dil.c("Quit"), func(): get_tree().quit()])
	_liste(l)
	# son iki satır ikişer düğme: alt alta hepsi ekrana sığmıyor
	var n := _yer.get_child_count()
	var cikis: Button = _yer.get_child(n - 1)
	var ayar: Button = _yer.get_child(n - 2)
	var kitap: Button = _yer.get_child(n - 3)
	_yan_yana(kitap, Kit.dugme(Dil.c("Deeds"), func(): arayuz.ekran_ac(Basarimlar.new().kur(arayuz.ana.ana_menu)), 220))
	_yan_yana(ayar, cikis)

func _yan_yana(sol: Button, sag: Button) -> void:
	var satir := Kit.kutu(false, 10)
	_yer.add_child(satir)
	_yer.move_child(satir, sol.get_index())
	sol.reparent(satir)
	if sag.get_parent(): sag.reparent(satir)
	else: satir.add_child(sag)
	for b: Button in [sol, sag]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 150
		b.add_theme_font_size_override("font_size", Kit.boyu(34))

func _kat(d: Dictionary) -> int: return int(d.get("en_derin", 0)) * (1 if int(d.get("surum", 1)) >= 4 else 2) + 1

func _ozet(y: int) -> String:
	if not Oyun.dolu(y): return Dil.c("%d.  Empty") % y
	var d := Oyun.ozet(y)
	if d.is_empty(): return Dil.c("%d.  Unreadable save") % y
	return Dil.c("%d.  %s\n%s   ·   %d souls   ·   %d deaths   ·   %d min   ·   floor %d%s") % [y, d.get("isim", Dil.c("Nameless")), Dil.c(Oyun.KOKEN.get(d.get("koken", "tas"), Oyun.KOKEN.tas).ad) if d.has("koken") else Dil.c("Save from an older version"), int(d.get("ruh", 0)), int(d.get("olum", 0)), int(d.get("sure", 0)) / 60, _kat(d), Dil.c("   ·   NG+%d") % int(d.dongu) if int(d.get("dongu", 0)) > 0 else ""]

func yuvalar(yeni: bool) -> void:
	var l: Array = []
	for y: int in [1, 2, 3]:
		if yeni: l.append([_ozet(y), func(): if Oyun.dolu(y): uzerine(y) else: yarat(y), true, 28])
		else: l.append([_ozet(y), func(): yuva_sec(y), not Oyun.ozet(y).is_empty(), 28])
	l.append([Dil.c("Back"), ana_liste])
	_liste(l, 620)

func yuva_sec(y: int) -> void: _liste([[Dil.c("Continue"), func(): devam(y)], [Dil.c("Delete this save"), func(): sil(y)], [Dil.c("Back"), func(): yuvalar(false)]])
func uzerine(y: int) -> void: _liste([[Dil.c("Cancel"), func(): yuvalar(true)], [Dil.c("Overwrite save %d") % y, func(): yarat(y)]], 520)
func sil(y: int) -> void: _liste([[Dil.c("Cancel"), func(): yuvalar(false)], [Dil.c("Delete save %d permanently") % y, func():
	Oyun.sil(y)
	ana_liste()]], 520)

func yarat(y: int) -> void: arayuz.ekran_ac(Yaratici.new().kur(y, false))

func devam(y: int) -> void:
	var eski := int(Oyun.ozet(y).get("surum", 1)) < 2
	if not Oyun.yukle(y): return
	if eski: arayuz.ekran_ac(Yaratici.new().kur(y, false, true))      # eski kayıt: ilerlemesi durur, karakterini seçer
	else: arayuz.ana.oyuna_gir()

func geri() -> void: ana_liste()

func _process(d: float) -> void:
	_t += d
	var f := clampf(get_viewport().get_mouse_position().x / 1440.0 - 0.5, -0.5, 0.5)
	for k in _katman: k[0].position.x = roundf((-f * k[1] - k[1]) + sin(_t * 0.15) * k[1] * 0.4) * 3 if k[1] > 0 else 0.0
	for i in _damla.size():
		var p := _damla[i]
		p.y += 520 * p.z * d
		p.x -= 90 * p.z * d
		if p.y > 810: p = Vector3(randf() * 1560, -20, p.z)
		_damla[i] = p
	_cizim.queue_redraw()

func _ciz() -> void:
	for p in _damla: _cizim.draw_line(Vector2(p.x, p.y), Vector2(p.x + 4, p.y - 26 * p.z), Color(0.75, 0.16, 0.16, 0.5 * p.z), 3)
	var k := int(_t / 0.24) % 4                                   # uçurumun kenarında, Ay'a karşı
	_cizim.draw_set_transform(Vector2(1016, 636), 0, Vector2(-1, 1))
	_cizim.draw_texture_rect_region(_kisi, Rect2(-60, -128, 120, 140), Rect2(k * 24, 0, 24, 28), Color(0.62, 0.45, 0.5))
	_cizim.draw_set_transform(Vector2.ZERO)
