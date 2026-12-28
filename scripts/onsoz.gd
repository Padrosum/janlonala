class_name Onsoz
extends Ekran
## Yeni karakterin önsözü. Oyunun kendi hikâyesidir (Sekizinci Parça), Yeni Yaratılış mitinin metni değildir.
## Her sayfa bir piksel sahnedir; boş satırla ayrılan sözler aynı sahnede sırayla gelir.

const SAYFA := [
	"It was the third age.\nThe heavens had gone to war twice.\n\nSomewhere below, someone was weaving himself a body\nfor the third.",
	"You knew nothing of this.\nYour roof leaked. You owed your neighbor money.",
	"Then the moon rose red, and the well began to speak.\nA child followed the voice down.\n\nNo one touched the rope. You did.",
	"In the morning a stranger sat by the well.\nFlowers had opened where they stepped.\n\n\"You were afraid. Why did you go down?\"\n\"The child was down there.\"",
	"\"I am Michael. If I go down, it is war. If you go, it is only a human going down.\nYou will die. Many times. Each time you will come back.\"\n\nA hand was laid on your chest.\n\n\"Fear not!\"",
]
var i := 0
var metin: Array = SAYFA
var sahneler: Array = ["savas", "ev", "kuyu", "yabanci", "michael"]
var sayfa: Array = []            # sırayla sözler: [sahne, kaçıncı söz, metin]
var sahne: Sahne
var _y: Label

func kur_ekran() -> void:
	get_child(0).color = Color.BLACK
	kapanir = false
	for k in metin.size():
		var s := Dil.c(metin[k]).split("\n\n")
		for j in s.size(): sayfa.append([sahneler[k], j, s[j]])
	sahne = Sahne.new()
	add_child(sahne)
	_y = Kit.etiket("", 40, Kit.KEMIK, true)
	_y.size = Vector2(1400, 90)
	_y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	koy(_y, Vector2(20, 645))
	koy(Kit.dugme(Dil.c("Skip"), geri, 140, true, 26), Vector2(1270, 732 if Kit.mobil else 746))
	Kit.odakla(koy(Kit.dugme(Dil.c("Next"), ileri, 200, true, 28), Vector2(620, 732 if Kit.mobil else 744)))
	goster()

func goster() -> void:
	sahne.oyna(sayfa[i][0], sayfa[i][1])
	_y.text = sayfa[i][2]
	_y.modulate.a = 0
	create_tween().tween_property(_y, "modulate:a", 1.0, 0.8)

func ileri() -> void:
	i += 1
	if i >= sayfa.size(): geri()
	else: goster()

func geri() -> void:
	arayuz.kapat()
	arayuz.duyuru(Dil.c("THE THRESHOLD"), Kit.ALTIN, 2.4, Dil.c("The bottom of the well. The gate opens further down."))
