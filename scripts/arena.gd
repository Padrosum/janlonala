class_name Arena
extends Node2D
## Boss odaları: bölge başına elle çizilmiş 20x15 harita (arena_harita.gd), zemin resmi, dekor ve dövüşü etkileyen tek bir kural.
## Resimler tools/arena_uret.py'den gelir. Kapı üstten açılmaz (Zindan._agac); kapı-merkez hattını koridor zaten açar.

## büyük dekor: [resim, taban noktası]; tane: [renk, adet, hız, yerçekimi]; isik: [[nokta, renk, güç, boy], ...]
const BILGI := {
	fisilti = {ad = "THE FOOT OF THE TREE", ipucu = "The low fruit still heals", buyuk = ["agac", Vector2(160, 64)], tane = [Color("d8a0b8"), 16, 9.0, 6.0], isik = [[Vector2(160, 40), Color("b8e090"), 0.8, 1.6], [Vector2(168, 140), Color("90c080"), 0.45, 1.8]]},
	kayin = {ad = "THE BLOODED FIELD", ipucu = "Let his charge meet the stones", tane = [Color("c4a160"), 22, 26.0, 0.0], isik = [[Vector2(168, 115), Color("e0a050"), 0.55, 1.9]]},
	canavar = {ad = "THE CLEARING", ipucu = "Keep out of the thorns", tane = [Color("a3b956"), 14, 7.0, -3.0], isik = [[Vector2(168, 118), Color("a8c8c0"), 0.65, 1.7]]},
	nephilim = {ad = "THE TOP OF THE TOWER", ipucu = "The tower will not hold for long", tane = [Color("9c7a70"), 18, 6.0, 20.0], isik = [[Vector2(160, 38), Color("e06050"), 0.6, 0.9], [Vector2(168, 120), Color("d0a090"), 0.5, 1.7]]},
	kule = {ad = "THE RIVER OF BLOOD", ipucu = "The blood holds your feet", tane = [Color("a32c33"), 20, 6.0, -12.0], isik = [[Vector2(80, 120), Color("e03040"), 0.5, 1.3], [Vector2(240, 120), Color("e03040"), 0.5, 1.3]]},
	azazel = {ad = "THE CIRCLE OF THE LESSON", ipucu = "Stand on the burning seal and break it", tane = [Color("c5b0ff"), 22, 5.0, -16.0], isik = [[Vector2(168, 120), Color("9a7af0"), 0.7, 1.8]]},
	baal = {ad = "THE MOUTH OF THE HEARTH", ipucu = "The grates breathe in turn", buyuk = ["ocak_agzi", Vector2(168, 34)], tane = [Color("ffa040"), 28, 10.0, -26.0], isik = [[Vector2(168, 30), Color("ff8030"), 1.2, 1.4], [Vector2(168, 130), Color("e08040"), 0.4, 1.8]]},
	baba = {ad = "THE BURNED STATUE", ipucu = "Strike the fallen stones back at him", buyuk = ["yanmis_heykel", Vector2(168, 34)], tane = [Color("b0a89c"), 24, 9.0, 10.0], isik = [[Vector2(168, 22), Color("ff7a30"), 1.0, 1.1], [Vector2(168, 130), Color("d8b890"), 0.55, 1.8]]},
	lucifer = {ad = "THE THRONE IN SHADOW", ipucu = "The shadow closes in as he falls", buyuk = ["taht", Vector2(168, 36)], tane = [Color("cfe0ff"), 26, 4.0, 9.0], isik = [[Vector2(168, 24), Color("a0b8ff"), 0.9, 1.1], [Vector2(168, 120), Color("7088e0"), 0.6, 1.7]]},
	# yan dövüşler (Oyun.EK)
	semyaza = {ad = "THE CHAINED WATCH", ipucu = "His chain can be caught on the pillars", tane = [Color("b8c4e0"), 18, 6.0, -5.0], isik = [[Vector2(168, 120), Color("a0b0e0"), 0.6, 1.8]]},
	tufan = {ad = "THE LAST DRY GROUND", ipucu = "The water rises. Find the high stones", tane = [Color("a0c8e0"), 30, 8.0, 40.0], isik = [[Vector2(168, 120), Color("70a8c8"), 0.65, 1.9]]},
	yokluk = {ad = "WHERE NOTHING IS", ipucu = "It wears the shapes you have broken", tane = [Color("e8e8ff"), 14, 3.0, -4.0], isik = [[Vector2(168, 120), Color("c0c0e8"), 0.6, 1.8]]},
	# yalnız düello (DuelloHarita)
	avlu = {ad = "THE COURT OF DAWN", ipucu = "", tane = [Color("f0dcb0"), 16, 6.0, -5.0], isik = [[Vector2(184, 120), Color("ffe0b0"), 0.45, 2.0]]},
	havuz = {ad = "THE STILL WATER", ipucu = "", tane = [Color("c0f0c0"), 18, 6.0, -4.0], isik = [[Vector2(184, 120), Color("80d8d0"), 0.6, 1.3]]},
	kopru = {ad = "THE BROKEN BRIDGE", ipucu = "", tane = [Color("a8b8ff"), 22, 8.0, -10.0], isik = [[Vector2(72, 120), Color("90a0ff"), 0.45, 1.3], [Vector2(296, 120), Color("90a0ff"), 0.45, 1.3]]},
	kitaplik = {ad = "THE SILENT LIBRARY", ipucu = "", tane = [Color("e8c890"), 14, 4.0, 3.0], isik = [[Vector2(184, 48), Color("ffb060"), 0.8, 1.0], [Vector2(184, 160), Color("ffb060"), 0.8, 1.0]]},
	kum = {ad = "THE RING OF SAND", ipucu = "", tane = [Color("e0c080"), 22, 22.0, 0.0], isik = [[Vector2(184, 120), Color("ffd090"), 0.4, 2.0]]},
}
const DIKEN: Array[Vector2i] = [Vector2i(2, 6), Vector2i(1, 7), Vector2i(8, 1), Vector2i(9, 1), Vector2i(12, 1), Vector2i(13, 1), Vector2i(17, 8), Vector2i(18, 8), Vector2i(17, 9), Vector2i(3, 11), Vector2i(4, 11), Vector2i(4, 12), Vector2i(14, 12), Vector2i(15, 12), Vector2i(7, 13)]
const MUHUR: Array[Vector2i] = [Vector2i(10, 3), Vector2i(5, 7), Vector2i(15, 7), Vector2i(10, 11)]
const IZGARA_X := [3, 4, 5, 6]        # sağdakiler ayna: 19 - x
const YANMA := 2.6                    # ızgara döngüsünün yarısı: 1 sn uyarı, 1,3 sn alev

