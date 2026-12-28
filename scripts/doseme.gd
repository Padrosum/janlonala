class_name Doseme
extends RefCounted
## Odaların eşyası: bölgeye özel parçalar, kurgulu odalar (mezarlık, kütüphane...), alçak duvarlar, dövüşte kırılanlar, gizli oda.
## Dolu eşya koridor hattına ve oda ortasına konmaz, odayı bölmez, tek karelik aralık bırakmaz (_sigar).

const AD := ["heykel_devrik", "dev_kok", "saksi", "saban", "balya", "cit", "kutuk_yatik", "kutuk", "kaya_yosun", "kemik_dag", "kafes", "direk",
	"araba", "kan_kupu", "dikili", "raf", "kursu", "kristal", "orak_masa", "kazan", "boga", "sutun_devrik", "melek", "taht",
	"mezar", "mezar_kirik", "masa", "cadir", "ates", "varil", "istif", "samdan",
	"cicek", "yaprak", "tirmik", "basak", "kapan", "mantarcik", "zincir", "kaburga", "kan_izi", "el", "parsomen", "run", "koz", "kul", "tuy", "cam",
	"mum", "post", "kase", "hali",
	"tas_yigini", "sunak_kirik", "heykel_kol", "moloz", "kundak"]              # esya.png kareleri; tools/sprite_uret.py ESYA ile aynı sıra
const SUTUN := 8
const GENIS := ["heykel_devrik", "dev_kok", "saban", "kutuk_yatik", "kemik_dag", "araba", "raf", "orak_masa", "sutun_devrik", "masa", "cadir", "heykel_kol"]       # iki karo
const ISIKLI := {ates = "ff9440", kazan = "ff7a30", samdan = "ffc070", kristal = "9a84e0"}
## Bölge başına: dolu eşya, yassı eşya, kurgulu oda türleri.
const BOLGE := [
	[["heykel_devrik", "dev_kok", "saksi"], ["cicek", "yaprak"], ["mezarlik", "kamp"]],
	[["saban", "balya", "cit"], ["tirmik", "basak"], ["ambar", "kamp"]],
	[["kutuk_yatik", "kutuk", "kaya_yosun"], ["kapan", "mantarcik"], ["kamp", "zindan"]],
	[["kemik_dag", "kafes", "direk"], ["zincir", "kaburga"], ["zindan", "mezarlik"]],
	[["araba", "kan_kupu", "dikili"], ["kan_izi", "el"], ["mezarlik", "ayin"]],
	[["kursu", "kristal", "raf"], ["parsomen", "run"], ["kutuphane", "ayin"]],
	[["orak_masa", "kazan", "boga"], ["koz", "kul"], ["yemekhane", "ayin"]],
	[["sutun_devrik", "melek", "taht"], ["tuy", "cam"], ["kutuphane", "zindan", "yemekhane"]],
	[["tas_yigini", "sunak_kirik", "heykel_kol"], ["moloz", "kundak"], ["ayin", "mezarlik", "kamp"]],
]
## Kurgulu oda: [eşya, dx, dy] dört köşeye aynalanır; duvar: üst duvar boyunca dizilenler; yassi: aralara serpilenler.
const TEMA := {
	mezarlik = {kose = [["mezar", 5, 3], ["mezar_kirik", 8, 3], ["mezar", 5, 6], ["mezar", 8, 6], ["mezar_kirik", 11, 3]], duvar = [], yassi = ["mum", "el", "kaburga"]},
	kamp = {kose = [["cadir", 8, 5], ["istif", 6, 3], ["varil", 9, 3]], duvar = ["varil", "istif"], yassi = ["post", "kase"], tek = "ates"},
	ambar = {kose = [["istif", 6, 4], ["varil", 7, 4], ["balya", 8, 4], ["varil", 6, 6]], duvar = ["istif", "varil", "balya", "istif"], yassi = ["basak", "kase"]},
	zindan = {kose = [["kafes", 6, 4], ["direk", 9, 4], ["kafes", 6, 6]], duvar = ["kafes", "kafes", "direk"], yassi = ["zincir", "kaburga", "kan_izi"]},
	kutuphane = {kose = [["raf", 5, 4], ["raf", 7, 4], ["kursu", 6, 6]], duvar = ["raf", "raf", "raf", "samdan"], yassi = ["parsomen", "mum"]},
	yemekhane = {kose = [["masa", 5, 4], ["masa", 7, 4], ["masa", 5, 7]], duvar = ["varil", "samdan", "istif"], yassi = ["kase", "kase", "hali"]},
	ayin = {kose = [["samdan", 5, 3], ["dikili", 7, 5]], duvar = ["samdan"], yassi = ["run", "mum", "kan_izi"], hali = true},
}
const GIZLI_YAZI := ["Someone hid here, and was not found.", "The dust has kept no footprint.", "It was walled up from the inside.", "What was left here was left for no one."]

