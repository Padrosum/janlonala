extends Node
## Kalıcı ilerleme (3 kayıt yuvası), eşyalar, gelişim ve o anki iniş. Her yerden `Oyun.` ile erişilir.

signal esya_degisti
signal basarim_acildi(ad: String)

## Dokuz bölge, bölge başına iki kat; ikincisinde boss var. Buradaki yer bölgenin değişmez numarasıdır (kayıt, düello ve kitap onu kullanır); iniş sırası SIRA'dır. karo: karolar.png satırı.
const KATLAR := [
	{ad = "FORBIDDEN GARDEN", alt = "The whisper began here", alt2 = "Someone waits at the foot of the tree", boss = "fisilti", muzik = "muzik_kat1", karo = 4, isik = Color(0.44, 0.52, 0.42)},
	{ad = "THE FIRST FIELD", alt = "The soil has not forgotten a brother's blood", alt2 = "The sound of the stone draws near", boss = "kayin", muzik = "muzik_kat2", karo = 5, isik = Color(0.52, 0.46, 0.38)},
	{ad = "THE HUNTING WOODS", alt = "You are not the hunter here", alt2 = "The tracks end here", boss = "canavar", muzik = "muzik_kat3", karo = 6, isik = Color(0.38, 0.48, 0.48)},
	{ad = "TOWERS OF BLOOD", alt = "The towers raised from corpses still stand", alt2 = "A son sits in the highest tower", boss = "nephilim", muzik = "muzik_kat1", karo = 0, isik = Color(0.5, 0.42, 0.44)},
	{ad = "RIVER OF BLOOD", alt = "The cries were heard from the heavens", alt2 = "The towers rose and walked away from here", boss = "kule", muzik = "muzik_kat2", karo = 7, isik = Color(0.52, 0.4, 0.46)},
	{ad = "THE CORRUPTING WORD", alt = "Magic was taught here", alt2 = "The lesson is about to begin", boss = "azazel", muzik = "muzik_kat3", karo = 8, isik = Color(0.46, 0.42, 0.6)},
	{ad = "BAAL'S HEARTH", alt = "The price of abundance is paid here", alt2 = "The mouth of the hearth is open", boss = "baal", muzik = "muzik_kat2", karo = 1, isik = Color(0.4, 0.47, 0.42)},
	{ad = "JANLONALA", alt = "What the exile founded in the shadow", alt2 = "The Throne", boss = "lucifer", muzik = "muzik_kat3", karo = 2, isik = Color(0.42, 0.42, 0.62)},
	{ad = "THE VALLEY OF STONES", alt = "They stoned a boy here", alt2 = "The first stone was his father's", boss = "baba", muzik = "muzik_kat1", karo = 9, isik = Color(0.5, 0.46, 0.42)},
]
## İniş sırası mitin zaman akışıdır: bahçeden tahta. Yeni Oyun+ bunu karıştırır (`sira`).
const SIRA := [0, 1, 2, 3, 4, 5, 6, 8, 7]
const DUELLO_ARENA := 8            # düellodaki boss arenası sayısı; değişirse eski sürümlerle uyum bozulur
## Kat sırası dışındaki dövüşler. Kapıdan seçilir; kaybedince bir şey gitmez. `ek` bunun sırasıdır.
const EK := [
	{ad = "THE CHAINED WATCH", alt = "Semyaza shows you who he was", boss = "semyaza", muzik = "muzik_kat1", karo = 0, bolge = 3, isik = Color(0.46, 0.46, 0.58)},
	{ad = "THE LAST DRY GROUND", alt = "After the war, the water came", boss = "tufan", muzik = "muzik_kat2", karo = 8, bolge = 5, isik = Color(0.4, 0.5, 0.58)},
	{ad = "WHERE NOTHING IS", alt = "The shadow that threw Lucifer's shadow", boss = "yokluk", muzik = "muzik_kat3", karo = 2, bolge = 7, isik = Color(0.46, 0.46, 0.56)},
]
const KAT_SAYISI := 18
const BOSS_SILAH := {nephilim = "ana_kemigi", baal = "kurban", lucifer = "surgun"}
## Efsane silahı olmayan bossların kendine özgü tılsımı: [ad, rütbe]
const BOSS_TILSIM := {fisilti = ["elma", 2], kayin = ["nephilim", 1], canavar = ["gozcu", 1], kule = ["ahit", 2], azazel = ["a_ay", 3], baba = ["ilktas", 2]}

## Köken: başlangıç silahı, tılsımı ve küçük bir kalıcı eğilim.
const KOKEN := {
	avci = {ad = "Hunter's Lineage", silah = "mizrak", tilsim = "tuy", st = {dayan = 12, kritik = 0.03},
		aciklama = "You hunt for the village. An ancestor told of a light that saved them in the forest. No one believed it."},
	kule = {ad = "Tower Runaway", silah = "gurz", tilsim = "kabuk", st = {can = 20, denge = 0.1},
		aciklama = "You mend walls. Your grandparents fled the land of the towers and never said why."},
	tas = {ad = "Stone Baby", silah = "kilic", tilsim = "kok", st = {can = 10, hasar = 0.05},
		aciklama = "Your mother keeps a swaddled stone by the hearth. She never told you why."},
	melez = {ad = "Half-Blood", silah = "tirpan", tilsim = "kan", st = {calma = 3, can = -10},
		aciklama = "You reap the village's wheat. When you cut your hand you feel a thirst, and you told no one."},
	oksuz = {ad = "Whisper's Apprentice", silah = "hancer", tilsim = "ay", etkin = "a_ay", st = {buyu = 0.2, can = -5},
		aciklama = "You found one strange line in your grandmother's notebook. You never read it aloud."},
}

