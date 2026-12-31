class_name Dusman
extends Canli
## Sıradan düşmanlar. Davranış farkı TUR tablosundan gelir.
## Döngü: UYKU -> TAKIP -> HAZIR (belirgin uyarı) -> SALDIRI -> TOPARLAN

enum D { UYKU, TAKIP, HAZIR, SALDIRI, TOPARLAN, SERSEM, HAMLE }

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
	# v1.0: her biri dövüşün sırasını değiştirir
	kok = {can = 38, hiz = 96, hasar = 15, menzil = 18, hazir = 0.7, topar = 1.7, denge = 20, ruh = 20, silah = -1, r = 6, stil = "kok"},
	tasci = {can = 74, hiz = 36, hasar = 20, menzil = 32, hazir = 0.75, topar = 1.2, denge = 44, ruh = 32, silah = -1, r = 7, stil = "ez", kalkan = true},
	agci = {can = 36, hiz = 50, hasar = 8, menzil = 130, hazir = 0.6, topar = 2.2, denge = 16, ruh = 24, silah = -1, r = 6, stil = "ag", isik = "a0b890"},
	emici = {can = 40, hiz = 52, hasar = 12, menzil = 130, hazir = 0.7, topar = 1.6, denge = 14, ruh = 34, silah = -1, r = 6, stil = "sifa", isik = "d05050"},
	yigin = {can = 90, hiz = 26, hasar = 18, menzil = 38, hazir = 0.7, topar = 1.2, denge = 50, ruh = 36, silah = -1, r = 9, stil = "atil", atil = 170, olunce = "bol"},
	yansi = {can = 44, hiz = 66, hasar = 14, menzil = 60, hazir = 0.45, topar = 1.0, denge = 16, ruh = 38, silah = -1, r = 6, stil = "atil", atil = 250, kopya = 2, isik = "9cc4dc"},
	davulcu = {can = 48, hiz = 44, hasar = 0, menzil = 150, hazir = 0.5, topar = 1.6, denge = 18, ruh = 34, silah = -1, r = 6, stil = "davul", isik = "f7a52b"},
	kanat = {can = 70, hiz = 58, hasar = 13, menzil = 140, hazir = 0.75, topar = 1.3, denge = 30, ruh = 50, silah = -1, r = 7, stil = "tuy", isik = "b9a2ff"},
	# vadi
	taslayan = {can = 46, hiz = 48, hasar = 14, menzil = 145, hazir = 0.65, topar = 1.3, denge = 18, ruh = 34, silah = -1, r = 6, stil = "tas"},
	tasbebek = {can = 54, hiz = 42, hasar = 16, menzil = 46, hazir = 0.5, topar = 1.1, denge = 60, ruh = 32, silah = -1, r = 6, stil = "atil", atil = 230, olunce = "tas", pusuda = 52.0},
	putparca = {can = 84, hiz = 0, hasar = 13, menzil = 140, hazir = 0.8, topar = 1.7, denge = 55, ruh = 40, silah = -1, r = 9, stil = "ufle", isik = "ff8a30"},
	rahip = {can = 38, hiz = 40, hasar = 12, menzil = 135, hazir = 0.7, topar = 1.3, denge = 16, ruh = 32, silah = 5, r = 6, stil = "buyu"},
}

