class_name Boss
extends Canli
## Dokuz boss ve üç ek dövüş. Her saldırı `plan`a zamanlanmış adımlar yazar; adımlar sırayla işler.
## Canı %50'nin altına inince 2. evre: daha hızlı ve yeni saldırılar. Tek patlamayla evre atlanmaz.
## Lucifer %25'te son nefesine geçer. Gardı her kırılışında daha zor kırılır.

const BILGI := {
	fisilti = {ad = "THE WHISPER, FIRST TEMPTER", can = 520, carpma = 16, hiz = 46, ruh = 300, saldirilar = ["surun", "elma", "yelpaze", "supur"], mermi = "yilan",
		sozler = ["\"Whose garden is this, to whom does it belong?\"", "\"He does not want you to be wise. I do!\""]},
	kayin = {ad = "CAIN, FIRST BLOOD", can = 1000, carpma = 20, hiz = 48, ruh = 380, saldirilar = ["kaya", "cekic", "hucum", "ciglik"], mermi = "tas",
		sozler = ["\"Am I my brother's keeper?\"", "\"Silence it! It is screaming from under the soil!\""]},
	canavar = {ad = "THE MONSTER OF THE WOODS", can = 1150, carpma = 18, hiz = 62, ruh = 460, saldirilar = ["sicra", "pence", "hucum", "cagir"], mermi = "kan", cagir = "akrep",
		sozler = ["Something between the trees had seen you long ago.", "The forest fell silent."]},
	nephilim = {ad = "THE FIRST NEPHILIM, KILLER OF HIS MOTHER", can = 2000, hiz = 44, ruh = 550, saldirilar = ["cekic", "supur", "hucum", "tas"], mermi = "kan",
		sozler = ["\"Mother... you again?\"", "\"Monster. That is what she called me. MONSTER!\""]},
	kule = {ad = "THE CORPSE TOWER, A THOUSAND CRIES", can = 2500, hiz = 9, ruh = 650, saldirilar = ["feryat", "kollar", "tas", "sarmal", "cagir"], mermi = "kan", cagir = "asker",
		sozler = ["\"Count us. Count us. Count us.\"", "\"THIS ONE HAS A BREATH THAT DOES NOT END.\""]},
	azazel = {ad = "AZAZEL, TEACHER OF MAGIC", can = 3000, hiz = 40, ruh = 750, saldirilar = ["run", "gudum", "isinlan", "yelpaze", "isin", "muhur"], mermi = "buyu",
		sozler = ["\"Sit. The lesson begins.\"", "\"So this is the breath. It came on its own feet.\""]},
	baal = {ad = "BAAL, THE PRICE OF ABUNDANCE", can = 2300, hiz = 30, ruh = 900, cagir = "rahip", saldirilar = ["cekic", "yelpaze", "sarmal", "alev", "cagir"], mermi = "alev",
		sozler = ["\"Give me your breath, and I return every child.\"", "\"One child was missing that night. You fed me stone!\""]},
	baba = {ad = "THE FATHER, FIRST STONE", can = 3700, hiz = 52, ruh = 1100, saldirilar = ["kaya", "cekic", "supur", "hucum", "tas"], mermi = "tas",
		sozler = ["\"Have you seen my son? I gave him to the fire myself.\"", "\"He burned our god! Throw! THROW!\""]},
	lucifer = {ad = "LUCIFER, CAST INTO SHADOW", can = 4800, hiz = 48, ruh = 1400, cagir = "etimmu", saldirilar = ["halka", "kanat", "isin", "sarmal", "isinlan", "yagmur", "cagir"], mermi = "buyu",
		sozler = ["\"Give me your breath, and wake this morning. The well was never opened.\"", "\"He sent you to me. Did you never wonder why?\""]},
	# Oyun.EK: kat sırasında yer almazlar
	semyaza = {ad = "SEMYAZA, THE WATCHER HE WAS", can = 3600, hiz = 46, ruh = 0, saldirilar = ["supur", "cekic", "hucum"], mermi = "tuy",
		sozler = ["\"You want to see who I was? Then stand.\"", "\"I loved her. That was the first link.\""]},
	tufan = {ad = "THE FLOOD, WHAT CAME AFTER", can = 4200, hiz = 26, ruh = 0, saldirilar = ["halka", "yelpaze"], mermi = "buyu",
		sozler = ["The rain has a voice. It is counting.", "The water remembers every name it closed over."]},
	yokluk = {ad = "JANLONALA, WHAT IS NOT", can = 5600, hiz = 44, ruh = 0, saldirilar = ["halka", "isin", "sarmal"], mermi = "buyu",
		sozler = ["There is no one here. It is looking at you.", "It has learned your breath."]},
}