## İlk İlkeler: yalnız o iniş boyunca geçerli güçler.
const ILKELER := {
	kan = {ad = "Nephilim Thirst", aciklama = "Each kill restores 6 health.", st = {calma = 6}},
	ofke = {ad = "Heavenly Wrath", aciklama = "You deal 25% more damage.", st = {hasar = 0.25}},
	el = {ad = "Hand of Raphael", aciklama = "+1 flask. Drinking heals 20% more.", st = {testi = 1, testi_g = 0.2}},
	kanat = {ad = "Son of the Heavens", aciklama = "Rolls cost 35% less and you move faster.", st = {yuvarlan = 0.35, hiz = 0.08}},
	ay = {ad = "Red Moon", aciklama = "Your hits burn and your talismans are 25% stronger.", st = {yanma = 1, buyu = 0.25}},
	varlik = {ad = "Being", aciklama = "You take 16% less damage.", st = {zirh = 0.16}},
	bereket = {ad = "Black Abundance", aciklama = "Gain 40% more souls and find 50% more loot.", st = {ruh = 0.4, bulma = 0.5}},
	ah = {ad = "Mother's Curse", aciklama = "Below 40% health you deal 60% more damage.", st = {hinc = 0.6}},
	yagmur = {ad = "Rain of Blood", aciklama = "Heavy attacks fling three drops of blood.", st = {civi = 1}, tek = true},
	elma = {ad = "Forbidden Apple", aciklama = "Your critical chance rises by 18%.", st = {kritik = 0.18}},
	bebek = {ad = "Stone Baby", aciklama = "Ignores one hit every 18 seconds.", st = {kalkan = 1}, tek = true},
	golge = {ad = "Cast into Shadow", aciklama = "Enemies you roll through take damage.", st = {golge = 1}, tek = true},
	sevinc = {ad = "Joy of Living", aciklama = "Stamina refills 40% faster.", st = {yenile = 0.4}},
	korkma = {ad = "Fear Not!", aciklama = "Once, when you die, you rise with half your health.", st = {diril = 1}, tek = true},
}

## Aynı ilke bir inişte en çok bu kadar kez alınır (`tek` olanlar bir kez).
const ILKE_SINIR := 2
## Bir inişte aynı anda taşınabilen toplam ilke.
const ILKE_TOPLAM := 4

## Düşman ve boss ruhlarının genel oranı.
const RUH_ORANI := 0.6
## Geniş zindanda düşman çok; kat başına toplam ruh ve ganimet aynı kalsın diye düşman başına pay azalır.
const KALABALIK := 0.54

## Yeni Oyun+ lanetleri: inişten önce seçilir, iniş boyunca sürer.
const LANETLER := {
	testi = {ad = "Bitter Water", aciklama = "Your flask heals half as much."},
	evre = {ad = "Second Face", aciklama = "Bosses begin in their second phase."},
	patla = {ad = "Restless Dead", aciklama = "The fallen burst a moment after they die."},
	ocak = {ad = "Cold Hearths", aciklama = "Hearths below do not heal you or fill your flasks."},
	hava = {ad = "Heavy Air", aciklama = "Stamina refills 35% slower."},
	av = {ad = "The Hunt", aciklama = "Enemies move and strike 20% faster."},
}
const LANET_SINIR := 3
const LANET_ODUL := {ruh = 0.2, bulma = 0.35}      # lanet başına

## Beden: ocakta ruhla kalıcı büyüyen can ve dayanıklılık. ad -> [stat artışı, azami seviye, ilk bedel]
const BEDEN := {can = [8, 10, 60], dayan = [6, 10, 60]}

const VARSAYILAN_AYAR := {muzik = 0.8, efekt = 0.9, sarsinti = 1.0, tamekran = false, titresim = true, isik = true, isik_secildi = false, dugme = 1.0, saydam = 1.0, solak = false, yer = {}, dil = "", sunucu = ""}

