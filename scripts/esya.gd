class_name Esya
extends RefCounted
## Silah ve tılsım tanımları. Eşyalar JSON'a doğrudan yazılabilen sözlüklerdir:
##   silah  {t="silah", ad, nadir, sv, oz=[[stat, değer]...], yuva=[tılsım ya da null]}
##   tılsım {t="tilsim", ad, rutbe=1..3}

const NADIR := ["Sıradan", "İşlenmiş", "Kutlu", "Kadim", "Efsane"]
const NADIR_RENK := ["c9b795", "77b05a", "6a8fe0", "b06ad0", "f3a52b"]
const CANTA := 30
const SV_MAX := 5

## bicim: savur (yay), sapla (uzun ve dar), ez (öndeki daire), don (çepeçevre), atil (ileri fırla), dalga (yay + mermi)
## kombo adımı: [bicim, hasar çarpanı, hız çarpanı]
const SILAH := {
	kilic = {ad = "Kılıç", kare = 7, hasar = 15, menzil = 32, aci = 115, hazir = 0.09, aktif = 0.12, toparla = 0.15, dayan = 14, denge = 13, itme = 90,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["sapla", 1.5, 1.2]], agir = ["dalga", 1.7, "Işık dalgası savurur"]},
	orak = {ad = "Orak Kılıç", kare = 0, hasar = 13, menzil = 31, aci = 140, hazir = 0.07, aktif = 0.11, toparla = 0.13, dayan = 12, denge = 11, itme = 80,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["savur", 1.1, 0.9], ["don", 1.4, 1.3]], agir = ["don", 1.8, "Çepeçevre biçer"]},
	hancer = {ad = "Hançer", kare = 8, hasar = 9, menzil = 24, aci = 100, hazir = 0.045, aktif = 0.08, toparla = 0.09, dayan = 8, denge = 6, itme = 40, kritik = 0.12,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["sapla", 1.2, 1.0], ["sapla", 1.2, 0.8]], agir = ["atil", 2.4, "Düşmanın içinden geçip deler"]},
	mizrak = {ad = "Mızrak", kare = 1, hasar = 16, menzil = 47, aci = 36, hazir = 0.12, aktif = 0.10, toparla = 0.18, dayan = 14, denge = 11, itme = 120,
		kombo = [["sapla", 1.0, 1.0], ["sapla", 1.0, 0.8], ["savur", 1.3, 1.3]], agir = ["atil", 1.9, "Uzun bir hamleyle atılır"]},
	gurz = {ad = "Gürz", kare = 2, hasar = 27, menzil = 32, aci = 130, hazir = 0.23, aktif = 0.14, toparla = 0.26, dayan = 23, denge = 34, itme = 190,
		kombo = [["savur", 1.0, 1.0], ["ez", 1.4, 1.2]], agir = ["ez", 2.1, "Yere indirir, çevreyi sarsar"]},
	balta = {ad = "Çifte Balta", kare = 9, hasar = 24, menzil = 34, aci = 160, hazir = 0.20, aktif = 0.13, toparla = 0.23, dayan = 20, denge = 24, itme = 140,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.15, 0.9], ["ez", 1.5, 1.2]], agir = ["don", 1.9, "Ağır bir dönüşle biçer"]},
	buyuk = {ad = "Büyük Kılıç", kare = 10, hasar = 30, menzil = 42, aci = 135, hazir = 0.27, aktif = 0.15, toparla = 0.28, dayan = 25, denge = 30, itme = 170,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.1, 0.9], ["sapla", 1.5, 1.1]], agir = ["ez", 2.0, "Tüm ağırlığıyla yarar"]},
	tirpan = {ad = "Tırpan", kare = 11, hasar = 19, menzil = 42, aci = 175, hazir = 0.18, aktif = 0.14, toparla = 0.21, dayan = 18, denge = 16, itme = 60,
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["don", 1.4, 1.2]], agir = ["dalga", 1.7, "Hasat dalgası gönderir"]},
	# --- efsaneler: yalnız bosslardan ---
	ana_kemigi = {ad = "Ana Kemiği", kare = 12, efsane = true, hasar = 29, menzil = 35, aci = 140, hazir = 0.22, aktif = 0.14, toparla = 0.24, dayan = 21, denge = 38, itme = 200,
		oz = [["denge", 0.3], ["hinc", 0.35]], lore = "Öldürdüğü annesinden kalan. Ah hâlâ içinde.",
		kombo = [["savur", 1.0, 1.0], ["ez", 1.4, 1.0], ["ez", 1.6, 1.1]], agir = ["ez", 2.3, "Yere indirir, çevreyi sarsar"]},
	kurban = {ad = "Kurban Bıçağı", kare = 13, efsane = true, hasar = 12, menzil = 27, aci = 110, hazir = 0.05, aktif = 0.08, toparla = 0.10, dayan = 9, denge = 8, itme = 40, kritik = 0.15,
		oz = [["calma", 4], ["yanma", 1]], lore = "Baal'in sunağından. Bir çocuk yerine taş kesmişti.",
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["sapla", 1.3, 0.9], ["don", 1.4, 1.1]], agir = ["atil", 2.5, "Düşmanın içinden geçip deler"]},
	surgun = {ad = "Sürgünün Kılıcı", kare = 14, efsane = true, hasar = 22, menzil = 38, aci = 130, hazir = 0.12, aktif = 0.12, toparla = 0.17, dayan = 17, denge = 20, itme = 110,
		oz = [["yanma", 1], ["buyu", 0.4]], lore = "Göklerden onunla sürüldü. Gölgede parlamayı sürdürdü.",
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["dalga", 1.4, 1.2]], agir = ["dalga", 2.0, "Kızıl bir dalga gönderir"]},
	michael = {ad = "Michael'in Kılıcı", kare = 15, efsane = true, hasar = 21, menzil = 36, aci = 125, hazir = 0.10, aktif = 0.12, toparla = 0.15, dayan = 14, denge = 18, itme = 100,
		oz = [["kritik", 0.12], ["zirh", 0.1]], lore = "Bir kez Lucifer'ın boğazına dayandı, sonra geri çekildi.",
		kombo = [["savur", 1.0, 1.0], ["savur", 1.0, 0.9], ["sapla", 1.5, 1.0], ["don", 1.6, 1.1]], agir = ["dalga", 1.9, "Işık dalgası savurur"]},
}