## Bossun Lucifer'ın bedenine verdiği parça; devrilince duyurulur.
const PARCA := {fisilti = "Lucifer's body lost its voice", kayin = "Lucifer's body lost its hand", canavar = "Lucifer's body lost its hunger",
	nephilim = "Lucifer's body lost its blood", kule = "Lucifer's body lost its flesh and bone", azazel = "Lucifer's body lost its name",
	baal = "Lucifer's body lost its heart", baba = "Lucifer's body lost its eyes", lucifer = "\"He did not hide. I came down.\""}

## Derindeki bosslar daha sert vurur: oyuncunun canı ve zırhı da yol boyunca büyür.
const SERTLIK := 0.11

const AGIR := ["kayin", "canavar", "nephilim", "baal", "baba"]     # adımı yeri titretir
const SUZULEN := ["azazel", "lucifer", "tufan", "yokluk"]

@onready var govde: Sprite2D = $Govde

var tur := "nephilim"
var b: Dictionary
var uyanik := false
var evre := 1
var plan: Array = []            # [[zaman, Callable], ...]
var pt := 0.0
var bekle := 1.0
var son_saldiri := ""
var onceki := ""                 # beş ve daha çok saldırısı olanlarda son iki saldırı yinelenmez
var denge := 0.0
var denge_esik := 150.0
var korun := 0.0                 # evre değişirken kısa süre az hasar alır
var son_nefes := false
var sersem := 0.0
var yanma := 0.0
var _yanma_t := 0.0
var donuk := 0.0
var poz := 0                     # 0 yürüyüş, 1 hazırlık, 2 vuruş
var atilma := Vector2.ZERO
var atilma_h := 0.0
var _iz := 0.0
var guc := 1.0
var _poz_on := 0
var _poz_t := 0.0
var _bas := 0                    # son basılan ayak
var ozel: BossOzel                # yalnız bu bossa ait hareketler
var ikiz := false                # Sonsuz İniş'te asıl bossun yanındaki ikincisi: canı az, özgün hareketi yok
var olcek := 1.0                 # kendi katından derindeyse (Yeni Oyun+) güçlenir, sığdaysa zayıflar

func _ready() -> void:
	b = BILGI[tur]
	yaricap = 15
	var ev := mini(Oyun.SIRA.find(Oyun.KATLAR.find_custom(func(k): return k.boss == tur)), 7)          # son iki boss aynı yerde sayılır
	var yer := Oyun.boss_yeri()
	if ev < 0: ev = yer
	olcek = (1.0 + 0.2 * yer) / (1.0 + 0.2 * ev)
	can_en = b.can * olcek * (1.0 + 0.6 * Oyun.seviye()) * (0.6 if ikiz else 0.8 if Oyun.ikiz_mi() else 1.0)
	can = can_en
	if tur == "baba": denge_esik = 240.0                   # kalabalığın ve geri vurulan taşların payı var, silah tek başına zor sarsar
	guc = (1.0 + SERTLIK * ev) * (1.0 + 0.3 * Oyun.seviye()) * (1.0 + 0.06 * yer) / (1.0 + 0.06 * ev)
	if Oyun.sonsuz: guc = (1.0 + SERTLIK * 7) * (1.0 + 0.3 * Oyun.seviye()) * (1.0 + 0.06 * Oyun.kat) * (0.85 if Oyun.ikiz_mi() else 1.0)      # her boss Lucifer gibi vurur, kat kat artar
	govde.texture = load("res://assets/sprites/boss_%s.png" % tur)
	_malzeme_kur(govde)
	var y := "res://scripts/ozel_%s.gd" % tur
	if not ikiz and ResourceLoader.exists(y):
		ozel = load(y).new()
		ozel.boss = self
		ozel.dunya = dunya
		ozel.kur()
		dunya.alt.add_child(ozel)
		tree_exiting.connect(ozel.queue_free)

func merkez() -> Vector2: return global_position + Vector2(0, -16)