# --- kalıcı (yuva başına) ---
var yuva := 1
var isim := ""
var koken := "tas"
var gorunus := Gorunus.varsayilan()
var ruh := 0
var kul := 0                     # parçalanan eşyadan çıkan; örste harcanır
var beden := {can = 0, dayan = 0}   # BEDEN seviyeleri
var agac := {}                   # Yasak Ağaç: "dal.düğüm" -> rütbe
var canta: Array = []
var sandik: Array = []           # eşikteki sandıkta bekleyenler
var silahlar: Array = [null, null]
var el := 0                      # elde tutulan silah yuvası
var pasif: Array = [null, null, null]
var etkin = null
var kalinti := {}
var devam := {}                  # boss sonrası eşiğe dönüldüyse: {kat, ilkeler, dirildi}
var dongu := 0
var olum := 0
var en_derin := 0                # bu döngüde ulaşılan en derin kat; kapıdan buraya kadar seçilir
var sira: Array = SIRA.duplicate()       # kaçıncı sırada hangi bölge/boss
var okunan: Array = []           # mitin okunan parçaları (Lore.PARCA)
var tanidik: Array = []          # görülen düşmanlar ve bölge kuralları ("kural0"): ipucu bir kez çıkar, defterde açılır
var oldurulen := {}              # tür -> kaç tane (yaratık defteri)
var yenilen: Array = []          # devrilen bosslar (kitapta açılır)
var sure := 0.0
var lanet_sec: Array = []        # sonraki iniş için seçilen lanetler
var kurtarilan: Array = []       # eşiğe yerleşen tutsaklar (Karsilasma.TUTSAK)
var izler: Array = []            # okunan izler (Karsilasma.IZ sırası)
var sahneler: Array = []         # izlenen ara sahneler (boss türü ya da "dusus"); bir kez oynarlar
var gecit_en := {}               # Boss Geçidi'nin en iyi derecesi: {boss, sure}
var sonsuz_en := 0               # Sonsuz İniş'te ulaşılan en derin kat
# --- iniş ---
var lanetler: Array = []         # bu inişte süren lanetler
var kat_laneti := ""             # lanetli sandıktan geldi, kat bitince kalkar
var gecit := false               # Boss Geçidi: dokuz boss art arda; kayda ve ruhlara dokunmaz
var gecit_sure := 0.0
var sonsuz := false              # Sonsuz İniş: `kat` sınırsız artar, kat kaydına ve yarım inişe dokunmaz
var _sonsuz_sira: Array = []
var _sonsuz_ruh := 0             # inmeden önceki ruhlar
var ek := -1                     # yan dövüş (EK sırası); geçidin kurallarıyla oynanır
var gecit_dur := false           # son boss düşünce süre durur
var iniste := false
var duello := false              # iki kişilik maç: herkes eşit, kayda dokunulmaz (Duello)
var duello_harita := -1          # DuelloHarita sırası; -1 ise bir boss arenası
var _duello_silah := {}
var kat := 0
var tohum := 0
var ilkeler: Array = []
var can := 100.0
var testi := 3
var dirildi := false

