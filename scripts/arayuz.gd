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
var perde: ColorRect
var panel: Control
var _sayilar: Array[Dictionary] = []
var _duyuru := {}
var _bildiri: Array[Dictionary] = []
var _soz := {}
var _can_iz := 100.0          # yavaş inen sarı can izi
var _boss_iz := 1.0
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
	perde = ColorRect.new()
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.color = Color(0, 0, 0, 0)
	perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perde.z_index = 20
	add_child(perde)

func karart(a: float, sure: float, renk: Color) -> void:
	perde.color = Color(renk, perde.color.a)
	var t := create_tween()
	t.tween_property(perde, "color:a", a, sure)
	await t.finished

func boss_goster(b: Boss) -> void:
	boss = b
	_boss_iz = 1.0

func duyuru(yazi: String, renk: Color, sure: float, alt := "") -> void:
	_duyuru = {yazi = yazi, renk = renk, sure = sure, t = 0.0, alt = alt}

func sayi(p: Vector2, yazi: String, renk: Color) -> void:
	_sayilar.append({p = p + Vector2(randf_range(-5, 5), -8), yazi = yazi, renk = renk, t = 0.0})

func bildir(yazi: String, renk: Color) -> void:
	_bildiri.append({yazi = yazi, renk = renk, t = 0.0})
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
	if panel:
		if panel is AnaMenu: panel.geri()
		elif panel.kapanir and (dur or panel is Envanter): panel.geri()
	elif is_instance_valid(dunya) and not dunya.oyuncu.oldu and not ana._gecis:
		if dur: duraklat_paneli()
		else: ekran_ac(Envanter.new())
	get_viewport().set_input_as_handled()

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

func _ciz() -> void:
	if not is_instance_valid(dunya) or not dunya.oyuncu or (panel and not panel.get_script() == Ekran): return
	if _flas > 0: cizim.draw_rect(Rect2(0, 0, 1440, 810), Color(0.6, 0.05, 0.05, _flas * 0.22))
	if Oyun.iniste and Oyun.can < Oyun.can_max() * 0.3:
		cizim.draw_rect(Rect2(0, 0, 1440, 810), Color(0.7, 0.05, 0.05, 0.25 + 0.15 * sin(Time.get_ticks_msec() * 0.006)), false, 24)
	for s in _sayilar:
		_yazi(dunya.ekrana(s.p), s.yazi, 36 if s.yazi.is_valid_int() else 28, Color(s.renk, minf(1, (0.9 - s.t) * 4)), true)
	var u := 2.6
	_cubuk(Rect2(36, 34, Oyun.can_max() * u, 18), Oyun.can / Oyun.can_max(), _can_iz / Oyun.can_max(), Color("7a9a30") if dunya.oyuncu.zehir > 0 else Color("b02a30"))
	var dr := Color("4f8a4a") if _dayan_uyari <= 0 else Color("d1503f")
	_cubuk(Rect2(36, 70, Oyun.dayan_max() * u, 12), dunya.oyuncu.dayan / Oyun.dayan_max(), 0, dr)
	for i in Oyun.testi_max():
		cizim.draw_texture_rect_region(_testi_doku, Rect2(28 + i * 46, 98, 48, 48), Rect2(0 if i < Oyun.testi else 16, 0, 16, 16))
	# etkin tılsım ve silahlar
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
	for i in Oyun.ilkeler.size():
		_yazi(Vector2(34, 172 + i * 24), Oyun.ILKELER[Oyun.ilkeler[i]].ad, 24, Color("6a8fe0"))
	for i in _bildiri.size():
		var bi := _bildiri[i]
		_yazi(Vector2(720, 590 - (_bildiri.size() - 1 - i) * 34), bi.yazi, 32, Color(bi.renk, minf(1, (3.5 - bi.t) * 2)), true)
	if not _soz.is_empty(): _yazi(Vector2(720, 160), _soz.yazi, 38, Color(Color("ffb0a0"), minf(1, minf(_soz.t * 3, (4.0 - _soz.t) * 2))), true)
	_yazi(Vector2(1300, 780), str(roundi(_ruh_g)), 45, KEMIK, true)
	cizim.draw_circle(Vector2(1225, 766), 9, Color("9ff0d8"))
	if Oyun.iniste: _harita()
	else: _yazi(Vector2(1410 - 150, 50), "EŞİK", 36, BRONZ, true)
	if is_instance_valid(boss):
		_yazi(Vector2(720, 712), boss.b.ad, 33, KEMIK, true)
		_cubuk(Rect2(320, 728, 800, 16), boss.can / boss.can_en, _boss_iz, Color("b02a30"))
	if not panel and not dunya.oyuncu.oldu:
		var n := dunya.yakin_nesne()
		if n: _yazi(Vector2(720, 640), "[%s]  %s" % ["E" if dunya.oyuncu.fareyle else "E / A", n.ipucu()], 36, KEMIK, true)
	if not _duyuru.is_empty():
		var a := minf(1, minf(_duyuru.t * 2.5, (_duyuru.sure - _duyuru.t) * 2))
		cizim.draw_rect(Rect2(0, 320, 1440, 150), Color(0, 0, 0, 0.55 * a))
		_yazi(Vector2(720, 425), _duyuru.yazi, 100, Color(_duyuru.renk, a), true)
		if _duyuru.alt != "": _yazi(Vector2(720, 460), _duyuru.alt, 30, Color(KEMIK, a), true)

