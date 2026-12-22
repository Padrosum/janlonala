class_name BedenEkrani
extends Ekran
## Ocak: ruhla kalıcı can ve dayanıklılık. Zindandaki her ocakta ve eşikte açılır.

const KART := {can = ["HEALTH", "b02a30", "How much you can bleed"], dayan = ["STAMINA", "4f8a4a", "Every strike and roll spends it"]}
var _ust: Label
var _parca := {}                # ad -> {deger, seviye, dugme, cubuk}

func kur_ekran() -> void:
	baslik(Dil.c("STRENGTHEN YOUR BODY"), Dil.c("The hearth turns souls into flesh. What you gain here is yours forever, even in death."))
	_ust = koy(Kit.etiket("", 34, Color("9ff0d8")), Vector2(1130, 46))
	var x := 170
	for ad: String in KART:
		var renk := Color(KART[ad][1])
		var v := Kit.kutu(true, 14)
		var ik := TextureRect.new()
		ik.texture = load("res://assets/simgeler/%s.svg" % ad)
		ik.modulate = renk.lightened(0.25)
		ik.custom_minimum_size = Vector2(0, 110)
		ik.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ik.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(ik)
		v.add_child(Kit.etiket(Dil.c(KART[ad][0]), 48, renk.lightened(0.35), true))
		v.add_child(Kit.etiket(Dil.c(KART[ad][2]), 26, Kit.SOLUK, true))
		var deger := Kit.etiket("", 44, Kit.KEMIK, true)
		v.add_child(deger)
		var cubuk := ProgressBar.new()
		cubuk.max_value = Oyun.BEDEN[ad][1]
		cubuk.show_percentage = false
		cubuk.custom_minimum_size = Vector2(0, 18)
		cubuk.add_theme_stylebox_override("background", Kit.stil(Color("2b1a20"), Color("4a2a1c"), 0))
		cubuk.add_theme_stylebox_override("fill", Kit.stil(renk, renk.lightened(0.2), 0))
		v.add_child(cubuk)
		var seviye := Kit.etiket("", 26, Kit.SOLUK, true)
		v.add_child(seviye)
		var b := Kit.dugme("", func(): al(ad), 440, true, 34)
		v.add_child(b)
		_parca[ad] = {deger = deger, seviye = seviye, dugme = b, cubuk = cubuk}
		koy(Kit.cerceve(v, Vector2(500, 480)), Vector2(x, 145))
		x += 600
	koy(Kit.dugme(Dil.c("Leave"), geri, 340, true, 32), Vector2(550, 700))
	tazele()
	Kit.odakla(_parca.can.dugme)

func tazele() -> void:
	_ust.text = Dil.c("Souls %d") % Oyun.ruh
	for ad: String in _parca:
		var p: Dictionary = _parca[ad]
		var n: int = Oyun.beden[ad]
		var son: bool = n >= Oyun.BEDEN[ad][1]
		var simdi := roundi(Oyun.can_max() if ad == "can" else Oyun.dayan_max())
		p.deger.text = str(simdi) if son else "%d  >  %d" % [simdi, simdi + Oyun.BEDEN[ad][0]]
		p.seviye.text = Dil.c("Level %d / %d") % [n, Oyun.BEDEN[ad][1]]
		p.cubuk.value = n
		p.dugme.text = Dil.c("Complete") if son else Dil.c("Raise for %d souls") % Oyun.beden_bedeli(ad)
		p.dugme.modulate.a = 1.0 if not son and Oyun.ruh >= Oyun.beden_bedeli(ad) else 0.5

func al(ad: String) -> void:
	if Oyun.beden_al(ad):
		Ses.cal("me", -6)
		Kit.titre(25)
	else: Ses.cal("red")
	tazele()
