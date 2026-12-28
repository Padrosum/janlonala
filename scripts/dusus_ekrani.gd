class_name DususEkrani
extends Onsoz
## Lucifer'in dokuduğu beden çözülür. İlk zaferde, sonuç panelinden önce bir kez oynar.

const DUSUS := ["The body he had woven for the third war came apart, thread by thread.\n\nThe shadow stayed. It could not walk.\n\nYou climbed toward the light."]

func kur_ekran() -> void:
	metin = DUSUS
	sahneler = ["dusus"]
	super()

func geri() -> void: arayuz.zafer_paneli()