var ayar := VARSAYILAN_AYAR.duplicate(true)
var arg := {}
var onek := "kayit"
var yuklu := false
var _st := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		var p: PackedStringArray = a.trim_prefix("--").split("=")
		arg[p[0]] = p[1] if p.size() > 1 else "1"
	if not arg.is_empty(): onek = "test_%d_kayit" % OS.get_process_id()     # testler gerçek kaydı bozmasın
	else: _eski_kaydi_tasi()
	Basarim.yukle()
	Kit.mobil = OS.has_feature("mobile") or (OS.has_feature("web") and JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches")) or arg.has("dokunmatik")
	if Kit.mobil:
		get_tree().quit_on_go_back = false
		_oran()
		get_window().size_changed.connect(_oran)
	_tuslar()
	_ayar_yukle()
	hesapla()

## Telefonda 16:9'dan geniş ekranı doldur; dar ekranda (tablet) kenar bandı kalır.
func _oran() -> void:
	var p := get_window()
	p.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP_HEIGHT if p.size.x * 9 > p.size.y * 16 else Window.CONTENT_SCALE_ASPECT_KEEP

func _tuslar() -> void:
	# [tuş, tuş ya da fare(-1 sol, -2 sağ), kumanda düğmesi]; 0 = yok
	var t := {
		yukari = [KEY_W, KEY_UP, JOY_BUTTON_DPAD_UP], asagi = [KEY_S, KEY_DOWN, JOY_BUTTON_DPAD_DOWN],
		sol = [KEY_A, KEY_LEFT, JOY_BUTTON_DPAD_LEFT], sag = [KEY_D, KEY_RIGHT, JOY_BUTTON_DPAD_RIGHT],
		hafif = [KEY_J, -1, JOY_BUTTON_X], agir = [KEY_K, -2, JOY_BUTTON_RIGHT_SHOULDER],
		yuvarlan = [KEY_SPACE, 0, JOY_BUTTON_B], ic = [KEY_Q, KEY_R, JOY_BUTTON_LEFT_SHOULDER],
		etkiles = [KEY_E, KEY_ENTER, JOY_BUTTON_A], duraklat = [KEY_ESCAPE, KEY_P, JOY_BUTTON_START],
		tilsim = [KEY_F, KEY_L, JOY_BUTTON_Y], degistir = [KEY_X, KEY_CTRL, JOY_BUTTON_RIGHT_STICK], canta = [KEY_TAB, KEY_I, JOY_BUTTON_BACK],
	}
	var eksen := {yukari = [JOY_AXIS_LEFT_Y, -1.0], asagi = [JOY_AXIS_LEFT_Y, 1.0], sol = [JOY_AXIS_LEFT_X, -1.0], sag = [JOY_AXIS_LEFT_X, 1.0]}
	for ad: String in t:
		InputMap.add_action(ad, 0.3)
		for i in 3:
			var k: int = t[ad][i]
			var o: InputEvent
			if i == 2:
				o = InputEventJoypadButton.new()
				o.button_index = k
			elif k == 0 or (k < 0 and Kit.mobil): continue          # dokunuş fare tıklaması sayılmasın
			elif k < 0:
				o = InputEventMouseButton.new()
				o.button_index = -k
			else:
				o = InputEventKey.new()
				o.physical_keycode = k
			InputMap.action_add_event(ad, o)
		if eksen.has(ad):
			var m := InputEventJoypadMotion.new()
			m.axis = eksen[ad][0]
			m.axis_value = eksen[ad][1]
			InputMap.action_add_event(ad, m)

# --- statlar: köken + ağaç + ilkeler + tılsımlar + eldeki silah tek tabloda toplanır ---
func hesapla() -> void:
	_st = {}
	if duello:
		_topla(Esya.statlar(_duello_silah), 1)
		esya_degisti.emit()
		return
	_topla(KOKEN[koken].st, 1)
	for d in Agac.DAL.size():
		for i in Agac.DAL[d].dugum.size(): _topla(Agac.DAL[d].dugum[i].st, int(agac.get(Agac.kimlik(d, i), 0)))
	for b: String in BEDEN: _topla({b: BEDEN[b][0]}, beden[b])
	for i: String in ilkeler: _topla(ILKELER[i].st, 1)
	for k: String in kurtarilan: _topla(Karsilasma.TUTSAK[k].st, 1)
	_topla(LANET_ODUL, lanetler.size())
	if "hava" in lanetler: _topla({yenile = -0.35}, 1)
	for p in pasif.slice(0, pasif_sayisi()):
		if p != null: _topla(Esya.statlar(p), 1)
	if etkin != null: _topla(Esya.statlar(etkin), 1)
	var s := silah()
	_topla(Esya.statlar(s), 1)
	for q in s.yuva:
		if q != null: _topla(Esya.statlar(q), 1)
	can = minf(can, can_max())
	testi = mini(testi, testi_max())
	esya_degisti.emit()

func _topla(st: Dictionary, kac: int) -> void:
	for k: String in st: _st[k] = _st.get(k, 0.0) + st[k] * kac

func stat(ad: String) -> float: return _st.get(ad, 0.0)
func var_mi(ad: String) -> bool: return stat(ad) > 0
func can_max() -> float: return maxf(30, 100.0 + stat("can"))
func dayan_max() -> float: return 90.0 + stat("dayan")
func testi_max() -> int: return 1 if duello else 3 + int(stat("testi"))
func pasif_sayisi() -> int: return 3 if int(agac.get("3.4", 0)) > 0 else 2
func zirh() -> float: return minf(0.6, stat("zirh"))
func bekleme() -> float: return maxf(0.4, 1.0 - stat("bekleme"))

func silah() -> Dictionary:
	if duello: return _duello_silah
	if silahlar[el] != null: return silahlar[el]
	if silahlar[1 - el] != null: return silahlar[1 - el]
	return Esya.silah("kilic")

func hasar_carpani() -> float:
	var c := 1.0 + stat("hasar")
	if can < can_max() * 0.4: c *= 1.0 + stat("hinc")
	return c

func ruh_ekle(n: int) -> void: ruh += int(n * (1.0 + stat("ruh")))

# --- eşya işlemleri ---
func canta_dolu() -> bool: return canta.size() >= Esya.CANTA

func esya_al(e: Dictionary) -> bool:
	if canta_dolu(): return false
	canta.append(e)
	esya_degisti.emit()
	return true

## Çantadaki eşyayı uygun yere kuşan; yerindeki çantaya döner. hedef: silah/pasif yuva numarası, -1 = kendisi bulsun.
func kusan(i: int, hedef := -1) -> void:
	var e: Dictionary = canta[i]
	canta.remove_at(i)
	var eski = null
	if e.t == "silah":
		if hedef < 0: hedef = el if silahlar[el] == null or silahlar[1 - el] != null else 1 - el
		eski = silahlar[hedef]
		silahlar[hedef] = e
	elif Esya.etkin_mi(e):
		eski = etkin
		etkin = e
	else:
		if hedef < 0:
			hedef = 0
			for k in pasif_sayisi():
				if pasif[k] == null:
					hedef = k
					break
		eski = pasif[hedef]
		pasif[hedef] = e
	if eski != null: canta.append(eski)
	hesapla()

## Kuşanılanı çantaya al. Son silah çıkarılamaz.
func cikar(yer: String, i: int) -> bool:
	if canta_dolu(): return false
	match yer:
		"silah":
			if silahlar[1 - i] == null: return false
			canta.append(silahlar[i])
			silahlar[i] = null
			el = 1 - i
		"pasif":
			canta.append(pasif[i])
			pasif[i] = null
		"etkin":
			canta.append(etkin)
			etkin = null
	hesapla()
	return true

func sandik_dolu() -> bool: return sandik.size() >= Esya.SANDIK
## Üstündeki, çantadaki ve sandıktaki her şey.
func butun_esya() -> Array: return (canta + sandik + silahlar + pasif + [etkin]).filter(func(e): return e != null)

## Çantadaki ya da kuşanılan eşyayı sandığa koy. Son silah bırakılamaz.
func sandiga_koy(yer: String, i: int) -> bool:
	if sandik_dolu(): return false
	var e: Variant = null
	match yer:
		"canta": if i < canta.size(): e = canta.pop_at(i)
		"silah":
			if silahlar[1 - i] == null: return false
			e = silahlar[i]
			silahlar[i] = null
			if e != null: el = 1 - i
		"pasif":
			e = pasif[i]
			pasif[i] = null
		"etkin":
			e = etkin
			etkin = null
	if e == null: return false
	sandik.append(e)
	hesapla()
	return true

func sandiktan_al(i: int) -> bool:
	if i >= sandik.size() or canta_dolu(): return false
	canta.append(sandik.pop_at(i))
	esya_degisti.emit()
	return true

func parcala(i: int) -> void:
	var e: Dictionary = canta[i]
	kul += Esya.kul_degeri(e)
	canta.remove_at(i)
	for q in e.get("yuva", []):
		if q != null: canta.append(q)          # yuvadaki tılsım kaybolmaz
	esya_degisti.emit()

func silah_degistir() -> bool:
	if silahlar[1 - el] == null: return false
	el = 1 - el
	hesapla()
	return true

func agac_al(d: int, i: int) -> bool:
	var k := Agac.kimlik(d, i)
	var r := int(agac.get(k, 0))
	if r >= Agac.DAL[d].dugum[i].en or not Agac.acik(agac, d, i) or ruh < Agac.bedel(d, i, r): return false
	ruh -= Agac.bedel(d, i, r)
	agac[k] = r + 1
	hesapla()
	can = can_max()
	testi = testi_max()
	kaydet()
	return true

func beden_bedeli(ad: String) -> int: return int(BEDEN[ad][2] * (1.0 + 0.45 * beden[ad]))

func beden_al(ad: String) -> bool:
	if beden[ad] >= BEDEN[ad][1] or ruh < beden_bedeli(ad): return false
	ruh -= beden_bedeli(ad)
	beden[ad] += 1
	hesapla()
	if ad == "can": can = minf(can_max(), can + BEDEN.can[0])
	kaydet()
	return true

func agac_sifirla() -> void:
	ruh += Agac.harcanan(agac)
	agac = {}
	if pasif[2] != null:
		canta.append(pasif[2])
		pasif[2] = null
	hesapla()
	kaydet()

# --- iniş ---
func inise_basla(kaldigin_yerden := false, k := 0) -> void:
	iniste = true
	gecit = false
	sonsuz = false
	ek = -1
	kat_laneti = ""
	lanetler = lanet_sec.duplicate() if dongu > 0 else []
	kat = int(arg.kat) - 1 if arg.has("kat") else clampi(k, 0, en_derin)
	ilkeler = []
	dirildi = false
	if kaldigin_yerden and not devam.is_empty():
		kat = devam.kat
		ilkeler = devam.ilkeler.duplicate()
		dirildi = devam.dirildi
		lanetler = devam.get("lanetler", []).duplicate()
	else: _sirala()
	devam = {}
	hesapla()
	testi = testi_max()
	can = can_max()
	yeni_tohum()

## İlk oyunda sıra sabit; Yeni Oyun+'da her yeni inişte bosslar karışır.
func _sirala() -> void:
	sira = SIRA.duplicate()
	if dongu > 0:
		while sira == SIRA: sira.shuffle()

func bolge(k := kat) -> int:
	if ek >= 0: return EK[ek].bolge
	if duello: return k / 2
	if sonsuz:                                       # her tur bütün bölgeler karışık; aynı bölge art arda gelmez
		while _sonsuz_sira.size() <= k / 2:
			var t := range(KATLAR.size())
			t.shuffle()
			if not _sonsuz_sira.is_empty() and t[0] == _sonsuz_sira[-1]: t.reverse()
			_sonsuz_sira += t
		return _sonsuz_sira[k / 2]
	return SIRA[k / 2] if gecit else sira[k / 2]
func kat_bilgi(k := kat) -> Dictionary: return EK[ek] if ek >= 0 else DuelloHarita.HARITA[duello_harita] if duello_harita >= 0 else KATLAR[bolge(k)]
func kat_alt(k := kat) -> String: return Dil.c(kat_bilgi(k).alt2 if k % 2 else kat_bilgi(k).alt)
func boss_kati(k := kat) -> bool: return k % 2 == 1
func son_kat() -> bool: return not sonsuz and kat >= KAT_SAYISI - 1
## Mit parçasının sırası: bölge ve katın bölgedeki yeri
func parca_no(k := kat) -> int: return bolge(k) * 2 + k % 2
func kata_ulas(k: int) -> void:
	if sonsuz: sonsuz_en = maxi(sonsuz_en, kat + 1)
	elif not gecit: en_derin = clampi(maxi(en_derin, k), 0, KAT_SAYISI - 1)
## Düşmanların Yeni Oyun+ seviyesi. Geçitte sabit: dereceler karşılaştırılabilsin.
func seviye() -> int: return 1 if gecit else dongu
## Düşman, ganimet ve zindan zorluğu: 0 (ilk kat) .. 3.3 (son kat)
func derinlik() -> float: return 2.2 + kat * 0.2 if sonsuz else minf(kat * 0.22, 3.3)
## Bossların gücünü belirleyen yer: 0 (ilk boss) .. 7 (son iki boss). Sonsuz İniş'te durmadan artar.
func boss_yeri() -> int: return 4 + kat / 2 if sonsuz else mini(kat / 2, 7)
## Sonsuz İniş'te bu kattan sonra bosslar ikişer gelir.
func ikiz_mi() -> bool: return sonsuz and kat >= 7
func kademe() -> int: return mini(kat / 6, 2)

func yeni_tohum() -> void: tohum = int(arg.tohum) if arg.has("tohum") else randi()

func kat_lanetle(l: String) -> void:
	kat_laneti = l
	lanetler.append(l)
	hesapla()

func kat_laneti_kalk() -> void:
	lanetler.erase(kat_laneti)
	kat_laneti = ""
	hesapla()

func ilke_sec(ad: String, birak := "") -> void:
	ilkeler.erase(birak)
	ilkeler.append(ad)
	hesapla()
	if ILKELER[ad].st.has("testi"): testi += 1

func ilke_siniri(ad: String) -> int: return 1 if ILKELER[ad].get("tek", false) else ILKE_SINIR

## Eski kayıtlardaki fazlalıkları at.
func _ilke_kirp(l: Array) -> Array:
	var s := []
	for i in l:
		if ILKELER.has(i) and s.count(i) < ilke_siniri(i) and s.size() < ILKE_TOPLAM: s.append(i)
	return s

func _lanet_kirp(l: Array) -> Array:
	var s := []
	for i in l:
		if LANETLER.has(i) and i not in s and s.size() < LANET_SINIR: s.append(i)
	return s

func ilke_onerileri(adet := 3) -> Array:
	var h: Array = ILKELER.keys().filter(func(m): return ilkeler.count(m) < ilke_siniri(m))
	h.shuffle()
	return h.slice(0, adet)

func oldu() -> void:
	if gecit: return gecit_bitir()
	if sonsuz:
		ruh = _sonsuz_kalan()
		return inisi_bitir()
	olum += 1
	if ruh > 0: kalinti = {kat = kat, ruh = ruh}
	elif not kalinti.is_empty() and kalinti.kat <= kat: kalinti = {}      # ulaşamadan öldün: kayıp
	ruh = 0
	inisi_bitir()

## Çıkıştan sağ dönmek: ruhlar seninle gelir. Kat bittiyse sonraki kattan devam edilebilir.
func esige_don(kat_bitti: bool) -> void:
	kat_laneti_kalk()
	if kat_bitti and not son_kat() and not sonsuz: devam = {kat = kat + 1, ilkeler = ilkeler.duplicate(), dirildi = dirildi, lanetler = lanetler.duplicate()}
	inisi_bitir()

# --- Sonsuz İniş ---
func sonsuz_acik() -> bool: return "lucifer" in yenilen

func sonsuza_basla() -> void:
	iniste = true
	gecit = false
	ek = -1
	sonsuz = true
	_sonsuz_sira = []
	_sonsuz_ruh = ruh
	kat = 0
	kat_laneti = ""
	lanetler = lanet_sec.duplicate() if dongu > 0 else []
	ilkeler = []
	dirildi = false
	hesapla()
	testi = testi_max()
	can = can_max()
	yeni_tohum()

## Aşağıda ölen, orada topladığının yarısını yitirir; önceden taşıdığına bir şey olmaz.
func _sonsuz_kalan() -> int: return _sonsuz_ruh + (ruh - _sonsuz_ruh) / 2 if ruh > _sonsuz_ruh else ruh

# --- Boss Geçidi ---
## Bu tür ilk kez mi görülüyor?
func tani(tur: String) -> bool:
	if tur in tanidik: return false
	tanidik.append(tur)
	return true

## İlk sekiz boss yeter: dokuzuncusu sonradan eklendi, açılmış kapı kapanmasın.
func gecit_acik() -> bool: return KATLAR.slice(0, 8).all(func(k): return k.boss in yenilen)

func ek_tur() -> String: return EK[ek].boss if ek >= 0 else ""

## Yokluk ancak bir kez karşına çıktıktan sonra kapıdan seçilebilir.
func ek_acik(i: int) -> bool: return gecit_acik() if i < 2 else "yokluk" in tanidik

## `tasi`: Lucifer'den hemen sonra gelir, inişin ilkeleri sürer.
func eke_basla(i: int, tasi := false) -> void:
	var l := ilkeler.duplicate() if tasi else []
	gecide_basla()
	ek = i
	kat = KAT_SAYISI - 1
	ilkeler = l
	if EK[i].boss == "yokluk": tani("yokluk")
	hesapla()
	testi = testi_max()
	can = can_max()

func gecide_basla() -> void:
	ek = -1
	iniste = true
	gecit = true
	gecit_sure = 0
	gecit_dur = false
	kat = 1
	ilkeler = []
	lanetler = []
	dirildi = false
	hesapla()
	testi = testi_max()
	can = can_max()
	yeni_tohum()

## harita_: önce sekiz boss arenası, sonra DuelloHarita.
func duelloya_gir(silah_: String, harita_: int, tohum_: int) -> void:
	yuklu = false
	duello = true
	gecit = true                     # yalnız boss arenası kurulsun
	iniste = true
	duello_harita = harita_ - DUELLO_ARENA if harita_ >= DUELLO_ARENA else -1
	kat = harita_ * 2 + 1 if duello_harita < 0 else 1
	tohum = tohum_
	ilkeler = []
	lanetler = []
	dirildi = false
	_duello_silah = Esya.silah(silah_)
	hesapla()
	can = can_max()
	testi = testi_max()

func duellodan_cik() -> void:
	duello = false
	duello_harita = -1
	gecit = false
	iniste = false
	hesapla()

## Kaç boss düştü: içinde bulunulan bossun düşüp düşmediğine göre.
func gecit_boss(dustu: bool) -> int: return kat / 2 + (1 if dustu else 0)

## Dereceyi yazar; yeni rekorsa true. Çok boss her zaman önde, eşitlikte kısa süre.
func gecit_yaz(boss: int) -> bool:
	if boss <= 0: return false
	if not gecit_en.is_empty() and (boss < gecit_en.boss or (boss == gecit_en.boss and gecit_sure >= gecit_en.sure)): return false
	gecit_en = {boss = boss, sure = gecit_sure}
	return true

func gecit_bitir() -> void: inisi_bitir()

static func sure_yaz(s: float) -> String: return "%d:%02d" % [int(s) / 60, int(s) % 60]

func inisi_bitir() -> void:
	kat_laneti = ""
	iniste = false
	gecit = false
	sonsuz = false
	ek = -1
	lanetler = []
	ilkeler = []
	hesapla()
	can = can_max()
	testi = testi_max()
	kaydet()

# --- kayıt ---
func yol(y: int) -> String: return "user://%s.json" % onek if y == 1 else "user://%s_%d.json" % [onek, y]
func dolu(y: int) -> bool: return FileAccess.file_exists(yol(y))

## Oyunun eski adıyla (Irkalla) tutulan kaydı bir kez kopyala; aslına dokunma.
func _eski_kaydi_tasi() -> void:
	var eski := OS.get_user_data_dir().get_base_dir().path_join("Irkalla/kayit.json")
	if not dolu(1) and FileAccess.file_exists(eski): DirAccess.copy_absolute(eski, ProjectSettings.globalize_path(yol(1)))

func ozet(y: int) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(yol(y))) if dolu(y) else null
	return d if d is Dictionary else {}

