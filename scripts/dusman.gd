class_name Dusman
extends Canli
## Sıradan düşmanlar. Davranış farkı TUR tablosundan gelir.
## Döngü: UYKU -> TAKIP -> HAZIR (belirgin uyarı) -> SALDIRI -> TOPARLAN

enum D { UYKU, TAKIP, HAZIR, SALDIRI, TOPARLAN, SERSEM }

const TUR := {
	asker = {can = 44, hiz = 50, hasar = 15, menzil = 25, aci = 110, hazir = 0.48, topar = 0.75, denge = 26, ruh = 18, silah = 3, r = 6, stil = "savur"},
	okcu = {can = 30, hiz = 46, hasar = 12, menzil = 125, hazir = 0.6, topar = 1.1, denge = 14, ruh = 20, silah = 4, r = 6, stil = "ok"},
	etimmu = {can = 32, hiz = 58, hasar = 14, menzil = 62, hazir = 0.42, topar = 0.9, denge = 16, ruh = 22, silah = -1, r = 6, stil = "atil", atil = 260, isik = "62bfae"},
	akrep = {can = 24, hiz = 76, hasar = 9, menzil = 34, hazir = 0.32, topar = 0.7, denge = 12, ruh = 14, silah = -1, r = 6, stil = "atil", atil = 190, zehir = 3.0},
	galla = {can = 120, hiz = 34, hasar = 28, menzil = 32, hazir = 0.8, topar = 1.1, denge = 65, ruh = 60, silah = 6, r = 10, stil = "ez"},
	# bahçe
	yilan = {can = 26, hiz = 70, hasar = 9, menzil = 40, hazir = 0.38, topar = 0.75, denge = 12, ruh = 14, silah = -1, r = 5, stil = "atil", atil = 230, zehir = 2.5, isik = "90c860"},
	sarmasik = {can = 40, hiz = 0, hasar = 10, menzil = 130, hazir = 0.7, topar = 1.5, denge = 30, ruh = 18, silah = -1, r = 7, stil = "buyu", mermi = "yilan"},
	# tarla
	korkuluk = {can = 50, hiz = 38, hasar = 17, menzil = 34, aci = 150, hazir = 0.6, topar = 0.9, denge = 30, ruh = 22, silah = 11, r = 6, stil = "savur"},
	karga = {can = 18, hiz = 92, hasar = 8, menzil = 72, hazir = 0.34, topar = 0.95, denge = 8, ruh = 12, silah = -1, r = 6, stil = "atil", atil = 310, isik = "c0a880"},
	# orman
	kurt = {can = 34, hiz = 86, hasar = 12, menzil = 46, hazir = 0.36, topar = 0.85, denge = 16, ruh = 20, silah = -1, r = 7, stil = "atil", atil = 240, cift = true, isik = "a0b890"},
	mantar = {can = 28, hiz = 52, hasar = 24, menzil = 24, hazir = 0.75, topar = 0.5, denge = 99, ruh = 18, silah = -1, r = 6, stil = "patlak"},
	# kan kuleleri, kan deresi
	melez = {can = 66, hiz = 60, hasar = 15, menzil = 28, aci = 110, hazir = 0.42, topar = 0.7, denge = 32, ruh = 34, silah = 9, r = 6, stil = "savur", emer = 2.0},
	ceset = {can = 46, hiz = 28, hasar = 15, menzil = 34, hazir = 0.6, topar = 1.1, denge = 30, ruh = 20, silah = -1, r = 6, stil = "atil", atil = 180, olunce = "halka"},
	# bozan söz
	cirak = {can = 36, hiz = 44, hasar = 12, menzil = 140, hazir = 0.6, topar = 1.2, denge = 14, ruh = 30, silah = -1, r = 6, stil = "gudum", isik = "62d0c0"},
	golge = {can = 40, hiz = 72, hasar = 14, menzil = 66, hazir = 0.38, topar = 0.9, denge = 16, ruh = 28, silah = -1, r = 6, stil = "atil", atil = 290, arkana = true, isik = "9a7ae0"},
	# ocak
	kurbanci = {can = 52, hiz = 68, hasar = 12, menzil = 23, aci = 100, hazir = 0.3, topar = 0.42, denge = 22, ruh = 30, silah = 8, r = 6, stil = "savur"},
	kor = {can = 40, hiz = 36, hasar = 12, menzil = 125, hazir = 0.6, topar = 1.4, denge = 26, ruh = 28, silah = -1, r = 7, stil = "alev", isik = "ff8a30"},
	# janlonala
	dusmus = {can = 78, hiz = 52, hasar = 14, menzil = 95, hazir = 0.65, topar = 1.1, denge = 40, ruh = 46, silah = -1, r = 7, stil = "halka", isik = "d0a060"},
	rahip = {can = 38, hiz = 40, hasar = 12, menzil = 135, hazir = 0.7, topar = 1.3, denge = 16, ruh = 32, silah = 5, r = 6, stil = "buyu"},
}