func uyan() -> void:
	uyanik = true
	if "evre" in Oyun.lanetler: evre = 2
	add_to_group("dusman")
	poz = 1
	Ses.cal("kukre", -2, 0.02)
	dunya.sars(9)
	dunya.arayuz.soz(Dil.c(b.sozler[0]))
	plan = [[1.3, func(): poz = 0]]
	pt = 0

func _physics_process(delta: float) -> void:
	_gorunum(delta)
	if not uyanik or oldu: return
	korun -= delta
	if yanma > 0:
		yanma -= delta
		_yanma_t -= delta
		if _yanma_t <= 0:
			_yanma_t = 0.5
			dunya.parca(merkez(), Color("f7a52b"), 5, -40)
			vurul(3.0 * Oyun.hasar_carpani(), Vector2.ZERO, 0, false, true)
			if oldu: return
	if donuk > 0:                       # "Korkma!" tılsımı
		donuk -= delta
		yuru(Vector2.ZERO, delta)
		return
	if sersem > 0:
		sersem -= delta
		yuru(Vector2.ZERO, delta)
		return
	var o := dunya.oyuncu
	if o.oldu:
		poz = 0
		return
	var fark := dunya.hedef() - merkez()
	if atilma_h > 0:
		atilma_h -= delta
		yuru(atilma, delta)
		_iz -= delta
		if _iz <= 0:
			_iz = 0.05
			dunya.golge_iz(govde, global_position)
		if o.merkez().distance_to(merkez()) < yaricap + 9: o.hasar_al(b.get("carpma", 22) * guc, merkez(), 230)
		_plan_isle(delta)
		return
	if not plan.is_empty():
		yuru(Vector2.ZERO, delta)
		_plan_isle(delta)
		return
	denge = maxf(0, denge - 5 * delta)
	var oteki: Boss = dunya.boss if ikiz else dunya.ikiz
	var it := Vector2.ZERO
	var har := NpcZeka.boss_hareket(self, fark, fark.length())
	if is_instance_valid(oteki) and oteki != self and not oteki.oldu:          # ikizler üst üste binmez, sırayla saldırır
		var a := global_position - oteki.global_position
		if a.length() < 58: it = (a.normalized() if a.length() > 1 else Vector2.RIGHT) * 45.0
		bekle -= delta * (0.65 if not oteki.plan.is_empty() else 1.0) * float(har.bekle)
	else: bekle -= delta * float(har.bekle)
	yuru((har.yon * b.hiz * (1.2 if evre == 2 else 1.0) * float(har.hiz)) + it, delta)
	if bekle <= 0: _sec(fark.length())

func _plan_isle(delta: float) -> void:
	pt += delta * (1.2 if evre == 2 else 1.0) * (0.88 if Kit.mobil else 1.0)
	while not plan.is_empty() and pt >= plan[0][0]:
		plan.pop_front()[1].call()

func _adim(z: float, f: Callable) -> void:
	plan.append([z, f])

func _bitir(z: float, dinlen: float) -> void:
	_adim(z, func():
		poz = 0
		bekle = dinlen * (0.45 if son_nefes else (0.7 if evre == 2 else 1.0)))
	plan.sort_custom(func(x, y): return x[0] < y[0])

## Şu an seçilebilecek saldırılar; hiç boş dönmez.
func _secenek(uzak: float) -> Array:
	var s: Array = b.saldirilar.filter(func(a): return a != son_saldiri and (a != onceki or b.saldirilar.size() < 5))          # az saldırılı bossta sıra ezberlenmesin
	if uzak > 85: s = s.filter(func(a): return a not in ["cekic", "supur", "pence"])
	if get_tree().get_nodes_in_group("dusman").size() > 1: s.erase("cagir")          # yardımcılar ölmeden yenisi gelmez
	if s.is_empty(): s = b.saldirilar.filter(func(a): return a != "cagir")
	return s + ozel.secenek(uzak).filter(func(a): return a != son_saldiri) if ozel else s

func _sec(uzak: float) -> void:
	var l := _secenek(uzak)
	var yeni: String = NpcZeka.boss_saldiri_sec(self, l, uzak)
	if evre == 2 and ozel:                                   # ikinci evrenin yeni hareketi ilk sırada gösterilir
		var ilk := l.filter(func(a): return ozel.hamle.has(a) and not ozel.goruldu.has(a))
		if not ilk.is_empty(): yeni = ilk[0]
	onceki = son_saldiri
	son_saldiri = yeni
	pt = 0
	plan = []
	if ozel and ozel.hamle.has(son_saldiri): ozel.sec(son_saldiri)
	else: call("_s_" + son_saldiri)
	if son_nefes and son_saldiri not in ["halka", "sarmal"]:          # her saldırının altına seyrek bir halka
		_adim(0.5, func(): _halka(9, 66, 11, b.mermi, randf() * TAU))
		plan.sort_custom(func(x, y): return x[0] < y[0])

