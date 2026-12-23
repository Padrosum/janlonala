class_name Esya
extends RefCounted
## Silah ve tılsım tanımları. Eşyalar JSON'a doğrudan yazılabilen sözlüklerdir:
##   silah  {t="silah", ad, nadir, sv, oz=[[stat, değer]...], yuva=[tılsım ya da null]}
##   tılsım {t="tilsim", ad, rutbe=1..3}

const NADIR := ["Common", "Wrought", "Blessed", "Ancient", "Legendary"]
const NADIR_RENK := ["c9b795", "77b05a", "6a8fe0", "b06ad0", "f3a52b"]
const CANTA := 30
const SANDIK := 48               # eşikteki sandık
const SV_MAX := 5

## uzaktan: ok, ucok (üç ok), buyu, kure (patlayan küre), balta (gider, döner); cek: zincirle kendine çeker
## bicim: savur (yay), sapla (uzun ve dar), ez (öndeki daire), don (çepeçevre), atil (ileri fırla), dalga (yay + mermi)
## kombo adımı: [bicim, hasar çarpanı, hız çarpanı]
const SILAH := {
	kilic = {ad = "Sword", kare = 7, hasar = 15, menzil = 32, aci = 115, hazir = 0.09, aktif = 0.12, toparla = 0.15, dayan = 14, denge = 13, itme = 90,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["sapla", 1.5, 1.2]], agir = ["dalga", 1.7, "Looses a wave of light"]},
	orak = {ad = "Sickle Sword", kare = 0, hasar = 13, menzil = 31, aci = 140, hazir = 0.07, aktif = 0.11, toparla = 0.13, dayan = 12, denge = 11, itme = 80,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["savur", 1.1, 0.9], ["don", 1.4, 1.3]], agir = ["don", 1.8, "Reaps all around you"]},
	hancer = {ad = "Dagger", kare = 8, hasar = 10, menzil = 24, aci = 100, hazir = 0.045, aktif = 0.08, toparla = 0.09, dayan = 8, denge = 6, itme = 40, kritik = 0.12,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["sapla", 1.2, 1.0], ["sapla", 1.2, 0.8]], agir = ["atil", 2.4, "Pierces straight through the enemy"]},
	mizrak = {ad = "Spear", kare = 1, hasar = 16, menzil = 47, aci = 36, hazir = 0.12, aktif = 0.10, toparla = 0.18, dayan = 14, denge = 11, itme = 120,
		kombo = [["sapla", 1.0, 1.0], ["sapla", 1.0, 0.8], ["savur", 1.3, 1.3]], agir = ["atil", 1.9, "Lunges with a long thrust"]},
	gurz = {ad = "Mace", kare = 2, hasar = 27, menzil = 32, aci = 130, hazir = 0.23, aktif = 0.14, toparla = 0.26, dayan = 23, denge = 34, itme = 190,
		kombo = [["savur", 1.0, 1.0], ["ez", 1.4, 1.2]], agir = ["ez", 2.1, "Slams the ground and shakes all around"]},
	balta = {ad = "Double Axe", kare = 9, hasar = 24, menzil = 34, aci = 160, hazir = 0.20, aktif = 0.13, toparla = 0.23, dayan = 20, denge = 24, itme = 140,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.15, 0.9], ["ez", 1.5, 1.2]], agir = ["don", 1.9, "Reaps in a heavy spin"]},
	buyuk = {ad = "Greatsword", kare = 10, hasar = 30, menzil = 42, aci = 135, hazir = 0.27, aktif = 0.15, toparla = 0.28, dayan = 25, denge = 30, itme = 170,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.1, 0.9], ["sapla", 1.5, 1.1]], agir = ["ez", 2.0, "Cleaves with its full weight"]},
	tirpan = {ad = "Scythe", kare = 11, hasar = 19, menzil = 42, aci = 175, hazir = 0.18, aktif = 0.14, toparla = 0.21, dayan = 18, denge = 16, itme = 60,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["don", 1.4, 1.2]], agir = ["dalga", 1.7, "Sends out a wave of harvest"]},
	yay = {ad = "Hunter's Bow", kare = 16, uzak = true, aciklama = "Weak at close range.", hasar = 13, menzil = 150, aci = 40, hazir = 0.16, aktif = 0.08, toparla = 0.20, dayan = 13, denge = 7, itme = 40,
		kombo = [["ok", 1.0, 1.0], ["ok", 1.0, 0.9], ["ok", 1.4, 1.3]], agir = ["ucok", 0.8, "Looses three arrows at once"]},
	zincir = {ad = "Semyaza's Chain", kare = 17, hasar = 17, menzil = 60, aci = 80, hazir = 0.16, aktif = 0.12, toparla = 0.20, dayan = 16, denge = 12, itme = 50,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["sapla", 1.4, 1.2]], agir = ["cek", 1.6, "Drags the enemy to you; bosses do not budge"]},
	yumruk = {ad = "Stone Fists", kare = 18, aciklama = "Breaks guard faster than anything.", hasar = 11, menzil = 21, aci = 110, hazir = 0.055, aktif = 0.08, toparla = 0.10, dayan = 10, denge = 20, itme = 60,
		kombo = [["sapla", 1.0, 1.0], ["sapla", 1.0, 0.9], ["sapla", 1.1, 0.9], ["ez", 1.5, 1.6]], agir = ["ez", 2.2, "Slams the ground and shakes all around"]},
	asa = {ad = "Seer's Staff", kare = 19, uzak = true, aciklama = "Talisman power adds to its damage.", hasar = 12, menzil = 125, aci = 40, hazir = 0.15, aktif = 0.09, toparla = 0.20, dayan = 14, denge = 8, itme = 40,
		kombo = [["buyu", 1.0, 1.0], ["buyu", 1.0, 0.9], ["buyu", 1.5, 1.3]], agir = ["kure", 2.0, "Hurls an orb that bursts"]},
	firlatma = {ad = "Throwing Axe", kare = 20, hasar = 17, menzil = 29, aci = 120, hazir = 0.12, aktif = 0.12, toparla = 0.17, dayan = 15, denge = 14, itme = 100,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["savur", 1.3, 1.1]], agir = ["balta", 1.2, "Flies out and back, cutting both ways"]},
	# --- efsaneler: yalnız bosslardan ---
	ana_kemigi = {ad = "Mother's Bone", kare = 12, efsane = true, hasar = 29, menzil = 35, aci = 140, hazir = 0.22, aktif = 0.14, toparla = 0.24, dayan = 21, denge = 38, itme = 200,
		oz = [["denge", 0.3], ["hinc", 0.35]], lore = "What is left of the mother he killed. Her curse is still inside.",
		kombo = [["savur", 1.0, 1.0], ["ez", 1.4, 1.0], ["ez", 1.6, 1.1]], agir = ["ez", 2.3, "Slams the ground and shakes all around"]},
	kurban = {ad = "Sacrificial Knife", kare = 13, efsane = true, hasar = 12, menzil = 27, aci = 110, hazir = 0.05, aktif = 0.08, toparla = 0.10, dayan = 9, denge = 8, itme = 40, kritik = 0.15,
		oz = [["calma", 4], ["yanma", 1]], lore = "From Baal's altar. It once cut stone in place of a child.",
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["sapla", 1.3, 0.9], ["don", 1.4, 1.1]], agir = ["atil", 2.5, "Pierces straight through the enemy"]},
	surgun = {ad = "Sword of the Exile", kare = 14, efsane = true, hasar = 22, menzil = 38, aci = 130, hazir = 0.12, aktif = 0.12, toparla = 0.17, dayan = 17, denge = 20, itme = 110,
		oz = [["yanma", 1], ["buyu", 0.4]], lore = "He was banished from the heavens with it. It went on shining in the shadow.",
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["dalga", 1.4, 1.2]], agir = ["dalga", 2.0, "Sends out a crimson wave"]},
	michael = {ad = "Michael's Sword", kare = 15, efsane = true, hasar = 21, menzil = 36, aci = 125, hazir = 0.10, aktif = 0.12, toparla = 0.15, dayan = 14, denge = 18, itme = 100,
		oz = [["kritik", 0.12], ["zirh", 0.1]], lore = "Once it rested on Lucifer's throat, then it was drawn back.",
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["sapla", 1.5, 1.0], ["don", 1.6, 1.1]], agir = ["dalga", 1.9, "Looses a wave of light"]},
}

