class_name Basarim
extends RefCounted
## Başarımlar: her hedef bir görünüş açar, güç vermez. Kayıt yuvalarından ayrı, tek dosyada durur.
## İlerlemeden okunabilenler `tara` ile (eski kayıtlar dahil), dövüş içi olanlar `ver` ile açılır.

const KESIM := 1000
const HIZLI := 1200.0             # geçit için saniye
const GERI_TAS := 5
const LISTE := [
	{id = "lucifer", ad = "Cast Down Again", alt = "Fell Lucifer.", odul = ["bas", 5]},
	{id = "baba", ad = "The Last Stone", alt = "Fell the Father in the Valley of Stones.", odul = ["bas", 6]},
	{id = "sonsuz20", ad = "No Bottom", alt = "Reach floor 20 of the Endless Descent.", odul = ["bas", 7]},
	{id = "yarasiz", ad = "Untouched", alt = "Fell any boss without being hurt.", odul = ["bas", 8]},
	{id = "yan", ad = "Three Doors", alt = "Fell Semyaza, the Flood and Nothingness.", odul = ["bas", 9]},
	{id = "dongu", ad = "Twice Buried", alt = "Reach New Game+2.", odul = ["bas", 10]},
	{id = "dokuz", ad = "Nine Bodies", alt = "Fell all nine bosses of the descent.", odul = ["kumas", 8]},
	{id = "kayin", ad = "The Mark Stays on Him", alt = "Fell Cain without being hurt.", odul = ["kumas", 9]},
	{id = "testisiz", ad = "Dry Throat", alt = "Fell a boss without drinking from the flask.", odul = ["kumas", 10]},
	{id = "tutsak", ad = "Open Cages", alt = "Free every captive.", odul = ["kumas", 11]},
	{id = "lore", ad = "The Whole Book", alt = "Read every page found in the descent.", odul = ["kumas", 12]},
	{id = "gecit", ad = "Against the Clock", alt = "Finish the Boss Gauntlet.", odul = ["kumas", 13]},
	{id = "sonsuz10", ad = "Beneath the Throne", alt = "Reach floor 10 of the Endless Descent.", odul = ["kumas", 14]},
	{id = "kesim", ad = "A Thousand Shadows", alt = "Fell 1000 creatures in one save.", odul = ["kumas", 15]},
	{id = "lanetli", ad = "Three Weights", alt = "Fell a boss while carrying three curses.", odul = ["kumas", 16]},
	{id = "tasla", ad = "Return to Sender", alt = "Strike five stones back at the Father in one fight.", odul = ["kumas", 17]},
	{id = "defter", ad = "I Know Your Names", alt = "Meet every creature.", odul = ["goz", 6]},
	{id = "gecit_hizli", ad = "Before the Sand Runs Out", alt = "Finish the Boss Gauntlet in under 20 minutes.", odul = ["goz", 7]},
	{id = "ikiz", ad = "Two at Once", alt = "Fell a pair of bosses in the Endless Descent.", odul = ["goz", 8]},
	{id = "efsane", ad = "Four Relics", alt = "Hold all four legendary weapons at once. Bag and chest count.", odul = ["goz", 9]},
	{id = "izler", ad = "Those Before You", alt = "Read every trace.", odul = ["sac", 6]},
	{id = "duello", ad = "One of Us", alt = "Win a duel.", odul = ["sac", 7]},
]
static var acik: Array = []

static func yol() -> String: return "user://%s_basarim.json" % Oyun.onek

## Açılışta: dosyayı oku, eski kayıtlarda zaten hak edilmiş olanları sessizce ver.
static func yukle() -> void:
	acik = []
	if FileAccess.file_exists(yol()):
		var d = JSON.parse_string(FileAccess.get_file_as_string(yol()))
		if d is Array: acik = LISTE.map(func(b): return b.id).filter(func(i): return i in d)
	for y in [1, 2, 3]:
		var o: Dictionary = Oyun.ozet(y)
		if not o.is_empty(): tara(o, true)

static func ver(id: String, sessiz := false) -> void:
	if id in acik: return
	acik.append(id)
	var f := FileAccess.open(yol() + ".yeni", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(acik))
		f.close()
		DirAccess.rename_absolute(yol() + ".yeni", yol())
	if not sessiz: Oyun.basarim_acildi.emit(bul(id).ad)

