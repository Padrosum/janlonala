class_name Zindan
extends RefCounted
## Prosedürel zindan üretici. Aynı tohum aynı zindanı verir.
## 1) ızgarada rastgele büyüyen oda ağacı  2) birkaç ek bağlantı (döngü)
## 3) girişe en uzak odadan sonra ocak + tek girişli boss odası  4) içerik

const HW := 36      # bir ızgara hücresinin karo genişliği
const HH := 29
const YONLER := [Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN]
## Bölgenin düşmanları (Oyun.KATLAR sırasıyla) ve elit/bekçi türü.
const HAVUZ := [
	["yilan", "yilan", "sarmasik", "asker", "kok"],
	["korkuluk", "korkuluk", "karga", "karga", "akrep", "tasci"],
	["kurt", "kurt", "mantar", "okcu", "agci"],
	["melez", "melez", "asker", "okcu", "etimmu", "emici"],
	["ceset", "ceset", "etimmu", "akrep", "melez", "yigin", "emici"],
	["cirak", "cirak", "golge", "rahip", "yansi"],
	["kurbanci", "kurbanci", "kor", "galla", "rahip", "davulcu"],
	["dusmus", "dusmus", "golge", "golge", "rahip", "galla", "kanat", "kanat"],
	["taslayan", "taslayan", "tasbebek", "tasbebek", "putparca", "kurbanci"],
]
const LANETLI_SANS := 0.45         # kat başına lanetli sandık (ilk katta yok)
const TEK := ["emici", "davulcu", "yansi", "agci", "yigin", "putparca"]      # bir odada en çok bir tane
const ELIT := ["asker", "korkuluk", "kurt", "melez", "galla", "cirak", "galla", "dusmus", "tasci"]

var g := 0
var y := 0
var zemin: PackedByteArray        # 1 = yürünür
var odalar: Array[Dictionary] = []
var sutunlar: Array[Vector2i] = []
var dekor := {}                    # sütun yerine çizilecek resim (ArenaHarita.DEKOR); "bolme" alçak duvar, "esya" resmi ve gövdesi ayrı
var esyalar: Array[Dictionary] = []      # Doseme: {ad, h, en, kati}
var kirilanlar: Array[Dictionary] = []   # Doseme: {tur, h, avize?}
var gizli := {}                    # Doseme.gizli: {kapi, alan, hucre, acik}
var yol := {}                      # koridor hatları: dolu eşya konmaz
var dikenler: Array[Vector2i] = []
var testiler: Array[Vector2i] = []
var mesaleler: Array[Vector2i] = []
var dokuntular: Array[Vector2i] = []
var sandiklar: Array[Vector2i] = []
var dusmanlar: Array[Dictionary] = []
var sis_hucre := Vector2i.ZERO     # boss kapısı
var sis_dikey := false             # kapı dikey bir çizgi mi (yandan giriş)
var boss_oda := -1                 # son oda: boss ya da "inis"
var bosslu := true
var tutsak := Vector2i(-1, -1)     # Karsilasma: kafesin, lanetli sandığın ve izin yeri; -1 ise yok
var lanetli := Vector2i(-1, -1)
var iz := Vector2i(-1, -1)
var pusu_oda := -1                 # içine girilince kapıları kapanan oda
var pusu_dalga: Array = []         # [[tür, ...], [tür, ...]]
var bolge := 0
var harita: Array = []             # boss odasının ya da düello arenasının satırları
var kati := {}                     # sunak/ocak gibi gövdeli nesneler: yol bulma etrafından dolaşır
var _dolu := {}
var _r := RandomNumberGenerator.new()

## Çift sıradaki katlarda (2, 4, ...) boss vardır; diğerlerinde merdiveni bir bekçi tutar.
static func uret(tohum: int, kat: int, bolge := -1) -> Zindan:
	if kat > 17: kat = 16 + kat % 2          # Sonsuz İniş: zindan büyümeyi bırakır, zorluk düşmanlarda sürer
	var z := Zindan.new()
	z._r.seed = tohum
	z.bosslu = kat % 2 == 1
	z.bolge = bolge if bolge >= 0 else kat / 2
	z.harita = ArenaHarita.HARITA[z.bolge]
	z._agac(9 + kat / 5)
	if not z.bosslu: z.odalar[z.boss_oda].tur = "inis"
	z._oy()
	z._icerik(kat)
	for h: Vector2i in z.yol:                    # koridorlar da çıplak kalmasın
		if z._r.randf() < 0.05 and z.oda_bul(h) < 0: Doseme.ser(z, Doseme.BOLGE[z.bolge][1][z._r.randi_range(0, 1)], h)
	Doseme.gizli(z)
	z._karsilasma(kat)
	return z