func _hazirlan() -> void:
	poz = 1
	Ses.cal("uyari", -10)

func _yon() -> Vector2: return (dunya.hedef() - merkez()).normalized()

func _ates(aci: float, hiz: float, h: float, ne: String) -> void:
	dunya.mermi(merkez(), Vector2.from_angle(aci) * hiz, h * guc, ne, false)

func _halka(n: int, hiz: float, h: float, ne: String, kay := 0.0) -> void:
	Ses.cal("buyu", -6)
	for i in n: _ates(TAU * i / n + kay, hiz, h, ne)

# --- Fısıltı ---
## Zikzak çizerek sürünür, geçtiği yerde zehir bırakır.
func _s_surun() -> void:
	var n := 4 if evre == 2 else 3
	var y: float = [-1.0, 1.0].pick_random()
	for k in n:
		var z := k * 0.72
		_adim(z, func():
			_hazirlan()
			atilma = _yon().rotated(y * (0.5 if k % 2 else -0.5) * (0.0 if k == n - 1 else 1.0)) * 250
			dunya.cizgi_uyari(merkez(), merkez() + atilma * 0.42, 22, 0.36))
		_adim(z + 0.38, func():
			poz = 2
			atilma_h = 0.32
			Ses.cal("yuvarlan", -4)
			dunya.tehlike(merkez(), 22, 0.7, 9 * guc, null, 2.0))
	_bitir(n * 0.72 + 0.1, 1.1)

## Yere düşen yasak meyveler: patlayınca tohum saçar.
func _s_elma() -> void:
	_hazirlan()
	var n := 7 if evre == 2 else 5
	for i in n:
		_adim(0.25 + i * 0.22, func():
			var p := dunya.hedef() + (Vector2.from_angle(randf() * TAU) * randf_range(25, 75) if i % 3 else Vector2.ZERO)
			dunya.tehlike(p, 18, 0.8, 14 * guc)
			_adim(pt + 0.8 * (1.2 if evre == 2 else 1.0), func():
				for j in 6: dunya.mermi(p, Vector2.from_angle(TAU * j / 6 + i) * 80, 10 * guc, b.mermi, false))
			plan.sort_custom(func(x, y): return x[0] < y[0]))
	_bitir(1.3 + n * 0.22, 0.9)

# --- Kayin ---
## Taşı atar; düştüğü yerde parçalanır.
func _s_kaya() -> void:
	for k in 1 + evre:
		var z := k * 0.95
		var yer := [Vector2.ZERO]
		_adim(z, func():
			_hazirlan()
			yer[0] = dunya.hedef()
			var h := dunya.tehlike(yer[0], 30, 0.8 / (1.2 if evre == 2 else 1.0), 24 * guc)
			h.tas = true
			h.birak = tur == "baba"
			h.atan = merkez() + Vector2(0, -34))
		_adim(z + 0.8, func():
			poz = 2
			for j in 8: dunya.mermi(yer[0], Vector2.from_angle(TAU * j / 8 + k * 0.4) * 105, 12 * guc, "tas", false))
	_bitir((1 + evre) * 0.95 + 0.2, 1.0)

## Kardeşinin kanı topraktan bağırır: oyuncunun üstünden geçen çizgiler.
func _s_ciglik() -> void:
	_hazirlan()
	Ses.cal("kukre", -10, 0.3)
	for k in 3 + evre:
		_adim(0.2 + k * 0.5, func():
			for j in evre:
				var y := Vector2.from_angle(randf() * PI)
				dunya.isin(dunya.hedef() - y * 170, y.angle(), 340, 9, 0.75, 17 * guc))
	_bitir(1.2 + (3 + evre) * 0.5, 0.9)