## stat adı -> [görünen ad, biçim]; biçim: "%" yüzde, "+" sayı, "!" var/yok
const STAT := {
	hasar = ["hasar", "%"], can = ["azami can", "+"], dayan = ["dayanıklılık", "+"], yenile = ["dayanıklılık dolumu", "%"], kritik = ["kritik ihtimali", "%"],
	kritik_g = ["kritik hasarı", "%"], calma = ["öldürünce can", "+"], yanma = ["vuruşlar yakar", "!"], zirh = ["hasar azaltma", "%"], yuvarlan = ["ucuz yuvarlanma", "%"],
	ruh = ["ruh kazancı", "%"], hinc = ["düşük canda hasar", "%"], denge = ["denge kırma", "%"], testi = ["testi", "+"], testi_g = ["testi gücü", "%"],
	buyu = ["tılsım gücü", "%"], bekleme = ["kısa tılsım beklemesi", "%"], menzil = ["menzil", "%"], hiz = ["yürüme hızı", "%"], bulma = ["ganimet şansı", "%"],
	civi = ["ağır saldırı kan yağdırır", "!"], golge = ["içinden yuvarlandığın yaralanır", "!"], kalkan = ["ara ara bir vuruşu yutar", "!"], diril = ["bir kez dirilirsin", "!"],
	patla = ["ölen düşman patlar", "!"], pusu = ["yuvarlanma sonrası ilk vuruş kritik", "!"], dolum = ["öldürüş bazen testi doldurur", "!"], infaz = ["dengesi kırılana ek hasar", "%"],
}
## Silahta rastgele çıkabilen özler: [stat, en az, en çok]
const OZLER := [["hasar", 0.06, 0.16], ["kritik", 0.04, 0.10], ["kritik_g", 0.15, 0.4], ["calma", 1, 4], ["yanma", 1, 1], ["denge", 0.12, 0.35], ["menzil", 0.06, 0.15],
	["can", 8, 22], ["dayan", 6, 16], ["ruh", 0.1, 0.25], ["buyu", 0.12, 0.3], ["infaz", 0.15, 0.4], ["hinc", 0.15, 0.35]]