@onready var govde: Sprite2D = $Govde
@onready var el: Node2D = $El
@onready var silah_s: Sprite2D = $El/Silah

var tur := "asker"
var elit := false
var v: Dictionary
var durum := D.UYKU
var t := 0.0
var bakis := Vector2.RIGHT
var denge := 0.0
var hasar := 10.0
var donuk := 0.0
var yanma := 0.0
var _yanma_t := 0.0
var vurdu := false
var _ikinci := false
var _bar_t := 0.0
var _daire := randf_range(-1, 1)     # sağa/sola dolanma eğilimi
var _bekle := 0.0

func kur(d: Dunya, ne: String, el_it: bool) -> void:
	dunya = d
	tur = ne
	elit = el_it

func _ready() -> void:
	add_to_group("dusman")
	v = TUR[tur]
	if Kit.mobil:                       # dokunmatikte tepki payı
		v = v.duplicate()
		v.hazir *= 1.2
	if "av" in Oyun.lanetler:
		v = v.duplicate()
		v.hazir /= 1.2
		v.hiz *= 1.2
	var zor := (1.0 + 0.4 * Oyun.derinlik()) * (1.0 + 0.5 * Oyun.seviye())
	can_en = v.can * zor * (2.2 if elit else 1.0)
	can = can_en
	hasar = v.hasar * (1.0 + 0.2 * Oyun.derinlik() + 0.3 * Oyun.seviye()) * (1.2 if elit else 1.0)
	yaricap = v.r
	govde.texture = load("res://assets/sprites/%s.png" % tur)
	govde.offset.y = -govde.texture.get_height() / 2.0 + 2
	_malzeme_kur(govde)
	silah_s.visible = v.silah >= 0
	if v.silah >= 0: silah_s.frame = v.silah
	if v.has("isik"): dunya.isik_ekle(self, Vector2(0, -8), Color(v.isik), 0.55, 0.32)      # koyu türler karanlıkta seçilsin
	if elit:
		scale = Vector2(1.25, 1.25)
		govde.self_modulate = Color(1.25, 0.85, 0.75)
	bakis = Vector2.from_angle(randf() * TAU)

func merkez() -> Vector2: return global_position + Vector2(0, -yaricap)

func uyandir() -> void:
	if durum == D.UYKU:
		_gec(D.TAKIP)
		_bekle = randf_range(0.1, 0.5)

func _gec(d: D) -> void:
	durum = d
	t = 0.0
	vurdu = false