# --- Canavar ---
## Oyuncunun üstüne sıçrar; indiği yer önceden kızarır.
func _s_sicra() -> void:
	for k in 1 + evre:
		var z := k * 1.1
		var yer := [Vector2.ZERO]
		_adim(z, func():
			_hazirlan()
			yer[0] = dunya.hedef()
			dunya.tehlike(yer[0], 40, 0.85 / (1.2 if evre == 2 else 1.0), 21 * guc))
		_adim(z + 0.5, func():
			poz = 2
			atilma = (yer[0] - merkez()) / 0.3
			atilma_h = 0.3
			dev.zipla(0.3, 24)
			Ses.cal("agir", -2))
		if evre == 2: _adim(z + 0.9, func(): _halka(8, 85, 11, b.mermi, k * 0.4))
	_bitir((1 + evre) * 1.1 + 0.1, 1.2)

func _s_pence() -> void:
	for k in 2 + evre:
		var z := k * 0.5
		_adim(z, func():
			_hazirlan()
			dunya.tehlike(merkez() + _yon() * 26, 28, 0.42 / (1.2 if evre == 2 else 1.0), 17 * guc))
		_adim(z + 0.42, func():
			poz = 2
			dunya.kesik(self, _yon().angle(), 46, 150, 1.0 if k % 2 else -1.0, Color("f0e4c3"), Vector2(0, -16))
			atilma = _yon() * 90
			atilma_h = 0.06)
	_bitir((2 + evre) * 0.5 + 0.2, 0.9)

# --- Ceset Kulesi ---
## Dört yana çığlık; halkada tek boşluk var, oradan geç.
func _s_feryat() -> void:
	_hazirlan()
	Ses.cal("kukre", -4, 0.2)
	for k in 2 + evre:
		_adim(0.7 + k * 0.85, func():
			poz = 2 if k % 2 == 0 else 1
			Ses.cal("buyu", -6)
			var bosluk := _yon().angle() + randf_range(-0.9, 0.9)
			for i in 30:
				var a := TAU * i / 30
				if absf(angle_difference(a, bosluk)) > 0.34: _ates(a, 78, 13, b.mermi))
	_bitir(0.9 + (2 + evre) * 0.85, 1.0)

## Topraktan uzanan kollar, dışarı doğru yürür.
func _s_kollar() -> void:
	_hazirlan()
	var kay := _yon().angle()
	var n := 8 if evre == 2 else 6
	for i in range(1, 7):
		_adim(0.35 + i * 0.16, func():
			for j in n: dunya.tehlike(merkez() + Vector2.from_angle(kay + TAU * j / n + i * 0.09) * i * 25, 13, 0.5, 18 * guc))
	_adim(0.9, func(): poz = 2)
	_bitir(1.9, 0.9)

# --- Azazel ---
## Odayı şerit şerit yakan yazı: önce yatay, sonra dikey.
func _s_run() -> void:
	_hazirlan()
	var h := dunya.boss_alani
	for k in 1 + evre:
		_adim(0.2 + k * 1.05, func():
			var kay := randf() * 30
			if k % 2 == 0:
				for i in 5: dunya.isin(Vector2(h.position.x, h.position.y + 14 + kay + i * 52), 0, h.size.x, 13, 0.95, 20 * guc)
			else:
				for i in 6: dunya.isin(Vector2(h.position.x + 14 + kay + i * 54, h.position.y), PI / 2, h.size.y, 13, 0.95, 20 * guc))
	_adim(1.1, func(): poz = 2)
	_bitir(1.3 + (1 + evre) * 1.05, 0.9)

## Peşinden dönen büyüler.
func _s_gudum() -> void:
	_hazirlan()
	for i in (9 if evre == 2 else 6):
		_adim(0.6 + i * 0.2, func():
			poz = 2
			Ses.cal("buyu", -10)
			var m := dunya.mermi(merkez(), Vector2.from_angle(_yon().angle() + (1.3 if i % 2 else -1.3)) * 105, 12 * guc, "buyu", false)
			m.gudum = 1.5
			m.omur = 3.2)
	_bitir(1.0 + (9 if evre == 2 else 6) * 0.2, 1.2)

## Oyuncunun çevresine tek açığı olan bir mühür çizer, sonra ortasını patlatır: açıktan çık ya da halka sönünce yuvarlan.
func _s_muhur() -> void:
	_hazirlan()
	for k in evre:
		_adim(0.2 + k * 1.5, func():
			var m := dunya.hedef()
			var acik := randi() % 9
			for j in 9:
				if j != acik: dunya.tehlike(m + Vector2.from_angle(TAU * j / 9) * 46, 17, 0.8, 18 * guc)
			dunya.tehlike(m, 32, 1.35, 22 * guc))
		_adim(1.0 + k * 1.5, func(): poz = 2)
	_bitir(0.3 + evre * 1.5, 0.9)