## stat adı -> [görünen ad, biçim]; biçim: "%" yüzde, "+" sayı, "!" var/yok
const STAT := {
	hasar = ["damage", "%"], can = ["max health", "+"], dayan = ["stamina", "+"], yenile = ["stamina regen", "%"], kritik = ["critical chance", "%"],
	kritik_g = ["critical damage", "%"], calma = ["health per kill", "+"], yanma = ["hits burn", "!"], zirh = ["damage reduction", "%"], yuvarlan = ["cheaper rolls", "%"],
	ruh = ["soul gain", "%"], hinc = ["damage at low health", "%"], denge = ["guard break", "%"], testi = ["flask", "+"], testi_g = ["flask strength", "%"],
	buyu = ["talisman power", "%"], bekleme = ["shorter talisman cooldown", "%"], menzil = ["range", "%"], hiz = ["move speed", "%"], bulma = ["loot chance", "%"],
	civi = ["heavy attacks rain blood", "!"], golge = ["rolling through enemies wounds them", "!"], kalkan = ["absorbs a hit now and then", "!"], diril = ["you rise again once", "!"],
	patla = ["slain enemies explode", "!"], pusu = ["first hit after a roll is critical", "!"], dolum = ["kills sometimes refill a flask", "!"], infaz = ["extra damage to guard-broken", "%"],
}
## Silahta rastgele çıkabilen özler: [stat, en az, en çok]
const OZLER := [["hasar", 0.06, 0.16], ["kritik", 0.04, 0.10], ["kritik_g", 0.15, 0.4], ["calma", 1, 4], ["yanma", 1, 1], ["denge", 0.12, 0.35], ["menzil", 0.06, 0.15],
	["can", 8, 22], ["dayan", 6, 16], ["ruh", 0.1, 0.25], ["buyu", 0.12, 0.3], ["infaz", 0.15, 0.4], ["hinc", 0.15, 0.35]]

