class_name Onsoz
extends Ekran
## Yeni karakterin önsözü. Yeni Yaratılış mitine dayanır; oyuncunun ölümü ve eşik oyunun kendi çerçevesidir.

const SAYFA := [
	"In the firsts there was Janlon.\nJanlon was Being.\n\nEvery being has its opposite.\nIts opposite was called Janlonala: Nothingness.",
	"It rained blood in the heavens.\nLucifer was banished, cast into shadow,\nand founded himself a home inside nothingness.",
	"The watchers descended, loved, and fell.\nTheir sons raised towers from corpses.\nThen came Baal, selling abundance.\nIn exchange he asked for the children.",
	"You died, too.\n\nYou had not bound your heart to Janlonala,\nbut no one asked as you fell.",
	"Footsteps in the dark.\nSomeone who makes flowers bloom where they step leaned down:\n\n\"Fear not!\"",
]
var i := 0
var _y: Label

func kur_ekran() -> void:
	karart = 1.0
	get_child(0).color = Color("07050a")
	kapanir = false
	_y = Kit.etiket("", 46, Kit.KEMIK, true)
	_y.set_anchors_preset(Control.PRESET_FULL_RECT)
	_y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_y)
	koy(Kit.dugme(Dil.c("Skip"), geri, 140, true, 26), Vector2(1260, 730))
	var d: Button = koy(Kit.dugme(Dil.c("Next"), ileri, 200), Vector2(620, 690))
	Kit.odakla(d)
	goster()

func goster() -> void:
	_y.text = Dil.c(SAYFA[i])
	_y.modulate.a = 0
	create_tween().tween_property(_y, "modulate:a", 1.0, 0.8)

func ileri() -> void:
	i += 1
	if i >= SAYFA.size(): geri()
	else: goster()

func geri() -> void:
	arayuz.kapat()
	arayuz.duyuru(Dil.c("THE THRESHOLD"), Kit.ALTIN, 2.4, Dil.c("The gate opens downward. There is no way up."))