# --- Nephilim ---
func _s_cekic() -> void:
	for k in (2 if evre == 2 else 1):
		var z := k * 1.05
		_adim(z, func():
			_hazirlan()
			var p := merkez() + _yon() * minf(34, merkez().distance_to(dunya.hedef()))
			dunya.tehlike(p, 38, 0.75 / (1.2 if evre == 2 else 1.0), 30 * guc))
		_adim(z + 0.75, func():
			poz = 2
			if evre == 2: _halka(10, 95, 13, b.mermi))
	_bitir(1.35 + (1.05 if evre == 2 else 0.0), 1.0)

func _s_supur() -> void:
	_hazirlan()
	dunya.tehlike(merkez(), 56, 0.7, 24 * guc, self)
	_adim(0.7 * (1.2 if evre == 2 else 1.0), func():
		poz = 2
		dunya.kesik(self, _yon().angle(), 56, 340, 1.0, Color("f7a52b"), Vector2(0, -16)))
	_bitir(1.3, 0.9)

func _s_hucum() -> void:
	for k in (3 if evre == 2 else 1):
		var z := k * 1.15
		_adim(z, func():
			_hazirlan()
			atilma = _yon() * 290
			dunya.cizgi_uyari(merkez(), merkez() + atilma * 0.6, 26, 0.5))
		_adim(z + 0.55, func():
			poz = 2
			atilma_h = 0.55
			Ses.cal("agir", -2))
	_bitir(1.5 + (2.3 if evre == 2 else 0.0), 1.1)

func _s_tas() -> void:
	_hazirlan()
	Ses.cal("kukre", -10)
	for i in (12 if evre == 2 else 7):
		_adim(0.2 + i * 0.16, func(): dunya.tehlike(dunya.hedef() + Vector2.from_angle(randf() * TAU) * randf_range(0, 55), 20, 0.85, 18 * guc).set("tas", tur == "baba" and i % 3 == 0))
	_bitir(0.8 + 0.16 * (12 if evre == 2 else 7), 1.0)

# --- Baal ---
func _s_isinlan() -> void:
	for k in (3 if evre == 2 else 2):
		var z := k * 1.0
		_adim(z, func():
			dunya.parca(merkez(), Color("5e4d8a"), 24, -20)
			Ses.cal("buyu", -6)
			dunya.golge_iz(govde, global_position)
			var o := dunya.oyuncu.global_position
			for _i in 12:
				var p := o + Vector2.from_angle(randf() * TAU) * 44
				if dunya.boss_alani.grow(-20).has_point(p):
					global_position = p
					break
			dev.vur(0.45)
			dunya.parca(merkez(), Color("d1503f"), 24, -20)
			poz = 1
			dunya.tehlike(merkez() + _yon() * 24, 36, 0.55 / (1.2 if evre == 2 else 1.0), 22 * guc))
		_adim(z + 0.55, func(): poz = 2)
	_bitir(1.0 * (3 if evre == 2 else 2) + 0.1, 1.0)

func _s_yelpaze() -> void:
	_hazirlan()
	var n := 7 if evre == 2 else 5
	for k in 3:
		_adim(0.55 + k * 0.42, func():
			poz = 2
			Ses.cal("ok", -6)
			for i in n: _ates(_yon().angle() + (i - (n - 1) / 2.0) * 0.24 + (0.12 if k % 2 else 0.0), 125, 13, b.mermi))
	_bitir(2.0, 0.9)

func _s_sarmal() -> void:
	_hazirlan()
	var kol := 2 + evre
	var kay := randf() * TAU
	var y: float = [-1.0, 1.0].pick_random()
	for i in 26:
		_adim(0.7 + i * 0.09, func():
			if i % 4 == 0: Ses.cal("buyu", -14)
			for j in kol: _ates(kay + y * i * 0.19 + TAU * j / kol, 88, 11 if tur == "baal" else 13, b.mermi))
	_bitir(3.6, 1.1)