const RUTBE := [1.0, 1.7, 2.6]
const TILSIM := {
	elma = {ad = "Forbidden Apple", kare = 0, st = {kritik = 0.07}, lore = "Two halves of one apple."},
	kan = {ad = "Drop of Blood", kare = 1, st = {calma = 3}, lore = "The brother's blood, screaming, mingled into Janlon."},
	ates = {ad = "Undying Ember", kare = 2, st = {yanma = 1, hasar = 0.03}, lore = "From the fire the Boy held to the statue of Baal."},
	kabuk = {ad = "Stone Shell", kare = 3, st = {zirh = 0.06}, lore = "A piece from the stone baby's back."},
	tuy = {ad = "Watcher's Feather", kare = 4, st = {yuvarlan = 0.14, hiz = 0.03}, lore = "It fell from the first legion to descend to the earth."},
	goz = {ad = "Hungry Eye", kare = 5, st = {ruh = 0.12, bulma = 0.15}, lore = "The eyes of the black-hearted are never full."},
	ah = {ad = "Mother's Curse", kare = 6, st = {hinc = 0.2}, lore = "Upon him and all his kind."},
	kok = {ad = "Garden Root", kare = 7, st = {can = 12}, lore = "From the soil Adam worked all day long."},
	nehir = {ad = "Stream Stone", kare = 8, st = {yenile = 0.14, dayan = 5}, lore = "A mother entrusted her son to this stream."},
	zincir = {ad = "Semyaza's Link", kare = 9, st = {denge = 0.18}, lore = "His chain is missing one link."},
	ay = {ad = "Red Moon", kare = 10, st = {buyu = 0.15, bekleme = 0.08}, lore = "The mourning for the war in the heavens."},
	# birleşimden doğanlar
	nephilim = {ad = "Nephilim Seal", kare = 11, ozel = true, st = {patla = 1, calma = 3, yanma = 1}, lore = "He tasted blood once."},
	ilktas = {ad = "Heart of the Stone Baby", kare = 12, ozel = true, st = {kalkan = 1, zirh = 0.06, can = 10}, lore = "It was given in the child's place."},
	gozcu = {ad = "Oath of the Watcher", kare = 13, ozel = true, st = {pusu = 1, yuvarlan = 0.14, kritik_g = 0.2}, lore = "Together they made a pact, together they fell."},
	bereket = {ad = "Baal's Abundance", kare = 14, ozel = true, st = {dolum = 1, ruh = 0.15, bulma = 0.2}, lore = "The price of abundance is always asked."},
	ahit = {ad = "Curse and Chain", kare = 15, ozel = true, st = {infaz = 0.4, denge = 0.2, hinc = 0.15}, lore = "The father's punishment, the mother's word."},
	# etkin tılsımlar (F)
	a_ay = {ad = "Ring of the Blood Moon", kare = 16, etkin = true, bekle = 9, st = {}, aciklama = "A crimson ring bursts around you and burns.", lore = "The heavens were watered crimson."},
	a_yagmur = {ad = "Michael's Rain", kare = 17, etkin = true, bekle = 13, st = {}, aciklama = "Light rains down on nearby enemies.", lore = "Such a rain that the statue was shattered."},
	a_kanat = {ad = "Watcher's Wing", kare = 18, etkin = true, bekle = 6, st = {}, aciklama = "Teleports you where you aim and cuts all in the way.", lore = "So the sons of the heavens used to descend."},
	a_bebek = {ad = "Stone Baby", kare = 19, etkin = true, bekle = 15, st = {}, aciklama = "Leaves a stone decoy for enemies to attack.", lore = "The father gave the stone he believed to be his son."},
	a_sifa = {ad = "Raphael's Breath", kare = 20, etkin = true, bekle = 22, st = {}, aciklama = "Restores part of your health.", lore = "You are a healer and a protector."},
	a_korkma = {ad = "Fear Not!", kare = 21, etkin = true, bekle = 18, st = {}, aciklama = "Enemies who hear the greeting freeze in place.", lore = "So the angels greeted humankind."},
}
## İki farklı tılsım -> özel tılsım. Rütbe, girenlerin düşüğüdür.
const TARIF := {"ates+kan": "nephilim", "kabuk+kok": "ilktas", "elma+tuy": "gozcu", "goz+nehir": "bereket", "ah+zincir": "ahit",
	"ates+ay": "a_ay", "ay+nehir": "a_yagmur", "ay+tuy": "a_kanat", "ay+kabuk": "a_bebek", "ay+kok": "a_sifa", "ah+ay": "a_korkma"}