var dunya: Dunya
var boss: Boss
var tur := ""
var bas := Vector2i.ZERO              # odanın sol üst hücresi
var boy := ArenaHarita.BOY
var bitti := false
var t := 0.0
var kayalar := {}                     # hücre -> düğüm
var meyveler: Array[Node2D] = []
var muhur := -1
var muhur_t := 0.0
var durus := 0.0
var golge := 0.0                      # gölgenin kenardan içeri genişliği (hücre)
var _moloz := 3.0
var _yak_t := 0.0
var _izgara := {}                     # hücre -> 0 sol, 1 sağ

## Düelloda boss yoktur: zemin ve dekor kurulur, kural işlemez.
static func kur(d: Dunya, b: Boss, oda: Dictionary, tur_: String) -> Arena:
	var a := Arena.new()
	a.dunya = d
	a.boss = b
	a.tur = tur_
	a.bitti = b == null
	a.boy = oda.alan.size
	a.bas = oda.alan.position
	a.position = Vector2(a.bas) * Dunya.K
	a.z_index = -4
	a.material = d.parlak
	return a

func _ready() -> void:
	for y in [3, 11]:
		for x: int in IZGARA_X:
			_izgara[Vector2i(x, y)] = 0
			_izgara[Vector2i(19 - x, y)] = 1
	for y in [4, 5, 9, 10]:
		_izgara[Vector2i(6, y)] = 0
		_izgara[Vector2i(13, y)] = 1
	_zemin()
	var b: Dictionary = BILGI[tur]
	if b.has("buyuk"):
		var n := Node2D.new()
		n.position = position + b.buyuk[1]
		dunya.varlik.add_child(n)
		var s := dunya._sprite("arena/" + b.buyuk[0], 1, Vector2.ZERO, n)
		s.offset.y = -s.texture.get_height() / 2.0 + 2
	for i in b.isik: dunya.isik_ekle(self, i[0], i[1], i[2], i[3])
	var p := CPUParticles2D.new()
	p.material = dunya.parlak
	p.position = Vector2(boy) * 8
	p.z_index = 9
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(boy) * 8 - Vector2(10, 10)
	p.amount = b.tane[1]
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.color = Color(b.tane[0], 0.6)
	p.direction = Vector2.RIGHT
	p.spread = 70
	p.initial_velocity_min = b.tane[2] * 0.4
	p.initial_velocity_max = b.tane[2]
	p.gravity = Vector2(0, b.tane[3] * 0.3)
	add_child(p)
	if tur == "fisilti" and not bitti:
		for h: Vector2i in [Vector2i(3, 9), Vector2i(16, 9)]:
			var m := Node2D.new()
			m.position = position + _o(h)
			dunya.varlik.add_child(m)
			dunya._sprite("arena/meyve", 1, Vector2(0, -7), m)
			dunya.isik_ekle(m, Vector2(0, -7), Color("ff8070"), 0.6, 0.4)
			meyveler.append(m)