func yeni_oyun(y: int, isim_: String, koken_: String, gorunus_: Dictionary, eski_ruh := 0) -> void:
	yuva = y
	isim = isim_
	koken = koken_
	gorunus = gorunus_
	ruh = eski_ruh
	kul = 0
	beden = {can = 0, dayan = 0}
	agac = {}
	canta = []
	sandik = []
	silahlar = [Esya.silah(KOKEN[koken].silah), null]
	el = 0
	pasif = [Esya.tilsim(KOKEN[koken].tilsim), null, null]
	etkin = Esya.tilsim(KOKEN[koken].etkin) if KOKEN[koken].has("etkin") else null
	kalinti = {}
	devam = {}
	sira = SIRA.duplicate()
	dongu = 0
	olum = 0
	en_derin = 0
	yenilen = []
	tanidik = []
	oldurulen = {}
	okunan = []
	sure = 0
	lanet_sec = []
	kat_laneti = ""
	kurtarilan = []
	izler = []
	sahneler = []
	gecit_en = {}
	sonsuz_en = 0
	iniste = false
	gecit = false
	sonsuz = false
	ek = -1
	lanetler = []
	ilkeler = []
	yuklu = true
	hesapla()
	can = can_max()
	testi = testi_max()

func kaydet() -> void:
	if not yuklu or duello: return
	var r := ruh
	var k := kalinti
	if sonsuz: r = _sonsuz_kalan()
	elif iniste and not gecit and ruh > 0:       # iniş ortasında çıkmak ölmek sayılır
		k = {kat = kat, ruh = ruh}
		r = 0
	var d := {surum = 5, isim = isim, koken = koken, gorunus = gorunus, ruh = r, kul = kul, beden = beden, agac = agac, canta = canta, sandik = sandik, silahlar = silahlar, el = el,
		pasif = pasif, etkin = etkin, kalinti = k, devam = devam, sira = sira, okunan = okunan, dongu = dongu, olum = olum, en_derin = en_derin, yenilen = yenilen, sahneler = sahneler, tanidik = tanidik, oldurulen = oldurulen, sure = sure, lanet_sec = lanet_sec, gecit_en = gecit_en, sonsuz_en = sonsuz_en, kurtarilan = kurtarilan, izler = izler}
	# önce geçici dosya: yazarken kapanırsa eski kayıt sağ kalır
	var f := FileAccess.open(yol(yuva) + ".yeni", FileAccess.WRITE)
	if not f: return
	f.store_string(JSON.stringify(d))
	f.close()
	DirAccess.rename_absolute(yol(yuva) + ".yeni", yol(yuva))
	Basarim.tara()

