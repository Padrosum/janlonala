extends CanvasLayer
## Göstergeler, mini harita, duyurular ve bütün paneller. 1440x810 uzayında çizer.

const Y := Kit.YAZI
const KEMIK := Color("f0e4c3")
const KOYU := Color("120c14")
const BRONZ := Color("c98a3c")
const CIKIS := Color("fff0a0")
const INIS := Color("ff8a30")
var ana: Node
var dunya: Dunya
var boss: Boss
var cizim: Control
var dokunma: Dokunma
var W := 1440.0                # ekran genişliği; masaüstünde hep 1440
var sol := 0.0                 # çentik ve kamera deliği dışında kalan alan
var sag := 1440.0
var perde: ColorRect
var panel: Control
var _sayilar: Array[Dictionary] = []
var _duyuru := {}
var _bildiri: Array[Dictionary] = []
var _soz := {}
var _can_iz := 100.0          # yavaş inen sarı can izi
var _boss_iz := 1.0
var ikiz: Boss
var _ikiz_iz := 1.0
var _ruh_g := 0.0
var _flas := 0.0
var _dayan_uyari := 0.0
var _testi_doku: Texture2D = preload("res://assets/sprites/testi_ikon.png")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	cizim = Control.new()
	cizim.set_anchors_preset(Control.PRESET_FULL_RECT)
	cizim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cizim.draw.connect(_ciz)
	add_child(cizim)
	dokunma = Dokunma.new()
	dokunma.arayuz = self
	add_child(dokunma.cubuk_kur())
	add_child(dokunma)
	_boyut()
	get_viewport().size_changed.connect(_boyut)
	perde = ColorRect.new()
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.color = Color(0, 0, 0, 0)
	perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perde.z_index = 20
	add_child(perde)
	Oyun.basarim_acildi.connect(func(ad: String):
		bildir(Dil.c("Deed: %s   ·   new look at the mirror") % Dil.c(ad), Color("f3cf72"), 3.5)
		Ses.cal("zafer", -14))

func _boyut() -> void:
	W = get_viewport().get_visible_rect().size.x
	sol = 0.0
	sag = W
	if OS.has_feature("mobile"):
		var g := DisplayServer.get_display_safe_area()
		var p := Vector2(get_window().size)
		sol = clampf(g.position.x * W / p.x, 0, 120)
		sag = W - clampf((p.x - g.end.x) * W / p.x, 0, 120)

## Büyük katların haritası köşeye sığsın.
func harita_olcek() -> float: return minf(1.7, minf(270.0 / dunya.z.g, 215.0 / dunya.z.y))
func harita_sol() -> float: return sag - 38 - (dunya.z.g * harita_olcek() if Oyun.iniste else 210.0)

func oynaniyor() -> bool: return not panel and is_instance_valid(dunya) and is_instance_valid(dunya.oyuncu) and not dunya.oyuncu.oldu and not ana._gecis

func karart(a: float, sure: float, renk: Color) -> void:
	perde.color = Color(renk, perde.color.a)
	var t := create_tween()
	t.tween_property(perde, "color:a", a, sure)
	await t.finished

func boss_goster(b: Boss, ikinci: Boss = null) -> void:
	boss = b
	ikiz = ikinci
	_boss_iz = 1.0
	_ikiz_iz = 1.0

func duyuru(yazi: String, renk: Color, sure: float, alt := "") -> void:
	_duyuru = {yazi = yazi, renk = renk, sure = sure, t = 0.0, alt = alt}

func sayi(p: Vector2, yazi: String, renk: Color) -> void:
	_sayilar.append({p = p + Vector2(randf_range(-5, 5), -8), yazi = yazi, renk = renk, t = 0.0})

func bildir(yazi: String, renk: Color, sure := 3.5) -> void:
	_bildiri.append({yazi = yazi, renk = renk, t = 3.5 - sure})
	if _bildiri.size() > 4: _bildiri.pop_front()

func soz(yazi: String) -> void: _soz = {yazi = yazi, t = 0.0}
func yara_flas() -> void: _flas = 1.0
func dayan_uyar() -> void:
	_dayan_uyari = 0.4
	Ses.cal("red", -12)

