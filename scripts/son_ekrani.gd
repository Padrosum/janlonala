class_name SonEkrani
extends Onsoz
## "Sabah" sonu: oyuncu geri doğma gücünü verir. Kayıt silinmez; sonunda ana menüye dönülür.

const SON := [
	"Michael laid a hand on your chest once more.\nThis time something left you.\n\n\"You will grow old,\" he said. \"You will die. Once.\"",
	"He was about to say something.\nYou spoke first.\n\n\"Fear not.\"",
	"Morning.\nThe child is drawing water from the well.\n\nYour roof still leaks.",
]

func kur_ekran() -> void:
	metin = SON
	sahneler = ["geri_ver", "veda", "sabah"]
	super()

func geri() -> void: arayuz.ana.menuye_don()