static func kapat(z: Zindan, h: Vector2i, dekor: String) -> void:
	z.sutunlar.append(h)
	z.dekor[h] = dekor
	z._dolu[h] = "sutun"

## Oyunda kırılan dolu eşyanın yeri açılır.
static func ac(z: Zindan, h: Vector2i) -> void:
	z.sutunlar.erase(h)
	z.dekor.erase(h)
	z._dolu.erase(h)

static func _ferah(h: Vector2i, bos: Callable) -> bool:       # hücre 2x2'lik boş bir alanın parçası mı
	for dx: int in [-1, 0]:
		for dy: int in [-1, 0]:
			var k := h + Vector2i(dx, dy)
			if bos.call(k) and bos.call(k + Vector2i.RIGHT) and bos.call(k + Vector2i.DOWN) and bos.call(k + Vector2i.ONE): return true
	return false

static func _sigar(z: Zindan, o: Dictionary, c: Array) -> bool:
	for h: Vector2i in c:
		var m: Vector2i = (h - o.orta).abs()
		if not o.alan.has_point(h) or not z.yurunur(h) or z._dolu.has(h) or z.yol.has(h) or (m.x <= 4 and m.y <= 2): return false
	var once := func(k: Vector2i) -> bool: return z.gecilir(k)
	var sonra := func(k: Vector2i) -> bool: return z.gecilir(k) and k not in c
	var halka := {}
	var cevre := {}
	for h: Vector2i in c:
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				var k := h + Vector2i(dx, dy)
				if not sonra.call(k): continue
				cevre[k] = true
				if absi(dx) < 2 and absi(dy) < 2: halka[k] = true
	if halka.is_empty(): return false
	for k: Vector2i in halka: if not _ferah(k, sonra) and _ferah(k, once): return false
	var sira: Array = [halka.keys()[0]]                       # çevre tek parça kalmalı
	var g := {sira[0]: true}
	while not sira.is_empty():
		var h: Vector2i = sira.pop_back()
		for d: Vector2i in Zindan.YONLER:
			if cevre.has(h + d) and not g.has(h + d):
				g[h + d] = true
				sira.append(h + d)
	return halka.keys().all(func(k): return g.has(k))

static func koy(z: Zindan, o: Dictionary, ad: String, h: Vector2i) -> bool:
	var c := [h, h + Vector2i.RIGHT] if ad in GENIS else [h]
	if not _sigar(z, o, c): return false
	for k: Vector2i in c: kapat(z, k, "esya")
	z.esyalar.append({ad = ad, h = h, en = c.size(), kati = true})
	return true

static func ser(z: Zindan, ad: String, h: Vector2i) -> void:
	if not z.yurunur(h) or z._dolu.has(h) or (ad == "hali" and not z.gecilir(h + Vector2i.RIGHT)): return
	z._dolu[h] = "dokuntu"
	z.esyalar.append({ad = ad, h = h, en = 2 if ad == "hali" else 1, kati = false})