func _process(d: float) -> void:
	if not is_instance_valid(dunya): return
	_can_iz = Oyun.can if Oyun.can > _can_iz else move_toward(_can_iz, Oyun.can, 35 * d)
	if is_instance_valid(boss): _boss_iz = move_toward(_boss_iz, boss.can / boss.can_en, 0.18 * d)
	if is_instance_valid(ikiz): _ikiz_iz = move_toward(_ikiz_iz, ikiz.can / ikiz.can_en, 0.18 * d)
	_ruh_g = lerpf(_ruh_g, Oyun.ruh, 1.0 - exp(-8 * d)) if absf(_ruh_g - Oyun.ruh) > 0.6 else float(Oyun.ruh)
	_flas = maxf(0, _flas - d * 3)
	_dayan_uyari = maxf(0, _dayan_uyari - d)
	for s in _bildiri: s.t += d
	_bildiri = _bildiri.filter(func(s): return s.t < 3.5)
	if not _soz.is_empty():
		_soz.t += d
		if _soz.t > 4.0: _soz = {}
	for s in _sayilar:
		s.t += d
		s.p.y -= 22 * d * (1.0 - s.t)
	_sayilar = _sayilar.filter(func(s): return s.t < 0.9)
	if not _duyuru.is_empty():
		_duyuru.t += d
		if _duyuru.t > _duyuru.sure: _duyuru = {}
	cizim.queue_redraw()

func _unhandled_input(o: InputEvent) -> void:
	var dur := o.is_action_pressed("duraklat")
	var cnt := o.is_action_pressed("canta")
	if not dur and not cnt: return
	geri_tusu(dur, cnt)
	get_viewport().set_input_as_handled()

func geri_tusu(dur: bool, _cnt: bool) -> void:
	if panel:
		if panel is AnaMenu: panel.geri()
		elif panel.kapanir and (dur or panel is Envanter): panel.geri()
	elif is_instance_valid(dunya) and not dunya.oyuncu.oldu and not ana._gecis:
		if dur or Oyun.duello: duraklat_paneli()
		else: ekran_ac(Envanter.new())

# --- çizim ---
func _yazi(p: Vector2, s: String, boy: int, renk: Color, orta := false) -> void:
	if orta: p.x -= Y.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x / 2
	p = p.round()
	var g := Color(0, 0, 0, renk.a * 0.85)
	for k: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(0, 3), Vector2(0, -3), Vector2(3, 3)]: cizim.draw_string(Y, p + k, s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, g)
	cizim.draw_string(Y, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)

func _cubuk(r: Rect2, oran: float, iz: float, renk: Color) -> void:
	cizim.draw_rect(r.grow(6), KOYU)
	cizim.draw_rect(r.grow(6), Color("87502a"), false, 3)
	cizim.draw_rect(r, Color("2b1a20"))
	cizim.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(iz, 0, 1), r.size.y)), Color("e0b040"))
	var d := Rect2(r.position, Vector2(r.size.x * clampf(oran, 0, 1), r.size.y))
	cizim.draw_rect(d, renk)
	cizim.draw_rect(Rect2(d.position, Vector2(d.size.x, 3)), renk.lightened(0.35))

## Çubukların piksel ölçeği: can büyüdükçe uzar ama ekranın üçte birini geçmez.
func _olcu() -> float: return minf(2.6, (400.0 if Kit.mobil else 520.0) / maxf(Oyun.can_max(), Oyun.dayan_max()))

func _ilke_satirlari() -> Array[String]:
	var s: Array[String] = []
	for i: String in Oyun.ILKELER:
		var n := Oyun.ilkeler.count(i)
		if n: s.append(Dil.c(Oyun.ILKELER[i].ad) + ("  x%d" % n if n > 1 else ""))
	return s

