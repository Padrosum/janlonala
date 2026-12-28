class_name Oyuncu
extends Canli
## Dayanıklılık temelli souls dövüşü: silaha özgü kombo ve ağır saldırı, yuvarlanma, testi, etkin tılsım.

enum D { NORMAL, SALDIRI, YUVARLAN, IC, SERSEM, OLU }

const HIZ := 88.0
const UZAKTAN := ["ok", "ucok", "buyu", "kure", "balta"]
const YUVARLAN_SURE := 0.36
const YUVARLAN_HIZ := 205.0
const MERMI_HIZ := {ok = 330.0, ucok = 330.0, buyu = 230.0, kure = 165.0, balta = 270.0}

@onready var govde: Sprite2D = $Govde
@onready var el: Node2D = $El
@onready var silah_s: Sprite2D = $El/Silah

var durum := D.NORMAL
var t := 0.0                    # durumda geçen süre
var dayan := 90.0
var dayan_bekle := 0.0
var bakis := Vector2.RIGHT
var fareyle := not Kit.mobil
var yenilmez := 0.0
var tampon := ""                # erken basılan tuşu kısa süre hatırla
var tampon_t := 0.0
var agir := false
var adim: Array = ["savur", 1.0, 1.0]   # o anki kombo adımı: [biçim, hasar, hız]
var kombo := 0
var kombo_t := 0.0
var pusu_t := 0.0                # yuvarlanma sonrası kesin kritik penceresi
var buyu_t := 0.0                # etkin tılsım beklemesi
var buyu_top := 1.0
var vurdu := false
var yon_isareti := 1.0           # savuruş yönü her vuruşta değişir
var yuvarlan_yon := Vector2.RIGHT
var kaydirma := Vector2.ZERO     # dokunmatik: parmak kaydırılan yöne yuvarlan
var yuvarlanan := []             # Gölge Adımı ile vurulanlar
var zehir := 0.0
var yavas := 0.0               # >0: ağda, yürüyüş yavaş (yuvarlanma değil)
var kalkan_t := 0.0
var tekerlek_t := 0.0            # bir kaydırma birden çok çentik gönderir; silah bir kez değişsin
var ucan: Mermi                  # fırlatılan balta; dönene dek el boş
var kilit := false               # sinematik / panel
var bot := Callable()            # test botu girdi üretir

func _ready() -> void:
	add_to_group("oyuncu")
	_malzeme_kur(govde)
	gorunus_guncelle()
	Oyun.esya_degisti.connect(silah_guncelle)
	dayan = Oyun.dayan_max()
	silah_guncelle()

func silah() -> Dictionary: return Esya.SILAH[Oyun.silah().ad]
func gorunus_guncelle() -> void: govde.texture = Gorunus.doku(Oyun.gorunus)
func silah_guncelle() -> void:
	if silah_s.frame != silah().kare and is_inside_tree():          # yeni silah elde belirir
		silah_s.scale = Vector2(0.2, 1.6)
		silah_s.create_tween().tween_property(silah_s, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	silah_s.frame = silah().kare
	dayan = minf(dayan, Oyun.dayan_max())
func menzil() -> float: return silah().menzil * (1.0 + Oyun.stat("menzil"))
func hiz() -> float: return HIZ * (1.0 + Oyun.stat("hiz")) * (dunya.arena.yuruyus() if dunya.arena else 1.0) * (0.5 if yavas > 0 else 1.0)

func _unhandled_input(o: InputEvent) -> void:
	if not Kit.mobil and not kilit and o is InputEventMouseButton and o.pressed and o.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		if tekerlek_t <= 0 and (tampon == "" or tampon_t <= 0):          # beklenen yuvarlanmayı ezmesin
			tampon = "degistir"
			tampon_t = 0.5                                        # saldırı sürüyorsa bitince değişir
		tekerlek_t = 0.2
	if Kit.mobil: fareyle = false
	elif o is InputEventMouseMotion or o is InputEventMouseButton: fareyle = true
	elif o is InputEventJoypadButton or (o is InputEventJoypadMotion and absf(o.axis_value) > 0.4): fareyle = false
	elif o is InputEventKey and o.physical_keycode in [KEY_J, KEY_K]: fareyle = false

func _girdi() -> Dictionary:
	if bot.is_valid(): return bot.call(self)
	if Oyun.duello and dunya.arayuz.panel: return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}      # düelloda panel oyunu durdurmaz
	var g := {yon = Input.get_vector("sol", "sag", "yukari", "asagi"), nisan = Vector2.ZERO, eylem = ""}
	for e in ["yuvarlan", "hafif", "agir", "ic", "etkiles", "tilsim", "degistir"]:
		if Input.is_action_just_pressed(e): g.eylem = e
	var dk: Dokunma = dunya.arayuz.dokunma
	if Kit.mobil and not dk.kumanda:
		if dk.yon != Vector2.ZERO: g.yon = dk.yon
		var e := dk.al()
		if e != "":
			g.eylem = e
			kaydirma = dk.kaydir if e == "yuvarlan" else Vector2.ZERO
		var h := dunya.nisan_hedefi(merkez(), g.yon, 115.0, dk.hedef)
		dk.hedef = h
		if dk.nisan != Vector2.ZERO: g.nisan = dk.nisan * 100.0
		else: g.nisan = h.merkez() - merkez() if h else g.yon * 100.0          # piksel ölçeğinde: bakış eşiğini geçsin
	elif fareyle:
		g.nisan = dunya.fare_konumu() - merkez()
	else:
		var s := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if s.length() > 0.4: g.nisan = s
		else:                    # nişan yardımı: yakındaki düşman, yoksa yürüyüş yönü
			var h: Canli = dunya.en_yakin_dusman(merkez(), 75.0)
			g.nisan = h.merkez() - merkez() if h else g.yon * 100.0          # piksel ölçeğinde: bakış eşiğini geçsin
	return g

