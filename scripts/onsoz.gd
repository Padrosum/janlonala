class_name Onsoz
extends Ekran
## Yeni karakterin önsözü. Oyunun kendi hikâyesidir (Sekizinci Parça), Yeni Yaratılış mitinin metni değildir.

const SAYFA := [
	"It was the third age.\nThe heavens had gone to war twice.\n\nSomewhere below, someone was weaving himself a body\nfor the third.",
	"You knew nothing of this.\nYour roof leaked. You owed your neighbor money.",
	"Then the moon rose red, and the well began to speak.\nA child followed the voice down.\n\nNo one touched the rope. You did.",
	"In the morning a stranger sat by the well.\nFlowers had opened where they stepped.\n\n\"You were afraid. Why did you go down?\"\n\"The child was down there.\"",
	"\"I am Michael. If I go down, it is war. If you go, it is only a human going down.\nYou will die. Many times. Each time you will come back.\"\n\nA hand was laid on your chest.\n\n\"Fear not!\"",
]
var i := 0
var sayfa: Array = SAYFA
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
	_y.text = Dil.c(sayfa[i])
	_y.modulate.a = 0
	create_tween().tween_property(_y, "modulate:a", 1.0, 0.8)

func ileri() -> void:
	i += 1
	if i >= sayfa.size(): geri()
	else: goster()

func geri() -> void:
	arayuz.kapat()
	arayuz.duyuru(Dil.c("THE THRESHOLD"), Kit.ALTIN, 2.4, Dil.c("The bottom of the well. The gate opens further down."))