func _ciz() -> void:
	if not is_instance_valid(dunya) or not dunya.oyuncu or (panel and not panel.get_script() == Ekran): return
	if _flas > 0: cizim.draw_rect(Rect2(0, 0, W, 810), Color(0.6, 0.05, 0.05, _flas * 0.22))
	if Oyun.iniste and Oyun.can < Oyun.can_max() * 0.3:
		cizim.draw_rect(Rect2(0, 0, W, 810), Color(0.7, 0.05, 0.05, 0.25 + 0.15 * sin(Time.get_ticks_msec() * 0.006)), false, 24)
	for s in _sayilar:
		_yazi(dunya.ekrana(s.p), s.yazi, 36 if s.yazi.is_valid_int() else 28, Color(s.renk, minf(1, (0.9 - s.t) * 4)), true)
	var u := _olcu()
	_cubuk(Rect2(sol + 36, 34, Oyun.can_max() * u, 18), Oyun.can / Oyun.can_max(), _can_iz / Oyun.can_max(), Color("7a9a30") if dunya.oyuncu.zehir > 0 else Color("b02a30"))
	var dr := Color("4f8a4a") if _dayan_uyari <= 0 else Color("d1503f")
	_cubuk(Rect2(sol + 36, 70, Oyun.dayan_max() * u, 12), dunya.oyuncu.dayan / Oyun.dayan_max(), 0, dr)
	for i in Oyun.testi_max():
		cizim.draw_texture_rect_region(_testi_doku, Rect2(sol + 28 + i * 46, 98, 48, 48), Rect2(0 if i < Oyun.testi else 16, 0, 16, 16))
	if Oyun.duello: _duello_ciz()
	elif not Kit.mobil: _kusanilan()                     # telefonda düğmelerin üstünde
	var orta := W / 2
	var ilk := _ilke_satirlari()
	for i in ilk.size():
		_yazi(Vector2(sol + 34, (222 if Kit.mobil else 172) + i * (28 if Kit.mobil else 24)), ilk[i], Kit.boyu(24), Color("6a8fe0"))
	for i in Oyun.lanetler.size():
		_yazi(Vector2(sol + 34, (222 if Kit.mobil else 172) + (ilk.size() + i) * (28 if Kit.mobil else 24)), Dil.c(Oyun.LANETLER[Oyun.lanetler[i]].ad) + (Dil.c("  (this floor)") if Oyun.lanetler[i] == Oyun.kat_laneti else ""), Kit.boyu(24), Kit.KIZIL)
	for i in _bildiri.size():
		var bi := _bildiri[i]
		_yazi(Vector2(orta, (530 if Kit.mobil else 590) - (_bildiri.size() - 1 - i) * 34), bi.yazi, 32, Color(bi.renk, minf(1, (3.5 - bi.t) * 2)), true)
	if not _soz.is_empty(): _yazi(Vector2(orta, 160), _soz.yazi, 38, Color(Color("ffb0a0"), minf(1, minf(_soz.t * 3, (4.0 - _soz.t) * 2))), true)
	if not Oyun.duello:
		if Kit.mobil: _yazi(Vector2(sol + 62, 186), str(roundi(_ruh_g)), 40, KEMIK)
		else: _yazi(Vector2(1300, 780), str(roundi(_ruh_g)), 45, KEMIK, true)
		cizim.draw_circle(Vector2(sol + 44, 173) if Kit.mobil else Vector2(1225, 766), 9, Color("9ff0d8"))
	if Oyun.duello: pass
	elif Oyun.iniste: _harita()
	else: _yazi(Vector2(sag - 180 + (45 if Kit.mobil else 0), 50), Dil.c("THRESHOLD"), 36, BRONZ, true)
	if is_instance_valid(boss):
		var bs := sol + 66 + maxf(Oyun.can_max(), Oyun.dayan_max()) * u            # telefonda: can çubuğu ile çanta düğmesi arası
		var bg := minf(520, harita_sol() - 215 - bs)
		var bo := (bs + harita_sol() - 215) / 2
		if is_instance_valid(ikiz):                                                  # iki boss: çubuklar yan yana, adlar kısa
			for k in 2:
				var x: Boss = [boss, ikiz][k]
				var g := bg / 2 - 12 if Kit.mobil else 385.0
				var r := Rect2(bo - bg / 2 + k * (g + 24), 62, g, 14) if Kit.mobil else Rect2(320 + k * (g + 30), 728, g, 14)
				_yazi(Vector2(r.get_center().x, r.position.y - 16), Dil.c(Kitap.VARLIK[x.tur][0]), 24 if Kit.mobil else 30, KEMIK, true)
				_cubuk(r, x.can / x.can_en, [_boss_iz, _ikiz_iz][k], Color("b02a30"))
		else:
			_yazi(Vector2(bo if Kit.mobil else orta, 46 if Kit.mobil else 712), Dil.c(boss.b.ad), 26 if Kit.mobil else 33, KEMIK, true)
			_cubuk(Rect2(bo - bg / 2, 62, bg, 16) if Kit.mobil else Rect2(320, 728, 800, 16), boss.can / boss.can_en, _boss_iz, Color("b02a30"))
	if not panel and not dunya.oyuncu.oldu and (not Kit.mobil or dokunma.kumanda):
		var n := dunya.yakin_nesne()
		if n: _yazi(Vector2(orta, 640), "[%s]  %s" % ["E" if dunya.oyuncu.fareyle else "E / A", n.ipucu()], 36, KEMIK, true)
	if not _duyuru.is_empty():
		var a := minf(1, minf(_duyuru.t * 2.5, (_duyuru.sure - _duyuru.t) * 2))
		cizim.draw_rect(Rect2(0, 320, W, 150), Color(0, 0, 0, 0.55 * a))
		_yazi(Vector2(orta, 425), _duyuru.yazi, 100, Color(_duyuru.renk, a), true)
		if _duyuru.alt != "": _yazi(Vector2(orta, 460), _duyuru.alt, Kit.boyu(30), Color(KEMIK, a), true)

