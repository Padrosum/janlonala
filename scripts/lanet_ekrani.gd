class_name LanetEkrani
extends Ekran
## Yeni Oyun+: inişten önce en çok üç lanet. Her biri inişi zorlaştırır, ruhu ve ganimeti artırır.

var _son := ""               # odak, son basılan kartta kalsın

func kur_ekran() -> void: _ciz()

func _ciz() -> void:
	while get_child_count() > 1:                       # ilk çocuk karartma
		var c := get_child(1)
		remove_child(c)
		c.queue_free()
	baslik(Dil.c("CURSES"), Dil.c("Take up to %d into the next descent. Each one: +%d%% souls, +%d%% loot. With all three, bosses drop one more item.") % [Oyun.LANET_SINIR, roundi(Oyun.LANET_ODUL.ruh * 100), roundi(Oyun.LANET_ODUL.bulma * 100)])
	var izgara := GridContainer.new()
	izgara.columns = 2
	izgara.add_theme_constant_override("h_separation", 20)
	izgara.add_theme_constant_override("v_separation", 16)
	var ilk: Button = null
	for l: String in Oyun.LANETLER:
		var var_: bool = l in Oyun.lanet_sec
		var b := Kit.dugme(("[ X ]  " if var_ else "[   ]  ") + Dil.c(Oyun.LANETLER[l].ad) + "\n" + Dil.c(Oyun.LANETLER[l].aciklama), func(): sec(l), 650, var_ or Oyun.lanet_sec.size() < Oyun.LANET_SINIR, 28)
		b.name = l
		b.custom_minimum_size.y = 140
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if var_: b.add_theme_stylebox_override("normal", Kit.stil(Color("3a1c22"), Kit.KIZIL))
		izgara.add_child(b)
		if not ilk and not b.disabled: ilk = b
		if l == _son: ilk = b
	koy(izgara, Vector2(60, 170))
	koy(Kit.dugme(Dil.c("Back to the gate"), geri, 320, true, 30), Vector2(1060, 710))
	koy(Kit.etiket(Dil.c("Chosen: %d / %d") % [Oyun.lanet_sec.size(), Oyun.LANET_SINIR], 30, Kit.ALTIN), Vector2(62, 720))
	Kit.odakla(ilk)

func sec(l: String) -> void:
	_son = l
	if l in Oyun.lanet_sec: Oyun.lanet_sec.erase(l)
	elif Oyun.lanet_sec.size() < Oyun.LANET_SINIR: Oyun.lanet_sec.append(l)
	Oyun.kaydet()
	_ciz()

func geri() -> void: arayuz.ekran_ac(KatSec.new())