func _harita() -> void:
	var z := dunya.z
	var o := 1.7
	var bas := Vector2(1410 - z.g * o, 26)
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
		var renk: Color = {boss = Color("a32c33"), ocak = Color("d9801e"), me = Color("3452b4")}.get(a.tur, Color("8f7d6c"))
		cizim.draw_rect(Rect2(bas + Vector2(a.alan.position) * o, Vector2(a.alan.size) * o), renk if gor else Color("3a3238"))
	# çıkış (yukarı, açık) ve iniş (aşağı, turuncu); boss devrilince büyür ve yanıp söner
	var vurgu := dunya.boss_devrildi
	var r := (7.0 + 1.5 * sin(Time.get_ticks_msec() * 0.006)) if vurgu else 6.0
	for n in get_tree().get_nodes_in_group("etkilesim"):
		if n.tur in ["cikis", "merdiven"]: _ok(bas + n.position / 16.0 * o, r, n.tur == "cikis")
	if vurgu:
		var y := bas.y + z.y * o + 34
		_ok(Vector2(1180, y - 8), 9, true)
		_yazi(Vector2(1198, y), "Eşiğe dön", 24, CIKIS)
		_ok(Vector2(1310, y - 8), 9, false)
		_yazi(Vector2(1328, y), "Bitir" if Oyun.son_kat() else "Aşağı in", 24, INIS)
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
	get_tree().paused = true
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
	panel_ac("NASIL OYNANIR", "WASD / sol çubuk: yürü        Fare / sağ çubuk: nişan\nSol tık, J / X: hafif saldırı (kombo)        Sağ tık, K / RB: silahın ağır saldırısı\nBoşluk / B: yuvarlan (o an hasar almazsın)        Q / LB: testiden iç\nF / Y: etkin tılsım        X / R3: silah değiştir        Tab / Back: çanta\nE / A: etkileş        Esc / Start: duraklat        F11: tam ekran\n\nHer eylem yeşil çubuğu harcar. Kırmızı uyarıyı gör, yuvarlan, sonra vur.\nÖlünce ruhların o katta kalır. Oraya tekrar inersen geri alırsın;\nulaşamadan ölürsen kaybolurlar. Eşyaların hep sende kalır.\nRuhlarınla sağ dönmek için girişteki ya da bossun yanındaki ışıklı merdivene git.\n\nEşikte: Ağaç ruhla geliştirir, Semyaza silah döver ve tılsım birleştirir.", [{ad = "Tamam", sec = geri}], false, false)

func duraklat_paneli() -> void:
	var s: Array = [{ad = "Devam et", sec = func(): pass}, {ad = "Çanta", sec = func(): ekran_ac(Envanter.new())}, {ad = "Kitap", sec = func(): ekran_ac(Kitap.new().kur(duraklat_paneli))},
		{ad = "Ayarlar", sec = func(): ekran_ac(Ayarlar.new().kur(duraklat_paneli))}, {ad = "Nasıl oynanır", sec = func(): yardim(duraklat_paneli)}]
	if Oyun.iniste: s.append({ad = "Vazgeç", alt = "Ruhların bu katta kalır. Onlarla dönmek için haritadaki yukarı oka git", sec = func(): ana.vazgec()})
	s.append({ad = "Kaydet ve ana menü", alt = "İniş yarıda kalır, ruhların bu katta seni bekler" if Oyun.iniste else "", sec = func(): ana.menuye_don()})
	panel_ac("DURAKLATILDI", "", s)

## Eşikteki kapı: yarım kalan iniş varsa sorar, yoksa doğrudan iner.
func kapi_paneli() -> void:
	if Oyun.devam.is_empty():
		ana.inise_basla()
		return
	var k: int = Oyun.devam.kat
	panel_ac("KAPI", "Aşağıda yarım bıraktığın bir yol var.", [
		{ad = "Devam et", alt = "%d. kat: %s, %d ilk ilkenle" % [k + 1, Oyun.kat_bilgi(k).ad, Oyun.devam.ilkeler.size()], sec = func(): ana.inise_basla(true)},
		{ad = "Baştan in", alt = "1. kattan başlar, yarım kalan iniş silinir" + (", bosslar yeniden karışır" if Oyun.dongu else ""), sec = func(): ana.inise_basla()},
		{ad = "Vazgeç", sec = func(): pass}])