## Rakibin adı ve canı sağ üstte, sayı ortada.
func _duello_ciz() -> void:
	var d: Duello = dunya.duello
	if d == null or not is_instance_valid(d.rakip): return
	_yazi(Vector2(W / 2, 60), "%d : %d" % d.skor, 56, KEMIK, true)
	var r := d.rakip
	var u := r.can_en * _olcu()
	_boss_iz = maxf(r.can / r.can_en, _boss_iz - get_process_delta_time() * 0.35)
	_cubuk(Rect2(sag - 36 - u, 34, u, 18), r.can / r.can_en, _boss_iz, Color("b02a30"))
	_yazi(Vector2(sag - 36 - Y.get_string_size(d.rakip_isim, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x, 88), d.rakip_isim, 30, KEMIK)

## Etkin tılsım ve iki silah (masaüstü).
func _kusanilan() -> void:
	var ty := Rect2(34, 726, 60, 60)
	cizim.draw_rect(ty, Color(0, 0, 0, 0.55))
	if Oyun.etkin != null:
		cizim.draw_texture_rect(Kit.ikon(Oyun.etkin), ty.grow(-4), false)
		var o: Oyuncu = dunya.oyuncu
		if o.buyu_t > 0:
			cizim.draw_rect(Rect2(ty.position, Vector2(60, 60 * o.buyu_t / o.buyu_top)), Color(0, 0, 0, 0.7))
			_yazi(ty.get_center() + Vector2(0, 11), str(ceili(o.buyu_t)), 32, KEMIK, true)
	cizim.draw_rect(ty, Color("87502a"), false, 3)
	_yazi(Vector2(38, 720), "F", 22, BRONZ)
	for i in 2:
		var e = Oyun.silahlar[i]
		var sy := Rect2(108 + i * 68, 726, 60, 60)
		cizim.draw_rect(sy, Color(0, 0, 0, 0.55))
		if e != null: cizim.draw_texture_rect(Kit.ikon(e), sy.grow(-2), false, Color.WHITE if i == Oyun.el else Color(0.5, 0.5, 0.5))
		cizim.draw_rect(sy, Kit.ALTIN if i == Oyun.el else Color("4a2a1c"), false, 3)
	_yazi(Vector2(112, 720), "X", 22, BRONZ)

func _harita() -> void:
	var z := dunya.z
	var o := harita_olcek()
	var bas := Vector2(sag - 30 - z.g * o, 26)
	cizim.draw_rect(Rect2(bas - Vector2(8, 8), Vector2(z.g, z.y) * o + Vector2(16, 16)), Color(0, 0, 0, 0.45))
	for i in z.odalar.size():
		var a := z.odalar[i]
		for k: int in a.bag:
			if k > i and (dunya.gorulen.has(i) or dunya.gorulen.has(k)):
				cizim.draw_line(bas + Vector2(a.orta) * o, bas + Vector2(z.odalar[k].orta) * o, Color("6d5a4a"), 3)
	for i in z.odalar.size():
		var a := z.odalar[i]
		var gor := dunya.gorulen.has(i)
		if not gor and not a.bag.any(func(k): return dunya.gorulen.has(k)): continue
		var renk: Color = {boss = Color("a32c33"), inis = Color("7a4a2a"), ocak = Color("d9801e"), me = Color("3452b4")}.get(a.tur, Color("8f7d6c"))
		cizim.draw_rect(Rect2(bas + Vector2(a.alan.position) * o, Vector2(a.alan.size) * o), renk if gor else Color("3a3238"))
	if z.gizli.get("acik", false): cizim.draw_rect(Rect2(bas + Vector2(z.gizli.alan.position) * o, Vector2(z.gizli.alan.size) * o), Color("f3cf72"))
	elif not z.gizli.is_empty() and dunya.iz_okundu and "haritaci" in Oyun.kurtarilan: cizim.draw_rect(Rect2(bas + Vector2(z.gizli.alan.position) * o, Vector2(z.gizli.alan.size) * o), Color("f3cf72"), false, 2)
	# çıkış (yukarı, açık) ve iniş (aşağı, turuncu); kat bitince büyür ve yanıp söner
	if Oyun.gecit and Oyun.ek < 0:
		_yazi(Vector2(sag - 130, bas.y + z.y * o + 36), "%d / 9   %s" % [Oyun.gecit_boss(true), Oyun.sure_yaz(Oyun.gecit_sure)], 30, Kit.ALTIN, true)
	var vurgu := dunya.kat_bitti and not Oyun.gecit
	var r := (7.0 + 1.5 * sin(Time.get_ticks_msec() * 0.006)) if vurgu else 6.0
	for n in get_tree().get_nodes_in_group("etkilesim"):
		if n.tur in ["cikis", "merdiven"]: _ok(bas + n.position / 16.0 * o, r, n.tur == "cikis")
	if vurgu:
		var y := bas.y + z.y * o + 34
		_ok(Vector2(sag - 260, y - 8), 9, true)
		_yazi(Vector2(sag - 242, y), Dil.c("Threshold"), 24, CIKIS)
		_ok(Vector2(sag - 130, y - 8), 9, false)
		_yazi(Vector2(sag - 112, y), Dil.c("Finish") if Oyun.son_kat() else Dil.c("Descend"), 24, INIS)
	var p := bas + dunya.oyuncu.position / 16.0 * o
	cizim.draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), Color.WHITE)