## İlk karşılaşmada bir kez gösterilen ad ve ipucu (Oyun.tanidik).
const AD := {
	kok = ["The Root", "It comes from below. Step off the cracks."],
	tasci = ["The Stone Bearer", "His stone stops blows. Get behind him or break his guard."],
	agci = ["The Web Weaver", "Her webs slow you. Roll out."],
	emici = ["The Blood Drinker", "It heals the others. Kill it first."],
	yigin = ["The Heap of Corpses", "When it falls, it splits in two."],
	yansi = ["The Mirror", "Only the true one casts a shadow."],
	davulcu = ["The Drummer", "His drum drives the others faster."],
	kanat = ["Broken Wing", "It vanishes and appears behind you."],
	taslayan = ["The Stoner", "The stone comes from above. Move, then send it back."],
	tasbebek = ["The Stone Baby", "It lies still until you are near, and bursts when it breaks."],
	putparca = ["The Shard of Baal", "It cannot move. Stand beside its mouth, not before it."],
}
const YAYILAN := ["etimmu", "akrep", "yilan", "sarmasik", "karga", "kurt", "mantar", "ceset", "kor", "kok", "agci", "yigin", "golge", "tasbebek", "putparca"]          # ölünce devrilmez, yere yayılır
const BUYU_MESAFE := 110.0       # şifacı ve davulcunun erişimi

@onready var govde: Sprite2D = $Govde
@onready var el: Node2D = $El
@onready var silah_s: Sprite2D = $El/Silah

var _golgelik: LightOccluder2D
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
var kucuk := false               # ceset yığınından kopan parça
var sahte := false               # aynanın kopyası
var kopyalar: Array = []
var pusudan := false             # pusu dalgasından geldi
var cosku := 0.0                 # davul: hızlı
var _kopya_t := 0.0
var _hasta: Dusman               # şifacının seçtiği
var hamle: BekciHamle            # türün ikinci hareketi

func kur(d: Dunya, ne: String, el_it: bool) -> void:
	dunya = d
	tur = ne
	elit = el_it

## Av laneti; lanetli sandık açılınca uyuyanlara da işler.
func avla() -> void:
	v = v.duplicate()
	v.hazir /= 1.2
	v.hiz *= 1.2

func _ready() -> void:
	add_to_group("dusman")
	v = TUR[tur]
	if Kit.mobil:                       # dokunmatikte tepki payı
		v = v.duplicate()
		v.hazir *= 1.2
	if "av" in Oyun.lanetler: avla()
	if kucuk:
		v = v.duplicate()
		v.merge({can = v.can * 0.35, hasar = v.hasar * 0.6, hiz = v.hiz * 2.0, ruh = v.ruh * 0.25, r = 6, denge = 14, olunce = "", hazir = v.hazir * 0.75}, true)
	if sahte:
		v = v.duplicate()
		v.merge({can = 1, hasar = v.hasar * 0.5, ruh = 0}, true)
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
	if kucuk: scale = Vector2(0.65, 0.65)
	if not sahte: _golgelik = Isik.golgelik(self, yaricap - 1)
	if sahte: $Golge.visible = false                 # tek ipucu: sahtenin gölgesi yok
	if elit:
		scale = Vector2(1.25, 1.25)
		govde.self_modulate = Color(1.25, 0.85, 0.75)
	bakis = Vector2.from_angle(randf() * TAU)
	var y := "res://scripts/bekci_%s.gd" % tur
	if not sahte and not kucuk and ResourceLoader.exists(y):
		hamle = load(y).new()
		hamle.d = self
		hamle.dunya = dunya
		hamle.kalan = randf_range(1.5, 4.0)
		dunya.alt.add_child(hamle)
		tree_exiting.connect(hamle.queue_free)

func merkez() -> Vector2: return global_position + Vector2(0, -yaricap)

func uyandir() -> void:
	if durum == D.UYKU:
		_gec(D.TAKIP)
		_bekle = randf_range(0.1, 0.5)
		dev.vur(0.16)
		dev.zipla(0.2, 4)
		if Oyun.tani(tur) and AD.has(tur): dunya.arayuz.bildir(Dil.c(AD[tur][0]) + ": " + Dil.c(AD[tur][1]), Color("f3cf72"), 6.0)

func gomulu() -> bool: return v.stil == "kok" and durum in [D.UYKU, D.TAKIP, D.HAZIR]
func yardimci() -> bool: return v.stil in ["sifa", "davul"]

func _gec(d: D) -> void:
	if hamle and durum == D.HAMLE: hamle.kapat()
	durum = d
	t = 0.0
	vurdu = false