func cikis_paneli() -> void:
	var alt := "Ruhların ve eşyaların seninle gelir."
	alt += "\nSonra %d. kattan, ilk ilkelerinle devam edebilirsin." % (Oyun.kat + 2) if dunya.boss_devrildi and not Oyun.son_kat() else "\nBu iniş biter: ilk ilkelerin dağılır, bir dahaki sefere 1. kattan inersin."
	panel_ac("EŞİĞE DÖN", alt, [{ad = "Dön", sec = func(): ana.esige_don()}, {ad = "Kal", sec = func(): pass}])

func ilke_paneli(sonra: Callable) -> void:
	Ses.cal("me")
	var s: Array = []
	for m: String in Oyun.ilke_onerileri():
		s.append({ad = Oyun.ILKELER[m].ad, alt = Oyun.ILKELER[m].aciklama, sec = func():
			Oyun.ilke_sec(m)
			sonra.call()})
	panel_ac("İLK İLKE", "Düşünen, düşündüğüne dönüşür. Bu iniş boyunca seninle.", s, true, false)

## Yabancı: insan kılığında gezen koruyucu. Sözleri ilerledikçe değişir; ilk konuşmada bir tılsım verir.
func yabanci() -> void:
	var y: Array = Oyun.yenilen
	var soz: String
	if "lucifer" in y: soz = "Kardeşimi gördün. Gülüyor muydu hâlâ?\nKılıcımı bir kez geri çekmiştim. Bir daha inersen onu orada bulabilirsin."
	elif "baal" in y: soz = "O gece bir çocuk kaçmıştı, biliyor musun? Yağmur yağıyordu.\nAltında gölgenin kendisi var artık. Sana hayvan diyecek. Aldırma."
	elif "nephilim" in y: soz = "Semyaza'ya söyleme. Zaten biliyor.\nBir sonraki kapının ardında ocak yanıyor. Çocukların sesini duyarsan yürümeye devam et."
	elif "azazel" in y: soz = "Azazel sayılarla konuşurdu, bilir misin? Sayılar ona cevap verdi.\nAşağıdan duman kokusu geliyor. Orada kimse yemek pişirmiyor."
	elif "kule" in y: soz = "O kuleyi ilk gördüğümde insan kılığındaydım. Sayabildiğim kadar saydım.\nBüyü, varlığı bozar. Bir sonraki kapıda gözüne inanma."
	elif "canavar" in y: soz = "Bir okçu vardı, o ormanda. Onu kurtaran ışığı sevdi. Her şey öyle başladı.\nOnların oğlu aşağıda."
	elif "kayin" in y: soz = "Onları küçükken ben beklemiştim, gizlice. İkisini de.\nOrmana girerken arkana bak."
	elif "fisilti" in y: soz = "Sana da sordu mu? \"Bu bahçe kimin?\" Güzel sorudur. Cevabı güzel değildir.\nTarlada biri taş taşıyor. Bıraktıramadım."
	elif Oyun.olum > 0: soz = ["Yine geldin. İnsanın en sevdiğim yanı bu.", "Düşmek kötü bir şey değil. Orada kalmak kötü.", "Bir çocuk ağaca tırmanır, düşer, yine tırmanırdı. Onu izlemeyi özledim."].pick_random()
	else: soz = "Korkma!\nBurası Eşik. Aşağıda yokluk var, yukarıda gök. İkisi de seni henüz istemiyor.\nAğacı besle, zincirli olana silahını göster, sonra in."
	var hediye: bool = Oyun.etkin == null and not Oyun.canta.any(func(e): return Esya.etkin_mi(e)) and not Oyun.canta_dolu()
	var s: Array = []
	if hediye: s.append({ad = "Uzattığını al", alt = "Etkin tılsım: Raphael'in Nefesi", sec = func():
		Oyun.etkin = Esya.tilsim("a_sifa")
		Oyun.hesapla()
		Oyun.kaydet()
		Ses.cal("me")
		bildir("Raphael'in Nefesi kuşanıldı   [F] kullan", Esya.renk(Oyun.etkin))})
	s.append({ad = "Ayrıl", sec = func(): pass})
	panel_ac("YABANCI", soz, s)

func zafer_paneli() -> void:
	panel_ac("GÖLGE DAĞILDI", "Janlonala'nın tahtı boş. Topraktan olan, yıldızlara bir adım yaklaştı.\nAma yokluk boşluğu sevmez. Aşağısı yeniden doluyor.\n\nÖlüm: %d     Süre: %d dk" % [Oyun.olum, int(Oyun.sure) / 60], [
		{ad = "Yeni Oyun+%d" % Oyun.dongu, alt = "Eşyan, ağacın ve ruhların kalır. Düşmanlar güçlenir, bosslar her inişte rastgele sırayla gelir.", sec = func(): ana.inise_basla()},
		{ad = "Önce eşikte hazırlan", alt = "Kapıdan indiğinde Yeni Oyun+%d başlar" % Oyun.dongu, sec = func(): pass}], false, false)