func _physics_process(delta: float) -> void:
	if durum == D.OLU: return
	t += delta
	yenilmez = maxf(0, yenilmez - delta)
	kalkan_t = maxf(0, kalkan_t - delta)
	tampon_t -= delta
	kombo_t -= delta
	tekerlek_t -= delta
	pusu_t -= delta
	yavas -= delta
	buyu_t = maxf(0, buyu_t - delta)
	dayan_bekle -= delta
	if dayan_bekle <= 0 and durum != D.SALDIRI:
		dayan = minf(Oyun.dayan_max(), dayan + 42.0 * (1.0 + Oyun.stat("yenile")) * (dunya.kural.dayan_hizi() if dunya.kural else 1.0) * delta)
	if zehir > 0:
		zehir -= delta
		Oyun.can = maxf(1.0, Oyun.can - 3.0 * delta)
	var g := {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""} if kilit else _girdi()
	if g.eylem != "":
		tampon = g.eylem
		tampon_t = 0.32 if Kit.mobil else 0.22          # dokunmatikte tuş hissi yok, erken basmaya pay
	if durum == D.NORMAL and g.nisan.length() > 2: bakis = g.nisan.normalized()
	match durum:
		D.NORMAL: _normal(g, delta)
		D.SALDIRI: _saldiri(g, delta)
		D.YUVARLAN: _yuvarlan(delta)
		D.IC:
			yuru(g.yon * hiz() * 0.35, delta)
			if t >= 0.75: _gec(D.NORMAL)
			elif t >= 0.45 and not vurdu:
				vurdu = true
				dev.vur(0.2)
				var iyi := Oyun.can_max() * 0.45 * (1.0 + Oyun.stat("testi_g")) * (0.5 if "testi" in Oyun.lanetler else 1.0)
				Oyun.can = minf(Oyun.can_max(), Oyun.can + iyi)
				zehir = 0
				dunya.parca(merkez(), Color("fff0a0"), 14, -30)
				dunya.sayi(merkez(), "+%d" % iyi, Color("9fe07a"))
		D.SERSEM:
			yuru(Vector2.ZERO, delta)
			if t > 0.28: _gec(D.NORMAL)
	_gorunum(g.yon, delta)

func _gec(d: D) -> void:
	durum = d
	t = 0.0
	vurdu = false

func _tuket(ne: String) -> bool:
	if tampon == ne and tampon_t > 0:
		tampon = ""
		return true
	return false

func _harca(n: float) -> void:
	dayan = maxf(-15.0, dayan - n)
	dayan_bekle = 0.5

