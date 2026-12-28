class_name Lore
extends Ekran
## Bir kata ilk inişte mitin o yere düşen parçası okunur. Alıntılar lore/new-creation.md içinden aynendir (test denetler).
## Sıra: bölge * 2 + kat (Oyun.parca_no).

const PARCA := [
	"In the firsts that are called the beginning there was Janlon. Janlon was; it was Being. This gave rise to the first opposites: there was Janlon, and there was Janlonala.",
	"One day, as Eve sat in the garden watching her husband, she heard a whispering voice behind her. The devil asked her, \"Whose garden is this, to whom does it belong?\"",
	"Adam noticed Michael and drew Eve behind him, wanting to protect her from Michael's wrath. Michael said, \"Fear not!\"",
	"Some time after Michael returned to the heavens, blood was shed between two brothers. The brother's blood, screaming, mingled into Janlon.",
	"After humanity's first sin, Michael sent angels to protect them. These were known as the guardian angels, or the watchers. Their leader was Semyaza.",
	"The woman whom Semyaza protected was the most beautiful and the most gifted archer of her time. One day, while hunting in the forest, she was about to be attacked by a monster when Semyaza saved her.",
	"Semyaza made a pact with the other watchers who were like him, and they began to live among them and to have children.",
	"The first nephilim, the son of Semyaza, killed his own mother; this was the first death within a family since Abel and Cain. His mother's curse lay upon him and all his kind, and she called them monsters.",
	"Before the war Michael, wandering the world, saw the blood the nephilim had shed and the colossal towers made of human corpses.",
	"Then, near the river of blood, he came upon a woman weeping, embracing the corpse of her son. When the tearful woman saw Michael she begged him for help and cried out, \"My own life in exchange for my son!\"",
	"Among them, Azazel taught magic to these children and to humans. Magic was against creation and against Janlon; it corrupted it, it altered it.",
	"The time of war had come. Semyaza was chained, the nephilim were killed before his eyes, and then the other fallen watchers were destroyed. Yet there was still evil in the world. And so from Janlon came the flood.",
	"In this time Baal had come to plague humankind. In exchange for abundance he demanded their children, for children and newborns were the purest representation of Janlon, that is, of Being.",
	"Before her husband could sacrifice their son, the woman hid him and gave her husband a baby made of stone in the child's place. The father sacrificed to Baal the stone he believed to be his own son, and wished for abundance.",
	"I do not understand what you see in them, they are animals made of earth who aspire to reach the stars!",
	"After the war Lucifer was banished from the heavens and cast into shadow. There he founded Janlonala, the place known as hell.",
	"One night he set the statue of Baal on fire. Everyone who heard of it ran there, fell to their knees and began to weep.",
	"Some of them began to stone the Boy, and the first among these was his own father.",
]

static func bolum_acik(metin: String, okunan: Array) -> bool: return okunan.any(func(i): return i < PARCA.size() and Dil.c(PARCA[i]) in metin)

static func bolum_adi(i: int) -> String:
	for b in Kitap.bolumler():
		if Dil.c(PARCA[i]) in b[1]: return b[0]
	return ""

func kur_ekran() -> void:
	get_child(0).color = Color(0.027, 0.02, 0.04, 0.96)
	var i := Oyun.parca_no()
	Oyun.okunan.append(i)
	Oyun.kaydet()
	Ses.cal("me", -6)
	koy(Kit.etiket(Dil.c("FLOOR %d   ·   %s") % [Oyun.kat + 1, Dil.c(Oyun.kat_bilgi().ad)], 30, Kit.BRONZ, true, 1440), Vector2(0, 150))
	var y: Label = koy(Kit.etiket(Dil.c(PARCA[i]) + ("" if Dil.c(PARCA[i])[-1] in [".", "!"] else "..."), 42, Kit.KEMIK, true, 960), Vector2(240, 225))
	y.custom_minimum_size.y = 330
	y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	y.visible_ratio = 0
	create_tween().tween_property(y, "visible_ratio", 1.0, 2.2)
	koy(Kit.etiket(Dil.c("The New Creation, \"%s\"   ·   The full chapter was added to the Book") % bolum_adi(i), 24, Kit.SOLUK, true, 1440), Vector2(0, 590))
	Kit.odakla(koy(Kit.dugme(Dil.c("Walk on"), geri, 220), Vector2(610, 660)))