static func _hucre(z: Zindan, o: Dictionary) -> Vector2i:
	return Vector2i(z._r.randi_range(o.alan.position.x, o.alan.end.x - 1), z._r.randi_range(o.alan.position.y, o.alan.end.y - 1))

static func _sec(z: Zindan, a: Array): return a[z._r.randi_range(0, a.size() - 1)]

## Duvara yakın bir hücre: birkaç adaydan çevresinde en çok duvar olanı.
static func _kenar(z: Zindan, o: Dictionary) -> Vector2i:
	var en := Vector2i(-1, -1)
	var puan := -1
	for _i in 5:
		var h := _hucre(z, o)
		if not z.gecilir(h): continue
		var p := 0
		for dy in range(-2, 3): for dx in range(-2, 3): if not z.yurunur(h + Vector2i(dx, dy)): p += 1
		if p > puan:
			puan = p
			en = h
	return en

static func oda(z: Zindan, i: int) -> void:
	var o := z.odalar[i]
	if o.tur == "boss": return
	var r := z._r
	var dovus: bool = o.tur in ["savas", "me"]
	var b: Array = BOLGE[z.bolge]
	var tema: String = _sec(z, b[2]) if dovus and r.randf() < 0.5 else ""
	if tema != "": _tema(z, o, tema)
	elif o.tur == "savas" and r.randf() < 0.5: _sutunlar(z, o)
	if dovus and o.alan.size.x >= 20 and r.randf() < (0.35 if tema != "" else 0.75): _bolmeler(z, o)
	var n := r.randi_range(1, 3) if tema != "" else r.randi_range(4, 7) if dovus else r.randi_range(2, 4)
	for _k in n * 4:
		if n > 0 and koy(z, o, _sec(z, b[0]), _kenar(z, o)): n -= 1
	for _k in r.randi_range(5, 9) if dovus else 4: ser(z, _sec(z, b[1]), _hucre(z, o))
	if dovus: _kirilanlar(z, o)

static func _tema(z: Zindan, o: Dictionary, ad: String) -> void:
	var t: Dictionary = TEMA[ad]
	o.tema = ad
	for sx: int in [-1, 1]:
		for sy: int in [-1, 1]:
			for e: Array in t.kose:
				if z._r.randf() < 0.85: koy(z, o, e[0], o.orta + Vector2i(sx * e[1] - (1 if sx < 0 and e[0] in GENIS else 0), sy * e[2]))
	if not t.duvar.is_empty():
		var x: int = o.alan.position.x + 1
		while x < o.alan.end.x - 1:
			var e: String = _sec(z, t.duvar)
			var h := Vector2i(x, o.alan.position.y)
			while h.y < o.orta.y and not z.yurunur(h): h.y += 1
			if z._r.randf() < 0.8: koy(z, o, e, h)
			x += 2 if e in GENIS else z._r.randi_range(1, 2)
	if t.has("tek"):
		for _i in 20: if koy(z, o, t.tek, _hucre(z, o)): break
	if t.has("hali"): for x: int in [-3, -1, 1]: ser(z, "hali", o.orta + Vector2i(x, 2))
	for _i in 8: ser(z, _sec(z, t.yassi), _hucre(z, o))

## Simetrik sütunlar; bir kısmı çatlaktır, vurulunca devrilir.
static func _sutunlar(z: Zindan, o: Dictionary) -> void:
	var b: Vector2i = o.alan.size
	for sx: int in [-1, 1]:
		for sy: int in [-1, 1]:
			for ux: int in ([3, b.x / 2 - 4] if b.x > 21 else [b.x / 4 + 1]):
				var h: Vector2i = o.orta + Vector2i(sx * ux, sy * maxi(3, b.y / 4))
				if not _sigar(z, o, [h]): continue
				var catlak := z._r.randf() < 0.35
				kapat(z, h, "esya" if catlak else "sutun")
				if catlak: z.kirilanlar.append({tur = "devrik", h = h})