func _ok(p: Vector2, r: float, yukari: bool) -> void:
	var s := -1.0 if yukari else 1.0
	for k: Array in [[r + 4, KOYU], [r, CIKIS if yukari else INIS]]:
		cizim.draw_colored_polygon(PackedVector2Array([p + Vector2(-k[0], -k[0] * 0.8 * s), p + Vector2(k[0], -k[0] * 0.8 * s), p + Vector2(0, k[0] * s)]), k[1])

# --- paneller ---
## Tam ekran bir Ekran aç (çanta, örs, ağaç, menü...). Oyun durur.
func ekran_ac(e: Ekran) -> void:
	kapat()
	get_tree().paused = not Oyun.duello
	panel = e
	e.arayuz = self
	add_child(e)

## Basit seçenek paneli. secenekler: [{ad, alt, etkin, sec: Callable}]
func panel_ac(baslik_: String, alt: String, secenekler: Array, kart := false, kapanir := true) -> void:
	var e := Ekran.new()
	e.kapanir = kapanir
	e.karart = 0.74
	ekran_ac(e)
	var orta := CenterContainer.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	e.add_child(orta)
	var v := Kit.kutu(true, 14)
	orta.add_child(v)
	v.add_child(Kit.etiket(baslik_, 70, Kit.ALTIN, true))
	if alt != "": v.add_child(Kit.etiket(alt, 30, Color("c9b795"), true))
	var kutu := Kit.kutu(not kart, 24 if kart else 10)
	kutu.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(kutu)
	var ilk: Button = null
	for s: Dictionary in secenekler:
		var b := Kit.dugme(s.ad + ("\n" + ("\n" if kart else "") + s.alt if s.get("alt", "") != "" else ""), func():
			kapat()
			s.sec.call(), 330 if kart else 620, s.get("etkin", true), 34)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if kart: b.custom_minimum_size.y = 260
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		kutu.add_child(b)
		if not ilk and not b.disabled: ilk = b
	Kit.odakla(ilk)

func kapat() -> void:
	if panel:
		panel.queue_free()
		panel = null
	get_tree().paused = false

func yardim(geri: Callable) -> void:
	if Kit.mobil:
		panel_ac(Dil.c("HOW TO PLAY"), Dil.c("Left thumb: move, anywhere on the left half of the screen\nWeapon button: light attack. Hold it for the combo, drag from it to aim yourself\nWave: heavy attack     Rushing figure: roll, no damage mid-roll. Or swipe any empty spot to roll that way\nGold corners mark the enemy you will hit. Move, resize or mirror the buttons in Settings\n\nEvery action spends the green bar. Watch for the red warning, roll, then strike.\nWhen you die your souls stay on that floor. Go back down there to reclaim them;\ndie before you reach them and they are lost. Your items always stay with you.\nTo return alive with your souls, take the bright stairs.\n\nHearths, below and at the Threshold: spend souls on health and stamina.\nAt the Threshold: the Tree strengthens you, Semyaza forges weapons and fuses talismans."), [{ad = Dil.c("Got it"), sec = geri}], false, false)
		return
	panel_ac(Dil.c("HOW TO PLAY"), Dil.c("WASD / left stick: move        Mouse / right stick: aim\nLeft click, J / X: light attack (combo)        Right click, K / RB: your weapon's heavy attack\nSpace / B: roll (you take no damage mid-roll)        Q / LB: drink from the flask\nF / Y: active talisman        X / mouse wheel / R3: switch weapon        Tab / Back: bag\nE / A: interact        Esc / Start: pause        F11: fullscreen\n\nEvery action spends the green bar. Watch for the red warning, roll, then strike.\nWhen you die your souls stay on that floor. Go back down there to reclaim them;\ndie before you reach them and they are lost. Your items always stay with you.\nTo return alive with your souls take the bright stairs, at the entrance and at the end of a floor.\nOn odd floors a warden holds the stairs, on even floors a boss. The gate leads to any floor you have reached.\n\nHearths, below and at the Threshold: spend souls on health and stamina.\nAt the Threshold: the Tree strengthens you for souls, Semyaza forges weapons and fuses talismans."), [{ad = Dil.c("Got it"), sec = geri}], false, false)

