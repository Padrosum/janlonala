class_name Kitap
extends Ekran
## Yeni Yaratılış metni (lore/new-creation.md; Türkçe aslı lore/yeni-yaratilis.md; bölümler indikçe açılır) ve devrilen bossların kayıtları.

const VARLIK := {
	semyaza = ["Semyaza, the Watcher", "He led the watchers sent to protect the first people. He loved one of them, and the rest followed him down.\n\nIn the game: the smith at the Threshold lets you fight what he used to be. The chain was already there."],
	tufan = ["The Flood", "Evil remained in the world after the war, and so the flood came forth from Janlon. Noah and those around him were spared.\n\nIn the game: it does not hate you. It has simply not finished."],
	yokluk = ["Janlonala", "In the first beginnings there were two: being and non-being.\n\nIn the game: Lucifer built his throne in a shadow and never asked what was casting it."],
	fisilti = ["The Whisper", "The angel closest to Lucifer. It asked Eve to whom the garden belonged, then the reason for the ban. Curiosity did the rest.\n\nIn the game: it has forgotten its own shape. The face it wears on a serpent's body is borrowed."],
	kayin = ["Cain", "Some time after Michael returned to the heavens, blood was shed between two brothers. The blood, screaming, mingled into Janlon.\n\nIn the game: the stone is still in his hand. He believes the screaming would stop if he let go, but he does not let go."],
	canavar = ["The Monster of the Woods", "It attacked the most gifted archer of her time while she hunted. Semyaza saved the woman, she saw him, and everything began in that forest.\n\nIn the game: it is searching for the scent of the only prey that ever got away."],
	kule = ["The Corpse Tower", "Wandering the earth before the war, Michael saw the colossal towers the nephilim had raised from human corpses.\n\nIn the game: one of the towers has stood up. Every mouth inside it screams at once."],
	azazel = ["Azazel", "One of the watchers. He taught magic to children and humans. Magic was against creation; it corrupted it, it altered it.\n\nIn the game: he was destroyed with the other watchers. Nothingness gave him a new classroom."],
	nephilim = ["The First Nephilim", "The son of Semyaza and an archer. The first thing he did was kill his mother. Her curse stayed upon him and all his kind.\n\nIn the game: the master of the Towers of Blood. The flood took him, nothingness gave him back."],
	baal = ["Baal", "He demanded children in exchange for abundance, for children were the purest representation of Being. His statue was first shattered by rain, then burned by a son's fire.\n\nIn the game: his hearth still burns. He has not forgotten the night he was fed stone."],
	baba = ["The Father", "He gave Baal the stone he believed to be his son and wished for abundance. Years later his son burned the statue, and he was the first to throw a stone.\n\nIn the game: he still carries the bundle. He has never looked inside."],
	lucifer = ["Lucifer", "He called humans \"animals made of earth who aspire to reach the stars\". After the war he was banished from the heavens, cast into shadow, and founded Janlonala.\n\nIn the game: he waits at the bottom of nothingness with his broken halo."],
}
var _geri: Callable
var _govde: VBoxContainer
var _kay: ScrollContainer

func kur(geri_: Callable) -> Kitap:
	_geri = geri_
	return self

func geri() -> void: _geri.call()

