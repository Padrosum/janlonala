class_name Dunya
extends Node2D
## Bir katı (ya da eşiği) kurar ve oyun içi ortak hizmetleri verir:
## karolar, ışık, yol bulma, görüş, mermi, parçacık, kamera sarsıntısı.

const K := 16
const YAN := 14           # harita dışına taşan dolgu

var ana: Node
var arayuz: CanvasLayer
var esik := false
var z: Zindan
var oyuncu: Oyuncu
var boss: Boss
var boss_yara := 0                # bu dövüşte alınan yara, içilen testi, geri vurulan taş (Basarim)
var boss_testi := 0
var geri_tas := 0
var _ciftti := false
var ikiz: Boss                    # Sonsuz İniş'in derininde bossun yanındaki ikincisi
var boss_alani := Rect2()
var arena: Arena
var duello: Duello
var kural: Bolge               # bölgenin kuralı (eşikte ve geçitte yok)
var boss_basladi := false
var kat_bitti := false
var pusu_durum := 0            # 0 bekliyor, 1-2 dalga, 3 bitti
var _pusu_d: Array = []
var _pusu_t := 0.0
var _pusu_kapi: Array = []
var yem: Node2D                # Taş Bebek: düşmanlar ona yönelir
var kamera: Camera2D
var varlik: Node2D         # y-sıralı
var alt: Node2D            # zeminde duran etkiler
var ust: Node2D            # her şeyin üstü
var parlak: CanvasItemMaterial
var gorulen := {}          # mini harita
var iz_okundu := false
var _karo: TileMapLayer
var _sis_govde: StaticBody2D
var _sis: Polygon2D
var _akis := PackedInt32Array()
var _akis_t := 0.0
var _sars := 0.0
var _it := Vector2.ZERO         # vuruş yönüne kamera itmesi
var _diken_t := 0.0
var _diken_acik := false
var _ortam: CanvasModulate
var _ortam_renk: Color
var _ortam_kay := [Color.WHITE, 0.0]          # boss evresinin rengi ve ağırlığı
var zemin_malzeme := ShaderMaterial.new()
var gorsel: Gorsel
var _duvar_golge: Node2D         # duvarların gölgelikleri

func _ready() -> void:
	if esik: _esik_kur()
	elif Oyun.duello_harita >= 0: z = Zindan.uret_duello(Oyun.tohum, Oyun.kat_bilgi().harita)
	elif Oyun.gecit: z = Zindan.uret_gecit(Oyun.tohum, Oyun.kat, Oyun.bolge(), ArenaHarita.EK.get(Oyun.ek_tur(), []))
	else: z = Zindan.uret(Oyun.tohum, Oyun.kat, Oyun.bolge())
	alt = Node2D.new()
	varlik = Node2D.new()
	varlik.y_sort_enabled = true
	ust = Node2D.new()
	ust.z_index = 10
	alt.child_entered_tree.connect(func(n): if n is CanvasItem: n.light_mask = Isik.ZEMIN)          # yerdeki lekeler zemin gibi gölge alır
	zemin_malzeme.shader = preload("res://scripts/zemin.gdshader")
	_karolar()
	for n in [alt, varlik, ust]: add_child(n)
	parlak = CanvasItemMaterial.new()                 # karanlıktan etkilenmez: tehlikeler hep okunur
	parlak.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_ortam = CanvasModulate.new()
	_ortam_renk = Color(0.62, 0.57, 0.68) if esik else Oyun.kat_bilgi().isik
	if not esik and not Oyun.gecit and Oyun.bolge() == Bolge.KARANLIK: _ortam_renk = _ortam_renk.darkened(0.15)
	add_child(_ortam)
	add_to_group("isik_ayari")
	isik_uygula()
	_yerlestir()
	oyuncu = preload("res://scenes/oyuncu.tscn").instantiate()
	oyuncu.dunya = self
	oyuncu.position = _p(z.odalar[0].orta) + Vector2(0, 40 if esik else 0)
	varlik.add_child(oyuncu)
	Isik.golgelik(oyuncu, 5, Isik.OYUNCU)
	kamera = Camera2D.new()
	kamera.position = oyuncu.position
	add_child(kamera)
	kamera.make_current()
	if not esik and not Oyun.gecit:
		kural = Bolge.kur(self, Oyun.bolge())
		add_child(kural)
	gorsel = Gorsel.kur(self)
	add_child(gorsel)
	_akis_hesapla()

## Gölgeler okunsun diye gelişmiş ışıkta ortam kısılır; eşik daha az.
func isik_uygula() -> void:
	var r: Color = _ortam_renk.lerp(_ortam_renk * _ortam_kay[0] * 1.25, _ortam_kay[1])
	_ortam.color = r.darkened(0.12 if esik else 0.26) if Oyun.ayar.isik else r

func ortam_kaydir(renk: Color, k: float) -> void:
	_ortam_kay = [renk, k]
	isik_uygula()

## Resmi normal haritasıyla (tools/normal_uret.py) birleştirir.
static func kabartmali(yol: String) -> CanvasTexture:
	var c := CanvasTexture.new()
	c.diffuse_texture = load(yol + ".png")
	c.normal_texture = load(yol + "_n.png")
	return c

func _p(h: Vector2i) -> Vector2: return Vector2(h) * K + Vector2(8, 8)
func hucre(p: Vector2) -> Vector2i: return Vector2i((p / K).floor())
func duvar_mi(p: Vector2) -> bool: return not z.gecilir(hucre(p))

func _esik_kur() -> void:
	z = Zindan.new()
	z.g = 26
	z.y = 21
	z.zemin.resize(z.g * z.y)
	z._oda_ekle(Vector2i.ZERO, "esik")
	z.odalar[0].alan = Rect2i(4, 5, 18, 11)
	z.odalar[0].orta = Vector2i(12, 10)
	for yy in 11:
		for xx in 18:
			if mini(xx, 17 - xx) + mini(yy, 10 - yy) >= 2: z._ac(Vector2i(4 + xx, 5 + yy))
	z.mesaleler.assign([Vector2i(8, 5), Vector2i(17, 5)])
	z.sutunlar.assign([Vector2i(9, 14), Vector2i(16, 14)])
	for s in z.sutunlar: z._dolu[s] = "sutun"
	z.dokuntular.assign([Vector2i(11, 12), Vector2i(18, 13), Vector2i(7, 13), Vector2i(14, 11)])

# --- karolar ---
func _karolar() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(K, K)
	ts.add_physics_layer()
	var kaynak := TileSetAtlasSource.new()
	kaynak.texture = kabartmali("res://assets/sprites/karolar")
	kaynak.texture_region_size = Vector2i(K, K)
	ts.add_source(kaynak)
	var satir := _karo_satir()
	var kare := PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)])
	for i in 32:
		kaynak.create_tile(Vector2i(i, satir))
		if (i >= 6 and i <= 11) or i >= 16:
			var d := kaynak.get_tile_data(Vector2i(i, satir), 0)
			d.add_collision_polygon(0)
			d.set_collision_polygon_points(0, 0, kare)
	_karo = TileMapLayer.new()
	_karo.tile_set = ts
	_karo.light_mask = Isik.ZEMIN
	_karo.material = zemin_malzeme
	_karo.rendering_quadrant_size = 8                 # bir parçaya en çok 16 ışık düşer
	_karo.z_index = -5                                # merdiven ve kırık testi (-1) zeminin üstünde kalsın
	add_child(_karo)
	_dose(Rect2i(-YAN - 4, -YAN, z.g + 2 * YAN + 8, z.y + 2 * YAN))
	_duvar_golgeleri()

