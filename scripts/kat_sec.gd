class_name KatSec
extends Ekran
## Kapı: ulaşılan katlar arasından seçim. Yeni Oyun+'da bölgeler her inişte karıştığı için adları gizlidir.

func kur_ekran() -> void:
	baslik("KAPI", "Hangi kata ineceksin?   Ulaştığın en derin kat: %d" % (Oyun.en_derin + 1) + ("   ·   Yeni Oyun+%d" % Oyun.dongu if Oyun.dongu else ""))
	var ilk: Button = null
	if not Oyun.devam.is_empty():
		var k: int = Oyun.devam.kat
		ilk = koy(Kit.dugme("Kaldığın yerden: %d. kat, %s   (%d ilk ilkenle)" % [k + 1, Oyun.kat_bilgi(k).ad, Oyun.devam.ilkeler.size()], func(): in_(true, 0), 1000, true, 30), Vector2(60, 140))
	var izgara := GridContainer.new()
	izgara.columns = 4
	izgara.add_theme_constant_override("h_separation", 12)
	izgara.add_theme_constant_override("v_separation", 12)
	for k in Oyun.KAT_SAYISI:
		var acik := k <= Oyun.en_derin
		var b := Kit.dugme(yazi(k) if acik else "%d. kat\n???" % (k + 1), func(): in_(false, k), 320, acik, 25)
		b.custom_minimum_size.y = 112
		izgara.add_child(b)
		if acik and Oyun.devam.is_empty(): ilk = b
	koy(izgara, Vector2(60, 215))
	koy(Kit.etiket("Seçtiğin kata ilk ilkesiz inersin." + (" Yarım kalan iniş silinir." if not Oyun.devam.is_empty() else ""), 24, Kit.SOLUK), Vector2(62, 716))
	koy(Kit.dugme("Vazgeç", geri, 200, true, 28), Vector2(1180, 730))
	Kit.odakla(ilk)

func yazi(k: int) -> String:
	var b: Dictionary = Oyun.KATLAR[k / 2]
	var s := "%d. kat" % (k + 1)
	if Oyun.dongu == 0: s += "   " + b.ad
	if Oyun.boss_kati(k): s += "\nBoss" + (": " + Kitap.VARLIK[b.boss][0] if Oyun.dongu == 0 and b.boss in Oyun.yenilen else "")
	else: s += "\nBekçi"
	if not Oyun.kalinti.is_empty() and Oyun.kalinti.kat == k: s += "\n%d ruhun burada" % Oyun.kalinti.ruh
	return s

func in_(kaldigi: bool, k: int) -> void:
	arayuz.kapat()
	arayuz.ana.inise_basla(kaldigi, k)