## Odayı köşelere ayıran alçak duvar parçaları: düz ya da L.
static func _bolmeler(z: Zindan, o: Dictionary) -> void:
	for sx: int in [-1, 1]:
		for sy: int in [-1, 1]:
			if z._r.randf() < 0.3: continue
			var k: Vector2i = o.orta + Vector2i(sx * z._r.randi_range(5, 7), sy * 3)
			var c := [k]
			var yatay := z._r.randf() < 0.5
			for i in range(1, z._r.randi_range(3, 4)): c.append(k + (Vector2i(sx * i, 0) if yatay else Vector2i(0, sy * i)))
			if z._r.randf() < 0.4: c.append(k + (Vector2i(0, sy) if yatay else Vector2i(sx, 0)))
			if not _sigar(z, o, c): continue
			for h: Vector2i in c: kapat(z, h, "bolme")

static func _kirilanlar(z: Zindan, o: Dictionary) -> void:
	var r := z._r
	for _i in _sec(z, [0, 1, 1, 2]):
		var h := z._bos(o, "kup", 4)
		if h.x >= 0: z.kirilanlar.append({tur = "kup", h = h})
	if r.randf() < 0.45:
		for _i in 12:
			var h := _hucre(z, o)
			var c := [h, h + (Vector2i.RIGHT if r.randf() < 0.6 else Vector2i.DOWN)]
			if not _sigar(z, o, c): continue
			for k: Vector2i in c:
				kapat(z, k, "esya")
				z.kirilanlar.append({tur = "barikat", h = k})
			break
	if o.tur == "savas" and r.randf() < 0.3:                  # avize ve onu tutan halat
		var h := z._bos(o, "halat", 4)
		var y: Vector2i = o.orta + Vector2i(r.randi_range(-3, 3), r.randi_range(-2, 2))
		if h.x >= 0 and z.gecilir(y): z.kirilanlar.append({tur = "halat", h = h, avize = y})

## Bir odanın üst duvarının ardında, çatlağı kırılınca açılan küçük oda. Zemini o ana dek duvardır.
static func gizli(z: Zindan) -> void:
	var aday := range(z.odalar.size()).filter(func(i): return i != z.pusu_oda and z.odalar[i].tur not in ["boss", "inis"])
	while not aday.is_empty():
		var i: int = aday.pop_at(z._r.randi_range(0, aday.size() - 1))
		var a: Rect2i = z.odalar[i].alan
		var xler := range(a.position.x, a.end.x - 1)
		while not xler.is_empty():
			var h := Vector2i(xler.pop_at(z._r.randi_range(0, xler.size() - 1)), a.position.y)
			while h.y < a.end.y and not z.yurunur(h): h.y += 1
			var ic := Rect2i(h.x - 2, h.y - 7, 6, 4)
			if ic.position.y < 2 or ic.position.x < 2 or ic.end.x > z.g - 2: continue
			var uygun := true
			for yy in range(ic.position.y - 2, h.y):
				for xx in range(ic.position.x - 2, ic.end.x + 2):
					if z.yurunur(Vector2i(xx, yy)) and (yy < ic.end.y + 1 or (xx >= h.x - 1 and xx <= h.x + 2)): uygun = false
			for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
				if not z.gecilir(h + d) or z._dolu.get(h + d, "") in ["mesale", "diken", "nesne"]: uygun = false
			if not uygun: continue
			var c: Array[Vector2i] = []
			for yy in range(ic.position.y, ic.end.y): for xx in range(ic.position.x, ic.end.x): c.append(Vector2i(xx, yy))
			for yy in range(ic.end.y, h.y): for xx: int in [h.x, h.x + 1]: c.append(Vector2i(xx, yy))
			z.gizli = {kapi = h + Vector2i.UP, alan = ic, hucre = c, acik = false, oda = i}
			return