const RUTBE := [1.0, 1.7, 2.6]
const TILSIM := {
	elma = {ad = "Yasak Elma", kare = 0, st = {kritik = 0.07}, lore = "Bir elmanın iki yarısı."},
	kan = {ad = "Kan Damlası", kare = 1, st = {calma = 3}, lore = "Kardeşinin kanı çığlıklar atarak Janlon'a karıştı."},
	ates = {ad = "Sönmeyen Köz", kare = 2, st = {yanma = 1, hasar = 0.03}, lore = "Oğlan'ın Baal heykeline tuttuğu ateşten."},
	kabuk = {ad = "Taş Kabuk", kare = 3, st = {zirh = 0.06}, lore = "Taştan bebeğin sırtından bir parça."},
	tuy = {ad = "Gözcü Tüyü", kare = 4, st = {yuvarlan = 0.14, hiz = 0.03}, lore = "Yeryüzüne inen ilk lejyondan düştü."},
	goz = {ad = "Aç Göz", kare = 5, st = {ruh = 0.12, bulma = 0.15}, lore = "Kalbi kara olanların gözü doymaz."},
	ah = {ad = "Annenin Ahı", kare = 6, st = {hinc = 0.2}, lore = "Onun ve bütün türünün üstünde."},
	kok = {ad = "Bahçe Kökü", kare = 7, st = {can = 12}, lore = "Âdem'in gün boyu çalıştığı topraktan."},
	nehir = {ad = "Dere Taşı", kare = 8, st = {yenile = 0.14, dayan = 5}, lore = "Bir anne oğlunu bu dereye emanet etti."},
	zincir = {ad = "Semyaza'nın Halkası", kare = 9, st = {denge = 0.18}, lore = "Zincirinden bir halka eksik."},
	ay = {ad = "Kızıl Ay", kare = 10, st = {buyu = 0.15, bekleme = 0.08}, lore = "Göklerdeki savaşın yası."},
	# birleşimden doğanlar
	nephilim = {ad = "Nephilim Mührü", kare = 11, ozel = true, st = {patla = 1, calma = 3, yanma = 1}, lore = "Kanın tadını bir kez aldı."},
	ilktas = {ad = "Taş Bebek Yüreği", kare = 12, ozel = true, st = {kalkan = 1, zirh = 0.06, can = 10}, lore = "Çocuğun yerine o verildi."},
	gozcu = {ad = "Gözcünün Yemini", kare = 13, ozel = true, st = {pusu = 1, yuvarlan = 0.14, kritik_g = 0.2}, lore = "Birlikte antlaştılar, birlikte düştüler."},
	bereket = {ad = "Baal'in Bereketi", kare = 14, ozel = true, st = {dolum = 1, ruh = 0.15, bulma = 0.2}, lore = "Bereketin karşılığı hep sorulur."},
	ahit = {ad = "Ah ile Zincir", kare = 15, ozel = true, st = {infaz = 0.4, denge = 0.2, hinc = 0.15}, lore = "Babanın cezası, annenin sözü."},
	# etkin tılsımlar (F)
	a_ay = {ad = "Kan Ayı Halkası", kare = 16, etkin = true, bekle = 9, st = {}, aciklama = "Çevrende kızıl bir halka patlar ve yakar.", lore = "Gökler kızıl kızıl sulandı."},
	a_yagmur = {ad = "Michael'in Yağmuru", kare = 17, etkin = true, bekle = 13, st = {}, aciklama = "Yakındaki düşmanların üstüne ışık yağar.", lore = "Öyle bir yağmur ki heykel parçalandı."},
	a_kanat = {ad = "Gözcü Kanadı", kare = 18, etkin = true, bekle = 6, st = {}, aciklama = "Nişan aldığın yöne ışınlanır, yolundakini keser.", lore = "Göklerin oğulları böyle inerdi."},
	a_bebek = {ad = "Taş Bebek", kare = 19, etkin = true, bekle = 15, st = {}, aciklama = "Düşmanların saldıracağı taş bir yem bırakır.", lore = "Baba, kendi oğlu sandığı taşı verdi."},
	a_sifa = {ad = "Raphael'in Nefesi", kare = 20, etkin = true, bekle = 22, st = {}, aciklama = "Canının bir kısmını geri getirir.", lore = "Sen iyileştirici ve koruyucusun."},
	a_korkma = {ad = "Korkma!", kare = 21, etkin = true, bekle = 18, st = {}, aciklama = "Selamı duyan düşmanlar donakalır.", lore = "Melekler insanı böyle selamladı."},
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
		return silah(SILAH.keys().filter(func(k): return not SILAH[k].get("efsane", false)).pick_random(), n)
	var etkin := randf() < 0.18
	var aday: Array = TILSIM.keys().filter(func(k): return bool(TILSIM[k].get("etkin", false)) == etkin and not TILSIM[k].get("ozel", false))
	return tilsim(aday.pick_random(), 2 if randf() < 0.08 + kat * 0.07 else 1)

static func ad(e: Dictionary) -> String:
	if e.t == "silah": return SILAH[e.ad].ad + (" +%d" % e.sv if e.sv > 0 else "")
	return TILSIM[e.ad].ad + ["", " II", " III"][e.rutbe - 1]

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
		"%": return "+%%%d %s" % [roundi(d * 100), STAT[k][0]]
		"+": return "+%d %s" % [roundi(d), STAT[k][0]]
	return STAT[k][0].substr(0, 1).to_upper() + STAT[k][0].substr(1)

static func aciklama(e: Dictionary) -> String:
	var y: Array[String] = []
	if e.t == "silah":
		var b: Dictionary = SILAH[e.ad]
		y.append(NADIR[e.nadir])
		y.append("Hasar %d   Menzil %d   Bedel %d" % [silah_hasari(e), b.menzil, b.dayan])
		y.append("%d'lü kombo   Hız %s" % [b.kombo.size(), "yüksek" if b.hazir < 0.1 else ("orta" if b.hazir < 0.19 else "düşük")])
		y.append("Ağır: " + b.agir[2])
	else:
		var t: Dictionary = TILSIM[e.ad]
		y.append(("Etkin tılsım" if t.get("etkin", false) else ("Özel tılsım" if t.get("ozel", false) else "Tılsım")) + ", rütbe %d" % e.rutbe)
		if t.has("aciklama"): y.append("%s Bekleme: %d sn" % [t.aciklama, t.bekle])
	var s := statlar(e)
	for k: String in s: y.append("· " + stat_yazi(k, s[k]))
	if e.t == "silah":
		for q in e.yuva: y.append("Yuva: " + ("boş" if q == null else ad(q)))
	var l: String = SILAH[e.ad].get("lore", "") if e.t == "silah" else TILSIM[e.ad].lore
	if l != "": y.append("\n\"%s\"" % l)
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
