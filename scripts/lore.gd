class_name Lore
extends Ekran
## Bir kata ilk inişte mitin o yere düşen parçası okunur. Alıntılar lore/yeni-yaratilis.md içinden aynendir (test denetler).
## Sıra: bölge * 2 + kat (Oyun.parca_no).

const PARCA := [
	"Başlangıç olarak anılan ilklerde Janlon vardı, Janlon; vardı, varlıktı. Bu ilk karşıtlıkları doğurdu, Janlon ve Janlonala vardı.",
	"Havva bir gün bahçede oturup kocasını izlerken arkasında fısıltılı bir ses duydu, şeytan ona \"bu bahçe kimin, kime ait\" diye sordu",
	"Adem Michael'i fark etti ve Havva'yı arkasına alarak onu Michael'in öfkesinden korumak istedi. Michael \"Korkma!\" dedi.",
	"Michael göklere geri döndükten bir süre sonra iki kardeş arasında kan döküldü. Kardeşinin kanı çığlıklar atarak Janlon'a karıştı.",
	"Michael, insanın ilk günahından sonra onları koruyacak melekler göndermiştir. Bunları koruyucu ya da gözcü melekler olarak bilinirdi. Liderleri Semyaza'dır.",
	"Semyaza'nın koruduğu kadın, döneminin en güzel ve en yetenekli okçusuymuş, kadın bir gün ormanda avlanırken bir canavarın saldırısına uğramak üzereyken Semyaza onu kurtarmış",
	"Semyaza kendisi gibi olan diğer gözlemciler ile birlikte antlaşırlar ve onların arasında yaşamaya çocuklar sahibi olmaya başlarlar.",
	"İlk nephilim Semyaza'nın oğlu kendi annesini öldürür, bu Habil ve Kayin'den sonraki ilk aile içi ölümdü. Annesinin ahı onun ve tüm türünün üstünde olur, onlara canavar der.",
	"Savaş öncesinde dünyada gezinen Michael, nephilimlerin döktüğü kanı ve insan cesetlerinden yapılan devasa kuleleri gördü.",
	"Derken kan deresi yakınında oğlunun cesedine sarılıp ağlayan bir kadın ile karşılaştı. Kadın ağlamaklı halde Michael'i görünce ondan yardım istedi, oğluna karşılık kendi canım diye bağırdı.",
	"Bunlardan Azazel bu çocuklara ve insanlara büyüyü öğretir. Büyü yaratılışa ve Janlon'a karşıydı, onu bozar değiştirirdi.",
	"Savaş vakti gelmiş, Semyaza zincirlenmiş ve gözleri önünde nephilimler öldürülmüş ardından diğer düşmüş gözlemciler yok edilmişti. Ancak dünyada hala kötülük vardı. Bu yüzden Janlon'dan tufan çıktı.",
	"Baal bu dönemde insanlara musallat olmuştu. Bereket karşılığında onlardan çocuklarını istiyordu, çünkü çocuklar ve yeni doğanlar Janlon'un yani varlığın en temiz temsiliydiler.",
	"Kadın kocası oğlunu kurban vermeden önce onu sakladı ve çocuk yerine ona taştan bir bebek verdi. Baba kendi öz oğlu sandığı taşı Baal'a kurban vererek bereket diledi.",
	"Onlarda ne bulduğunu anlamıyorum, topraktan olup da yıldızlara ulaşmayı amaçlayan hayvanlar onlar!",
	"Savaş sonrası Lucifer göklerden sürüldü, gölgeye atıldı. Orada janlonala yani cehennem olarak bilinen yeri kurdu.",
]

static func bolum_acik(metin: String, okunan: Array) -> bool: return okunan.any(func(i): return i < PARCA.size() and PARCA[i] in metin)

static func bolum_adi(i: int) -> String:
	for b in Kitap.bolumler():
		if PARCA[i] in b[1]: return b[0]
	return ""

func kur_ekran() -> void:
	get_child(0).color = Color(0.027, 0.02, 0.04, 0.96)
	var i := Oyun.parca_no()
	Oyun.okunan.append(i)
	Oyun.kaydet()
	Ses.cal("me", -6)
	koy(Kit.etiket("%d. KAT   ·   %s" % [Oyun.kat + 1, Oyun.kat_bilgi().ad], 30, Kit.BRONZ, true, 1440), Vector2(0, 150))
	var y: Label = koy(Kit.etiket(PARCA[i] + ("" if PARCA[i][-1] in [".", "!"] else "..."), 42, Kit.KEMIK, true, 960), Vector2(240, 225))
	y.custom_minimum_size.y = 330
	y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	y.visible_ratio = 0
	create_tween().tween_property(y, "visible_ratio", 1.0, 2.2)
	koy(Kit.etiket("Yeni Yaratılış, \"%s\"   ·   Bölümün tamamı Kitap'a eklendi" % bolum_adi(i), 24, Kit.SOLUK, true, 1440), Vector2(0, 590))
	Kit.odakla(koy(Kit.dugme("Yürü", geri, 220), Vector2(610, 660)))