func _normal(g: Dictionary, delta: float) -> void:
	yuru(g.yon * hiz(), delta)
	if _eylem_baslat(g): return
	if Oyun.duello: if tampon in ["etkiles", "degistir", "tilsim"]: tampon = ""
	if _tuket("etkiles"): dunya.etkiles()
	if _tuket("degistir"):
		if Oyun.silah_degistir():
			Ses.cal("savur", -14)
			dunya.sayi(merkez(), Esya.ad(Oyun.silah()), Esya.renk(Oyun.silah()))
		else: Ses.cal("red", -12)
	if _tuket("tilsim"): _tilsim_kullan(g)
	if _tuket("ic"):
		if Oyun.testi > 0:
			Oyun.testi -= 1
			dunya.boss_testi += 1
			Ses.cal("ic")
			_gec(D.IC)
		else: Ses.cal("red")

func _eylem_baslat(g: Dictionary) -> bool:
	if tampon in ["yuvarlan", "hafif", "agir"] and tampon_t > 0 and dayan <= 0:
		tampon = ""
		dunya.arayuz.dayan_uyar()
		return false
	if _tuket("yuvarlan"):
		yuvarlan_yon = (kaydirma if kaydirma != Vector2.ZERO else (g.yon if g.yon.length() > 0.2 else -bakis)).normalized()
		kaydirma = Vector2.ZERO
		_harca(22.0 * maxf(0.3, 1.0 - Oyun.stat("yuvarlan")))
		yenilmez = YUVARLAN_SURE * 0.78
		yuvarlanan.clear()
		Ses.cal("yuvarlan")
		dunya.parca(global_position, Color("8f7d6c"), 5, 0)
		dev.zipla(YUVARLAN_SURE * 0.9, 4)
		_gec(D.YUVARLAN)
		return true
	for e in ["hafif", "agir"]:
		if is_instance_valid(ucan): break
		if _tuket(e):
			if g.nisan.length() > 2: bakis = g.nisan.normalized()
			agir = e == "agir"
			var s := silah()
			if agir: adim = [s.agir[0], s.agir[1], 1.0]
			else:
				kombo = (kombo + 1) % s.kombo.size() if kombo_t > 0 else 0
				adim = s.kombo[kombo]
			_harca(s.dayan * (1.8 if agir else 1.0))
			yon_isareti = -yon_isareti
			_gec(D.SALDIRI)
			if dunya.duello: dunya.duello.saldirdim(self)
			return true
	return false

func _saldiri(g: Dictionary, delta: float) -> void:
	var s := silah()
	var hazir := _hazir()
	var son: float = hazir + s.aktif + s.toparla * (1.4 if agir else 1.0)
	var ileri := bakis * (150.0 if agir else 95.0) if t > hazir and t < hazir + 0.09 else Vector2.ZERO
	if adim[0] == "atil" and t > hazir and t < hazir + 0.17:
		ileri = bakis * 390.0
		yenilmez = maxf(yenilmez, 0.06)
	yuru(g.yon * hiz() * 0.28 + ileri, delta)
	if t >= hazir and not vurdu:
		vurdu = true
		_vur(s)
	if t >= hazir + s.aktif and _eylem_baslat(g): return    # toparlanmayı zincirle / yuvarlanarak kes
	if t >= son: _gec(D.NORMAL)

func _hazir() -> float: return silah().hazir * (2.4 if agir else 1.0) * adim[2]

func _vur(s: Dictionary) -> void:
	kombo_t = 0.75
	_vurus_pozu()
	if adim[0] in UZAKTAN:
		_firlat(s)
		if agir and Oyun.var_mi("civi"): _civi()
		return
	var v := _iz(s)
	var m: float = v.m
	var isabet := false
	for d in get_tree().get_nodes_in_group("dusman"):
		if d.oldu: continue
		var degdi: bool = d.merkez().distance_to(v.ez_p) < v.ez_r + d.yaricap if adim[0] == "ez" else _yayda(d.merkez(), d.yaricap, m, v.aci)
		if degdi:
			isabet = true
			var itme: float = s.itme * (1.5 if agir else 1.0)
			if adim[0] == "cek": itme = -sqrt(1240.0 * maxf(0, d.merkez().distance_to(merkez()) - d.yaricap - 14))      # sürtünme 620: tam önüne gelir
			_hasar_ver(d, Esya.silah_hasari(Oyun.silah()) * adim[1], s.denge * (2.0 if agir else adim[1]), itme)
	for n in get_tree().get_nodes_in_group("kirilan"):
		if _yayda(n.global_position, 7, m, v.aci): n.kiril()
	if isabet:
		dunya.dur(0.09 if agir else 0.05)
		dunya.sars(4.0 if agir else 2.0)
		dunya.it(bakis * (5.0 if agir else 2.5))
	if adim[0] == "dalga": _dalga(Esya.silah_hasari(Oyun.silah()) * adim[1] * 0.7 * Oyun.hasar_carpani())
	if agir and Oyun.var_mi("civi"): _civi()