## Boss Geçidi: küçük bir giriş ve üstünde boss arenası.
static func uret_gecit(tohum: int, kat: int, bolge_: int, harita_ := []) -> Zindan:
	var z := Zindan.new()
	z._r.seed = tohum
	z.bolge = bolge_
	z.harita = harita_ if harita_ else ArenaHarita.HARITA[bolge_]
	z._oda_ekle(Vector2i.ZERO, "giris")
	z.boss_oda = z._oda_ekle(Vector2i.UP, "boss")
	z._bagla(0, 1)
	z._oy()
	z._icerik(kat)
	return z

## Düello arenası: tek oda, kapısı yok.
static func uret_duello(tohum: int, harita_: Array) -> Zindan:
	var z := Zindan.new()
	z._r.seed = tohum
	z.harita = harita_
	z.boss_oda = z._oda_ekle(Vector2i.ZERO, "boss")
	z._oy()
	z._icerik(0)
	return z

func yurunur(h: Vector2i) -> bool:
	return h.x >= 0 and h.y >= 0 and h.x < g and h.y < y and zemin[h.y * g + h.x] == 1

func gecilir(h: Vector2i) -> bool:
	return yurunur(h) and not _dolu.get(h, "") == "sutun"

func oda_bul(h: Vector2i) -> int:
	for i in odalar.size():
		if odalar[i].alan.has_point(h):
			return i
	return -1

func oda_tur(tur: String) -> int:
	for i in odalar.size():
		if odalar[i].tur == tur:
			return i
	return -1

func _oda_ekle(izgara: Vector2i, tur: String) -> int:
	odalar.append({izgara = izgara, tur = tur, bag = [], uzak = 0, alan = Rect2i(), orta = Vector2i.ZERO})
	return odalar.size() - 1

func _bagla(a: int, b: int) -> void:
	odalar[a].bag.append(b)
	odalar[b].bag.append(a)

func _agac(adet: int) -> void:
	var yer := {Vector2i.ZERO: _oda_ekle(Vector2i.ZERO, "giris")}
	while odalar.size() < adet:
		var i := _r.randi_range(maxi(0, odalar.size() - 4), odalar.size() - 1) if _r.randf() < 0.7 else _r.randi_range(0, odalar.size() - 1)
		var h: Vector2i = odalar[i].izgara + YONLER[_r.randi_range(0, 3)]
		if yer.has(h):
			continue
		yer[h] = _oda_ekle(h, "savas")
		_bagla(i, yer[h])
	for i in odalar.size():
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			var k: int = yer.get(odalar[i].izgara + d, -1)
			if k >= 0 and k not in odalar[i].bag and _r.randf() < 0.18:
				_bagla(i, k)
	# girişe uzaklık
	var kuyruk := [0]
	var goruldu := {0: true}
	while not kuyruk.is_empty():
		var i: int = kuyruk.pop_front()
		for k: int in odalar[i].bag:
			if not goruldu.has(k):
				goruldu[k] = true
				odalar[k].uzak = odalar[i].uzak + 1
				kuyruk.append(k)
	# boss odası: en uzak, boş komşusu olan odaya eklenir
	var sira := range(1, odalar.size())
	sira.sort_custom(func(a, b): return odalar[a].uzak > odalar[b].uzak)
	for i: int in sira:
		for d: Vector2i in YONLER:
			var h: Vector2i = odalar[i].izgara + d
			if bosslu and d == Vector2i.DOWN: continue      # arenaların üst duvarı dekorundur, kapı oradan açılmaz
			if boss_oda < 0 and not yer.has(h):
				boss_oda = _oda_ekle(h, "boss")
				_bagla(i, boss_oda)
				odalar[boss_oda].uzak = odalar[i].uzak + 1
				odalar[i].tur = "ocak"
				sis_dikey = d.x != 0
		if boss_oda >= 0:
			break
	# iki ME odası: önce çıkmaz sokaklar
	var aday := range(1, odalar.size()).filter(func(i): return odalar[i].tur == "savas")
	aday.sort_custom(func(a, b): return odalar[a].bag.size() * 10 - odalar[a].uzak < odalar[b].bag.size() * 10 - odalar[b].uzak)
	for i: int in aday.slice(0, 2):
		odalar[i].tur = "me"
	var pusu := aday.slice(2)
	var uzakta := pusu.filter(func(i): return odalar[i].uzak >= 2)
	if not uzakta.is_empty(): pusu = uzakta
	if not pusu.is_empty(): pusu_oda = pusu[_r.randi_range(0, pusu.size() - 1)]

## Pusu odasının kapı ağızları: odayı çeviren karelerden yürünür olanlar.
func pusu_kapilari() -> Array[Vector2i]:
	var c: Array[Vector2i] = []
	var a: Rect2i = odalar[pusu_oda].alan.grow(1)
	for yy in range(a.position.y, a.end.y):
		for xx in range(a.position.x, a.end.x):
			if (yy in [a.position.y, a.end.y - 1] or xx in [a.position.x, a.end.x - 1]) and yurunur(Vector2i(xx, yy)): c.append(Vector2i(xx, yy))
	return c