func _o(h: Vector2i) -> Vector2: return Vector2(h) * 16 + Vector2(8, 8)

## Zemin resmi 20x15 karoya bölünür, yalnız yürünür hücrelere serilir.
func _zemin() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	var k := TileSetAtlasSource.new()
	k.texture = Dunya.kabartmali("res://assets/sprites/arena/zemin_" + tur)
	k.texture_region_size = Vector2i(16, 16)
	ts.add_source(k)
	var m := TileMapLayer.new()
	m.tile_set = ts
	m.z_as_relative = false
	m.z_index = -5
	m.position = position
	m.light_mask = Isik.ZEMIN
	m.material = dunya.zemin_malzeme
	m.rendering_quadrant_size = 8
	dunya.add_child(m)
	for y in boy.y:
		for x in boy.x:
			var h := Vector2i(x, y)
			k.create_tile(h)
			if dunya.z.yurunur(bas + h): m.set_cell(h, 0, h)

func hucre() -> Vector2i: return dunya.hucre(dunya.oyuncu.position) - bas

## Oyuncunun yürüme çarpanı (Kan Deresi; köprüler 6-8. sırada).
func yuruyus() -> float:
	if is_instance_valid(boss) and boss.ozel and not bitti: return boss.ozel.yuruyus() * _kan_deresi()
	return _kan_deresi()

func _kan_deresi() -> float:
	if tur != "kule" or bitti: return 1.0
	var h := hucre()
	return 0.55 if h.x in [4, 5, 14, 15] and h.y >= 0 and h.y < ArenaHarita.BOY.y and (h.y < 6 or h.y > 8) else 1.0

func basla() -> void:
	dunya.arayuz.duyuru(Dil.c(BILGI[tur].ad), BILGI[tur].tane[0].lightened(0.3), 1.8, Dil.c(BILGI[tur].ipucu))

func bitir() -> void:
	bitti = true
	muhur = -1
	queue_redraw()