func _dalga(hasar: float) -> Mermi:
	var w := dunya.mermi(merkez(), bakis * 250.0, hasar, "dalga", true)
	w.genis = 20.0
	w.omur = 0.65
	return w

## Savuruşun görüntüsü ve sesi; menzili ve alanı döndürür.
func _iz(s: Dictionary) -> Dictionary:
	var m := menzil() * (1.15 if agir else 1.0)
	var aci: float = s.aci
	var renk := Color("fff0c0") if not agir else Color("f7a52b")
	if Oyun.silah().nadir >= 3: renk = Esya.renk(Oyun.silah()).lightened(0.35)
	Ses.cal("agir" if agir or adim[1] >= 1.4 else "savur")
	match adim[0]:
		"sapla", "atil", "cek":
			aci = minf(aci, 44.0)
			m *= 1.15 if adim[0] == "sapla" else 1.5
		"don": aci = 360.0
	var ez_p := merkez() + bakis * m * 0.62
	var ez_r := m * (0.85 if agir else 0.62)
	if adim[0] == "ez":
		Ses.cal("sarsinti", -9)
		dunya.halka(ez_p, ez_r, renk)
		dunya.sars(4.0)
	elif adim[0] == "cek": dunya.zincir(self, bakis, m)
	else: dunya.kesik(self, bakis.angle(), m, aci, yon_isareti, renk, Vector2(0, -7), 0.16 if m > 55 and aci > 60 else 0.48)
	return {m = m, aci = aci, ez_p = ez_p, ez_r = ez_r}

func _civi() -> void:
	for i in 3: dunya.mermi(merkez(), bakis.rotated((i - 1) * 0.22) * 230.0, Esya.silah_hasari(Oyun.silah()) * 0.6 * Oyun.hasar_carpani(), "civi", true)

## Uzaktan vuran hamleler. Mermi değdiğinde hasar, silahın kendi vuruşu gibi hesaplanır.
func _firlat(s: Dictionary) -> void:
	var h: float = Esya.silah_hasari(Oyun.silah()) * adim[1]
	var gard: float = s.denge * (1.5 if agir else adim[1])
	Ses.cal({ok = "ok", ucok = "ok", balta = "agir"}.get(adim[0], "buyu"), -7)
	if adim[0] in ["buyu", "kure"]: h *= 1.0 + Oyun.stat("buyu")
	var bas := merkez()
	for i in 3 if adim[0] == "ucok" else 1:
		var w := _mermi_yap(i)
		w.vurus = func(d: Canli, yon: Vector2):
			var k := 0.6 if s.kombo[0][0] == "ok" and d.merkez().distance_to(bas) < 34 + d.yaricap else 1.0
			_hasar_ver(d, h * k, gard, s.itme, yon)
		match adim[0]:
			"balta":
				w.genis = 5.0
				w.material = null                  # parlak karışımda demir görünmez
				ucan = w
			"kure":
				w.vurus = func(_d: Canli, _yon: Vector2): pass
				w.bitis = func(p: Vector2):
					_kure_patla(p)
					for d in get_tree().get_nodes_in_group("dusman"):
						if not d.oldu and d.merkez().distance_to(p) < 36 + d.yaricap: _hasar_ver(d, h, gard, s.itme, (d.merkez() - p).normalized())

func _mermi_yap(i: int) -> Mermi:
	var y := bakis.rotated((i - 1) * 0.17) if adim[0] == "ucok" else bakis
	var hizi: float = MERMI_HIZ[adim[0]]
	var w := dunya.mermi(merkez() + y * 7, y * hizi, 0, {ok = "avci", ucok = "avci", buyu = "asa"}.get(adim[0], adim[0]), true)
	w.omur = (100.0 * (1.0 + Oyun.stat("menzil")) if adim[0] == "balta" else menzil() * 1.15) / hizi
	return w

func _kure_patla(p: Vector2) -> void:
	dunya.halka(p, 36, Color("62bfae"))
	dunya.parca(p, Color("c5f5dc"), 22, 0)
	dunya.sars(3)
	Ses.cal("sarsinti", -10)