func _physics_process(delta: float) -> void:
	if oldu: return
	t += delta
	_bar_t -= delta
	_bekle -= delta
	if cosku > 0:
		cosku -= delta
		if durum == D.HAZIR: t += delta * 0.25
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
		_gorunum(0.0)
		return
	var h := dunya.hedef()                  # oyuncu ya da taş bebek
	var fark := h - merkez()
	var uzak := fark.length()
	var b := dunya.kural
	var gorur := uzak < (b.gorus() if b else 170.0) and dunya.gorus(merkez(), h)
	match durum:
		D.UYKU:
			yuru(Vector2.ZERO, delta)
			if gorur and uzak < minf(v.get("pusuda", 999.0), b.fark_etme() if b else 125.0) and not o.oldu:
				uyandir()
				for d in get_tree().get_nodes_in_group("dusman"):       # yakındakileri de uyandır
					if d is Dusman and d.global_position.distance_to(global_position) < 70: d.uyandir()
		D.TAKIP: _takip(fark, uzak, gorur, delta)
		D.HAZIR:
			yuru(Vector2.ZERO, delta)
			if v.has("kalkan"): _agir_don(fark, delta)
			elif t < v.hazir * 0.7: bakis = bakis.slerp(fark.normalized(), 0.15).normalized()
			if t >= v.hazir:
				_gec(D.SALDIRI)
				_vurus()
		D.SALDIRI: _saldiri(delta)
		D.HAMLE: if not hamle.ilerle(delta): _gec(D.TOPARLAN)
		D.TOPARLAN:
			yuru(Vector2.ZERO, delta)
			if t >= v.topar: _gec(D.TAKIP)
		D.SERSEM:
			yuru(Vector2.ZERO, delta)
			if t >= 1.5:
				denge = 0
				_gec(D.TAKIP)
	_gorunum(delta)
	queue_redraw()