func yukle(y: int) -> bool:
	var d := ozet(y)
	if d.is_empty(): return false
	if int(d.get("surum", 1)) < 2:                  # ilk sürüm: eski seviye ve silahların bedeli ruh olarak iade
		var iade := int(d.get("ruh", 0))
		var n := 0
		for s in d.get("seviye", {}).values():
			for _i in int(s):
				iade += int(60 * pow(1.18, n))
				n += 1
		for s in d.get("acik", []): iade += {mizrak = 250, gurz = 350}.get(s, 0)
		yeni_oyun(y, Dil.c("Nameless"), "tas", Gorunus.varsayilan(), iade)
	else:
		yeni_oyun(y, str(d.get("isim", Dil.c("Nameless"))), d.koken if KOKEN.has(d.get("koken", "")) else "tas", Gorunus.duzelt(d.get("gorunus", {})), int(d.get("ruh", 0)))
		kul = int(d.get("kul", 0))
		for k: String in d.get("agac", {}): agac[k] = int(d.agac[k])
		var bd: Dictionary = d.get("beden", {})
		for b: String in BEDEN: beden[b] = clampi(int(bd.get(b, 0)), 0, BEDEN[b][1])
		canta = d.get("canta", []).map(Esya.duzelt).filter(func(e): return not e.is_empty())
		sandik = d.get("sandik", []).map(Esya.duzelt).filter(func(e): return not e.is_empty())
		silahlar = _yuvalar(d.get("silahlar", []), 2)
		pasif = _yuvalar(d.get("pasif", []), 3)
		etkin = _yuvalar([d.get("etkin")], 1)[0]
		el = clampi(int(d.get("el", 0)), 0, 1)
		if silahlar[0] == null and silahlar[1] == null: silahlar[0] = Esya.silah("kilic")
		yenilen = d.get("yenilen", [])
		sahneler = d.get("sahneler", [])
		sure = float(d.get("sure", 0))
		sonsuz_en = int(d.get("sonsuz_en", 0))
		lanet_sec = _lanet_kirp(d.get("lanet_sec", []))
		var kr: Array = d.get("kurtarilan", [])
		kurtarilan = Karsilasma.TUTSAK.keys().filter(func(x): return x in kr)
		var iz: Array = d.get("izler", []).map(func(x): return int(x))
		izler = range(Karsilasma.IZ.size()).filter(func(x): return x in iz)
		var ge: Dictionary = d.get("gecit_en", {})
		if ge.has("boss") and ge.has("sure"): gecit_en = {boss = clampi(int(ge.boss), 1, KATLAR.size()), sure = float(ge.sure)}
	var k: Dictionary = d.get("kalinti", {})
	kalinti = {kat = int(k.kat), ruh = int(k.ruh)} if k.has("kat") and k.has("ruh") else {}
	var dv: Dictionary = d.get("devam", {})
	devam = {kat = clampi(int(dv.kat), 0, KAT_SAYISI - 1), ilkeler = _ilke_kirp(dv.get("ilkeler", [])), dirildi = bool(dv.get("dirildi", false)), lanetler = _lanet_kirp(dv.get("lanetler", []))} if dv.has("kat") else {}
	dongu = int(d.get("dongu", 0))
	var sr: Array = d.get("sira", []).map(func(x): return int(x))
	var srt := sr.duplicate()
	srt.sort()
	if srt == range(KATLAR.size()): sira = sr
	elif srt == range(8):                           # sekiz bölgeli sürüm: vadi sondan bir önceye girer
		sr.insert(7, 8)
		sira = sr
	if int(d.get("surum", 1)) < 3:                  # 3 katlı sürüm: Baal ve Lucifer'ın yeni yeri; kalan ruhlar ilk katta bekler
		if not devam.is_empty(): devam.kat = {1: 6, 2: 7}.get(int(dv.kat), 1)
		if not kalinti.is_empty(): kalinti.kat = 0
	olum = int(d.get("olum", 0))
	en_derin = clampi(int(d.get("en_derin", 0)), 0, KAT_SAYISI - 1)
	tanidik = d.get("tanidik", [])
	oldurulen = d.get("oldurulen", {})
	okunan = d.get("okunan", []).map(func(x): return int(x))
	if int(d.get("surum", 1)) < 4:                  # 8 katlı sürüm: her kat bir bölgenin ilk katı oldu
		if int(d.get("surum", 1)) < 3: en_derin = 0
		en_derin = clampi(en_derin, 0, 7) * 2
		if not devam.is_empty(): devam.kat *= 2
		if not kalinti.is_empty(): kalinti.kat *= 2
		kata_ulas(devam.get("kat", 0))
		kata_ulas(kalinti.get("kat", 0))
		okunan = range(en_derin)
	if int(d.get("surum", 1)) < 5:                  # 16 katlı sürüm: son bölge iki kat aşağı kaydı
		if en_derin >= 14: en_derin += 2
		if not devam.is_empty() and devam.kat >= 14: devam.kat += 2
		if not kalinti.is_empty() and kalinti.kat >= 14: kalinti.kat += 2
	hesapla()
	can = can_max()
	testi = testi_max()
	return true