func _yayda(p: Vector2, r: float, menzil: float, aci: float) -> bool:
	var f := p - merkez()
	if f.length() - r > menzil: return false
	var pay := rad_to_deg(asin(clampf(r / maxf(f.length(), 0.1), 0, 1)))
	if f.length() > r + 4 and absf(rad_to_deg(bakis.angle_to(f))) > aci * 0.5 + pay: return false
	return dunya.gorus(merkez(), p)

func _hasar_ver(d: Canli, hasar: float, denge: float, itme: float, yon := Vector2.ZERO) -> void:
	hasar *= Oyun.hasar_carpani() * randf_range(0.92, 1.08)
	var kritik := randf() < Oyun.stat("kritik") or pusu_t > 0
	pusu_t = 0
	if kritik: hasar *= 1.8 + Oyun.stat("kritik_g")
	d.vurul(hasar, (yon if yon != Vector2.ZERO else (d.merkez() - merkez()).normalized()) * itme, denge * (1.0 + Oyun.stat("denge")), kritik)
	if Oyun.var_mi("yanma"): d.yanma = 3.0

## Etkin tılsım: gücü rütbe ve "buyu" statıyla artar.
func _tilsim_kullan(g: Dictionary) -> void:
	if Oyun.etkin == null or buyu_t > 0:
		Ses.cal("red", -12)
		return
	var e: Dictionary = Oyun.etkin
	var guc: float = Esya.RUTBE[e.rutbe - 1] * (1.0 + Oyun.stat("buyu"))
	if g.nisan.length() > 2: bakis = g.nisan.normalized()
	buyu_top = Esya.TILSIM[e.ad].bekle * Oyun.bekleme()
	buyu_t = buyu_top
	Ses.cal("buyu", -3)
	dev.vur(0.25)
	match e.ad:
		"a_ay": dunya.patlat(merkez(), 62, 26 * guc, true, Color("d1503f"))
		"a_yagmur":
			var h := get_tree().get_nodes_in_group("dusman").filter(func(d): return d.merkez().distance_to(merkez()) < 150)
			for i in 6 + 2 * e.rutbe:
				var p: Vector2 = h.pick_random().merkez() if not h.is_empty() else merkez() + Vector2.from_angle(randf() * TAU) * randf_range(20, 70)
				dunya.isik_yagdir(p + Vector2(randf_range(-9, 9), randf_range(-9, 9)), 0.12 * i, 13 * guc)
		"a_kanat":
			var bas := merkez()
			var son := position
			for i in range(1, 13):
				var p := position + bakis * 8.0 * i
				if dunya.duvar_mi(p) or dunya.duvar_mi(p + Vector2(0, -6)): break
				son = p
			for d in get_tree().get_nodes_in_group("dusman"):
				if Geometry2D.get_closest_point_to_segment(d.merkez(), bas, son + Vector2(0, -6)).distance_to(d.merkez()) < d.yaricap + 12: d.vurul(24 * guc, Vector2.ZERO, 20)
			dunya.golge_iz(govde, position)
			dunya.parca(bas, Color("9a97a3"), 20, 0)
			position = son
			dev.vur(0.35)
			yenilmez = maxf(yenilmez, 0.35)
			dunya.parca(merkez(), Color("e4e2e6"), 20, 0)
		"a_bebek": dunya.yem_birak(position + bakis * 14, 4.0 + 1.5 * guc)
		"a_sifa":
			var iyi := Oyun.can_max() * 0.22 * guc
			Oyun.can = minf(Oyun.can_max(), Oyun.can + iyi)
			zehir = 0
			dunya.parca(merkez(), Color("9fe07a"), 30, -40)
			dunya.sayi(merkez(), "+%d" % iyi, Color("9fe07a"))
		"a_korkma":
			dunya.sayi(merkez() + Vector2(0, -14), Dil.c("FEAR NOT!"), Color("fff0a0"))
			dunya.halka(merkez(), 90, Color("fff0a0"))
			dunya.sars(4)
			for d in get_tree().get_nodes_in_group("dusman"):
				if d.merkez().distance_to(merkez()) < 95: d.donuk = (0.9 if d is Boss else 1.8) * sqrt(guc)