## Zeminin çevresindeki duvar halkası ışığı keser. Yalnız ışığa uzak kenar gölge düşürür: duvarın kendisi aydınlık kalır.
func _duvar_golgeleri() -> void:
	if _duvar_golge: _duvar_golge.queue_free()
	_duvar_golge = Node2D.new()
	add_child(_duvar_golge)
	# Hücreler tek geçişte bayt dizilerine açılır; her hücrede yeniden sormak kat kurulumunu uzatıyordu.
	var g := z.g + 10                               # kenarda beş hücre pay
	var n := g * (z.y + 10)
	var yur := PackedByteArray()
	yur.resize(n)
	for yy in z.y: for xx in z.g: yur[(yy + 5) * g + xx + 5] = z.zemin[yy * z.g + xx]
	var tepe := PackedByteArray()                    # duvarın ön yüzü (iki karo) ışık alır; arkası zeminse o da keser
	tepe.resize(n)
	tepe.fill(1)
	for i in range(2 * g, n - 2 * g):
		if yur[i] or ((yur[i + g] or yur[i + 2 * g]) and not yur[i - g]): tepe[i] = 0
	var halka_ := PackedByteArray()
	halka_.resize(n)
	for i in range(g + 1, n - g - 1):
		if not tepe[i]:
			for k in [i - g - 1, i - g, i - g + 1, i - 1, i + 1, i + g - 1, i + g, i + g + 1]: if tepe[k]: halka_[k] = 1
	var acik := {}                                   # üst sıradan süren dikdörtgenler: (x, en) -> Rect2i
	for yy in range(-3, z.y + 3):
		var yeni := {}
		var xx := -3
		while xx < z.g + 3:
			if not halka_[(yy + 5) * g + xx + 5]:
				xx += 1
				continue
			var b := xx
			while xx < z.g + 3 and halka_[(yy + 5) * g + xx + 5]: xx += 1
			var k := Vector2i(b, xx - b)
			var r: Rect2i = acik.get(k, Rect2i(b, yy, xx - b, 0))
			acik.erase(k)
			r.size.y += 1
			yeni[k] = r
		for r in acik.values(): _duvar_parcasi(r)
		acik = yeni
	for r in acik.values(): _duvar_parcasi(r)

func _duvar_parcasi(r: Rect2i) -> void:
	var a := Vector2(r.position) * K
	var s := Vector2(r.end) * K
	var o := LightOccluder2D.new()
	o.occluder = OccluderPolygon2D.new()
	o.occluder.cull_mode = OccluderPolygon2D.CULL_CLOCKWISE
	o.occluder.polygon = PackedVector2Array([a, Vector2(s.x, a.y), s, Vector2(a.x, s.y)])
	o.occluder_light_mask = Isik.DUVAR
	_duvar_golge.add_child(o)

func _karo_satir() -> int: return 3 if esik else int(Oyun.kat_bilgi().karo)

## Alanın karolarını döşer; gizli oda açılınca `onceki` (eski zemin) değişmeyen zemini korur.
func _dose(alan: Rect2i, onceki := {}) -> void:
	var satir := _karo_satir()
	var r := RandomNumberGenerator.new()
	r.seed = Oyun.tohum
	var yuz := func(h: Vector2i) -> int:       # 0 tepe, 1 alt yüz, 2 üst yüz, 3 zemin
		if z.yurunur(h): return 3
		if z.yurunur(h + Vector2i.DOWN): return 1
		if z.yurunur(h + Vector2i(0, 2)): return 2
		return 0
	for yy in range(alan.position.y, alan.end.y):
		for xx in range(alan.position.x, alan.end.x):
			var h := Vector2i(xx, yy)
			if onceki.has(h) and (onceki.has(h + Vector2i.UP) or not z.yurunur(h + Vector2i.UP)): continue
			var x := 0
			match yuz.call(h):
				3:
					x = 4 if r.randf() < 0.06 else r.randi_range(0, 3)
					if not z.yurunur(h + Vector2i.UP): x = 5
				1:
					var s := r.randf()
					x = 7 if s < 0.07 else (8 if s < 0.12 else 6)
				2: x = 10 if posmod(xx, 5) < 2 else 9
				0:
					var m := 0
					if yuz.call(h + Vector2i.UP) != 0: m |= 1
					if yuz.call(h + Vector2i.RIGHT) != 0: m |= 2
					if yuz.call(h + Vector2i.DOWN) != 0: m |= 4
					if yuz.call(h + Vector2i.LEFT) != 0: m |= 8
					x = 16 + m
			_karo.set_cell(h, 0, Vector2i(x, satir))
	for d in z.dikenler: _karo.set_cell(d, 0, Vector2i(12, satir))