func _takip(fark: Vector2, uzak: float, gorur: bool, delta: float) -> void:
	denge = maxf(0, denge - 6 * delta)
	if dunya.oyuncu.oldu:
		yuru(Vector2.ZERO, delta)
		return
	if gorur:
		if v.has("kalkan"): _agir_don(fark, delta)
		else: bakis = fark.normalized()
	if v.has("kopya") and not sahte:
		_kopya_t -= delta
		if gorur and _kopya_t <= 0 and not kopyalar.any(func(k): return is_instance_valid(k) and not k.oldu):
			_kopya_t = 11.0
			_kopyala()
	if v.stil == "sifa" and _bekle <= 0 and _hasta_bul():
		Ses.cal("uyari", -16)
		_gec(D.HAZIR)
		return
	var yon := Vector2.ZERO
	var uzaktan: bool = v.stil in ["ok", "buyu", "gudum", "alev", "halka", "ag", "sifa", "davul", "tuy", "tas", "ufle"]
	var yoldas_say := 0
	var saldiran_say := dunya.saldiran_sayisi()
	for d in get_tree().get_nodes_in_group("dusman"):
		if d is Dusman and d != self and not d.oldu and d.global_position.distance_to(global_position) < 110.0:
			yoldas_say += 1
	var karar := NpcZeka.dusman_karar(self, uzak, uzaktan, yoldas_say, saldiran_say) if (gorur and not sahte) else {eylem = -1, baski = 0.0}
	if gorur:
		match int(karar.eylem):
			NpcZeka.Eylem.KUSAT_SOL:
				yon = (fark.normalized() * (0.45 if uzak > v.menzil * 0.75 else -0.15) + fark.orthogonal().normalized() * 0.85)
			NpcZeka.Eylem.KUSAT_SAG:
				yon = (fark.normalized() * (0.45 if uzak > v.menzil * 0.75 else -0.15) - fark.orthogonal().normalized() * 0.85)
			NpcZeka.Eylem.MESAFE_AC:
				yon = -fark.normalized() + fark.orthogonal().normalized() * _daire * 0.65
			NpcZeka.Eylem.BASKI_SALDIR:
				yon = fark.normalized() if uzak > v.menzil * 0.55 else fark.orthogonal().normalized() * signf(_daire) * 0.35
			NpcZeka.Eylem.KOORDINE_BEKLE:
				yon = fark.orthogonal().normalized() * signf(_daire) * 0.55 if uzak < 85.0 else fark.normalized() * 0.5
			_:
				if uzaktan and uzak < (95 if yardimci() else 65): yon = -fark.normalized() + fark.orthogonal().normalized() * _daire
				elif uzak > v.menzil * 0.8: yon = fark.normalized() if uzak < 60 else dunya.akis_yon(global_position)
				elif _bekle > 0: yon = fark.orthogonal().normalized() * signf(_daire) * 0.5
		if uzak > 78.0 and int(karar.eylem) in [NpcZeka.Eylem.YAKLAS, NpcZeka.Eylem.BASKI_SALDIR]:
			yon = dunya.akis_yon(global_position)
	else:
		yon = dunya.akis_yon(global_position)
		if yon != Vector2.ZERO: bakis = yon
	for d in get_tree().get_nodes_in_group("dusman"):                      # birbirinin içine girme
		var f: Vector2 = global_position - d.global_position
		if d != self and f.length() < 16 and f.length() > 0.1: yon += f.normalized() * 0.7
	var hiz_carpan := (1.35 if cosku > 0 else 1.0) * (1.12 if float(karar.baski) > 0.45 else 1.0)
	yuru(yon.limit_length(1.0) * v.hiz * hiz_carpan, delta)
	if float(karar.baski) > 0.45 and _bekle > 0.0:
		_bekle = maxf(0.0, _bekle - delta * 0.75)
	if hamle and _bekle <= 0:
		hamle.kalan -= delta
		if (yardimci() or saldiran_say < 3) and hamle.dene(uzak, gorur):
			_gec(D.HAMLE)
			return
	if gorur and uzak < v.menzil and _bekle <= 0:
		if v.stil == "davul" and _yoldaslar().is_empty(): return            # tek başına kalan davulcu yalnız kaçar
		var firsat_saldiri := float(karar.baski) > 0.55 and saldiran_say < 4
		if v.stil == "savur" or v.stil == "ez" or yardimci() or saldiran_say < 3 or firsat_saldiri:
			Ses.cal("uyari", -16)
			_ikinci = false
			if v.has("arkana") and randf() < 0.5:                         # gölge: yanında belirip oradan atılır
				_isinlan(dunya.oyuncu.position, 36, 50)
				bakis = (dunya.hedef() - merkez()).normalized()
			if v.stil == "tuy" and randf() < 0.6:
				_arkaya()
				bakis = (dunya.hedef() - merkez()).normalized()
			_gec(D.HAZIR)

## Taş taşıyan yavaş döner: arkasına geçilebilsin.
func _agir_don(fark: Vector2, delta: float) -> void: bakis = bakis.rotated(clampf(bakis.angle_to(fark), -1.9 * delta, 1.9 * delta))

func _yoldaslar() -> Array:
	return get_tree().get_nodes_in_group("dusman").filter(func(d): return d is Dusman and d != self and not d.oldu and not d.yardimci() and d.durum != D.UYKU and d.global_position.distance_to(global_position) < BUYU_MESAFE)

func _hasta_bul() -> bool:
	_hasta = null
	var az := 0.75
	for d in _yoldaslar():
		if not d.sahte and d.can / d.can_en < az and dunya.gorus(merkez(), d.merkez()):
			az = d.can / d.can_en
			_hasta = d
	return _hasta != null