func duraklat_paneli() -> void:
	if Oyun.duello:                                 # maç sürer
		panel_ac(Dil.c("DUEL"), Dil.c("The fight does not stop while this is open."), [{ad = Dil.c("Resume"), sec = func(): pass}, {ad = Dil.c("Settings"), sec = func(): ekran_ac(Ayarlar.new().kur(duraklat_paneli))},
			{ad = Dil.c("How to play"), sec = func(): yardim(duraklat_paneli)}, {ad = Dil.c("Leave the duel"), sec = ana.duellodan_cik}])
		return
	var s: Array = [{ad = Dil.c("Resume"), sec = func(): pass}, {ad = Dil.c("Bag"), sec = func(): ekran_ac(Envanter.new())}, {ad = Dil.c("Book"), sec = func(): ekran_ac(Kitap.new().kur(duraklat_paneli))}, {ad = Dil.c("Deeds"), sec = func(): ekran_ac(Basarimlar.new().kur(duraklat_paneli))},
		{ad = Dil.c("Settings"), sec = func(): ekran_ac(Ayarlar.new().kur(duraklat_paneli))}, {ad = Dil.c("How to play"), sec = func(): yardim(duraklat_paneli)}]
	if Kit.mobil: s.remove_at(3)                              # telefonda sığmıyor; Başarımlar ana menüde
	if Oyun.gecit: s.append({ad = Dil.c("Give up"), alt = Dil.c("The fight ends here. You lose nothing") if Oyun.ek >= 0 else Dil.c("The gauntlet ends here. You lose nothing"), sec = func(): ana.vazgec()})
	elif Oyun.sonsuz: s.append({ad = Dil.c("Give up"), alt = Dil.c("You keep half of the souls gathered in this descent. The up arrow on the map keeps them all"), sec = func(): ana.vazgec()})
	elif Oyun.iniste: s.append({ad = Dil.c("Give up"), alt = Dil.c("Your souls stay on this floor. To return with them, go to the up arrow on the map"), sec = func(): ana.vazgec()})
	s.append({ad = Dil.c("Save and quit to menu"), alt = Dil.c("The descent ends here. You keep half of the souls gathered in it") if Oyun.sonsuz else Dil.c("The descent is cut short, your souls wait for you on this floor") if Oyun.iniste and not Oyun.gecit else "", sec = func(): ana.menuye_don()})
	panel_ac(Dil.c("PAUSED"), "", s)

## Eşikteki kapı: ulaşılan katlar arasından seçtirir; ilk inişte doğrudan açılır.
func kapi_paneli() -> void:
	if Oyun.en_derin == 0 and Oyun.devam.is_empty() and Oyun.dongu == 0: ana.inise_basla()
	else: ekran_ac(KatSec.new())

func cikis_paneli() -> void:
	var alt := Dil.c("Your souls and items come with you.\n")
	if Oyun.sonsuz: alt += Dil.c("The endless descent ends here, on floor %d. The next one starts from the top.") % (Oyun.kat + 1)
	elif dunya.kat_bitti and not Oyun.son_kat(): alt += Dil.c("You can continue later from floor %d with your first principles.") % (Oyun.kat + 2)
	else: alt += Dil.c("This descent ends and your first principles scatter. From the gate you can descend again to any floor you have reached.")
	panel_ac(Dil.c("RETURN TO THE THRESHOLD"), alt, [{ad = Dil.c("Return"), sec = func(): ana.esige_don()}, {ad = Dil.c("Stay"), sec = func(): pass}])

## Taşınan ilke sayısı sınırlı: yer yoksa yenisi için biri bırakılır ya da hiç alınmaz.
func ilke_paneli(sonra: Callable) -> void:
	Ses.cal("me")
	var dolu: bool = Oyun.ilkeler.size() >= Oyun.ILKE_TOPLAM
	var s: Array = []
	for m: String in Oyun.ilke_onerileri():
		s.append(_ilke_karti(m, " II" if m in Oyun.ilkeler else "", func():
			if dolu: _ilke_birak(m, sonra)
			else:
				Oyun.ilke_sec(m)
				sonra.call()))
	if dolu: s.append({ad = Dil.c("Keep what you carry"), alt = Dil.c("The tablet falls silent"), sec = sonra})
	panel_ac(Dil.c("FIRST PRINCIPLE"), Dil.c("You carry %d. To take a new one you must let one go.") % Oyun.ILKE_TOPLAM if dolu else Dil.c("The one who thinks becomes what is thought. It stays with you for this descent."), s, true, false)

## Lanet önceden görünür, ganimet görünmez.
func lanetli_paneli(n: Nesne) -> void:
	var l: Dictionary = Oyun.LANETLER[Karsilasma.lanet(dunya)]
	panel_ac(Dil.c("THE CHAINED CHEST"), Dil.c("Something good is inside, and something else is holding the lid.\n\n%s: %s\nIt lasts until you leave this floor. While it lasts you gain 20%% more souls.") % [Dil.c(l.ad), Dil.c(l.aciklama)], [
		{ad = Dil.c("Leave it closed"), sec = func(): pass}, {ad = Dil.c("Open it"), alt = Dil.c("A strong find, and ash"), sec = n.lanetli_ac}])

func iz_paneli() -> void:
	var no := Oyun.parca_no()
	if no not in Oyun.izler: Oyun.izler.append(no)
	dunya.iz_okundu = true
	Ses.cal("me", -10)
	var yon := Karsilasma.yon(dunya.z)
	panel_ac(Dil.c("A TRACE"), Dil.c(Karsilasma.IZ[no]) + ("\n\n" + Dil.c("Lower down, in another hand: they walled up a room, to the %s of here.") % Dil.c(yon) if yon != "" else ""), [{ad = Dil.c("Leave"), sec = func(): pass}])