func _physics_process(delta: float) -> void:
	if bitti or not dunya.boss_basladi or dunya.oyuncu.oldu or not is_instance_valid(boss) or boss.oldu: return
	if Kit.mobil: delta *= 0.88
	t += delta
	match tur:
		"fisilti": _meyve()
		"kayin": _kaya()
		"canavar":
			if hucre() in DIKEN: _yak(8)
		"nephilim":
			if boss.evre == 2: _dokul(delta)
		"azazel": _ders(delta)
		"baba": _tasla(delta)
		"baal":
			if _izgara.has(hucre()) and alev(_izgara[hucre()]) == 2: _yak(12)
		"lucifer":
			golge = move_toward(golge, 4.0 if boss.son_nefes else (2.0 if boss.evre == 2 else 0.0), delta * 0.7)
			if _golgede(hucre()): _yak(9)
	queue_redraw()

func _yak(n: float) -> void:
	if t >= _yak_t and dunya.oyuncu.hasar_al(n * boss.guc, dunya.oyuncu.merkez() + Vector2(randf_range(-1, 1), 1), 40): _yak_t = t + 0.8

func _meyve() -> void:
	for m in meyveler:
		if Oyun.can < Oyun.can_max() - 1 and m.position.distance_to(dunya.oyuncu.position) < 16:
			var n := Oyun.can_max() * 0.25
			Oyun.can = minf(Oyun.can_max(), Oyun.can + n)
			dunya.sayi(m.position + Vector2(0, -14), "+%d" % n, Color("a3e080"))
			dunya.parca(m.position, Color("d1503f"), 14, -30)
			Ses.cal("me", -8)
			meyveler.erase(m)
			m.queue_free()
			return

## Hücumu kayaya çarpan Kayin sersemler; kaya kırılır.
func _kaya() -> void:
	if boss.atilma_h <= 0: return
	for h: Vector2i in kayalar:
		var f: Vector2 = dunya._p(h) - boss.position
		if f.length() > 32 or f.dot(boss.atilma) <= 0: continue
		var n: Node2D = kayalar[h]
		kayalar.erase(h)
		dunya.z.sutunlar.erase(h)
		dunya.z._dolu.erase(h)
		dunya.parca(n.position + Vector2(0, -8), Color("9a97a3"), 30, -20)
		dunya.sars(9)
		Ses.cal("sarsinti", -2)
		n.queue_free()
		boss.sersemle(2.0)
		return

func _dokul(delta: float) -> void:
	_moloz -= delta
	if _moloz > 0: return
	_moloz = 5.0
	dunya.sars(4)
	Ses.cal("sarsinti", -8)
	for i in 5:
		var p := dunya.hedef() if i == 0 else position + Vector2(randf_range(40, 280), randf_range(40, 200))
		dunya.tehlike(p, 19, 1.2 + i * 0.12, 15 * boss.guc)

## Kalabalık susmaz: arada bir taş yağar. Taşlar yerde kalır, geri vurulabilir.
func _tasla(delta: float) -> void:
	_moloz -= delta
	if _moloz > 0: return
	_moloz = 4.0 if boss.evre == 2 else 6.0
	for i in 3:
		var p := dunya.hedef() if i == 0 else dunya.hedef() + Vector2.from_angle(randf() * TAU) * randf_range(45, 105)
		if not dunya.duvar_mi(p): dunya.tehlike(p, 17, 1.0 + i * 0.15, 15 * boss.guc).tas = true

## Sırayla bir mühür tutuşur: üstünde durulursa kırılıp Azazel'in gardını sarsar, durulmazsa patlar.
func _ders(delta: float) -> void:
	muhur_t += delta
	if muhur < 0:
		if muhur_t < 5.0: return
		var uzak := range(4).filter(func(i): return (position + _o(MUHUR[i])).distance_to(dunya.oyuncu.position) > 50)
		muhur = uzak.pick_random()
		muhur_t = 0
		durus = 0
		Ses.cal("uyari", -6)
		return
	var p := position + _o(MUHUR[muhur])
	if p.distance_to(dunya.oyuncu.position) < 22: durus += delta
	if durus >= 1.0:
		for m in dunya.ust.get_children():
			if m is Mermi and not m.dost: m.queue_free()
		dunya.halka(p, 60, Color("c5b0ff"))
		dunya.sayi(p + Vector2(0, -16), Dil.c("SEAL BROKEN"), Color("c5f5dc"))
		Ses.cal("me", -4)
		boss.vurul(boss.can_en * 0.015, Vector2.ZERO, boss.denge_esik * 0.4)
	elif muhur_t >= 5.0:
		Ses.cal("buyu", -4)
		for i in 14: dunya.mermi(p, Vector2.from_angle(TAU * i / 14) * 90, 13 * boss.guc, "buyu", false)
	else: return
	muhur = -1
	muhur_t = 0

