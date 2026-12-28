class_name Defter
extends Ekran
## Yaratık defteri: Kitap'ın bir bölümü. Karşılaşılan türün resmi ve püf noktası açılır; HIKAYE_SINIR kadarı devrilince hikâyesi de.
## Bölge başlığı, o bölgenin kuralını gösterir (Bolge.KURAL).

const HIKAYE_SINIR := 5
## [ad, püf noktası]; sonradan gelen sekiz tür Dusman.AD'dedir.
const AD := {
	asker = ["The Nameless Soldier", "Its swing is wide but slow. Roll through it."],
	okcu = ["The Bone Archer", "It backs away while you chase. Use the walls."],
	etimmu = ["The Unburied", "It lunges from afar in a straight line. Step aside."],
	akrep = ["The Scorpion", "Small, fast and venomous. Do not let it circle you."],
	galla = ["The Galla", "Slow but crushing. Roll late, then strike."],
	yilan = ["The Serpent", "Quick and venomous. A flask washes the poison out."],
	sarmasik = ["The Devouring Flower", "It cannot move, it spits from afar. Close in."],
	korkuluk = ["The Scarecrow", "Its reach is long. Strike after the swing."],
	karga = ["The Crow", "It dives fast, but it is frail."],
	kurt = ["The Wolf", "It leaps twice. Wait for the second."],
	mantar = ["The Bursting Mushroom", "It runs at you and bursts. Strike first or step back."],
	melez = ["The Half-Blood", "Every wound it deals heals it. Do not trade blows."],
	ceset = ["The Crawling Corpse", "Its blood bursts in every direction when it dies."],
	cirak = ["The Apprentice", "Its spell follows you. Come close and it flees."],
	golge = ["The Shadow", "It may appear at your side before it strikes."],
	kurbanci = ["The Sacrificer", "It strikes fast and gives no rest. Break its guard."],
	kor = ["The Living Ember", "The fire it throws keeps burning. Do not stand still."],
	dusmus = ["The Fallen Angel", "It throws fire in a ring. Stand between two flames."],
	rahip = ["The Fallen Priest", "Three bolts at once. Slip between them."],
}
const HIKAYE := {
	asker = "Someone who died before you. It no longer remembers what it was guarding.",
	okcu = "It heard of the most gifted archer of her time and wanted to be better than her. It is still practising.",
	etimmu = "The spirit of one left without a grave. It asks every passer-by for a name.",
	akrep = "It lives under the stones of the first field. It does not like it when they are lifted.",
	galla = "A giant that drags the dead down. It has never once looked up.",
	yilan = "The Whisper borrowed its face from them. They are still waiting for it to be given back.",
	sarmasik = "It drinks from the soil of the garden. No one has told it that the garden is closed.",
	korkuluk = "It stood in the field on the day of the first blood. It saw everything, and no one asked.",
	karga = "They came to the smell of the first blood. They never left the field.",
	kurt = "They used to flee from the Monster of the Woods. Down here they hunt for it.",
	mantar = "It grows wherever something died in the forest. The forest is full of them.",
	melez = "A child of the watchers. Its thirst came with its blood, and it told no one.",
	ceset = "It fell from one of the towers. It is trying to climb back to its place.",
	cirak = "One of the children Azazel taught. The lesson never ended.",
	golge = "Magic corrupted the body, and the shadow walked away on its own.",
	kurbanci = "A father who gave his child to Baal. He was promised abundance.",
	kor = "A spark of the fire that burned Baal's statue. It never learned whose side it was on.",
	dusmus = "It was cast down with Lucifer. It still counts the steps back to the heavens.",
	rahip = "It knelt to Baal for abundance. It rose, but inside it is still kneeling.",
	kok = "The roots of the forbidden tree reach this far. They are looking for whoever ate the fruit.",
	tasci = "He carries a stone like Cain's. He does not know where to put it down.",
	agci = "She wove a web for the archer of the forest and caught nothing. She has been weaving ever since.",
	emici = "It drank the blood the nephilim shed. Now it gives it back to whoever still stands.",
	yigin = "Those who fell by the river held on to one another. They still do.",
	yansi = "Azazel told it to become itself. It could not remember which one that was.",
	davulcu = "They beat the drums so that no one would hear the children. He is still beating.",
	taslayan = "They ran to the burning statue and wept. Then someone put a stone in their hands.",
	tasbebek = "It was given to the fire in a child's place. No one ever asked it.",
	putparca = "What was left of the statue after a son's fire. It still asks for children, more quietly.",
	kanat = "One of its wings stayed in the heavens. It vanishes to look for it.",
}
var _geri: Callable
var _govde: VBoxContainer
var _resim: AtlasTexture
var _t := 0.0

static func bilgi(tur: String) -> Array: return (AD[tur] if AD.has(tur) else Dusman.AD[tur]) + [HIKAYE[tur]]

## Ana menüden açılınca bütün kayıtların toplamı.
static func _kayitlar() -> Array: return [1, 2, 3].map(func(y): return Oyun.ozet(y))
static func _tanidik() -> Array:
	if Oyun.yuklu: return Oyun.tanidik
	var c := []
	for d: Dictionary in _kayitlar(): c += d.get("tanidik", [])
	return c