## Havuzdan n düşman; destekçiler (TEK) bir arada yığılmaz.
func _sec(havuz: Array, n: int) -> Array:
	var c := []
	while c.size() < n:
		var t: String = havuz[_r.randi_range(0, havuz.size() - 1)]
		if t not in TEK or t not in c: c.append(t)
	return c

func _ac(h: Vector2i) -> void:
	zemin[h.y * g + h.x] = 1

func _oy() -> void:
	var az := Vector2i(999, 999)
	var cok := Vector2i(-999, -999)
	for o in odalar:
		az = az.min(o.izgara)
		cok = cok.max(o.izgara)
	g = (cok.x - az.x + 1) * HW
	y = (cok.y - az.y + 1) * HH
	zemin.resize(g * y)
	for o in odalar:
		o.izgara -= az
		var b := Vector2i(_r.randi_range(18, 26), _r.randi_range(13, 19)) if _r.randf() < 0.65 else Vector2i(_r.randi_range(15, 19), _r.randi_range(12, 14))
		if o.tur == "boss": b = Vector2i(harita[0].length(), harita.size())
		elif o.tur == "inis": b = Vector2i(19, 15)
		elif o.tur == "giris": b = Vector2i(14, 11)
		elif o.tur == "ocak": b = Vector2i(17, 13)
		var bos := Vector2i(HW, HH) - b
		var k := Vector2i(_r.randi_range(5, bos.x - 5), _r.randi_range(5, bos.y - 5))
		o.alan = Rect2i(o.izgara * Vector2i(HW, HH) + k, b)
		o.orta = o.alan.position + b / 2
		var bicim := _r.randi_range(0, 4) if o.tur in ["savas", "me"] else 0
		for yy in b.y:
			for xx in b.x:
				var kx := mini(xx, b.x - 1 - xx)
				var ky := mini(yy, b.y - 1 - yy)
				var kapali := false
				match bicim:
					1: kapali = kx + ky < 5
					2: kapali = pow((xx + 0.5) / b.x * 2 - 1, 2) + pow((yy + 0.5) / b.y * 2 - 1, 2) > 1.1
					3: kapali = kx < 5 and ky < 4
				if o.tur == "boss": kapali = harita[yy][xx] == "#"
				if not kapali:
					_ac(o.alan.position + Vector2i(xx, yy))
	for i in odalar.size():
		for k: int in odalar[i].bag:
			if k > i:
				_koridor(odalar[i], odalar[k])

func _koridor(a: Dictionary, b: Dictionary) -> void:
	var p: Vector2i = a.orta
	var q: Vector2i = b.orta
	var yari := 1 if b.tur in ["boss", "inis"] else 2          # sis kapısı üç karo; öbür koridorlar beş
	if a.izgara.y == b.izgara.y:
		var xm: int = maxi(a.izgara.x, b.izgara.x) * HW
		_serit(p, Vector2i(xm, p.y), yari)
		_serit(Vector2i(xm, p.y), Vector2i(xm, q.y), yari)
		_serit(Vector2i(xm, q.y), q, yari)
	else:
		var ym: int = maxi(a.izgara.y, b.izgara.y) * HH
		_serit(p, Vector2i(p.x, ym), yari)
		_serit(Vector2i(p.x, ym), Vector2i(q.x, ym), yari)
		_serit(Vector2i(q.x, ym), q, yari)
	if b.tur in ["boss", "inis"]:
		var r: Rect2i = b.alan
		if sis_dikey:
			sis_hucre = Vector2i(r.position.x if p.x < q.x else r.end.x - 1, q.y)
		else:
			sis_hucre = Vector2i(q.x, r.position.y if p.y < q.y else r.end.y - 1)

func _serit(a: Vector2i, b: Vector2i, n: int) -> void:
	for yy in range(mini(a.y, b.y) - n, maxi(a.y, b.y) + n + 1):
		for xx in range(mini(a.x, b.x) - n, maxi(a.x, b.x) + n + 1):
			_ac(Vector2i(xx, yy))
			if xx >= mini(a.x, b.x) - 1 and xx <= maxi(a.x, b.x) + 1 and yy >= mini(a.y, b.y) - 1 and yy <= maxi(a.y, b.y) + 1: yol[Vector2i(xx, yy)] = true