static func silah(ad: String, nadir := 0) -> Dictionary:
	var b: Dictionary = SILAH[ad]
	if b.get("efsane", false): nadir = 4
	var e := {t = "silah", ad = ad, nadir = nadir, sv = 0, oz = [], yuva = []}
	for o: Array in b.get("oz", []): e.oz.append(o.duplicate())
	var havuz := OZLER.duplicate()
	havuz.shuffle()
	for o: Array in havuz.slice(0, [0, 1, 2, 3, 1][nadir]):
		var d: float = randf_range(o[1], o[2]) * (1.0 + 0.12 * nadir)
		e.oz.append([o[0], roundf(d) if STAT[o[0]][1] != "%" else snappedf(d, 0.01)])
	for _i in [0, 1, 1, 2, 2][nadir]: e.yuva.append(null)
	return e

static func tilsim(ad: String, rutbe := 1) -> Dictionary: return {t = "tilsim", ad = ad, rutbe = rutbe}

static func rastgele(kat: float, sans := 0.0, elit := false) -> Dictionary:
	if randf() < 0.5:
		var z := randf() - sans * 0.12 - kat * 0.05 - (0.2 if elit else 0.0)
		var n := 3 if z < 0.03 else (2 if z < 0.2 else (1 if z < 0.55 else 0))
		return silah(siradan().pick_random(), n)
	var etkin := randf() < 0.18
	var aday: Array = TILSIM.keys().filter(func(k): return bool(TILSIM[k].get("etkin", false)) == etkin and not TILSIM[k].get("ozel", false))
	return tilsim(aday.pick_random(), 2 if randf() < 0.08 + kat * 0.07 else 1)

static func siradan() -> Array: return SILAH.keys().filter(func(k): return not SILAH[k].get("efsane", false))

static func ad(e: Dictionary) -> String:
	if e.t == "silah": return Dil.c(SILAH[e.ad].ad) + (" +%d" % e.sv if e.sv > 0 else "")
	return Dil.c(TILSIM[e.ad].ad) + ["", " II", " III"][e.rutbe - 1]

static func renk(e: Dictionary) -> Color:
	if e.t == "silah": return Color(NADIR_RENK[e.nadir])
	var t: Dictionary = TILSIM[e.ad]
	return Color(NADIR_RENK[4] if t.get("ozel", false) else (NADIR_RENK[2] if t.get("etkin", false) else NADIR_RENK[e.rutbe - 1]))

static func etkin_mi(e: Dictionary) -> bool: return e.t == "tilsim" and TILSIM[e.ad].get("etkin", false)
static func kare(e: Dictionary) -> int: return SILAH[e.ad].kare if e.t == "silah" else TILSIM[e.ad].kare