func _yuvarlan(delta: float) -> void:
	var k := 1.0 - 0.55 * (t / YUVARLAN_SURE)
	yuru(yuvarlan_yon * YUVARLAN_HIZ * k * (1.0 + 0.4 * Oyun.stat("yuvarlan")), delta)
	if Oyun.var_mi("golge"):
		for d in get_tree().get_nodes_in_group("dusman"):
			if not d.oldu and d not in yuvarlanan and d.merkez().distance_to(merkez()) < d.yaricap + 11:
				yuvarlanan.append(d)
				_hasar_ver(d, 18, 14, 40)
	if t >= YUVARLAN_SURE:
		if Oyun.var_mi("pusu"): pusu_t = 0.8
		dev.vur(-0.2)
		dunya.parca(global_position, Color("8f7d6c"), 4, 0)
		_gec(D.NORMAL)

## Düello raundu: ayağa kalk, yerine geç.
func yeniden(p: Vector2) -> void:
	oldu = false
	position = p
	velocity = Vector2.ZERO
	itilme = Vector2.ZERO
	yenilmez = 0.0
	zehir = 0.0
	yavas = 0.0
	tampon = ""
	kombo_t = 0.0
	dayan = Oyun.dayan_max()
	if is_instance_valid(ucan): ucan.queue_free()
	ucan = null
	govde.position = Vector2.ZERO
	govde.scale = Vector2.ONE
	_gec(D.NORMAL)

## true dönerse vuruş işledi.
func hasar_al(miktar: float, kaynak: Vector2, itme := 130.0) -> bool:
	if durum == D.OLU or (kilit and not Oyun.duello): return false
	if yenilmez > 0: return false
	yenilmez = 0.45
	if Oyun.var_mi("kalkan") and kalkan_t <= 0:
		kalkan_t = 18.0
		Ses.cal("testi")
		dunya.parca(merkez(), Color("a3633f"), 16, 0)
		dunya.sayi(merkez(), Dil.c("SHIELD"), Color("d09058"))
		return false
	miktar *= 1.0 - Oyun.zirh()
	Oyun.can -= miktar
	dunya.boss_yara += 1
	itilme = (merkez() - kaynak).normalized() * itme
	parla(Color("ff4030"), 0.2)
	var it := (merkez() - kaynak).normalized()
	dev.vur(-0.2, it.x * 0.4, it * 5)
	dunya.it(it * 5)
	Ses.cal("yara")
	Kit.titre(60)
	dunya.sars(5.0)
	dunya.dur(0.07)
	dunya.parca(merkez(), Color("a32c33"), 12, 0)
	dunya.gorsel.leke.ekle(position, 6, Leke.KAN)
	dunya.sayi(merkez(), str(int(miktar)), Color("ff6a50"))
	dunya.arayuz.yara_flas()
	if Oyun.can <= 0:
		if Oyun.var_mi("diril") and not Oyun.dirildi:
			Oyun.dirildi = true
			Oyun.can = Oyun.can_max() * 0.5
			yenilmez = 2.0
			Ses.cal("ocak")
			dunya.parca(merkez(), Color("c5f5dc"), 40, -40)
			dunya.sayi(merkez(), Dil.c("FEAR NOT!"), Color("c5f5dc"))
		else:
			Oyun.can = 0
			Kit.titre(350)
			durum = D.OLU
			oldu = true
			govde.frame = 15
			el.visible = false
			_yigil(it.x)
			dunya.oyuncu_oldu()
			return true
	_gec(D.SERSEM)
	return true

## Vuruş karesi: beden silahın ardından gider.
func _vurus_pozu() -> void:
	var s := bakis.x
	var g := 1.5 if agir else 1.0
	match adim[0]:
		"sapla", "atil": dev.vur(-0.1 * g, s * 0.35, bakis * 5 * g)
		"cek", "ok", "ucok": dev.vur(-0.06 * g, -s * 0.2, -bakis * 3 * g)          # geri teper
		"ez": dev.vur(-0.4, s * 0.25, bakis * 4)
		"don": dev.vur(-0.14)
		_: dev.vur(0.06, s * 0.3 * g, bakis * 4 * g)