func _physics_process(delta: float) -> void:
	if oldu: return
	t += delta
	_bar_t -= delta
	_bekle -= delta
	if yanma > 0:
		yanma -= delta
		_yanma_t -= delta
		if _yanma_t <= 0:
			_yanma_t = 0.5
			dunya.parca(merkez(), Color("f7a52b"), 4, -40)
			vurul(3.0 * Oyun.hasar_carpani(), Vector2.ZERO, 0, false, true)
			if oldu: return
	var o := dunya.oyuncu
	if donuk > 0:                       # "Korkma!" tılsımı
		donuk -= delta
		t = 0
		yuru(Vector2.ZERO, delta)
		_gorunum()
		return
	var h := dunya.hedef()                  # oyuncu ya da taş bebek
	var fark := h - merkez()
	var uzak := fark.length()
	var gorur := uzak < 170 and dunya.gorus(merkez(), h)
	match durum:
		D.UYKU:
			yuru(Vector2.ZERO, delta)
			if gorur and uzak < 125 and not o.oldu:
				uyandir()
				for d in get_tree().get_nodes_in_group("dusman"):       # yakındakileri de uyandır
					if d is Dusman and d.global_position.distance_to(global_position) < 70: d.uyandir()
		D.TAKIP: _takip(fark, uzak, gorur, delta)
		D.HAZIR:
			yuru(Vector2.ZERO, delta)
			if t < v.hazir * 0.7: bakis = bakis.slerp(fark.normalized(), 0.15).normalized()
			if t >= v.hazir:
				_gec(D.SALDIRI)
				_vurus()
		D.SALDIRI: _saldiri(delta)
		D.TOPARLAN:
			yuru(Vector2.ZERO, delta)
			if t >= v.topar: _gec(D.TAKIP)
		D.SERSEM:
			yuru(Vector2.ZERO, delta)
			if t >= 1.5:
				denge = 0
				_gec(D.TAKIP)
	_gorunum()
	queue_redraw()

func _takip(fark: Vector2, uzak: float, gorur: bool, delta: float) -> void:
	denge = maxf(0, denge - 6 * delta)
	if dunya.oyuncu.oldu:
		yuru(Vector2.ZERO, delta)
		return
	if gorur: bakis = fark.normalized()
	var yon := Vector2.ZERO
	var uzaktan: bool = v.stil in ["ok", "buyu", "gudum", "alev", "halka"]
	if gorur:
		if uzaktan and uzak < 65: yon = -fark.normalized() + fark.orthogonal().normalized() * _daire
		elif uzak > v.menzil * 0.8: yon = fark.normalized() if uzak < 60 else dunya.akis_yon(global_position)
		elif _bekle > 0: yon = fark.orthogonal().normalized() * signf(_daire) * 0.5
	else:
		yon = dunya.akis_yon(global_position)
		if yon != Vector2.ZERO: bakis = yon
	for d in get_tree().get_nodes_in_group("dusman"):                      # birbirinin içine girme
		var f: Vector2 = global_position - d.global_position
		if d != self and f.length() < 16 and f.length() > 0.1: yon += f.normalized() * 0.7
	yuru(yon.limit_length(1.0) * v.hiz, delta)
	if gorur and uzak < v.menzil and _bekle <= 0:
		if v.stil == "savur" or v.stil == "ez" or dunya.saldiran_sayisi() < 3:
			Ses.cal("uyari", -16)
			_ikinci = false
			if v.has("arkana") and randf() < 0.5:                         # gölge: yanında belirip oradan atılır
				_isinlan(dunya.oyuncu.position, 36, 50)
				bakis = (dunya.hedef() - merkez()).normalized()
			_gec(D.HAZIR)

## Oyuncunun çevresinde, yürünür bir noktada belir.
func _isinlan(p: Vector2, az: float, cok: float) -> void:
	for _i in 14:
		var y := p + Vector2.from_angle(randf() * TAU) * randf_range(az, cok)
		if not dunya.duvar_mi(y) and dunya.gorus(p + Vector2(0, -6), y + Vector2(0, -6)):
			dunya.parca(merkez(), Color("6f55c8"), 14, -20)
			position = y
			dunya.parca(merkez(), Color("6f55c8"), 14, -20)
			return

