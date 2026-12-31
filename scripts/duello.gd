class_name Duello
extends Node
## İki kişilik maç: herkes kendi oyuncusunu yürütür, yerini ve hamlelerini yollar. Vuran "vurdum" der,
## vurulan kendi ekranında yuvarlanıyorsa kurtulur. Raundu ve sayıyı odayı kuran yönetir. İki kazanan raunt maçı alır.
## Karşıdan gelen her değer sınırlanır: ağdaki öbür uç güvenilir sayılmaz.

const SURUM := 2                   # ileti biçimi değişince artar
const HEDEF := 2
const HASAR := 0.62                # zindan silahları bir oyuncuya fazla ağır
const ARA := 33                    # ms

enum { TANISMA, HAZIRLIK, DOVUS, SONUC, BITTI }

var ana: Node
var ag: Ag
var silah_ad := "kilic"
var rakip: Rakip
var rakip_isim := ""
var durum := TANISMA
var skor := [0, 0]                 # ben, rakip
var red := 0                       # akla uymadığı için sayılmayan vuruşlar
var _bilgi := {}
var _hazir := [false, false]
var _oldu := [false, false]
var _yeniden := [false, false]
var _son := 0
var _no := 0                       # eski zamanlayıcılar yeni rauntta iş görmesin

func _init() -> void: process_mode = Node.PROCESS_MODE_ALWAYS

func kur(ana_: Node, ag_: Ag, silah: String) -> Duello:
	ana = ana_
	ag = ag_
	silah_ad = silah
	ag.geldi.connect(_geldi)
	ag.koptu.connect(_koptu)
	return self

func _ready() -> void: ag.yolla(["m", SURUM, Oyun.isim.left(16), Oyun.gorunus, silah_ad])

# --- kendi oyuncumdan ---
func saldirdim(o: Oyuncu) -> void:
	ag.yolla(["s", o.adim[0], o.adim[2], o.agir, snappedf(o.bakis.angle(), 0.01), o.yon_isareti])

func vurdum(n: float, itme: Vector2, kritik: bool) -> void:
	if durum == DOVUS: ag.yolla(["v", snappedf(n * HASAR, 0.1), roundf(itme.x), roundf(itme.y), kritik])

func yenildim() -> void:
	ag.yolla(["o"])
	_olum(0)

func _process(_d: float) -> void:
	var simdi := Time.get_ticks_msec()
	if durum in [TANISMA, BITTI] or simdi - _son < ARA or not is_instance_valid(rakip): return
	_son = simdi
	var o: Oyuncu = ana.dunya.oyuncu
	ag.yolla(["d", snappedf(o.position.x, 0.1), snappedf(o.position.y, 0.1), roundf(o.velocity.x), roundf(o.velocity.y), snappedf(o.bakis.angle(), 0.01), o.durum, snappedf(Oyun.can, 0.1)])

# --- rakipten ---
static func _s(m: Array, i: int, en := -INF, cok := INF) -> float:
	return clampf(float(m[i]), en, cok) if i < m.size() and (m[i] is float or m[i] is int or m[i] is bool) and is_finite(float(m[i])) else clampf(0.0, en, cok)

func _geldi(m: Array) -> void:
	match m[0]:
		"m":
			if durum != TANISMA or not _bilgi.is_empty() or m.size() < 5: return
			if int(_s(m, 1)) != SURUM: return _koptu("surum")
			var ad: String = m[4] if m[4] is String and m[4] in Esya.siradan() else "kilic"
			_bilgi = {silah = ad, gorunus = Gorunus.duzelt(m[3] if m[3] is Dictionary else {})}
			rakip_isim = m[2].left(16) if m[2] is String else ""
			if rakip_isim.strip_edges() == "": rakip_isim = Dil.c("Nameless")
			if ag.kurucu: _yeni_mac()
		"b": if not ag.kurucu and not _bilgi.is_empty(): _arena(int(_s(m, 1, 0, harita_sayisi() - 1)), int(_s(m, 2, 0, 1 << 30)))
		"h":
			_hazir[1] = true
			_basla_mi()
		"t": if not ag.kurucu: _raunt()
		"p": if not ag.kurucu: _sonuc(bool(_s(m, 2)), bool(_s(m, 1)))
		"o": if durum in [DOVUS, SONUC] and not _oldu[1]:
			ana.dunya.oyuncu.yenilmez = 99.0
			if is_instance_valid(rakip): rakip.ol(signf(rakip.position.x - ana.dunya.oyuncu.position.x))
			_olum(1)
		"r":
			_yeniden[1] = true
			_yeniden_mi()
		"d", "s", "v", "y":
			if is_instance_valid(rakip) and durum not in [TANISMA, BITTI]: _dovus(m)