func _arkaya() -> void:
	var o := dunya.oyuncu
	var p := o.position - o.bakis.normalized() * 54
	if dunya.duvar_mi(p) or not dunya.gorus(o.merkez(), p + Vector2(0, -6)):
		_isinlan(o.position, 45, 70)
		return
	dunya.parca(merkez(), Color("6f55c8"), 14, -20)
	position = p
	dev.vur(0.4)
	dunya.parca(merkez(), Color("6f55c8"), 14, -20)

## Ayna: iki sahte çıkar, sonra hangisinin gerçek olduğu karışsın diye yer değiştirir.
func _kopyala() -> void:
	kopyalar = []
	var yer := [position]
	for i in v.kopya:
		var p := position + Vector2.from_angle(TAU * (i + randf() * 0.4) / v.kopya) * 30
		if dunya.duvar_mi(p) or not dunya.gorus(merkez(), p + Vector2(0, -6)): p = position + Vector2(randf_range(-6, 6), randf_range(-6, 6))
		yer.append(p)
	yer.shuffle()
	position = yer.pop_back()
	for p: Vector2 in yer:
		var k := dunya.dusman_ekle(tur, p, false, {sahte = true})
		k.uyandir()
		k._bekle = randf_range(0.4, 1.4)
		kopyalar.append(k)
	_bekle = randf_range(0.6, 1.4)
	dunya.halka(merkez(), 34, Color("9cc4dc"))
	Ses.cal("buyu", -12)

## Oyuncunun çevresinde, yürünür bir noktada belir.
func _isinlan(p: Vector2, az: float, cok: float) -> void:
	for _i in 14:
		var y := p + Vector2.from_angle(randf() * TAU) * randf_range(az, cok)
		if not dunya.duvar_mi(y) and dunya.gorus(p + Vector2(0, -6), y + Vector2(0, -6)):
			dunya.parca(merkez(), Color("6f55c8"), 14, -20)
			position = y
			dev.vur(0.4)
			dunya.parca(merkez(), Color("6f55c8"), 14, -20)
			return

func _vurus() -> void:
	_vurus_pozu()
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
		"kok":
			Ses.cal("sarsinti", -9)
			dunya.parca(merkez(), Color("6d3e30"), 16, 0)
			if dunya.oyuncu.merkez().distance_to(merkez()) < 25: _isabet(170)
		"tas":
			Ses.cal("savur", -9)
			var h := dunya.tehlike(dunya.hedef(), 19, 0.8, hasar)
			h.tas = true
			h.atan = merkez() + Vector2(0, -10)
		"ufle":
			Ses.cal("ocak", -14)
			for i in 6: dunya.mermi(merkez() + bakis * 10, bakis.rotated((i - 2.5) * 0.17) * (88 if i % 2 else 122), hasar, "alev", false)
		"ag":
			Ses.cal("ok", -12)
			dunya.tehlike(dunya.hedef(), 22, 0.65, hasar).ag = true
		"sifa":
			if is_instance_valid(_hasta) and not _hasta.oldu:
				var n: float = _hasta.can_en * (0.1 if _hasta.elit else 0.25)
				_hasta.can = minf(_hasta.can_en, _hasta.can + n)
				_hasta._bar_t = 3.0
				Ses.cal("ic", -12)
				dunya.sayi(_hasta.merkez(), "+%d" % n, Color("9fe07a"))
				dunya.parca(_hasta.merkez(), Color("d1503f"), 14, -30)
			else:
				Ses.cal("buyu", -10)
				for i in 2: dunya.mermi(merkez() + bakis * 8, bakis.rotated((i - 0.5) * 0.24) * 115, hasar, "kan", false)
			_hasta = null
			_bekle = 0.9
		"davul":
			Ses.cal("sarsinti", -12)
			dunya.halka(merkez(), BUYU_MESAFE, Color("f7a52b"))
			for d in _yoldaslar(): d.cosku = 3.6
			_bekle = 1.2
		"tuy":
			Ses.cal("savur", -8)
			for i in 5: dunya.mermi(merkez() + bakis * 8, bakis.rotated((i - 2) * 0.24) * 135, hasar, "tuy", false)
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
	if durum == D.UYKU and not sessiz and dunya.kural and dunya.kural.gizli():          # uzun ottan ilk darbe
		n *= 2.0
		kritik = true
	uyandir()
	var infaz := durum == D.SERSEM and not sessiz
	if gomulu() and not sessiz:                                           # toprağın altındayken az işler
		n *= 0.35
		denge_h = 0
	if v.has("kalkan") and durum in [D.TAKIP, D.HAZIR] and itme.length() > 1 and itme.normalized().dot(bakis) < -0.35:
		n *= 0.2
		itme *= 0.3
		Ses.cal("red", -10)
		dunya.parca(merkez() + bakis * 9, Color("9a97a3"), 6, 0)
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
		dev.vur(-0.2 if kritik else -0.13, clampf(itme.x * 0.0022, -0.3, 0.3), (itme * 0.03).limit_length(5))
		Ses.cal("kritik" if kritik else "isabet", -5)
		dunya.parca(merkez(), Color("c9b795") if tur in ["asker", "okcu", "rahip"] else Color("a32c33"), 8, 0)
		denge += denge_h
		if denge >= v.denge * (1.6 if elit else 1.0) and not infaz and durum != D.SERSEM:
			_gec(D.SERSEM)
			dunya.sayi(merkez() + Vector2(0, -12), Dil.c("GUARD BROKEN"), Color("ffd84a"))
		elif durum == D.HAZIR and yaricap < 8 and not elit and not v.has("kalkan") and not gomulu() and t < v.hazir * 0.5: _gec(D.TAKIP)
	if not sessiz and not sahte and tur not in Leke.KURU: dunya.gorsel.leke.ekle(position + itme.limit_length(9), 5 if can > 0 else 10, Leke.KAN)
	if can <= 0: _ol()