func _yerlestir() -> void:
	for h in z.dokuntular:
		var s := _sprite("dokuntu", 4, _p(h), alt)
		s.frame = randi() % 4
		s.flip_h = randf() < 0.5
	var kayalar := {}
	for h in z.sutunlar:
		var n := Node2D.new()
		n.position = _p(h) + Vector2(0, 7)
		varlik.add_child(n)
		var ad: String = z.dekor.get(h, "sutun")
		if ad == "esya":
			n.free()
			continue
		if ad == "sutun": _sprite("sutun", 1, Vector2(0, -18), n)
		elif ad == "bolme": _sprite("bolme", 10, Vector2(0, -12), n).frame = _karo_satir()
		elif ad not in ["", "su"]:
			var s := _sprite("arena/" + ad, 1, Vector2.ZERO, n)
			s.offset.y = -s.texture.get_height() / 2.0 + 2
			if ad == "kaya": kayalar[h] = n
		_govde(n, 16.0 if ad == "bolme" else 15.0)
		if ad not in ["", "su"]: Isik.golgelik(n, 8.0 if ad == "bolme" else 6.0)
	_esyalar()
	for h in z.mesaleler:
		var n := Node2D.new()
		n.position = _p(h) + Vector2(0, 2)
		varlik.add_child(n)
		var s := _sprite("mesale", 4, Vector2(0, -12), n)
		var t := s.create_tween().set_loops()
		for i in 4: t.tween_callback(func(): s.frame = i).set_delay(0.12)
		isik_ekle(n, Vector2(0, -20), Color("ff9440"), 0.95, 1.05, true, true)
	if esik:
		nesne("kapi", _p(Vector2i(12, 6)) + Vector2(8, 0))
		nesne("yabanci", _p(Vector2i(9, 8)))
		nesne("semyaza", _p(Vector2i(19, 10)))
		nesne("agac", _p(Vector2i(6, 11)) + Vector2(4, 0))
		nesne("ayna", _p(Vector2i(16, 7)))
		nesne("depo", _p(Vector2i(19, 7)))
		nesne("beden", _p(Vector2i(15, 10)))
		for k: String in Oyun.kurtarilan: nesne("sakin", _p(Karsilasma.TUTSAK[k].esik), k)
		return
	if not Oyun.gecit: nesne("cikis", _p(z.odalar[0].orta + Vector2i(-3, -2)))
	for h in z.testiler: nesne("testi", _p(h))
	for o in z.odalar:
		if o.tur == "ocak": nesne("ocak", _p(o.orta))
		elif o.tur == "me": nesne("sunak", _p(o.orta))
	for h in z.sandiklar: nesne("sandik", _p(h))
	if z.iz.x >= 0: nesne("iz", _p(z.iz))
	if z.lanetli.x >= 0: nesne("lanetli", _p(z.lanetli))
	if z.tutsak.x >= 0 and Karsilasma.bekleyen() != "": nesne("tutsak", _p(z.tutsak), Karsilasma.bekleyen())
	dusmanlari_diz()
	if not Oyun.gecit and not Oyun.sonsuz and not Oyun.kalinti.is_empty() and Oyun.kalinti.kat == Oyun.kat:
		var aday := z.odalar.filter(func(o): return o.tur == "savas")
		nesne("kalinti", _p(aday.pick_random().orta))
	var bo: Dictionary = z.odalar[z.boss_oda]
	boss_alani = Rect2(Vector2(bo.alan.position) * K, Vector2(bo.alan.size) * K)
	if Oyun.duello:                                 # boss yok, kapı baştan kapalı
		arena = Arena.kur(self, null, bo, Oyun.kat_bilgi().get("boss", Oyun.kat_bilgi().get("tur", "")))
		add_child(arena)
		if Oyun.duello_harita < 0:
			_sis_kur()
			_sis_kapat()
		return
	if not z.bosslu: return
	var yer := _p(bo.orta) + (Vector2(0, -20) if z.sis_dikey else Vector2.ZERO)
	var iki := Oyun.ikiz_mi()
	boss = _boss_ekle(Oyun.kat_bilgi().boss, yer + Vector2(-44 if iki else 0, 0), false)
	if iki:
		var aday := Oyun.KATLAR.map(func(k): return k.boss).filter(func(t): return t != boss.tur)
		ikiz = _boss_ekle(aday[Oyun.tohum % aday.size()], yer + Vector2(44, 0), true)
	arena = Arena.kur(self, boss, bo, boss.tur)
	arena.kayalar = kayalar
	add_child(arena)
	_sis_kur()

func _boss_ekle(tur: String, p: Vector2, ikinci: bool) -> Boss:
	var b: Boss = preload("res://scenes/boss.tscn").instantiate()
	b.tur = tur
	b.dunya = self
	b.ikiz = ikinci
	b.position = p
	varlik.add_child(b)
	Isik.golgelik(b, 13)
	isik_ekle(b, Vector2(0, -20), Color("d06050"), 0.7, 1.3)
	return b

func _sis_kur() -> void:
	_sis = Polygon2D.new()
	var u := Vector2(5, 24) if z.sis_dikey else Vector2(24, 7)
	_sis.polygon = PackedVector2Array([-u, Vector2(u.x, -u.y), u, Vector2(-u.x, u.y)])
	_sis.color = Color(0.75, 0.85, 0.95, 0.5)
	_sis.position = _p(z.sis_hucre)
	ust.add_child(_sis)
	isik_ekle(_sis, Vector2.ZERO, Color("a0b8e0"), 0.6, 0.6)
	var t := _sis.create_tween().set_loops()      # düğüme bağlı: sis silinince tween de biter
	t.tween_property(_sis, "color:a", 0.25, 1.1)
	t.tween_property(_sis, "color:a", 0.55, 1.1)

func dusmanlari_diz() -> void:
	for d in z.dusmanlar:
		if d.elit and d.get("bitti", false): continue
		var n := dusman_ekle(d.tur, _p(d.hucre), d.elit)
		if d.elit: n.tree_exiting.connect(func():
			if n.oldu:
				d.bitti = true
				if d.get("bekci", false): _yol_ac.call_deferred())

## Bosssuz katta bekçi düşünce merdiven açılır.
func _yol_ac() -> void:
	if kat_bitti or not is_inside_tree(): return
	kat_bitti = true
	Oyun.kata_ulas(Oyun.kat + 1)
	Oyun.kul += 8 + 3 * Oyun.kat
	var o: Vector2 = _p(z.odalar[z.boss_oda].orta)
	nesne("cikis", o + Vector2(-56, 0))
	nesne("merdiven", o + Vector2(56, 0))
	arayuz.duyuru(Dil.c("THE WAY IS OPEN"), Color("f3cf72"), 2.0, Dil.c("The warden has fallen"))
	Ses.cal("kapi", -4)

func dusman_ekle(tur: String, p: Vector2, elit: bool, ek := {}) -> Dusman:
	var d: Dusman = preload("res://scenes/dusman.tscn").instantiate()
	d.kur(self, tur, elit)
	for k in ek: d.set(k, ek[k])
	d.position = p
	varlik.add_child(d)
	return d

## Ceset yığını ikiye bölünür.
func bol(tur: String, p: Vector2, pusudan: bool) -> void:
	if not is_inside_tree(): return
	for s: int in [-1, 1]:
		var y := p + Vector2(11 * s, 0)
		var d := dusman_ekle(tur, p if duvar_mi(y) else y, false, {kucuk = true, pusudan = pusudan})
		d.uyandir()
		d._bekle = 0.6
		d.itilme = Vector2(120 * s, 0)
		if pusudan: _pusu_d.append(d)

# --- pusu odası ---
func _pusu(delta: float) -> void:
	if z.pusu_oda < 0 or pusu_durum == 3 or oyuncu.oldu: return
	var o: Dictionary = z.odalar[z.pusu_oda]
	var alan := Rect2(Vector2(o.alan.position) * K, Vector2(o.alan.size) * K)
	if pusu_durum == 0:
		if alan.grow(-36).has_point(oyuncu.position): _pusu_basla()
		return
	if not alan.grow(24).has_point(oyuncu.position):          # bir yolunu bulup çıktıysa kapılar kilitli kalmasın
		_pusu_bitir(o)
		return
	_pusu_d = _pusu_d.filter(func(d): return is_instance_valid(d) and not d.oldu)
	for d in _pusu_d:
		if not alan.grow(8).has_point(d.position): d.position = _p(o.orta)
	_pusu_t = 0.0 if not _pusu_d.is_empty() else _pusu_t + delta
	if _pusu_t < 0.8: return
	if pusu_durum == 2: _pusu_bitir(o)
	else: _pusu_dalgasi(2)