func _dovus(m: Array) -> void:
	var w: Dunya = ana.dunya
	var o: Oyuncu = w.oyuncu
	match m[0]:
		"d":
			var a := w.boss_alani.grow(24)
			rakip.durum_al(Vector2(_s(m, 1), _s(m, 2)).clamp(a.position, a.end), Vector2(_s(m, 3), _s(m, 4)).limit_length(700), _s(m, 5), int(_s(m, 6, 0, 5)), _s(m, 7, 0, rakip.can_en))
		"s": if m.size() > 1 and m[1] is String and m[1] in BICIM: rakip.saldiri_al(m[1], _s(m, 2, 0.5, 3), bool(_s(m, 3)), _s(m, 4), signf(_s(m, 5) + 0.01))
		"v":
			if durum != DOVUS or o.oldu: return
			if not rakip.vurabilir(o.position):
				red += 1
				return
			var n := _s(m, 1, 0, rakip.en_hasar)
			var itme := Vector2(_s(m, 2), _s(m, 3)).limit_length(500)
			var kacti := o.durum == Oyuncu.D.YUVARLAN
			var tuttu := o.hasar_al(n, o.merkez() - (itme.normalized() if itme != Vector2.ZERO else rakip.position.direction_to(o.position)) * 20.0, itme.length())
			ag.yolla(["y", ceilf(n) if tuttu else 0.0, bool(_s(m, 4)), kacti])
		"y":
			var n := int(_s(m, 1, 0, 99))
			if n > 0:
				w.sayi(rakip.merkez(), str(n), Color("ffd84a") if _s(m, 2) else Color("f0e4c3"))
				w.parca(rakip.merkez(), Color("a32c33"), 12, 0)
				Ses.cal("yara", -6)
			elif _s(m, 3): w.sayi(rakip.merkez(), Dil.c("DODGED"), Color("a8d8ff"))

const BICIM := ["savur", "sapla", "atil", "cek", "don", "ez", "dalga", "ok", "ucok", "buyu", "kure", "balta"]

# --- maç ---
static func harita_sayisi() -> int: return Oyun.DUELLO_ARENA + DuelloHarita.HARITA.size()

func _bekle(sure: float, is_: Callable) -> void:
	var no := _no
	await get_tree().create_timer(sure, true, false, true).timeout
	if is_inside_tree() and no == _no: is_.call()

func _yeni_mac() -> void:
	var b := ag.harita if ag.harita >= 0 else int(Oyun.arg.harita) if Oyun.arg.has("harita") else randi() % harita_sayisi()
	var t := randi() % (1 << 30)
	ag.yolla(["b", b, t])
	_arena(b, t)

func _arena(harita: int, tohum: int) -> void:
	_no += 1
	durum = HAZIRLIK
	skor = [0, 0]
	_hazir = [false, false]
	_yeniden = [false, false]
	while ana._gecis: await get_tree().process_frame
	ana._gec(func():
		ana.arayuz.kapat()
		Oyun.duelloya_gir(silah_ad, harita, tohum)
		ana._kur(false)
		rakip = _rakip_yap()
		_diz()
		_hazir[0] = true
		ag.yolla(["h"])
		_basla_mi())

func _rakip_yap() -> Rakip:
	var n: Node = preload("res://scenes/oyuncu.tscn").instantiate()
	n.set_script(Rakip)
	var r: Rakip = n
	r.dunya = ana.dunya
	r.duello = self
	r.silah_ad = _bilgi.silah
	r.gor = _bilgi.gorunus
	ana.dunya.varlik.add_child(r)
	return r

func _basla_mi() -> void:
	if ag.kurucu and _hazir[0] and _hazir[1] and durum == HAZIRLIK:
		_hazir = [false, false]
		ag.yolla(["t"])
		_raunt()