func kur_ekran() -> void:
	karart = 0.95
	get_child(0).color.a = 0.95
	baslik(Dil.c("BOOK"), Dil.c("The New Creation"))
	var liste := Kit.kutu(true, 6)
	var okunan: Array = Oyun.okunan
	if not Oyun.yuklu:
		okunan = []
		for y in [1, 2, 3]:
			var o := Oyun.ozet(y)
			okunan += o.get("okunan", []).map(func(x): return int(x)) if int(o.get("surum", 1)) >= 4 else range(int(o.get("en_derin", 0)) * 2)
	var ilk: Button = null
	for b in bolumler():
		if b[1] == "": liste.add_child(Kit.etiket(b[0], 22, Kit.ALTIN, false, 370))
		else:
			var acik := Lore.bolum_acik(b[1], okunan)
			var d := Kit.dugme(b[0] if acik else "???", func(): ac(b[0], b[1]), 380, acik, 23)
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			liste.add_child(d)
			if not ilk and acik: ilk = d
	liste.add_child(Kit.etiket(Dil.c("THE FALLEN"), 22, Kit.ALTIN))
	var yenilen: Array = Oyun.yenilen
	if not Oyun.yuklu:                                      # ana menüden: bütün kayıtlardaki zaferler
		yenilen = []
		for y in [1, 2, 3]: yenilen += Oyun.ozet(y).get("yenilen", [])
	for v: String in VARLIK:
		var acik: bool = v in yenilen
		liste.add_child(Kit.dugme(Dil.c(VARLIK[v][0]) if acik else "???", func(): ac(Dil.c(VARLIK[v][0]), Dil.c(VARLIK[v][1])), 380, acik, 23))
	var izler: Array = Oyun.izler
	if not Oyun.yuklu:
		izler = []
		for y in [1, 2, 3]: izler += Oyun.ozet(y).get("izler", []).map(func(x): return int(x))
	var iz_metin: Array = range(Karsilasma.IZ.size()).filter(func(x): return x in izler).map(func(x): return Dil.c(Oyun.KATLAR[x / 2].ad) + "\n" + Dil.c(Karsilasma.IZ[x]))
	liste.add_child(Kit.dugme(Dil.c("Traces   %d / %d") % [iz_metin.size(), Karsilasma.IZ.size()], func(): ac(Dil.c("Traces of those before you"), "\n\n".join(iz_metin)), 380, not iz_metin.is_empty(), 23))
	var sk := ScrollContainer.new()
	sk.custom_minimum_size = Vector2(410, 610 if Kit.mobil else 560)
	sk.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sk.follow_focus = true
	sk.add_child(liste)
	koy(Kit.cerceve(sk), Vector2(50, 135))
	_govde = Kit.kutu(true, 16)
	_kay = ScrollContainer.new()
	_kay.custom_minimum_size = Vector2(860, 610 if Kit.mobil else 560)
	_kay.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_kay.add_child(_govde)
	koy(Kit.cerceve(_kay), Vector2(510, 135))
	var g := _geri
	var ar := arayuz
	koy(Kit.dugme(Dil.c("Creatures   %d / %d") % [Defter.gorulenler().size(), Dusman.TUR.size()], func(): ar.ekran_ac(Defter.new().kur(func(): ar.ekran_ac(Kitap.new().kur(g)))), 290, true, 28), Vector2(890 if Kit.mobil else 1116, 40))
	koy(Kit.dugme(Dil.c("Back"), geri, 200, true, 28), Vector2(1206, 40) if Kit.mobil else Vector2(50, 746))
	if not ilk: ac(Dil.c("Closed pages"), Dil.c("The Book opens as you descend. Every floor holds a piece of the myth."))
	if ilk:
		ilk.pressed.emit()
		Kit.odakla(ilk)

## Markdown başlıklarından [başlık, metin] listesi; metin boşsa çağ adı.
static func bolumler() -> Array:
	var b: Array = []
	for s in FileAccess.get_file_as_string("res://lore/%s.md" % ("yeni-yaratilis" if Dil.turkce else "new-creation")).split("\n"):
		if s.begins_with("### "): b.append([s.substr(4).strip_edges(), ""])
		elif s.begins_with("## "): b.append([s.substr(3).strip_edges(), ""])
		elif s.strip_edges() != "" and not b.is_empty(): b[-1][1] += ("\n\n" if b[-1][1] != "" else "") + s.strip_edges()
	return b

func ac(ad: String, metin: String) -> void:
	Kit.bosalt(_govde)
	_govde.add_child(Kit.etiket(ad, 42, Kit.ALTIN, false, 830))
	_govde.add_child(Kit.etiket(metin, 29, Kit.KEMIK, false, 830))
	_kay.scroll_vertical = 0

func _process(d: float) -> void:                              # W/S ya da çubukla metni kaydır
	if _kay: _kay.scroll_vertical += int(Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y) * 700 * d) if absf(Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)) > 0.3 else 0