func _ilke_birak(yeni: String, sonra: Callable) -> void:
	var s: Array = []
	for m: String in Oyun.ilkeler:
		s.append(_ilke_karti(m, "", func():
			Oyun.ilke_sec(yeni, m)
			sonra.call()))
	panel_ac(Dil.c("LET ONE GO"), Dil.c("It makes room for: %s") % Dil.c(Oyun.ILKELER[yeni].ad), s, true, false)

func _ilke_karti(m: String, ek: String, sec: Callable) -> Dictionary:
	return {ad = Dil.c(Oyun.ILKELER[m].ad) + ek, alt = Dil.c(Oyun.ILKELER[m].aciklama), sec = sec}

## Yabancı: insan kılığında gezen koruyucu. Sözleri ilerledikçe değişir; ilk konuşmada bir tılsım verir.
func yabanci() -> void:
	var y: Array = Oyun.yenilen
	var soz: String
	if "lucifer" in y: soz = Dil.c("Was he still laughing? ... So he fell silent.\nThe shadow remains, and it will weave again. But the third war did not begin today.")
	elif "baba" in y: soz = Dil.c("You took back his eyes. Now he can only listen for your breath.\nI gave the order for that valley. The mother lived. The rest... I was sorry then, too.")
	elif "baal" in y: soz = Dil.c("He has everything now but a breath that does not end. You carry it. I put it there.\nI did not tell you, because I was afraid you would not go down.\nNow you know. If you stay here, I will understand.")
	elif "nephilim" in y: soz = Dil.c("You took back the blood. Say nothing to Semyaza. He heard his son's voice.\nThey know you down there now. Be careful.")
	elif "azazel" in y: soz = Dil.c("You took back the name. What did Azazel say to you?\n... No, do not tell me. We will talk when you return. I promise.")
	elif "kule" in y: soz = Dil.c("You took back the flesh and the bone. It listened to your chest?\n... It is nothing. Go on.")
	elif "canavar" in y: soz = Dil.c("The hunger is gone from him. Now he only wants. Wanting is worse.\nSomeone below killed his own mother. Do not pity him too early.")
	elif "kayin" in y: soz = Dil.c("That hand was the first to rise against a brother. Mine rose once, too. I lowered it.\nI still do not know if I was right.")
	elif "fisilti" in y: soz = Dil.c("You took back his voice. He can call no one else from the well.\nNext is the hand. Someone in the field is still carrying a stone.")
	elif Oyun.olum == 1: soz = Dil.c("You came back. They say the first is the hardest.\nI would not know. I have never died.")
	elif Oyun.olum > 0: soz = [Dil.c("You came again. It is what I love most about humans."), Dil.c("Falling is not a bad thing. Staying there is."), Dil.c("A child used to climb a tree, fall, and climb again. I miss watching that.")].pick_random()
	else: soz = Dil.c("Fear not! This is the Threshold, the bottom of the well.\nEight below each gave my brother a piece of a body. Take them back before he can walk.\nFeed the tree, show your weapon to the one in chains, then descend.")
	var hediye: bool = not Oyun.butun_esya().any(func(e): return Esya.etkin_mi(e)) and not Oyun.canta_dolu()
	var s: Array = []
	if hediye: s.append({ad = Dil.c("Take what is offered"), alt = Dil.c("Active talisman: Raphael's Breath"), sec = func():
		Oyun.etkin = Esya.tilsim("a_sifa")
		Oyun.hesapla()
		Oyun.kaydet()
		Ses.cal("me")
		bildir(Dil.c("Raphael's Breath equipped") + ("" if Kit.mobil else Dil.c("   [F] to use")), Esya.renk(Oyun.etkin))})
	s.append({ad = Dil.c("Leave"), sec = func(): pass})
	panel_ac(Dil.c("MICHAEL"), soz, s)

func gecit_sor() -> void:
	panel_ac(Dil.c("BOSS GAUNTLET"), Dil.c("Nine bosses, one after another, against the clock.\nNo hearth between them: one flask and one first principle for each boss you fell.\nNo souls, no loot, and nothing is lost if you die.\nEnemies have New Game+1 strength."), [
		{ad = Dil.c("Begin"), sec = func(): ana.gecide_basla()}, {ad = Dil.c("Back to the gate"), sec = kapi_paneli}])

## Yan dövüşler: Semyaza, Tufan ve bir kez görüldüyse Yokluk.
func ek_sor() -> void:
	var s: Array = []
	for i in Oyun.EK.size():
		var e: Dictionary = Oyun.EK[i]
		if Oyun.ek_acik(i): s.append({ad = Dil.c(Kitap.VARLIK[e.boss][0]) + (Dil.c("   (felled)") if e.boss in Oyun.yenilen else ""), alt = Dil.c(e.alt), sec = func(): ana.eke_basla(i)})
	s.append({ad = Dil.c("Back to the gate"), sec = kapi_paneli})
	panel_ac(Dil.c("ECHOES"), Dil.c("Fights that lie outside the descent.\nNothing is lost if you die. The first victory leaves you a gift."), s)