## Oda kuran solda başlar.
func _diz() -> void:
	var w: Dunya = ana.dunya
	var orta := w._p(w.z.odalar[w.z.boss_oda].orta)
	var ben := -112.0 if ag.kurucu else 112.0
	Oyun.can = Oyun.can_max()
	Oyun.testi = Oyun.testi_max()
	w.oyuncu.yeniden(orta + Vector2(ben, 0))
	rakip.yeniden(orta - Vector2(ben, 0))
	w.oyuncu.bakis = Vector2(-signf(ben), 0)
	rakip.bakis = -w.oyuncu.bakis
	w.kamera.position = w.oyuncu.position
	for m in w.ust.get_children(): if m is Mermi: m.queue_free()

func _raunt() -> void:
	if not is_instance_valid(rakip): return
	_no += 1
	durum = HAZIRLIK
	_oldu = [false, false]
	_diz()
	ana.dunya.oyuncu.kilit = true
	ana.arayuz.duyuru(Dil.c("ROUND %d") % (skor[0] + skor[1] + 1), Color("e8d5a8"), 1.9, Dil.c(Arena.BILGI[ana.dunya.arena.tur].ad) if skor == [0, 0] else "%s  %d : %d  %s" % [Oyun.isim, skor[0], skor[1], rakip_isim])
	_bekle(2.0, func():
		durum = DOVUS
		ana.dunya.oyuncu.kilit = false
		ana.arayuz.duyuru(Dil.c("FIGHT"), Color("d1503f"), 0.8)
		Ses.cal("kapi", -4))

## Son darbeler yoldayken iki taraf da düşebilir; kurucu biraz bekleyip hükmünü verir.
func _olum(kim: int) -> void:
	_oldu[kim] = true
	if durum != DOVUS: return
	durum = SONUC
	if ag.kurucu: _bekle(1.4, func():
		ag.yolla(["p", _oldu[0], _oldu[1]])
		_sonuc(_oldu[0], _oldu[1]))

func _sonuc(ben_dustum: bool, o_dustu: bool) -> void:
	if not is_instance_valid(rakip) or durum in [TANISMA, BITTI]: return
	durum = SONUC
	if ben_dustum != o_dustu: skor[0 if o_dustu else 1] += 1
	var y := "DRAW" if ben_dustum == o_dustu else "ROUND WON" if o_dustu else "ROUND LOST"
	ana.arayuz.duyuru({"DRAW": Dil.c("DRAW"), "ROUND WON": Dil.c("ROUND WON"), "ROUND LOST": Dil.c("ROUND LOST")}[y], Color("f3cf72") if o_dustu else Color("b02a2a"), 2.0, "%d : %d" % skor)
	_no += 1
	if maxi(skor[0], skor[1]) >= HEDEF: _bekle(2.2, _mac_bitti)
	elif ag.kurucu: _bekle(2.2, func():
		ag.yolla(["t"])
		_raunt())

func _mac_bitti() -> void:
	durum = BITTI
	ana.dunya.oyuncu.kilit = true
	if skor[0] > skor[1] and not ag is YzRakip: Basarim.ver("duello")
	Ses.cal("zafer" if skor[0] > skor[1] else "oldun", -4, 0)
	ana.arayuz.panel_ac(Dil.c("VICTORY") if skor[0] > skor[1] else Dil.c("DEFEAT"), "%s  %d : %d  %s" % [Oyun.isim, skor[0], skor[1], rakip_isim], [
		{ad = Dil.c("Rematch"), sec = func():
			_yeniden[0] = true
			ag.yolla(["r"])
			if not _yeniden[1]: ana.arayuz.panel_ac(Dil.c("Rematch"), Dil.c("Waiting for %s...") % rakip_isim, [{ad = Dil.c("Leave the duel"), sec = ana.duellodan_cik}], false, false)
			_yeniden_mi()},
		{ad = Dil.c("Leave the duel"), sec = ana.duellodan_cik}], false, false)

func _yeniden_mi() -> void:
	if ag.kurucu and durum == BITTI and _yeniden[0] and _yeniden[1]: _yeni_mac()

func _koptu(neden: String) -> void:
	_no += 1
	durum = BITTI
	if is_instance_valid(ana.dunya): ana.dunya.oyuncu.kilit = true
	ag.kapat()
	while ana._gecis: await get_tree().process_frame
	ana.arayuz.panel_ac(Dil.c("THE DUEL IS OVER"), Dil.c("The two of you have different versions of the game.") if neden == "surum" else Dil.c("Your opponent left or the connection was lost."),
		[{ad = Dil.c("Main menu"), sec = ana.duellodan_cik}], false, false)