func _ol() -> void:
	oldu = true
	if hamle: hamle.kapat()
	remove_from_group("dusman")
	if sahte:                                                             # dağılır: ruh da ganimet de yok
		Ses.cal("testi", -12)
		dunya.parca(merkez(), Color("9cc4dc"), 18, 0)
		dev.vur(0.4)
		eri(0.2, queue_free)
		return
	for k in kopyalar: if is_instance_valid(k) and not k.oldu: k._ol()
	Ses.cal("dusman_ol", -8)
	if not kucuk: Oyun.oldurulen[tur] = int(Oyun.oldurulen.get(tur, 0)) + 1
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
	elif v.get("olunce", "") == "tas":
		for i in 6: dunya.mermi(merkez(), Vector2.from_angle(TAU * i / 6 + 0.3) * 80, hasar * 0.7, "tas", false)
		dunya.tas_birak.call_deferred(position)
	elif v.get("olunce", "") == "bol" and not (dunya.boss and dunya.kat_bitti): dunya.bol.call_deferred(tur, position, pusudan)
	if not kucuk: dunya.ganimet_dusur(self)
	el.visible = false
	queue_redraw()
	dev.yikil(signf(itilme.x) if absf(itilme.x) > 1 else -signf(bakis.x + 0.01), tur not in YAYILAN)
	create_tween().tween_property($Golge, "modulate:a", 0.0, 0.4)
	create_tween().tween_callback(eri.bind(0.34, queue_free)).set_delay(0.2)          # önce düşer, sonra dağılır

## Vuruş karesi: beden hazırlıktan saldırıya bir anda geçer, yay toparlar.
func _vurus_pozu() -> void:
	var s := signf(bakis.x + 0.01)
	match v.stil:
		"savur": dev.vur(0.1, s * 0.35, bakis * 5)
		"ez": dev.vur(-0.42, s * 0.25, bakis * 5)
		"atil":
			dev.vur(0.12, s * 0.45, bakis * 4)
			dev.zipla(0.24, 5)
		"ok", "ag", "tuy", "tas", "ufle": dev.vur(-0.06, -s * 0.12, -bakis * 4)          # geri teper
		"kok": dev.vur(0.4)
		"davul": dev.vur(-0.3)
		_: dev.vur(-0.2, s * 0.3, bakis * 3)