func _yuvalar(d: Array, n: int) -> Array:
	var s: Array = []
	for i in n:
		var e: Dictionary = Esya.duzelt(d[i]) if i < d.size() else {}
		s.append(null if e.is_empty() else e)
	return s

func sil(y: int) -> void: DirAccess.remove_absolute(ProjectSettings.globalize_path(yol(y)))

# --- ayarlar ---
func _ayar_yukle() -> void:
	if arg.is_empty() and FileAccess.file_exists("user://ayar.json"):
		var d = JSON.parse_string(FileAccess.get_file_as_string("user://ayar.json"))
		if d is Dictionary:
			for k: String in ayar:
				if d.has(k): ayar[k] = d[k]
			if Kit.mobil and not ayar.isik_secildi: ayar.isik = true          # 1.6.0'da telefonda kapalı başlıyordu
	if arg.has("dil"): ayar.dil = arg.dil
	elif ayar.dil not in ["en", "tr"]: ayar.dil = "tr" if arg.is_empty() and OS.get_locale_language() == "tr" else "en"          # ilk açılış: sistem dili
	ayar_uygula()

func ayar_uygula() -> void:
	Dil.turkce = ayar.dil == "tr"
	if is_inside_tree():
		get_tree().call_group("isik", "uygula")
		get_tree().call_group("isik_ayari", "isik_uygula")
	if AudioServer.bus_count < 3:
		for ad in ["Muzik", "Efekt"]:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, ad)
	for p in [["Muzik", ayar.muzik], ["Efekt", ayar.efekt]]:
		var i := AudioServer.get_bus_index(p[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, p[1])))
		AudioServer.set_bus_mute(i, p[1] <= 0.001)
	if arg.is_empty() and not Kit.mobil and not OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if ayar.tamekran else DisplayServer.WINDOW_MODE_WINDOWED)

func ayar_kaydet() -> void:
	ayar_uygula()
	if not arg.is_empty(): return
	var f := FileAccess.open("user://ayar.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(ayar))

func _process(d: float) -> void:
	if yuklu and not get_tree().paused:
		sure += d
		if gecit and iniste and not gecit_dur: gecit_sure += d

func _exit_tree() -> void:
	if not arg.is_empty():
		for y in [1, 2, 3]:
			if dolu(y): sil(y)
		if FileAccess.file_exists(Basarim.yol()): DirAccess.remove_absolute(ProjectSettings.globalize_path(Basarim.yol()))

func _notification(ne: int) -> void:
	if ne == NOTIFICATION_WM_CLOSE_REQUEST: kaydet()

func web_tam_ekran() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("if (document.fullscreenElement) { document.exitFullscreen(); } else { document.documentElement.requestFullscreen?.(); }")