func _beden(yon: Vector2, delta: float) -> void:
	dev.hedef()
	match durum:
		D.NORMAL: dev.hedef(0.0, clampf(velocity.x / 700.0, -0.14, 0.14))
		D.SALDIRI:
			var hazir := _hazir()
			if t < hazir:                                                  # gerilir; ağır saldırıda daha çok
				var e := ease(t / hazir, 0.4) * (1.6 if agir else 1.0)
				dev.hedef(0.1 * e if adim[0] == "ez" else -0.07 * e, -bakis.x * 0.18 * e, -bakis * 2.5 * e)
			else: dev.hedef(0.0, bakis.x * 0.12, bakis * 1.5)
		D.YUVARLAN: dev.hedef(-0.08)
		D.IC: dev.hedef(0.05, (0.2 if govde.flip_h else -0.2) * clampf(minf(t, 0.75 - t) / 0.15, 0, 1))          # başını geriye atar
		D.SERSEM: dev.hedef(-0.06)
	if durum in [D.NORMAL, D.IC, D.SALDIRI] and yon.length() > 0.1:
		var once := int(dev.adim) % 6
		var geri := velocity.x * bakis.x < 0 and absf(velocity.x) > 20          # geri geri yürürken ayaklar da geri gider
		dev.yuru(velocity.length() * delta * (-1.0 if geri else 1.0), 6.6)
		var simdi := int(dev.adim) % 6
		if simdi != once and simdi in [1, 4] and durum == D.NORMAL: dunya.parca(global_position, Color("8f7d6c80"), 2, 0)
	dev.ilerle(delta)

## Ölüm: darbe yönüne savrulur, yere çarpıp bir kez seker.
func _yigil(yon: float) -> void:
	govde.skew = 0
	govde.position = Vector2(0, -8)
	govde.scale = Vector2(0.8, 1.3)
	var t1 := govde.create_tween().set_parallel()
	t1.tween_property(govde, "position:x", signf(yon) * 9.0, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t1.tween_property(govde, "position:y", 0.0, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	t1.tween_property(govde, "scale", Vector2(1.3, 0.6), 0.14)
	t1.tween_property(govde, "scale", Vector2.ONE, 0.2).set_delay(0.14)

func _gorunum(yon: Vector2, delta: float) -> void:
	_beden(yon, delta)
	var sola := bakis.x < 0
	if durum == D.YUVARLAN: sola = yuvarlan_yon.x < 0
	govde.flip_h = sola
	match durum:
		D.YUVARLAN: govde.frame = 10 + int(minf(t / YUVARLAN_SURE, 0.99) * 5) % 4
		D.SERSEM: govde.frame = 14
		_: govde.frame = 4 + int(dev.adim) % 6 if yon.length() > 0.1 else int(dev.saat / 0.22) % 4
	govde.modulate = Color(0.75, 1, 0.6) if zehir > 0 else Color.WHITE
	el.visible = durum != D.YUVARLAN and durum != D.IC and not is_instance_valid(ucan)
	var s := silah()
	var a := bakis.angle()
	var uz := 5.0
	var uzat := 1.0                  # savrulurken demir uzar
	var itis: bool = adim[0] in ["sapla", "atil", "cek", "ok", "ucok", "buyu", "kure"] if durum == D.SALDIRI else s.aci < 60
	if durum == D.SALDIRI:
		var hazir := _hazir()
		var yari := deg_to_rad(s.aci * 0.5 + 20) if adim[0] != "don" else PI
		if t < hazir:
			var k := ease(t / hazir, 0.5)
			if itis: uz = 5.0 - 7.0 * k
			else: a -= yon_isareti * yari * k
		else:
			var k := ease(clampf((t - hazir) / s.aktif, 0, 1), 0.4)
			var don := clampf((t - hazir - s.aktif) / 0.2, 0, 1)
			if itis: uz = lerpf(lerpf(-2, 17, k), 5, don)
			else: a += yon_isareti * lerpf(lerpf(-yari, yari, k), 0.6, don)
			uzat = 1.0 + 0.35 * sin(k * PI)
			if adim[0] == "don" and don < 0.5: govde.flip_h = cos(a) < 0          # gövde de silahla döner
		if agir and t < hazir and int(t * 30) % 2: silah_s.modulate = Color(2, 1.7, 1)
		else: silah_s.modulate = Color.WHITE
	else:
		silah_s.modulate = Color.WHITE
		a += (0.5 if not sola else -0.5)
	el.rotation = a
	el.position = Vector2(0, -8) + Vector2.from_angle(a) * uz + govde.position
	el.scale.x = uzat
	el.scale.y = -1.0 if absf(wrapf(a, -PI, PI)) > PI / 2 else 1.0
	el.show_behind_parent = bakis.y < -0.35