static func gorulenler() -> Array:
	var c := _tanidik()
	return Dusman.TUR.keys().filter(func(t): return t in c)
static func sayi(tur: String) -> int:
	if Oyun.yuklu: return int(Oyun.oldurulen.get(tur, 0))
	var n := 0
	for d: Dictionary in _kayitlar(): n += int(d.get("oldurulen", {}).get(tur, 0))
	return n

## Her tür, mitin sırasında ilk göründüğü bölgede bir kez yazılır.
static func bolge_turleri() -> Array:
	var gecen := []
	var c := []
	for i in Zindan.HAVUZ.size():
		var b := []
		for t: String in Zindan.HAVUZ[i] + [Zindan.ELIT[i]]:
			if t in gecen: continue
			gecen.append(t)
			b.append(t)
		c.append(b)
	return c

func kur(geri_: Callable) -> Defter:
	_geri = geri_
	return self

func geri() -> void: _geri.call()

func kur_ekran() -> void:
	get_child(0).color.a = 0.95
	var gorulen := gorulenler()
	var kurallar := _tanidik()
	baslik(Dil.c("CREATURES"), Dil.c("Met: %d / %d") % [gorulen.size(), Dusman.TUR.size()])
	var liste := Kit.kutu(true, 8)
	var ilk: Button = null
	var bt := bolge_turleri()
	for i in bt.size():
		var bilinen: bool = "kural%d" % i in kurallar
		liste.add_child(Kit.dugme(Dil.c(Oyun.KATLAR[i].ad) if bilinen else "???", ac_bolge.bind(i), 384, bilinen, 23))
		var g := GridContainer.new()
		g.columns = 4
		for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 8)
		for t: String in bt[i]:
			var var_: bool = t in gorulen
			var d := Kit.dugme("" if var_ else "?", ac.bind(t), 90, var_, 34)
			d.custom_minimum_size = Vector2(90, 90)
			if var_: _resimle(d, t)
			if var_ and not ilk: ilk = d
			g.add_child(d)
		liste.add_child(g)
	var sk := ScrollContainer.new()
	sk.custom_minimum_size = Vector2(410, 610 if Kit.mobil else 560)
	sk.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sk.follow_focus = true
	sk.add_child(liste)
	koy(Kit.cerceve(sk), Vector2(50, 135))
	_govde = Kit.kutu(true, 16)
	var kay := ScrollContainer.new()
	kay.custom_minimum_size = Vector2(860, 610 if Kit.mobil else 560)
	kay.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kay.add_child(_govde)
	koy(Kit.cerceve(kay), Vector2(510, 135))
	var g: Button = koy(Kit.dugme(Dil.c("Back"), geri, 200, true, 28), Vector2(1206, 40) if Kit.mobil else Vector2(50, 746))
	if ilk: ilk.pressed.emit()
	else: _yaz(Dil.c("Empty pages"), [[Dil.c("A creature is written here once you meet it."), 29, Kit.KEMIK]])
	Kit.odakla(ilk if ilk else g)

func _resimle(d: Button, tur: String) -> void:
	var r := TextureRect.new()
	r.texture = Kit.kare_doku(tur, 10, 0)
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 9)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.add_child(r)

func _yaz(ad: String, satirlar: Array) -> void:
	Kit.bosalt(_govde)
	_resim = null
	_govde.add_child(Kit.etiket(ad, 46, Kit.ALTIN, false, 830))
	for s: Array in satirlar: _govde.add_child(Kit.etiket(s[0], s[1], s[2], false, 830))

func ac(tur: String) -> void:
	var b := bilgi(tur)
	var n := sayi(tur)
	var yer := []
	for i in Zindan.HAVUZ.size(): if tur in Zindan.HAVUZ[i] or tur == Zindan.ELIT[i]: yer.append(Dil.c(Oyun.KATLAR[i].ad))
	_yaz(Dil.c(b[0]), [["  ·  ".join(yer), 23, Kit.BRONZ], [Dil.c(b[1]), 31, Kit.KEMIK],
		[Dil.c(b[2]), 29, Kit.SOLUK] if n >= HIKAYE_SINIR else [Dil.c("Fell %d more to learn its story.") % (HIKAYE_SINIR - n), 25, Color("6d6a7a")], [Dil.c("Fallen by your hand: %d") % n, 25, Kit.BRONZ]])
	var r := TextureRect.new()
	_resim = Kit.kare_doku(tur, 10, 0).duplicate()
	r.texture = _resim
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.custom_minimum_size = Vector2(830, 196)
	_govde.add_child(r)
	_govde.move_child(r, 0)

func ac_bolge(i: int) -> void:
	_yaz(Dil.c(Oyun.KATLAR[i].ad), [[Dil.c(Oyun.KATLAR[i].alt), 27, Kit.SOLUK], [Dil.c(Bolge.KURAL[i][0]), 34, Kit.BRONZ], [Dil.c(Bolge.KURAL[i][1]), 31, Kit.KEMIK]])

func _process(d: float) -> void:                              # resim yerinde kımıldar
	_t += d
	if _resim: _resim.region.position.x = _resim.region.size.x * (int(_t / 0.23) % 4)