func ek_sonu(i: int, kazandi: bool) -> void:
	panel_ac(Dil.c("THE ECHO IS SILENT") if kazandi else Dil.c("THE ECHO REMAINS"), Dil.c(Oyun.EK[i].ad), [
		{ad = Dil.c("Again"), sec = func(): ana.eke_basla(i)}, {ad = Dil.c("Back to the Threshold"), sec = func(): pass}], false, false)

func sonsuz_sor() -> void:
	panel_ac(Dil.c("ENDLESS DESCENT"), Dil.c("Beneath the throne the floors go on, and no one built them.\nIt starts deeper than Lucifer and never stops growing harder. From floor 8 on, bosses come in pairs.\nThe souls you carry now are safe. If you die you keep half of what you gather below.\nThe up arrow brings all of it back.") + ("\n\n" + Dil.c("Deepest floor: %d") % Oyun.sonsuz_en if Oyun.sonsuz_en else ""), [
		{ad = Dil.c("Begin"), sec = func(): ana.sonsuza_basla()}, {ad = Dil.c("Back to the gate"), sec = kapi_paneli}])

func sonsuz_paneli(derin: int, rekor: bool, oldu: bool) -> void:
	panel_ac(Dil.c("THE DESCENT ENDS") if oldu else Dil.c("YOU CAME BACK UP"), Dil.c("Floor reached: %d") % derin + ("\n" + Dil.c("A new best!") if rekor else "\n" + Dil.c("Deepest floor: %d") % Oyun.sonsuz_en), [
		{ad = Dil.c("Again"), sec = func(): ana.sonsuza_basla()}, {ad = Dil.c("Back to the Threshold"), sec = func(): pass}], false, false)

func gecit_paneli(boss: int, sure: float, rekor: bool) -> void:
	panel_ac(Dil.c("THE GAUNTLET IS CLEARED") if boss >= Oyun.KATLAR.size() else Dil.c("THE GAUNTLET ENDS"), Dil.c("Bosses felled: %d / 9     Time: %s") % [boss, Oyun.sure_yaz(sure)] + ("\n" + Dil.c("A new best!") if rekor else ("\n" + Dil.c("Your best: %d / 9 in %s") % [Oyun.gecit_en.boss, Oyun.sure_yaz(Oyun.gecit_en.sure)] if not Oyun.gecit_en.is_empty() else "")), [
		{ad = Dil.c("Again"), sec = func(): ana.gecide_basla()}, {ad = Dil.c("Back to the Threshold"), sec = func(): pass}], false, false)

## Ara sahne oynasın mı? Her biri kayıtta bir kez; testler ve botlar ancak --sahne ile görür.
func _sahne_yeni(ad: String) -> bool:
	if ad in Oyun.sahneler or not (Oyun.arg.is_empty() or Oyun.arg.has("sahne")): return false
	Oyun.sahneler.append(ad)
	Oyun.kaydet()
	return true

## Bossla ilk karşılaşma. Oynarsa true döner, dövüşü sahne bitince `sonra` başlatır.
func boss_sahnesi(tur: String, sonra: Callable) -> bool:
	if Oyun.gecit and Oyun.ek < 0 or Oyun.sonsuz or Oyun.duello or tur in Oyun.yenilen or not _sahne_yeni(tur): return false
	ekran_ac(BossSahnesi.new().kur(tur, sonra))
	return true

func zafer() -> void:
	if _sahne_yeni("dusus"): ekran_ac(DususEkrani.new())
	else: zafer_paneli()

func zafer_paneli() -> void:
	panel_ac(Dil.c("THE BODY HAS FALLEN"), Dil.c("The shadow remains, but it cannot walk. The third war did not begin today.\nMichael is waiting by the well. He can take the gift back.\n\nDeaths: %d     Time: %d min") % [Oyun.olum, int(Oyun.sure) / 60], [
		{ad = Dil.c("New Game+%d") % Oyun.dongu, alt = Dil.c("Your items, tree and souls remain. Enemies grow stronger and bosses come in a random order on every descent. At the gate you can take on curses for more souls and loot."), sec = kapi_paneli},
		{ad = Dil.c("Prepare at the Threshold first"), alt = Dil.c("New Game+%d begins when you go down through the gate") % Oyun.dongu, sec = func(): pass},
		{ad = Dil.c("Give the gift back"), alt = Dil.c("Ending: Morning. Your save stays, and the well can still call you"), sec = func(): ekran_ac(SonEkrani.new())}], false, false)