static func bul(id: String) -> Dictionary: return LISTE[LISTE.find_custom(func(b): return b.id == id)]

## Kayıt sözlüğünden ya da (boşsa) süren oyundan okunan hedefler.
static func tara(d := {}, sessiz := false) -> void:
	var al := func(k: String, yok): return d.get(k, yok) if not d.is_empty() else Oyun.get(k)
	var yenilen: Array = al.call("yenilen", [])
	var hepsi := func(l: Array, icinde: Array) -> bool: return l.all(func(x): return x in icinde)
	var sayilar := func(l: Array) -> Array: return l.map(func(x): return int(x))
	if "lucifer" in yenilen or int(al.call("dongu", 0)) >= 1: ver("lucifer", sessiz)
	if "baba" in yenilen: ver("baba", sessiz)
	if hepsi.call(Oyun.KATLAR.map(func(k): return k.boss), yenilen): ver("dokuz", sessiz)
	if hepsi.call(Oyun.EK.map(func(k): return k.boss), yenilen): ver("yan", sessiz)
	if int(al.call("dongu", 0)) >= 2: ver("dongu", sessiz)
	if hepsi.call(Karsilasma.TUTSAK.keys(), al.call("kurtarilan", [])): ver("tutsak", sessiz)
	if hepsi.call(range(Karsilasma.IZ.size()), sayilar.call(al.call("izler", []))): ver("izler", sessiz)
	if int(d.get("surum", 5)) >= 4 and hepsi.call(range(Lore.PARCA.size()), sayilar.call(al.call("okunan", []))): ver("lore", sessiz)
	if hepsi.call(Dusman.TUR.keys(), al.call("tanidik", [])): ver("defter", sessiz)
	var g: Dictionary = al.call("gecit_en", {})
	if int(g.get("boss", 0)) >= (Oyun.KATLAR.size() if int(d.get("surum", 5)) >= 5 else 8):      # sekiz bosslu sürümde bitirmek de sayılır
		ver("gecit", sessiz)
		if float(g.get("sure", INF)) < HIZLI: ver("gecit_hizli", sessiz)
	for n in [10, 20]: if int(al.call("sonsuz_en", 0)) >= n: ver("sonsuz%d" % n, sessiz)
	var t := 0
	for v in al.call("oldurulen", {}).values(): t += int(v)
	if t >= KESIM: ver("kesim", sessiz)
	var var_: Array = []
	for l: String in ["canta", "sandik", "silahlar"]:
		for e in al.call(l, []): if e is Dictionary and e.get("t", "") == "silah": var_.append(e.get("ad", ""))
	if hepsi.call(Esya.SILAH.keys().filter(func(k): return Esya.SILAH[k].get("efsane", false)), var_): ver("efsane", sessiz)

## Boss düştü; dunya dövüş boyunca yarayı ve içilen testiyi saydı.
static func boss(tur: String, yara: int, testi: int, cift: bool) -> void:
	if yara == 0:
		ver("yarasiz")
		if tur == "kayin" and not cift: ver("kayin")
	if testi == 0: ver("testisiz")
	if cift: ver("ikiz")
	if Oyun.lanetler.size() >= Oyun.LANET_SINIR: ver("lanetli")
	tara()

## Seçeneği açan başarımın kimliği; baştan açıksa "".
static func kilit(parca: String, i: int) -> String:
	var tur := "kumas" if parca in ["pelerin", "atki"] else parca
	for b in LISTE: if b.odul[0] == tur and b.odul[1] == i: return b.id
	return ""

static func acik_mi(parca: String, i: int) -> bool:
	var k := kilit(parca, i)
	return k == "" or k in acik

static func odul_yazi(b: Dictionary) -> String:
	var p: String = b.odul[0]
	return Dil.c({bas = "Head", kumas = "Cloth", goz = "Eyes", sac = "Hair"}[p]) + ": " + Gorunus.ad("pelerin" if p == "kumas" else p, b.odul[1])

static func odul_gorunus(b: Dictionary) -> Dictionary:
	var g := Gorunus.varsayilan()
	match b.odul[0]:
		"kumas": g.pelerin = b.odul[1]
		"sac":
			g.bas = 1
			g.sac = b.odul[1]
		_: g[b.odul[0]] = b.odul[1]
	return g