## Duruma göre yayların hedefi. Hazırlık bedenden de okunur, renk tek ipucu değildir.
func _beden(delta: float) -> void:
	var s := signf(bakis.x + 0.01)
	dev.hedef()
	dev.boy = 1.0
	dev.bat = 0.0
	match durum:
		D.TAKIP: dev.hedef(0.0, clampf(velocity.x / 420.0, -0.2, 0.2))
		D.HAZIR:
			var k: float = clampf(t / v.hazir, 0, 1)
			var e := 1.0 - (1.0 - k) * (1.0 - k)
			match v.stil:
				"savur": dev.hedef(-0.08 * e, -s * 0.28 * e, -bakis * 3.0 * e)
				"ez": dev.hedef(0.16 * e, -s * 0.18 * e, -bakis * 2.0 * e)
				"atil": dev.hedef(-0.24 * e, -s * 0.16 * e, -bakis * 4.0 * e)
				"ok", "ag", "tuy", "tas", "ufle": dev.hedef(0.0, -s * 0.18 * e, -bakis * 1.5 * e)
				"davul": dev.hedef(0.14 * absf(sin(t * 16.0)))
				"patlak":
					dev.boy = 1.0 + 0.35 * k * k + 0.05 * sin(t * (14.0 + 26.0 * k))
				_: dev.hedef(0.14 * e, 0.0, Vector2(0, -3.0 * e))
			if k > 0.65 and v.stil != "patlak": dev.kay_h.x += 1.6 * signf(sin(t * 70.0))
		D.SALDIRI:
			dev.hedef(0.0, s * 0.3, bakis * 3)
			if v.stil == "kok":                                            # topraktan dik fırlar
				dev.hedef(0.12)
				dev.bat = 0.85 * maxf(0, 1.0 - t / 0.08)
		D.TOPARLAN:
			var k: float = 1.0 - clampf(t / v.topar, 0, 1)
			dev.hedef(-0.05 * k, s * 0.14 * k)          # soluklanır: vurmanın tam vakti
			if v.stil == "kok": dev.bat = clampf(1.0 - (v.topar - t) / 0.22, 0, 0.9)
		D.SERSEM: dev.hedef(-0.1, sin(dev.saat * 4.0) * 0.16)
	if delta > 0:
		if durum == D.TAKIP and velocity.length() > 12: dev.yuru(velocity.length() * delta, maxf(4.5, v.hiz / 15.0))
		dev.ilerle(delta)

func _gorunum(delta: float) -> void:
	_beden(delta)
	govde.flip_h = bakis.x < 0
	govde.frame = 4 + int(dev.adim) % 6 if velocity.length() > 12 and durum == D.TAKIP else int(dev.saat / (0.34 if durum in [D.UYKU, D.SERSEM] else 0.23)) % 4
	govde.modulate = Color(0.6, 0.6, 0.85) if durum == D.SERSEM or donuk > 0 else (Color(1.5, 1.15, 1.0) if durum == D.HAZIR else Color.WHITE)
	if v.has("pusuda") and durum == D.UYKU:                               # taş gibi yatar
		govde.frame = 0
		govde.modulate = Color(0.72, 0.72, 0.78)
	if cosku > 0 and durum in [D.TAKIP, D.TOPARLAN]: govde.modulate = Color(1.35, 1.1, 0.75)
	if durum == D.HAMLE: hamle.gorunum()
	if v.stil == "kok":
		govde.visible = not gomulu()
		if _golgelik: _golgelik.visible = govde.visible          # gölgesi gömülü olanı ele vermesin
		$Golge.visible = govde.visible
	elif v.stil == "tuy" and durum == D.HAZIR: govde.modulate.a = minf(1.0, t / 0.3)          # gölgeden belirir
	var a := bakis.angle()
	if v.stil in ["savur", "ez"]:
		if durum == D.HAZIR: a -= 1.9 * ease(minf(1, t / (v.hazir * 0.6)), 0.4)
		elif durum == D.SALDIRI: a += lerpf(-1.9, 1.0, minf(1, t / 0.1))
		elif durum == D.TOPARLAN: a += lerpf(1.0, 0.4, minf(1, t / 0.5))
		else: a += 0.4 * signf(bakis.x + 0.01)
	el.rotation = a
	el.position = Vector2(0, -8 if yaricap < 8 else -12) + Vector2.from_angle(a) * (5 if yaricap < 8 else 11) + govde.position
	el.scale.y = -1.0 if absf(wrapf(a, -PI, PI)) > PI / 2 else 1.0

