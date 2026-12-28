class_name KatSec
extends Ekran
## Kapı: ulaşılan katlar arasından seçim. Yeni Oyun+'da bölgeler her inişte karıştığı için adları gizlidir.

func kur_ekran() -> void:
	baslik(Dil.c("THE GATE"), Dil.c("Which floor will you descend to?   Deepest floor reached: %d") % (Oyun.en_derin + 1) + (Dil.c("   ·   New Game+%d") % Oyun.dongu if Oyun.dongu else ""))
	var ilk: Button = null
	if not Oyun.devam.is_empty():
		var k: int = Oyun.devam.kat
		ilk = koy(Kit.dugme(Dil.c("Where you left off: floor %d, %s   (with %d first principles)") % [k + 1, Dil.c(Oyun.kat_bilgi(k).ad), Oyun.devam.ilkeler.size()], func(): in_(true, 0), 1000, true, 30), Vector2(60, 140))
	var ust := Kit.kutu(false, 14)
	if Oyun.dongu > 0: ust.add_child(Kit.dugme(Dil.c("Curses: %d / %d") % [Oyun.lanet_sec.size(), Oyun.LANET_SINIR], func(): arayuz.ekran_ac(LanetEkrani.new()), 180, true, 25))
	if Oyun.gecit_acik(): ust.add_child(Kit.dugme(Dil.c("Boss Gauntlet") + ("  ·  %d / 9" % Oyun.gecit_en.boss if not Oyun.gecit_en.is_empty() else ""), arayuz.gecit_sor, 190, true, 25))
	if Oyun.gecit_acik(): ust.add_child(Kit.dugme(Dil.c("Echoes"), arayuz.ek_sor, 130, true, 25))
	if Oyun.sonsuz_acik(): ust.add_child(Kit.dugme(Dil.c("Endless") + ("  ·  %d" % Oyun.sonsuz_en if Oyun.sonsuz_en else ""), arayuz.sonsuz_sor, 130, true, 25))
	koy(ust, Vector2(360, 14))
	var izgara := GridContainer.new()
	izgara.columns = 6                                    # satır başına üç bölge
	izgara.add_theme_constant_override("h_separation", 10)
	izgara.add_theme_constant_override("v_separation", 12)
	for k in Oyun.KAT_SAYISI:
		var acik := k <= Oyun.en_derin
		var b := Kit.dugme(yazi(k) if acik else Dil.c("Floor %d\n???") % (k + 1), func(): in_(false, k), 212, acik, 19 if Kit.mobil else 22)
		b.custom_minimum_size.y = 156
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		izgara.add_child(b)
		if acik and Oyun.devam.is_empty(): ilk = b
	koy(izgara, Vector2(60, 218 if Kit.mobil else 215))
	koy(Kit.etiket(Dil.c("You descend to a chosen floor without first principles.") + (Dil.c(" Your unfinished descent is erased.") if not Oyun.devam.is_empty() else ""), 24, Kit.SOLUK), Vector2(62, 752 if Kit.mobil else 716))
	koy(Kit.dugme(Dil.c("Cancel"), geri, 200, true, 28), Vector2(1180, 40) if Kit.mobil else Vector2(1180, 730))
	Kit.odakla(ilk)

func yazi(k: int) -> String:
	var b: Dictionary = Oyun.KATLAR[Oyun.SIRA[k / 2]]
	var s := Dil.c("Floor %d") % (k + 1)
	if Oyun.dongu == 0: s += "\n" + Dil.c(b.ad)
	if Oyun.boss_kati(k): s += "\nBoss" + (": " + Dil.c(Kitap.VARLIK[b.boss][0]) if Oyun.dongu == 0 and b.boss in Oyun.yenilen else "")
	else: s += Dil.c("\nWarden")
	if not Oyun.kalinti.is_empty() and Oyun.kalinti.kat == k: s += Dil.c("\n%d of your souls are here") % Oyun.kalinti.ruh if not Kit.mobil else Dil.c("  ·  %d souls") % Oyun.kalinti.ruh
	return s

func in_(kaldigi: bool, k: int) -> void:
	arayuz.kapat()
	arayuz.ana.inise_basla(kaldigi, k)