func _vurus() -> void:
	match v.stil:
		"savur":
			itilme = bakis * 110
			Ses.cal("savur", -10)
			dunya.kesik(self, bakis.angle(), v.menzil, v.aci, 1.0, Color("ff8a70"))
		"ez":
			Ses.cal("sarsinti", -8)
			dunya.sars(4)
			var p := merkez() + bakis * 20
			dunya.halka(p, 26, Color("f7a52b"))
			if dunya.oyuncu.merkez().distance_to(p) < 30: _isabet(200)
		"atil":
			itilme = bakis * v.atil
			Ses.cal("savur", -10)
		"ok":
			Ses.cal("ok", -8)
			dunya.mermi(merkez() + bakis * 8, bakis * 165, hasar, "ok", false)
		"buyu":
			Ses.cal("buyu", -8)
			for i in 3: dunya.mermi(merkez() + bakis * 8, bakis.rotated((i - 1) * 0.3) * 105, hasar, v.get("mermi", "buyu"), false)
		"gudum":                                                         # peşinden dönen büyü; yakına girilirse kaybolur
			Ses.cal("buyu", -8)
			var m := dunya.mermi(merkez() + bakis * 8, bakis * 100, hasar, "buyu", false)
			m.gudum = 1.4
			m.omur = 2.6
			if dunya.oyuncu.merkez().distance_to(merkez()) < 60: _isinlan(dunya.oyuncu.position, 80, 110)
		"alev": dunya.tehlike(dunya.hedef(), 18, 0.8, hasar, null, 0.0, true)
		"halka":
			Ses.cal("buyu", -8)
			for i in 8: dunya.mermi(merkez(), Vector2.from_angle(bakis.angle() + TAU * i / 8) * 95, hasar, "alev", false)
		"patlak":
			dunya.tehlike(merkez(), 32, 0.12, hasar)
			_ol()

func _saldiri(delta: float) -> void:
	yuru(Vector2.ZERO, delta)
	var f := dunya.oyuncu.merkez() - merkez()
	if not vurdu:
		if v.stil == "savur" and t < 0.12 and f.length() < v.menzil + 5 and absf(rad_to_deg(bakis.angle_to(f))) < v.aci * 0.5 + 12: _isabet(140)
		if v.stil == "atil" and t < 0.35 and f.length() < yaricap + 8: _isabet(150)
	if v.has("cift") and not _ikinci and t > 0.36:                          # kurt iki kez atılır
		_ikinci = true
		_gec(D.SALDIRI)
		bakis = f.normalized()
		_vurus()
		return
	if t > (0.38 if v.stil == "atil" else 0.18): _gec(D.TOPARLAN)

func _isabet(itme: float) -> void:
	vurdu = true
	if v.has("emer"): can = minf(can_en, can + hasar * v.emer)
	if dunya.oyuncu.hasar_al(hasar, merkez(), itme) and v.has("zehir"): dunya.oyuncu.zehir = v.zehir

func vurul(n: float, itme: Vector2, denge_h: float, kritik := false, sessiz := false) -> void:
	if oldu: return
	uyandir()
	var infaz := durum == D.SERSEM and not sessiz
	if infaz:                                                             # denge kırıkken kritik vuruş
		n *= 2.0 + Oyun.stat("infaz")
		kritik = true
		denge = 0
		_gec(D.TOPARLAN)
	can -= n
	_bar_t = 3.0
	dunya.sayi(merkez(), str(int(ceil(n))), Color("ffd84a") if kritik else Color("f0e4c3"))
	if not sessiz:
		itilme = itme * (0.45 if yaricap > 8 or elit else 1.0)
		parla()
		Ses.cal("kritik" if kritik else "isabet", -5)
		dunya.parca(merkez(), Color("c9b795") if tur in ["asker", "okcu", "rahip"] else Color("a32c33"), 8, 0)
		denge += denge_h
		if denge >= v.denge * (1.6 if elit else 1.0) and not infaz and durum != D.SERSEM:
			_gec(D.SERSEM)
			dunya.sayi(merkez() + Vector2(0, -12), Dil.c("GUARD BROKEN"), Color("ffd84a"))
		elif durum == D.HAZIR and yaricap < 8 and not elit and t < v.hazir * 0.5: _gec(D.TAKIP)
	if can <= 0: _ol()