func _s_alev() -> void:
	_hazirlan()
	for i in (14 if evre == 2 else 9):
		_adim(0.3 + i * 0.13, func():
			var h := dunya.boss_alani.grow(-14)
			var p := Vector2(randf_range(h.position.x, h.end.x), randf_range(h.position.y, h.end.y))
			dunya.tehlike(dunya.oyuncu.merkez() if i % 3 == 0 else p, 27, 0.9, 18 * guc, null, 0.0, true))
	_bitir(2.4, 0.8)

func _s_cagir() -> void:
	_hazirlan()
	Ses.cal("kukre", -8)
	_adim(0.8, func():
		poz = 2
		for s: int in [-1, 1]: dunya.dusman_ekle(b.cagir, global_position + Vector2(s * 34, 6), false).uyandir())
	_bitir(1.3, 0.8)

# --- Lucifer ---
func _s_halka() -> void:
	_hazirlan()
	for k in 3 + evre:
		_adim(0.7 + k * 0.5, func():
			poz = 2 if k % 2 else 1
			_halka(14, 92, 14, "buyu", k * 0.22))
	_bitir(1.4 + (3 + evre) * 0.5, 1.0)

func _s_kanat() -> void:
	for k in 2 + evre:
		var z := k * 0.95
		_adim(z, func():
			_hazirlan()
			atilma = _yon() * 330
			dunya.cizgi_uyari(merkez(), merkez() + atilma * 0.5, 24, 0.42))
		_adim(z + 0.45, func():
			poz = 2
			atilma_h = 0.45
			Ses.cal("agir", -2)
			if evre == 2: _halka(8, 80, 13, "buyu"))
	_bitir(0.95 * (2 + evre) + 0.3, 1.2)

func _s_isin() -> void:
	_hazirlan()
	for k in 2 + evre:
		_adim(0.2 + k * 0.85, func():
			var a := _yon().angle()
			for i in 6: dunya.isin(merkez(), a + TAU * i / 6, 230, 9, 0.8, 24 * guc))
	_bitir(1.5 + 0.85 * (1 + evre), 1.0)

func _s_yagmur() -> void:
	_s_tas()

func vurul(n: float, itme: Vector2, denge_h: float, kritik := false, sessiz := false) -> void:
	if oldu or not uyanik: return
	if ozel and n < 9999:
		n = ozel.hasar(n, sessiz)
		if n <= 0: return
	if sersem > 0 and not sessiz:
		n *= 1.6 + Oyun.stat("infaz")
		kritik = true
	if korun > 0 and n < 9999: n *= 0.2
	can -= n
	if n < 9999:                        # evre eşiği atlanmaz
		if evre == 1: can = maxf(can, can_en * 0.499)
		elif tur == "lucifer" and not son_nefes: can = maxf(can, can_en * 0.249)
	dunya.sayi(merkez() + Vector2(randf_range(-10, 10), -14), str(int(ceil(n))), Color("ffd84a") if kritik else Color("f0e4c3"))
	if not sessiz:
		parla()
		dev.vur(-0.07 if kritik else -0.035, clampf(itme.x * 0.0006, -0.08, 0.08), itme.limit_length(2))
		Ses.cal("kritik" if kritik else "isabet", -5)
		dunya.parca(merkez(), Color("a32c33"), 8, 0)
		if sersem <= 0:
			denge += denge_h
			if denge >= denge_esik and atilma_h <= 0:
				denge = 0
				denge_esik *= 1.1
				sersem = 2.4
				dev.vur(-0.25)
				plan = []
				if ozel: ozel.iptal()
				poz = 0
				bekle = 0.4
				dunya.sayi(merkez() + Vector2(0, -34), Dil.c("GUARD BROKEN"), Color("ffd84a"))
	if randf() < 0.4: dunya.gorsel.leke.ekle(position + Vector2(randf_range(-14, 14), 4), 6, Leke.KAN)
	if can <= 0: _ol()
	elif (evre == 1 and can < can_en * 0.5) or (tur == "lucifer" and not son_nefes and can < can_en * 0.25):
		if evre == 2: son_nefes = true
		evre = 2
		korun = 1.2
		sersem = 0
		atilma_h = 0
		plan = []
		if ozel: ozel.iptal()
		pt = 0
		poz = 1
		Ses.cal("kukre", 0, 0.02)
		dunya.sars(10)
		dunya.gorsel.evre("nefes" if son_nefes else tur, merkez())
		dev.vur(0.35)
		dunya.arayuz.soz(Dil.c("\"My brother hid behind an animal!\"") if son_nefes else Dil.c(b.sozler[1]))
		_halka(16, 70, 12, b.mermi)
		_bitir(1.2, 0.4)