## Odada, çevresi tamamen boş bir hücre bul.
func _bos(o: Dictionary, ne: String, merkezden := 0) -> Vector2i:
	for _i in 80:
		var h := Vector2i(_r.randi_range(o.alan.position.x + 1, o.alan.end.x - 2), _r.randi_range(o.alan.position.y + 1, o.alan.end.y - 2))
		if _dolu.has(h) or Vector2(h - o.orta).length() < merkezden:
			continue
		var uygun := true
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var k := h + Vector2i(dx, dy)
				if not yurunur(k) or _dolu.get(k, "") == "sutun":
					uygun = false
		if uygun:
			_dolu[h] = ne
			return h
	return Vector2i(-1, -1)

func _icerik(kat_: int) -> void:
	var kat := kat_ * 2.0 / 15.0            # 0..2
	var kd := mini(kat_ / 6, 2)
	var havuz: Array = HAVUZ[bolge]
	for i in odalar.size():
		var o := odalar[i]
		var b: Vector2i = o.alan.size
		if o.tur == "boss":
			for yy in b.y:
				for xx in b.x:
					var c: String = harita[yy][xx]
					if ArenaHarita.DEKOR.has(c):
						var h: Vector2i = o.alan.position + Vector2i(xx, yy)
						sutunlar.append(h)
						dekor[h] = ArenaHarita.DEKOR[c]
						_dolu[h] = "su" if c == "~" else "sutun"
		if o.tur in ["ocak", "me", "giris", "inis"]:
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					_dolu[o.orta + Vector2i(dx, dy)] = "nesne"
		# meşaleler üst duvar dibinde
		for px: int in ([1, 3] if b.x > 14 else [2]):
			var h := Vector2i(o.alan.position.x + b.x * px / 4, o.alan.position.y)
			for _k in 5:
				if not yurunur(h): h.y += 1
			if yurunur(h) and not yurunur(h + Vector2i.UP) and not _dolu.has(h):
				mesaleler.append(h)
				_dolu[h] = "mesale"
		Doseme.oda(self, i)
		for _k in 0 if o.tur == "boss" else _r.randi_range(2, 5):
			var h := _bos(o, "dokuntu")
			if h.x >= 0: dokuntular.append(h)
		if o.tur == "inis":
			_dusman(o, ELIT[bolge], true)
			if not dusmanlar.is_empty(): dusmanlar[-1].bekci = true
			for t: String in _sec(havuz, 3 + kd): _dusman(o, t, false)
		if o.tur not in ["savas", "me"]:
			continue
		if o.tur == "savas" and i != pusu_oda and _r.randf() < 0.32:
			var h := _bos(o, "sandik", 4)
			if h.x >= 0: sandiklar.append(h)
		for _k in _r.randi_range(0, 4):
			var h := _bos(o, "testi", 4)
			if h.x >= 0: testiler.append(h)
		if _r.randf() < 0.3 + kat * 0.12:
			var h := _bos(o, "diken")
			for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
				if h.x >= 0 and yurunur(h + d) and _dolu.get(h + d, "diken") == "diken":
					_dolu[h + d] = "diken"
					dikenler.append(h + d)
		if i == pusu_oda:                       # boş görünür; düşmanlar iki dalgada gelir
			var az := 1 if kat_ == 0 else 0
			pusu_dalga = [_sec(havuz, 3 + kd - az), _sec(havuz, 4 + kd - az)]
			continue
		var adet := _r.randi_range(4, 5) + (1 if o.uzak > 2 and _r.randf() < 0.25 + kat * 0.2 else 0)
		if o.tur == "me":
			adet = 2 + kd
			_dusman(o, ELIT[bolge], true)
		for t: String in _sec(havuz, adet): _dusman(o, t, false)

func _dusman(o: Dictionary, tur: String, elit: bool) -> void:
	var h := _bos(o, "dusman", 2)
	if h.x >= 0:
		dusmanlar.append({tur = tur, hucre = h, elit = elit})

## İçerik bittikten sonra çağrılır: zindanın kalanı aynı tohumda değişmesin.
func _karsilasma(kat: int) -> void:
	var aday := range(1, odalar.size()).filter(func(i): return odalar[i].tur == "savas" and i != pusu_oda)
	aday.sort_custom(func(a, b): return odalar[a].uzak > odalar[b].uzak)
	if not bosslu: tutsak = _yer(aday)
	if kat > 0 and _r.randf() < LANETLI_SANS: lanetli = _yer(aday)
	aday.reverse()                                            # iz girişe yakın: ipucu işe yarasın
	var baska := aday.filter(func(i): return i != gizli.get("oda", -1))
	iz = _yer(baska if not baska.is_empty() else range(odalar.size()).filter(func(i): return odalar[i].tur == "me"))

## Adayların ilk uygun odasında boş bir yer; oda listeden düşer.
func _yer(aday: Array) -> Vector2i:
	while not aday.is_empty():
		var h := _bos(odalar[aday.pop_front()], "nesne", 3)
		if h.x >= 0: return h
	return Vector2i(-1, -1)