static func statlar(e: Dictionary) -> Dictionary:
	var s := {}
	if e.t == "silah":
		for o: Array in e.oz: s[o[0]] = s.get(o[0], 0.0) + float(o[1])
		if SILAH[e.ad].has("kritik"): s.kritik = s.get("kritik", 0.0) + SILAH[e.ad].kritik
	else:
		for k: String in TILSIM[e.ad].st:
			s[k] = float(TILSIM[e.ad].st[k]) if STAT[k][1] == "!" else TILSIM[e.ad].st[k] * RUTBE[e.rutbe - 1]
	return s

static func silah_hasari(e: Dictionary) -> float:
	return SILAH[e.ad].hasar * (1.0 + 0.1 * mini(e.nadir, 3)) * (1.0 + 0.14 * e.sv)

static func stat_yazi(k: String, d: float) -> String:
	match STAT[k][1]:
		"%": return Dil.c("+%d%% %s") % [roundi(d * 100), Dil.c(STAT[k][0])]
		"+": return "+%d %s" % [roundi(d), Dil.c(STAT[k][0])]
	return Dil.bas(Dil.c(STAT[k][0]))

static func aciklama(e: Dictionary) -> String:
	var y: Array[String] = []
	if e.t == "silah":
		var b: Dictionary = SILAH[e.ad]
		y.append(Dil.c(NADIR[e.nadir]))
		y.append(Dil.c("Damage %d   Range %d   Cost %d") % [silah_hasari(e), b.menzil, b.dayan])
		y.append(Dil.c("%d-hit combo   Speed: %s") % [b.kombo.size(), Dil.c("fast") if b.hazir < 0.1 else (Dil.c("medium") if b.hazir < 0.19 else Dil.c("slow"))])
		y.append(Dil.c("Heavy: ") + Dil.c(b.agir[2]))
		if b.has("aciklama"): y.append(Dil.c(b.aciklama))
	else:
		var t: Dictionary = TILSIM[e.ad]
		y.append((Dil.c("Active talisman") if t.get("etkin", false) else (Dil.c("Special talisman") if t.get("ozel", false) else Dil.c("Talisman"))) + Dil.c(", rank %d") % e.rutbe)
		if t.has("aciklama"): y.append(Dil.c("%s Cooldown: %d s") % [Dil.c(t.aciklama), t.bekle])
	var s := statlar(e)
	for k: String in s: y.append("· " + stat_yazi(k, s[k]))
	if e.t == "silah":
		for q in e.yuva: y.append(Dil.c("Slot: ") + (Dil.c("empty") if q == null else ad(q)))
	var l: String = SILAH[e.ad].get("lore", "") if e.t == "silah" else TILSIM[e.ad].lore
	if l != "": y.append("\n\"%s\"" % Dil.c(l))
	return "\n".join(y)

static func kul_degeri(e: Dictionary) -> int:
	return [6, 12, 24, 48, 80][e.nadir] + e.sv * 10 if e.t == "silah" else [5, 12, 30][e.rutbe - 1]

static func yukselt_bedeli(e: Dictionary) -> Dictionary: return {kul = 10 + 12 * e.sv, ruh = 60 + 90 * e.sv}

## İki tılsımın sonucu; olmuyorsa boş.
static func birlestir(a: Dictionary, b: Dictionary) -> Dictionary:
	if a.t != "tilsim" or b.t != "tilsim": return {}
	if a.ad == b.ad: return tilsim(a.ad, a.rutbe + 1) if a.rutbe == b.rutbe and a.rutbe < 3 else {}
	var k := [a.ad, b.ad]
	k.sort()
	var s: String = TARIF.get("+".join(k), "")
	return tilsim(s, mini(a.rutbe, b.rutbe)) if s != "" else {}

## Kayıttan gelen sözlüğü denetle: bozuksa boş döner, sayılar tamsayıya çevrilir.
static func duzelt(e: Variant) -> Dictionary:
	if not e is Dictionary: return {}
	if e.get("t") == "tilsim" and TILSIM.has(e.get("ad", "")): return tilsim(e.ad, clampi(int(e.get("rutbe", 1)), 1, 3))
	if e.get("t") == "silah" and SILAH.has(e.get("ad", "")):
		var s := {t = "silah", ad = e.ad, nadir = clampi(int(e.get("nadir", 0)), 0, 4), sv = clampi(int(e.get("sv", 0)), 0, SV_MAX), oz = [], yuva = []}
		for o in e.get("oz", []):
			if o is Array and o.size() == 2 and STAT.has(o[0]): s.oz.append([o[0], float(o[1])])
		for q in e.get("yuva", []):
			var d := duzelt(q)
			s.yuva.append(null if d.is_empty() else d)
		return s
	return {}