## Arena etkisi: saldırısı yarıda kesilir.
func sersemle(sure: float) -> void:
	sersem = sure
	atilma_h = 0
	plan = []
	if ozel: ozel.iptal()
	poz = 0
	bekle = 0.4
	dunya.sayi(merkez() + Vector2(0, -34), Dil.c("STUNNED"), Color("ffd84a"))

func _ol() -> void:
	oldu = true
	can = 0
	remove_from_group("dusman")
	plan = []
	if ozel:
		ozel.iptal()
		ozel.queue_redraw()
	_poz_t = 0
	dunya.boss_oldu(self)
	eri(2.2, queue_free)

func _beden(delta: float) -> void:
	_poz_t += delta
	var yon := _yon() if dunya.oyuncu else Vector2.DOWN
	if poz != _poz_on:
		_poz_t = 0
		if poz == 1: dev.vur(-0.12)                                       # önce çöker, sonra yükselir
		elif poz == 2: dev.vur(-0.2, yon.x * 0.2, yon * 7)
		_poz_on = poz
	var s := dev.saat
	dev.yuksek = 3.0 + 2.0 * sin(s * 2.1) if tur in SUZULEN and not oldu and sersem <= 0 else 0.0
	if oldu:                                                             # diz çöker, titreyerek dağılır
		dev.hedef(-0.32 * minf(1.0, _poz_t / 1.6), sin(s * 3.0) * 0.06, Vector2(3.0 * signf(sin(s * 60.0)), 0))
	elif sersem > 0: dev.hedef(-0.1, sin(s * 3.4) * 0.12)
	elif atilma_h > 0: dev.hedef(0.1 * absf(atilma.normalized().y) - 0.05, atilma.normalized().x * 0.32)
	elif poz == 1:
		var e := 1.0 - exp(-4.0 * _poz_t)
		dev.hedef(0.09 * e, -yon.x * 0.1 * e, -yon * 4.0 * e + Vector2(0.8 * signf(sin(s * 55.0)) * e, 0))
	elif poz == 2: dev.hedef(-0.03, yon.x * 0.08, yon * 2.0)
	else:
		match tur:
			"kule": dev.hedef(0.02 * sin(s * 1.7), sin(s * 0.9) * 0.06)
			"fisilti": dev.hedef(0.02 * sin(s * 2.0), sin(s * 2.2) * 0.09)
			_: dev.hedef(0.025 * sin(s * 2.2), clampf(velocity.x / 900.0, -0.07, 0.07))
	if poz == 0 and atilma_h <= 0 and velocity.length() > 5:
		dev.yuru(velocity.length() * delta, 6.6)
		var bas := int(dev.adim) / 2
		if bas != _bas:
			_bas = bas
			if tur in AGIR and not oldu:
				dev.vur(-0.06, 0.05 if bas % 2 else -0.05)
				dunya.parca(global_position + Vector2(9 if bas % 2 else -9, 0), Color("8f7d6c"), 3, 0)
	dev.ilerle(delta)

func _draw() -> void:
	if sersem > 0 and not oldu: _yildizlar(-72, 18.0)

func _gorunum(delta: float) -> void:
	_beden(delta)
	queue_redraw()
	govde.frame = [int(dev.adim) % 4 if velocity.length() > 5 else int(dev.saat / 0.26) % 4, 4, 5][poz]
	# oyuncu arkada kalınca saydamlaş ki kaybolmasın
	var f := dunya.oyuncu.position - position if dunya.oyuncu else Vector2.ZERO
	govde.self_modulate.a = move_toward(govde.self_modulate.a, 0.5 if f.y < 0 and f.y > -66 and absf(f.x) < 34 else 1.0, 0.08)
	govde.modulate = Color(0.6, 0.6, 0.9) if sersem > 0 else (Color(1.5, 0.75, 0.85) if son_nefes else (Color(1.25, 0.9, 0.9) if evre == 2 else Color.WHITE))
	if ozel and not oldu:
		ozel.gorunum(govde)
		var acik := govde.visible and govde.modulate.a > 0.5          # gizlenen bossun yerini gölgesi ve ışığı ele vermesin
		for n in get_children(): if n is LightOccluder2D or n is PointLight2D or n.name == "Golge": n.visible = acik