func _draw() -> void:
	if oldu: return
	if gomulu(): _catlak()
	if v.has("kalkan") and durum in [D.TAKIP, D.HAZIR]: draw_arc(Vector2(0, -yaricap), 13, bakis.angle() - 0.9, bakis.angle() + 0.9, 9, Color(0.85, 0.85, 0.95, 0.4), 2.0)
	if durum == D.SERSEM: _yildizlar(-30.0 if yaricap < 8 else -40.0, 8.0)
	if durum == D.HAZIR:                                                   # yerde saldırı uyarısı
		var k: float = t / v.hazir
		var m := Vector2(0, -yaricap)
		if v.stil == "savur": draw_colored_polygon(Dunya.yay(m, bakis.angle(), v.menzil * (0.4 + 0.6 * k), v.aci), Color(1, 0.25, 0.15, 0.22))
		elif v.stil == "ez":
			draw_circle(m + bakis * 20, 27, Color(1, 0.25, 0.15, 0.15))
			draw_circle(m + bakis * 20, 27 * k, Color(1, 0.25, 0.15, 0.22))
		elif v.stil == "patlak": draw_circle(m, 32 * k, Color(1, 0.25, 0.15, 0.25))
		elif v.stil == "kok":
			draw_circle(m, 22, Color(1, 0.25, 0.15, 0.15))
			draw_circle(m, 22 * k, Color(1, 0.25, 0.15, 0.22))
		elif v.stil == "sifa" and is_instance_valid(_hasta): draw_line(m, m.lerp(to_local(_hasta.merkez()), k), Color(0.95, 0.3, 0.3, 0.7), 2.0)
		elif v.stil == "davul": draw_arc(m, 10 + 14 * k, 0, TAU, 24, Color(1, 0.7, 0.2, 0.6), 1.0)
		else: draw_line(m, m + bakis * minf(v.menzil, 60) * k, Color(1, 0.35, 0.2, 0.4), 1.0)
	if _bar_t > 0 or elit:
		var u := -26.0 if yaricap < 8 else -36.0
		draw_rect(Rect2(-9, u, 18, 3), Color("120c14"))
		draw_rect(Rect2(-8, u + 1, 16 * maxf(0, can / can_en), 1), Color("ffb03a") if elit else Color("d1503f"))

## Köke ait yer işareti: kabaran toprak ve çatlaklar.
func _catlak() -> void:
	var s := sin(Time.get_ticks_msec() * 0.012) if durum != D.UYKU else 0.0
	draw_set_transform(Vector2(0, -2), 0, Vector2(1, 0.55))
	draw_circle(Vector2.ZERO, 8 + s, Color("3d2322"))
	draw_circle(Vector2(0, -2), 5.5 + s, Color("6d3e30"))
	draw_set_transform(Vector2.ZERO)
	for i in 5:
		var y := Vector2.from_angle(i * TAU / 5 + 0.4) * Vector2(1, 0.6)
		draw_polyline(PackedVector2Array([y * 6, y.rotated(0.25) * 10, y * (14 + s)]), Color("120c14"), 1.0)