## Izgara grubu: 0 sönük, 1 kızarıyor, 2 yanıyor.
func alev(grup: int) -> int:
	var u := fmod(t, YANMA * 2) - YANMA * grup
	return 0 if u < 0.3 or u > YANMA else (1 if u < 1.3 else 2)

func _golgede(h: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, ArenaHarita.BOY).has_point(h) and (mini(h.x, 19 - h.x) < int(golge) or mini(h.y, 14 - h.y) < int(golge * 0.75))

func _draw() -> void:
	for y in boy.y:                                   # duvar dibi gölgesi
		for x in boy.x:
			var h := bas + Vector2i(x, y)
			if dunya.z.yurunur(h) and not dunya.z.yurunur(h + Vector2i.UP):
				draw_rect(Rect2(x * 16, y * 16, 16, 3), Color(0, 0, 0, 0.45))
				draw_rect(Rect2(x * 16, y * 16 + 3, 16, 4), Color(0, 0, 0, 0.22))
	if bitti or not dunya.boss_basladi: return
	match tur:
		"kule":
			for i in 14:                  # akan kan
				var y := fmod(i * 37.0 + t * 22, 240)
				if y > 90 and y < 146: continue
				draw_rect(Rect2((68 if i % 2 else 228) + (i * 7) % 24, y, 2, 6), Color(0.9, 0.3, 0.3, 0.35))
		"azazel":
			if muhur >= 0:
				var p := _o(MUHUR[muhur])
				draw_circle(p, 21, Color(0.6, 0.45, 1, 0.22 + 0.12 * sin(t * 9)))
				draw_arc(p, 21, 0, TAU, 32, Color(0.8, 0.7, 1), 1.5)
				draw_arc(p, 25, -PI / 2, -PI / 2 + TAU * (1 - muhur_t / 5.0), 32, Color("d1503f"), 2)
				if durus > 0: draw_circle(p, 21 * minf(1, durus), Color(0.77, 0.96, 0.86, 0.55))
		"baal":
			for h: Vector2i in _izgara:
				var d := alev(_izgara[h])
				if d == 0: continue
				draw_rect(Rect2(Vector2(h) * 16, Vector2(16, 16)), Color(1, 0.3, 0.08, 0.28 if d == 1 else 0.4))
				if d == 2:
					for i in 3:
						var a := Vector2(h) * 16 + Vector2(3 + i * 5, 14 - (i % 2) * 5)
						var u := 10.0 + 4.0 * sin(t * 13 + i * 2.1 + h.x * 1.3)
						draw_colored_polygon(PackedVector2Array([a + Vector2(-3, 0), a + Vector2(0, -u), a + Vector2(3, 0)]), Color("f7a52b") if i % 2 else Color("ffe08a"))
		"lucifer":
			if golge <= 0: return
			for y in ArenaHarita.BOY.y:
				for x in ArenaHarita.BOY.x:
					var h := Vector2i(x, y)
					if not dunya.z.yurunur(bas + h): continue
					if _golgede(h):
						draw_rect(Rect2(x * 16, y * 16, 16, 16), Color(0.04, 0.02, 0.1, 0.82))
						draw_rect(Rect2(x * 16 + 4 + 4 * sin(t * 2 + x + y * 1.7), y * 16 + 6, 5, 1), Color(0.45, 0.4, 0.85, 0.6))
					elif golge > int(golge) and (mini(x, 19 - x) < ceili(golge) or mini(y, 14 - y) < ceili(golge * 0.75)):
						draw_rect(Rect2(x * 16, y * 16, 16, 16), Color(0.5, 0.15, 0.6, 0.3))