func _pusu_basla() -> void:
	for h in z.pusu_kapilari():
		var g := StaticBody2D.new()
		g.position = _p(h)
		var c := CollisionShape2D.new()
		c.shape = RectangleShape2D.new()
		c.shape.size = Vector2(K, K)
		g.add_child(c)
		var s := _sprite("engel", 3, Vector2(0, -6), g)
		s.frame = randi() % 3
		s.material = parlak
		s.scale.y = 0.1
		s.create_tween().tween_property(s, "scale:y", 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		varlik.add_child(g)
		_pusu_kapi.append(g)
		z._dolu[h] = "sutun"                              # mermi ve yol bulma da geçmesin
	_akis_hesapla()
	Ses.cal("kapi", -2)
	sars(5)
	arayuz.duyuru(Dil.c("AMBUSH"), Color("d1503f"), 1.8, Dil.c("The way out is closed"))
	_pusu_dalgasi(1)

func _pusu_dalgasi(n: int) -> void:
	pusu_durum = n
	_pusu_t = 0.0
	if n == 2: arayuz.duyuru(Dil.c("SECOND WAVE"), Color("d1503f"), 1.2)
	var a: Rect2i = z.odalar[z.pusu_oda].alan
	for tur: String in z.pusu_dalga[n - 1]:
		var p := _p(z.odalar[z.pusu_oda].orta)
		for _i in 40:                                        # oyuncunun dibinde belirme
			var h := Vector2i(randi_range(a.position.x + 1, a.end.x - 2), randi_range(a.position.y + 1, a.end.y - 2))
			if z.gecilir(h) and not z.kati.has(h) and _p(h).distance_to(oyuncu.position) > 70:
				p = _p(h)
				break
		var d := dusman_ekle(tur, p, false, {pusudan = true})
		parca(d.merkez(), Color("6f55c8"), 18, -30)
		d.uyandir()
		d._bekle = randf_range(0.8, 1.4)
		_pusu_d.append(d)
	Ses.cal("buyu", -6)

func _pusu_bitir(o: Dictionary) -> void:
	pusu_durum = 3
	for h in z.pusu_kapilari(): z._dolu.erase(h)
	for g in _pusu_kapi:
		parca(g.position, Color("6f55c8"), 5, -20)
		g.queue_free()
	_pusu_kapi = []
	_akis_hesapla()
	Ses.cal("kapi", -4)
	arayuz.duyuru(Dil.c("THE WAY IS OPEN"), Color("f3cf72"), 1.6)
	var p := _p(o.orta)
	if oyuncu.position.distance_to(p) < 26: p += Vector2(0, -36 if oyuncu.position.y >= p.y else 36)
	nesne("sandik", p)

func _govde(n: Node2D, en := 15.0) -> void:
	var g := StaticBody2D.new()
	var c := CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = Vector2(en, 13)
	c.position = Vector2(0, -7)
	g.add_child(c)
	n.add_child(g)

func _esyalar() -> void:
	for e in z.esyalar:
		var n := Node2D.new()
		n.position = _p(e.h) + Vector2(8 if e.en == 2 else 0, 7)
		(varlik if e.kati else alt).add_child(n)
		var s := _sprite("esya", Doseme.SUTUN, Vector2(0, -18 if e.kati else -11), n)
		s.vframes = ceili(Doseme.AD.size() / float(Doseme.SUTUN))
		s.frame = Doseme.AD.find(e.ad)
		s.flip_h = hash(e.h) % 2 == 0
		if e.kati: _govde(n, e.en * 16.0 - 1.0)
		if Doseme.ISIKLI.has(e.ad): isik_ekle(n, Vector2(0, -16), Color(Doseme.ISIKLI[e.ad]), 0.65, 0.8, e.ad != "kristal", true)
		elif e.kati: Isik.golgelik(n, e.en * 8.0 - 2.0)
	for e in z.kirilanlar:
		var n := nesne(e.tur, _p(e.h) + Vector2(0, 7))
		if e.tur in ["barikat", "devrik"]: _govde(n)
		if e.has("avize"): _avize(n, _p(e.avize))
	if not z.gizli.is_empty(): nesne("catlak", _p(z.gizli.kapi) + Vector2(8, 7))

## Tavandaki avize; halatı kesilince düşer (Nesne.kiril).
func _avize(halat: Nesne, p: Vector2) -> void:
	var n := Node2D.new()
	n.position = p
	ust.add_child(n)
	var golge := Polygon2D.new()
	golge.polygon = yay(Vector2.ZERO, 0, 17, 360)
	golge.scale.y = 0.45
	golge.color = Color(0, 0, 0, 0.28)
	n.add_child(golge)
	var ip := Line2D.new()
	ip.points = PackedVector2Array([Vector2(0, -72), Vector2(0, -92), halat.position - p + Vector2(0, -12)])
	ip.width = 1.0
	ip.default_color = Color("b98f4a")
	n.add_child(ip)
	_sprite("avize", 1, Vector2(0, -60), n)
	isik_ekle(n, Vector2(0, -40), Color("ffc070"), 0.75, 1.1, true)
	halat.avize = n

func avize_dusur(n: Node2D) -> void:
	n.get_child(1).queue_free()
	vurgun(n.position, 32, 0.55, 16, 48)
	var t := n.create_tween()
	t.tween_property(n.get_child(2), "position:y", -8.0, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func():
		parca(n.position, Color("f3cf72"), 26, -40)
		sars(6)
		Ses.cal("testi")
		n.queue_free())

## Kırılan eşyanın verdiği hasar: uyuyan düşmana da işler, yakındaki kırılanları da kırar.
func vurgun(p: Vector2, r: float, sure: float, oyuncuya: float, dusmana: float) -> Tehlike:
	var h := tehlike(p, r, sure, Bolge.hasar(oyuncuya))
	h.dusmana = Bolge.dusman_hasari(dusmana)
	h.kirar = true
	return h

func gizli_ac() -> void:
	var g := z.gizli
	if g.acik: return
	g.acik = true
	var alan: Rect2i = g.alan.grow(3)
	alan.end.y = g.kapi.y + 2
	var onceki := {}
	for yy in range(alan.position.y - 1, alan.end.y): for xx in range(alan.position.x, alan.end.x): if z.yurunur(Vector2i(xx, yy)): onceki[Vector2i(xx, yy)] = true
	for h: Vector2i in g.hucre: z._ac(h)
	_dose(alan, onceki)
	_duvar_golgeleri()
	gorsel.maskele()
	var o := _p(g.alan.position)
	nesne("sandik", o + Vector2(40, 18))
	for x: int in [0, 80]: nesne("testi", o + Vector2(x, 4))
	for x: int in [6, 74]:
		var s := _sprite("esya", Doseme.SUTUN, o + Vector2(x, 34), alt)
		s.vframes = ceili(Doseme.AD.size() / float(Doseme.SUTUN))
		s.frame = Doseme.AD.find("mum")
	var i := Node2D.new()
	i.position = o + Vector2(40, 20)
	alt.add_child(i)
	isik_ekle(i, Vector2.ZERO, Color("ffc070"), 0.9, 1.1)
	_akis_hesapla()
	sars(6)
	Ses.cal("sarsinti", -5)
	arayuz.duyuru(Dil.c("A SEALED CHAMBER"), Color("f3cf72"), 2.2, Dil.c(Doseme.GIZLI_YAZI[Oyun.tohum % Doseme.GIZLI_YAZI.size()]))

func _sprite(ad: String, n: int, p: Vector2, ebeveyn: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/sprites/%s.png" % ad)
	s.hframes = n
	s.position = p
	ebeveyn.add_child(s)
	return s

func nesne(tur: String, p: Vector2, kim := "") -> Nesne:
	var n := Nesne.new()
	n.tur = tur
	n.kim = kim
	n.dunya = self
	n.position = p
	varlik.add_child(n)
	if tur in ["ocak", "sunak", "sandik", "lanetli", "tutsak", "iz"]: z.kati[hucre(p)] = true
	return n

func isik_ekle(n: Node, p: Vector2, renk: Color, guc: float, boy: float, titrek := false, golgeli := false) -> Isik:
	var l := Isik.new()
	l.titrek = titrek
	l.golgeli = golgeli
	l.color = renk
	l.energy = guc
	l.texture_scale = boy
	l.position = p
	n.add_child(l)
	return l

## Bir an parlayıp sönen ışık: patlama, darbe, büyü.
func cakis(p: Vector2, renk: Color, guc: float, boy: float, sure := 0.3) -> void:
	var l := isik_ekle(ust, p, renk, guc, boy)
	var t := l.create_tween()
	t.tween_property(l, "energy", 0.0, sure).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(l.queue_free)

# --- döngü ---
func _physics_process(delta: float) -> void:
	_akis_t -= delta
	if _akis_t <= 0:
		_akis_t = 0.2
		_akis_hesapla()
		var o := z.oda_bul(hucre(oyuncu.position))
		if o >= 0: gorulen[o] = true
		for n: Nesne in get_tree().get_nodes_in_group("kirilan"):
			if Nesne.TANIT.has(n.tur) and n.position.distance_to(oyuncu.position) < 72 and Oyun.tani("esya_" + n.tur): arayuz.bildir(Dil.c(Nesne.TANIT[n.tur]), Color("f3cf72"), 6.0)
	_dikenler(delta)
	_pusu(delta)
	if boss and not boss_basladi and not oyuncu.oldu:
		var ic := boss_alani.grow_individual(-20, -20, -20, -20)
		if ic.has_point(oyuncu.position): _boss_basla()
	var hedef := oyuncu.position + Vector2(0, -8)
	if oyuncu.fareyle and not oyuncu.bot.is_valid(): hedef += (fare_konumu() - oyuncu.position).limit_length(160) * 0.16
	kamera.position = kamera.position.lerp(hedef, 1.0 - exp(-9.0 * delta))
	_sars = move_toward(_sars, 0, 22 * delta)
	_it = _it.lerp(Vector2.ZERO, 1.0 - exp(-13.0 * delta))
	kamera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _sars + _it

func _dikenler(delta: float) -> void:
	if z.dikenler.is_empty(): return
	_diken_t += delta
	var acik := fmod(_diken_t, 2.6) > 1.7
	if acik != _diken_acik:
		_diken_acik = acik
		for h in z.dikenler: _karo.set_cell(h, 0, Vector2i(13 if acik else 12, Oyun.kat_bilgi().karo))
	if acik and hucre(oyuncu.position) in z.dikenler and oyuncu.yenilmez <= 0: oyuncu.hasar_al(12, oyuncu.merkez() + Vector2(randf_range(-1, 1), 1), 60)

func fare_konumu() -> Vector2:
	return kamera.get_screen_center_position() + ana.fare_ekran() - Vector2(ana.gorunum.size) / 2

func ekrana(p: Vector2) -> Vector2:              # dünya -> arayüz pikseli
	return (p - kamera.get_screen_center_position() + Vector2(ana.gorunum.size) / 2) * 3.0

# --- boss ---
func _boss_basla() -> void:
	boss_basladi = true
	if not arayuz.boss_sahnesi(boss.tur, _boss_uyan): _boss_uyan()

func _boss_uyan() -> void:
	boss_yara = 0
	boss_testi = 0
	geri_tas = 0
	_ciftti = ikiz != null
	_sis_kapat()
	Ses.cal("kapi")
	Ses.muzik("muzik_son" if Oyun.son_kat() or boss.tur == "lucifer" else "muzik_boss")
	arayuz.boss_goster(boss, ikiz)
	arena.basla()
	if ikiz: ikiz.uyan()
	boss.uyan()
	if boss.evre == 2: gorsel.evre(boss.tur, boss.merkez())

func _sis_kapat() -> void:
	_sis_govde = StaticBody2D.new()
	var c := CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = Vector2(10, 52) if z.sis_dikey else Vector2(52, 10)
	_sis_govde.add_child(c)
	_sis_govde.position = _sis.position
	add_child(_sis_govde)

## İkizlerden biri düştü: öbürü tek başına sürdürür.
func _biri_dustu(b: Boss) -> void:
	if b == boss: boss = ikiz
	ikiz = null
	arena.boss = boss
	dur(0.2)
	sars(9)
	Ses.cal("kukre", -8)
	parca(b.merkez(), Color("c5f5dc"), 50, -30)
	ruh_uc(b.merkez(), int(b.b.ruh * Oyun.RUH_ORANI * b.olcek * 0.6))
	arayuz.boss_goster(boss)
	arayuz.duyuru(Dil.c("ONE HAS FALLEN"), Color("f3cf72"), 1.8, Dil.c(boss.b.ad))
	Oyun.testi = mini(Oyun.testi + 1, Oyun.testi_max())

func boss_oldu(b: Boss) -> void:
	if ikiz: return _biri_dustu(b)
	kat_bitti = true
	arena.bitir()
	gorsel.evre("")
	for d in get_tree().get_nodes_in_group("dusman"): d.vurul(9999, Vector2.ZERO, 0, false, true)
	for m in ust.get_children():
		if m is Mermi: m.queue_free()
	for m in alt.get_children():
		if m is Tehlike: m.queue_free()
	oyuncu.yenilmez = 3.0
	dur(0.35)
	sars(12)
	Ses.muzik("")
	Ses.cal("zafer", -2, 0)
	Ses.cal("kukre", -6)
	parca(b.merkez(), Color("c5f5dc"), 70, -30)
	ruh_uc(b.merkez(), int(b.b.ruh * Oyun.RUH_ORANI * b.olcek))
	arayuz.boss_goster(null)
	arayuz.duyuru(Dil.c("THE SHADOW HAS LIFTED") if Oyun.son_kat() else Dil.c("THE GATE IS OPEN"), Color("f3cf72"), 3.0, "" if Oyun.gecit else Dil.c("Floor %d of the endless descent") % (Oyun.kat + 1) if Oyun.sonsuz else Dil.c(Boss.PARCA[b.tur]))
	_sis_govde.queue_free()
	_sis.queue_free()
	if Oyun.gecit:                                  # dinlenme yok: boss başına bir testi
		Oyun.testi = mini(Oyun.testi + 1, Oyun.testi_max())
		Oyun.gecit_dur = Oyun.son_kat()
	else:
		Oyun.can = Oyun.can_max()
		Oyun.testi = Oyun.testi_max()
	Oyun.kata_ulas(Oyun.kat + 1)
	var ilk := b.tur not in Oyun.yenilen
	if ilk: Oyun.yenilen.append(b.tur)
	Basarim.boss(b.tur, boss_yara, boss_testi, _ciftti)
	if not Oyun.gecit: boss_ganimeti(b)
	elif Oyun.ek >= 0: _ek_ganimeti(b, ilk)
	var o: Vector2 = _p(z.odalar[z.boss_oda].orta)
	await get_tree().create_timer(2.6, false).timeout
	if not is_inside_tree(): return
	if not Oyun.son_kat():
		nesne("sunak", o + Vector2(-44, 0))
		if not Oyun.gecit: nesne("cikis", o + Vector2(-112, 0))
	nesne("merdiven", o if Oyun.son_kat() else o + Vector2(112, 0))
	Ses.cal("kapi", -8)

func oyuncu_oldu() -> void:
	if duello:
		Ses.cal("oldun", -6, 0)
		duello.yenildim()
		return
	Ses.muzik("")
	Ses.cal("oldun", 0, 0)
	dur(0.4)
	ana.oldu()

func dinlen(n: Nesne) -> void:
	if "ocak" in Oyun.lanetler:
		arayuz.bildir(Dil.c("The hearth is cold"), Color("9a97a3"))
		return
	Ses.cal("ocak")
	Oyun.can = Oyun.can_max()
	Oyun.testi = Oyun.testi_max()
	oyuncu.zehir = 0
	parca(n.global_position + Vector2(0, -10), Color("f7a52b"), 30, -50)
	arayuz.duyuru(Dil.c("THE HEARTH BURNS"), Color("f7a52b"), 1.6)
	for d in get_tree().get_nodes_in_group("dusman"):
		if d is Dusman:
			d.oldu = false
			d.queue_free()
	dusmanlari_diz()                                # souls kuralı: dinlenirsen onlar da döner

# --- etkileşim ---
## Bu yerin odasında ayakta düşman var mı.
func odada_dusman(p: Vector2) -> bool:
	var i := z.oda_bul(hucre(p))
	if i < 0: return false
	var a := Rect2(Vector2(z.odalar[i].alan.position) * K, Vector2(z.odalar[i].alan.size) * K)
	return get_tree().get_nodes_in_group("dusman").any(func(d): return not d.oldu and a.has_point(d.position))

## Lanetli sandığın laneti hemen işler.
func lanetle(l: String) -> void:
	Oyun.kat_lanetle(l)
	if l == "av": for d in get_tree().get_nodes_in_group("dusman"): if d is Dusman: d.avla()
	if l == "ocak": for n in get_tree().get_nodes_in_group("etkilesim"): if n.tur == "ocak": n.s.modulate = Nesne.SOGUK
	sars(7)
	Ses.cal("kukre", -8)
	arayuz.duyuru(Dil.c(Oyun.LANETLER[l].ad), Color("d1503f"), 2.2, Dil.c("Until you leave this floor"))

func yakin_nesne() -> Nesne:
	var en: Nesne = null
	var u := 30.0
	for n in get_tree().get_nodes_in_group("etkilesim"):
		var d: float = n.global_position.distance_to(oyuncu.global_position)
		if n.etkin() and d < u:
			u = d
			en = n
	return en

func etkiles() -> void:
	var n := yakin_nesne()
	if n: n.kullan()

func en_yakin_dusman(p: Vector2, menzil: float) -> Canli:
	var en: Canli = null
	for d in get_tree().get_nodes_in_group("dusman"):
		var u: float = d.merkez().distance_to(p)
		if u < menzil and not d.oldu:
			menzil = u
			en = d
	return en

## Dokunmatik nişan: yakındakini seçer, yürünen yöndekini kayırır.
func nisan_hedefi(p: Vector2, yon: Vector2, menzil: float, onceki = null) -> Canli:
	var en: Canli = null
	var puan := INF
	for d in get_tree().get_nodes_in_group("dusman"):
		var f: Vector2 = d.merkez() - p
		var s := f.length() - 45.0 * f.normalized().dot(yon) - (16.0 if is_same(d, onceki) else 0.0)          # hedef iki düşman arasında titremesin
		if f.length() < menzil and not d.oldu and s < puan and gorus(p, d.merkez()):
			puan = s
			en = d
	return en

func saldiran_sayisi() -> int:
	var n := 0
	for d in get_tree().get_nodes_in_group("dusman"):
		if d is Dusman and not d.yardimci() and d.durum in [Dusman.D.HAZIR, Dusman.D.SALDIRI, Dusman.D.HAMLE]: n += 1
	return n

# --- görüş ve yol ---
func gorus(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 6.0) + 1
	for i in range(1, n):
		if duvar_mi(a.lerp(b, float(i) / n)): return false
	return true

## Oyuncudan dışarı doğru BFS: her hücre oyuncuya adım uzaklığını tutar.
func _akis_hesapla(menzil := 26) -> void:
	_akis.resize(z.g * z.y)
	_akis.fill(-1)
	_akis_doldur(hucre(yem.position if yem_var() else oyuncu.position), menzil)

func _akis_doldur(bas: Vector2i, menzil: int) -> void:
	if not z.gecilir(bas): return
	var kuyruk: Array[Vector2i] = [bas]
	_akis[bas.y * z.g + bas.x] = 0
	var i := 0
	while i < kuyruk.size():
		var h := kuyruk[i]
		i += 1
		var u := _akis[h.y * z.g + h.x]
		if u >= menzil: continue
		for d: Vector2i in Zindan.YONLER:
			var k := h + d
			if z.gecilir(k) and not z.kati.has(k) and _akis[k.y * z.g + k.x] < 0:
				_akis[k.y * z.g + k.x] = u + 1
				kuyruk.append(k)

func akis_yon(p: Vector2) -> Vector2:
	var h := hucre(p)
	if not z.gecilir(h): return Vector2.ZERO
	var en := _akis[h.y * z.g + h.x]
	if en == 0: return Vector2.ZERO
	if en < 0: en = 9999                # sunağın dibinde: herhangi bir açık komşuya çık
	var hedef := h
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var k := h + Vector2i(dx, dy)
			if not z.gecilir(k) or not z.gecilir(h + Vector2i(dx, 0)) or not z.gecilir(h + Vector2i(0, dy)): continue
			var u := _akis[k.y * z.g + k.x]
			if u >= 0 and u < en:
				en = u
				hedef = k
	return (_p(hedef) - p).normalized()

# --- efektler ---
static func yay(m: Vector2, aci: float, r: float, derece: float) -> PackedVector2Array:
	var p := PackedVector2Array([m])
	for i in 13: p.append(m + Vector2.from_angle(aci + deg_to_rad(derece) * (i / 12.0 - 0.5)) * r)
	return p

## Yayın [bas, son] arası; uçlara doğru incelir, savrulan uca doğru kalınlaşır, yön okunur.
static func _hilal(r: float, yari: float, kalin: float, bas: float, son: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	var n := 16
	for i in n + 1: p.append(Vector2.from_angle(lerpf(-yari, yari, lerpf(bas, son, float(i) / n))) * r)
	for i in range(n - 1, 0, -1):
		var k := float(i) / n
		p.append(Vector2.from_angle(lerpf(-yari, yari, lerpf(bas, son, k))) * r * (1.0 - kalin * sin(pow(k, 1.9) * PI)))
	return p

func kesik(sahip: Node2D, aci: float, r: float, derece: float, isaret: float, renk: Color, kay := Vector2(0, -7), kalin := 0.48) -> void:
	var p := Polygon2D.new()
	var yari := deg_to_rad(minf(derece, 356.0)) * 0.5
	p.material = parlak
	p.color = renk
	p.rotation = aci
	p.scale.y = isaret
	p.position = kay
	sahip.add_child(p)
	var t := p.create_tween().set_parallel()
	if derece < 60:                                      # saplama izi: ileri fırlar
		p.polygon = PackedVector2Array([Vector2(8, -2), Vector2(r - 6, -4), Vector2(r + 3, 0), Vector2(r - 6, 4), Vector2(8, 2)])
		p.scale.x = 0.55
		t.tween_property(p, "scale:x", 1.0, 0.05)
	else:                                                # yay silahla birlikte açılır, kuyruğu ardından kapanır
		var ciz := func(k: float): p.polygon = _hilal(r, yari, kalin, clampf((k - 0.4) / 0.6, 0, 1) * 0.8, minf(1.0, 0.5 + k * 1.6))
		ciz.call(0.0)
		t.tween_method(ciz, 0.0, 1.0, 0.18)
	t.tween_property(p, "color:a", 0.0, 0.18).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.chain().tween_callback(p.queue_free)

## Semyaza'nın zinciri: uzanıp geri çekilen halkalar.
func zincir(sahip: Node2D, yon: Vector2, uz: float) -> void:
	var z := Node2D.new()
	z.position = Vector2(0, -7)
	z.rotation = yon.angle()
	for i in int(uz / 5):
		var h := Polygon2D.new()
		h.polygon = PackedVector2Array([Vector2(-3, -1.5), Vector2(3, -1.5), Vector2(3, 1.5), Vector2(-3, 1.5)] if i % 2 else [Vector2(-2, -0.5), Vector2(2, -0.5), Vector2(2, 0.5), Vector2(-2, 0.5)])
		h.color = Color("c9b795") if i % 2 else Color("9a97a3")
		h.position.x = 8 + i * 5
		z.add_child(h)
	sahip.add_child(z)
	var t := z.create_tween()
	t.tween_interval(0.07)
	t.tween_property(z, "scale:x", 0.1, 0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(z.queue_free)

func halka(p: Vector2, r: float, renk: Color) -> void:
	var l := Line2D.new()
	l.width = 3
	l.default_color = renk
	l.closed = true
	for i in 24: l.add_point(Vector2.from_angle(TAU * i / 24) * r)
	l.position = p
	l.scale = Vector2(0.4, 0.4)
	alt.add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "scale", Vector2.ONE * 1.15, 0.22)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.25)
	t.tween_callback(l.queue_free)

func parca(p: Vector2, renk: Color, n: int, yukari: float) -> void:
	var c := CPUParticles2D.new()
	c.position = p
	c.amount = n
	c.one_shot = true
	c.explosiveness = 0.95
	c.lifetime = 0.5
	c.direction = Vector2.UP
	c.spread = 180
	c.initial_velocity_min = 20
	c.initial_velocity_max = 80
	c.gravity = Vector2(0, 90 if yukari == 0 else yukari * 3)
	c.damping_min = 40
	c.damping_max = 90
	c.scale_amount_min = 1
	c.scale_amount_max = 2.5
	c.color = renk
	ust.add_child(c)
	c.emitting = true
	c.finished.connect(c.queue_free)

func golge_iz(kaynak: Sprite2D, p: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = kaynak.texture
	s.hframes = kaynak.hframes
	s.frame = kaynak.frame
	s.offset = kaynak.offset
	s.position = p + kaynak.position
	s.flip_h = kaynak.flip_h
	s.scale = kaynak.scale
	s.skew = kaynak.skew
	s.modulate = Color(0.6, 0.3, 0.8, 0.5)
	alt.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 0.0, 0.3)
	t.tween_callback(s.queue_free)

## Ruhlar oyuncuya doğru uçar, varınca sayılır.
func ruh_uc(p: Vector2, miktar: int) -> void:
	if Oyun.gecit: return
	Oyun.ruh_ekle(miktar)
	Ses.cal("ruh", -14)
	for i in clampi(miktar / 8, 2, 16):
		var s := Polygon2D.new()
		s.polygon = PackedVector2Array([Vector2(-1, -2), Vector2(1, -2), Vector2(2, 1), Vector2(0, 2), Vector2(-2, 1)])
		s.color = Color("9ff0d8")
		s.material = parlak
		s.position = p
		ust.add_child(s)
		var ara := p + Vector2.from_angle(randf() * TAU) * randf_range(14, 34)
		var t := s.create_tween()
		t.tween_property(s, "position", ara, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_method(func(k: float): s.position = ara.lerp(oyuncu.merkez(), k), 0.0, 1.0, randf_range(0.3, 0.5)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_callback(s.queue_free)

func mermi(p: Vector2, hiz: Vector2, hasar: float, ne: String, dost: bool) -> Mermi:
	var m := Mermi.new()
	m.dunya = self
	m.position = p
	m.hiz = hiz
	m.hasar = hasar
	m.ne = ne
	m.dost = dost
	m.material = parlak
	ust.add_child(m)
	return m

func _tehlike_yap(p: Vector2, r: float, sure: float, hasar: float) -> Tehlike:
	var h := Tehlike.new()
	h.dunya = self
	h.material = parlak
	h.position = p
	h.r = r
	h.sure = sure
	h.hasar = hasar
	return h

func tehlike(p: Vector2, r: float, sure: float, hasar: float, takip: Node2D = null, zehir := 0.0, alev := false) -> Tehlike:
	var h := _tehlike_yap(p, r, sure, hasar)
	h.takip = takip
	h.zehir = zehir
	h.alev = alev
	alt.add_child(h)
	return h

## Düşen taş yerde kalır; silahla vurulunca düşmana uçar (Nesne.kiril). En çok TAS_EN_COK tane durur, eskisi ufalanır.
const TAS_EN_COK := 7
func tas_birak(p: Vector2) -> void:
	if duello or duvar_mi(p): return
	var l := get_tree().get_nodes_in_group("atiltas")
	if l.any(func(n): return n.position.distance_to(p) < 14): return
	if l.size() >= TAS_EN_COK:
		l[0].remove_from_group("atiltas")
		l[0].remove_from_group("kirilan")
		l[0].queue_free()
	nesne("atiltas", p).add_to_group("atiltas")

## Geri vurulan taşın isabeti.
func tas_vurdu(d: Canli, y: Vector2) -> void:
	if d is Boss:
		if d.tur == "baba":
			geri_tas += 1
			if geri_tas >= Basarim.GERI_TAS: Basarim.ver("tasla")
		d.vurul(Bolge.dusman_hasari(16), y * 60, d.denge_esik * 0.2)
	else: d.vurul(Bolge.dusman_hasari(26), y * 190, 30)
	parca(d.merkez(), Color("a8a4b4"), 12, -20)
	sars(3)

func isin(p: Vector2, aci: float, uz: float, gen: float, sure: float, hasar: float) -> void:
	var h := _tehlike_yap(p, gen, sure, hasar)
	h.rotation = aci
	h.uzunluk = uz
	alt.add_child(h)

func cizgi_uyari(a: Vector2, b: Vector2, gen: float, sure: float) -> void:
	var h := _tehlike_yap(a, gen * 0.5, sure, 0)
	h.rotation = (b - a).angle()
	h.uzunluk = a.distance_to(b)
	h.sadece_uyari = true
	alt.add_child(h)

func sayi(p: Vector2, yazi: String, renk: Color) -> void: arayuz.sayi(p, yazi, renk)
func sars(g: float) -> void: _sars = maxf(_sars, g * Oyun.ayar.sarsinti)
func it(y: Vector2) -> void: _it = (_it + y * Oyun.ayar.sarsinti).limit_length(6)

## Vuruş anında kısa donma: darbeyi hissettirir.
func dur(sure: float) -> void:
	if duello: return                              # iki ekranın saati ayrılmasın
	Engine.time_scale = 0.05
	await get_tree().create_timer(sure, true, false, true).timeout
	Engine.time_scale = 1.0

# --- hedef, yem, tılsım etkileri ---
func yem_var() -> bool: return is_instance_valid(yem) and not yem.is_queued_for_deletion()
func hedef() -> Vector2: return yem.global_position + Vector2(0, -6) if yem_var() else oyuncu.merkez()

func yem_birak(p: Vector2, sure: float) -> void:
	if yem_var(): yem.queue_free()
	if duvar_mi(p): p = oyuncu.position
	yem = Node2D.new()
	yem.position = p
	varlik.add_child(yem)
	var s := _sprite("tilsimlar", 22, Vector2(0, -8), yem)
	s.frame = Esya.TILSIM.a_bebek.kare
	s.scale = Vector2(1.5, 1.5)
	isik_ekle(yem, Vector2(0, -8), Color("9ab0f0"), 0.7, 0.5)
	var t := yem.create_tween()
	t.tween_interval(sure)
	var y := yem
	t.tween_callback(func():
		patlat(y.position, 38, 15 * (1.0 + Oyun.stat("buyu")))
		y.queue_free())

## Oyuncudan yana patlama.
func patlat(p: Vector2, r: float, hasar: float, yak := false, renk := Color("f7a52b")) -> void:
	halka(p, r, renk)
	cakis(p, renk, 2.4, r / 40.0)
	gorsel.dalga(p, r)
	if yak or renk == Color("f7a52b"): gorsel.leke.ekle(p, r * 0.6, Leke.YANIK)
	parca(p, renk, 26, 0)
	sars(4)
	Ses.cal("sarsinti", -10)
	for d in get_tree().get_nodes_in_group("dusman"):
		if not d.oldu and d.merkez().distance_to(p) < r + d.yaricap:
			d.vurul(hasar, (d.merkez() - p).normalized() * 130, 16)
			if yak: d.yanma = 4.0

func isik_yagdir(p: Vector2, gecikme: float, hasar: float) -> void:
	var l := Line2D.new()
	l.points = PackedVector2Array([Vector2(12, -120), Vector2.ZERO])
	l.width = 4
	l.default_color = Color("cfe6ff")
	l.material = parlak
	l.position = p
	l.modulate.a = 0
	ust.add_child(l)
	var t := l.create_tween()
	t.tween_interval(gecikme + 0.05)
	t.tween_callback(func():
		l.modulate.a = 1
		patlat(p, 20, hasar, false, Color("cfe6ff")))
	t.tween_property(l, "modulate:a", 0.0, 0.18)
	t.tween_callback(l.queue_free)

# --- ganimet ---
func ganimet(p: Vector2, e: Dictionary) -> void:
	var n := Nesne.new()
	n.tur = "ganimet"
	n.esya = e
	n.dunya = self
	n.position = p
	varlik.add_child.call_deferred(n)

func ganimet_dusur(d: Dusman) -> void:
	if Oyun.gecit: return
	var sans := 0.055 * Oyun.KALABALIK * (1.0 + Oyun.stat("bulma"))
	if d.elit or randf() < sans: ganimet(d.position, Esya.rastgele(Oyun.derinlik(), Oyun.stat("bulma"), d.elit))
	elif randf() < 0.22 * Oyun.KALABALIK:
		var k := randi_range(1, 3) + Oyun.kat / 2
		Oyun.kul += k
		sayi(d.merkez() + Vector2(0, -8), Dil.c("+%d ash") % k, Color("9a97a3"))

func _sahip(ad: String) -> bool:
	return Oyun.butun_esya().any(func(e): return e.ad == ad)

## Yan dövüşün ödülü yalnız ilk zaferde verilir.
func _ek_ganimeti(b: Boss, ilk: bool) -> void:
	if not ilk: return
	Oyun.kul += 120
	var p := b.position.clamp(boss_alani.position + Vector2(50, 40), boss_alani.end - Vector2(50, 60))
	ganimet(p + Vector2(-22, 14), Esya.silah({semyaza = "zincir", tufan = "yay", yokluk = "asa"}[b.tur], 3))
	ganimet(p + Vector2(22, 14), Esya.tilsim({semyaza = "zincir", tufan = "nehir", yokluk = "a_korkma"}[b.tur], 3))

func boss_ganimeti(b: Boss) -> void:
	Oyun.kul += 20 + 5 * Oyun.kat
	var ef: String = Oyun.BOSS_SILAH.get(b.tur, "")
	var oz: Array = Oyun.BOSS_TILSIM.get(b.tur, [])
	var p := b.position.clamp(boss_alani.position + Vector2(50, 40), boss_alani.end - Vector2(50, 30))
	if ef != "" and not _sahip(ef): ganimet(p + Vector2(-22, 14), Esya.silah(ef))
	else: ganimet(p + Vector2(-22, 14), Esya.silah(Esya.siradan().pick_random(), 3 if ef != "" or Oyun.kat >= 7 else 2))
	if b.tur == "lucifer" and Oyun.dongu >= 1 and not _sahip("michael"): ganimet(p + Vector2(0, 26), Esya.silah("michael"))
	if Oyun.lanetler.size() >= Oyun.LANET_SINIR: ganimet(p + Vector2(0, -14), Esya.rastgele(Oyun.derinlik(), Oyun.stat("bulma") + 0.5, true))
	if not oz.is_empty() and not _sahip(oz[0]): ganimet(p + Vector2(22, 14), Esya.tilsim(oz[0], oz[1]))
	else: ganimet(p + Vector2(22, 14), Esya.tilsim(["a_korkma", "a_bebek", "a_yagmur", "a_sifa", "a_kanat"].pick_random(), 1 + Oyun.kademe()))