func _ol() -> void:
	oldu = true
	remove_from_group("dusman")
	Ses.cal("dusman_ol", -8)
	var r := int(v.ruh * Oyun.RUH_ORANI * Oyun.KALABALIK * (1 + 0.5 * Oyun.derinlik()) * (3 if elit else 1))
	dunya.ruh_uc(merkez(), r)
	Oyun.can = minf(Oyun.can_max(), Oyun.can + Oyun.stat("calma"))
	if Oyun.var_mi("dolum") and randf() < 0.07 and Oyun.testi < Oyun.testi_max():
		Oyun.testi += 1
		dunya.sayi(merkez(), Dil.c("+1 FLASK"), Color("f7a52b"))
	if Oyun.var_mi("patla"): dunya.patlat.call_deferred(merkez(), 34, 14 * Oyun.hasar_carpani())
	if "patla" in Oyun.lanetler: dunya.tehlike.call_deferred(merkez(), 26, 0.75, hasar * 0.8)
	if v.get("olunce", "") == "halka":
		for i in 6: dunya.mermi(merkez(), Vector2.from_angle(TAU * i / 6) * 70, hasar * 0.7, "kan", false)
	dunya.ganimet_dusur(self)
	el.visible = false
	queue_redraw()
	eri(0.45, queue_free)

func _gorunum() -> void:
	govde.flip_h = bakis.x < 0
	var ms := Time.get_ticks_msec()
	govde.frame = 4 + int(ms / 90.0) % 6 if velocity.length() > 12 and durum == D.TAKIP else int(ms / 230.0) % 4
	govde.position = Vector2(randf_range(-1, 1), 0) if durum == D.HAZIR and t > v.hazir * 0.5 else Vector2.ZERO
	govde.modulate = Color(0.6, 0.6, 0.85) if durum == D.SERSEM or donuk > 0 else (Color(1.5, 1.15, 1.0) if durum == D.HAZIR else Color.WHITE)
	var a := bakis.angle()
	if v.stil in ["savur", "ez"]:
		if durum == D.HAZIR: a -= 1.9 * minf(1, t / (v.hazir * 0.5))
		elif durum == D.SALDIRI: a += lerpf(-1.9, 1.0, minf(1, t / 0.1))
		elif durum == D.TOPARLAN: a += lerpf(1.0, 0.4, minf(1, t / 0.5))
		else: a += 0.4 * signf(bakis.x + 0.01)
	el.rotation = a
	el.position = Vector2(0, -8 if yaricap < 8 else -12) + Vector2.from_angle(a) * (5 if yaricap < 8 else 11)
	el.scale.y = -1.0 if absf(wrapf(a, -PI, PI)) > PI / 2 else 1.0

func _draw() -> void:
	if oldu: return
	if durum == D.HAZIR:                                                   # yerde saldırı uyarısı
		var k: float = t / v.hazir
		var m := Vector2(0, -yaricap)
		if v.stil == "savur": draw_colored_polygon(Dunya.yay(m, bakis.angle(), v.menzil * (0.4 + 0.6 * k), v.aci), Color(1, 0.25, 0.15, 0.22))
		elif v.stil == "ez":
			draw_circle(m + bakis * 20, 27, Color(1, 0.25, 0.15, 0.15))
			draw_circle(m + bakis * 20, 27 * k, Color(1, 0.25, 0.15, 0.22))
		elif v.stil == "patlak": draw_circle(m, 32 * k, Color(1, 0.25, 0.15, 0.25))
		else: draw_line(m, m + bakis * minf(v.menzil, 60) * k, Color(1, 0.35, 0.2, 0.4), 1.0)
	if _bar_t > 0 or elit:
		var u := -26.0 if yaricap < 8 else -36.0
		draw_rect(Rect2(-9, u, 18, 3), Color("120c14"))
		draw_rect(Rect2(-8, u + 1, 16 * maxf(0, can / can_en), 1), Color("ffb03a") if elit else Color("d1503f"))
