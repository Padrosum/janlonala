class_name Kitap
extends Ekran
## Yeni Yaratılış metni (lore/yeni-yaratilis.md, aynen; bölümler indikçe açılır) ve devrilen bossların kayıtları.

const VARLIK := {
	fisilti = ["Fısıltı", "Lucifer'ın en yakını olan melek. Havva'ya bahçenin kime ait olduğunu sordu, sonra da yasağın sebebini. Gerisini merak halletti.\n\nOyunda: kendi kılığını unutmuş. Yılan gövdesinde taşıdığı yüz ödünç."],
	kayin = ["Kayin", "Michael göklere döndükten bir süre sonra iki kardeş arasında kan döküldü. Dökülen kan çığlıklar atarak Janlon'a karıştı.\n\nOyunda: taşı hâlâ elinde. Bırakırsa çığlığın kesileceğini sanıyor, ama bırakmıyor."],
	canavar = ["Ormanın Canavarı", "Döneminin en yetenekli okçusuna avlanırken saldırdı. Semyaza kadını kurtardı, kadın onu gördü ve her şey o ormanda başladı.\n\nOyunda: kaçırdığı tek avın kokusunu arıyor."],
	kule = ["Ceset Kulesi", "Michael savaştan önce yeryüzünde gezerken nephilimlerin insan cesetlerinden diktiği devasa kuleleri gördü.\n\nOyunda: kulelerden biri ayağa kalkmış. İçindeki her ağız aynı anda bağırıyor."],
	azazel = ["Azazel", "Gözcülerden biri. Çocuklara ve insanlara büyüyü öğretti. Büyü yaratılışa karşıydı, onu bozar, değiştirirdi.\n\nOyunda: diğer gözcülerle yok edildi. Yokluk ona yeni bir ders salonu verdi."],
	nephilim = ["İlk Nephilim", "Semyaza ile bir okçunun oğlu. İlk işi annesini öldürmek oldu. Annesinin ahı hem onun hem bütün türünün üstünde kaldı.\n\nOyunda: Kan Kulelerinin sahibi. Tufan onu götürdü, yokluk geri verdi."],
	baal = ["Baal", "Bereket karşılığında çocukları istedi, çünkü çocuklar varlığın en temiz temsiliydi. Heykeli önce yağmurla parçalandı, sonra bir oğulun ateşiyle yandı.\n\nOyunda: ocağı hâlâ yanıyor. Bir gece ona taş yedirildiğini unutmadı."],
	lucifer = ["Lucifer", "İnsanlara \"topraktan olup da yıldızlara ulaşmayı amaçlayan hayvanlar\" dedi. Savaştan sonra göklerden sürüldü, gölgeye atıldı ve Janlonala'yı kurdu.\n\nOyunda: yokluğun dibinde, kırık halesiyle bekliyor."],
}
var _geri: Callable
var _govde: VBoxContainer
var _kay: ScrollContainer

func kur(geri_: Callable) -> Kitap:
	_geri = geri_
	return self

func geri() -> void: _geri.call()

func kur_ekran() -> void:
	karart = 0.95
	get_child(0).color.a = 0.95
	baslik("KİTAP", "Yeni Yaratılış")
	var liste := Kit.kutu(true, 6)
	var okunan: Array = Oyun.okunan
	if not Oyun.yuklu:
		okunan = []
		for y in [1, 2, 3]:
			var o := Oyun.ozet(y)
			okunan += o.get("okunan", []).map(func(x): return int(x)) if int(o.get("surum", 1)) >= 4 else range(int(o.get("en_derin", 0)) * 2)
	var ilk: Button = null
	for b in bolumler():
		if b[1] == "": liste.add_child(Kit.etiket(b[0], 22, Kit.ALTIN, false, 370))
		else:
			var acik := Lore.bolum_acik(b[1], okunan)
			var d := Kit.dugme(b[0] if acik else "???", func(): ac(b[0], b[1]), 380, acik, 23)
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			liste.add_child(d)
			if not ilk and acik: ilk = d
	liste.add_child(Kit.etiket("DEVRİLENLER", 22, Kit.ALTIN))
	var yenilen: Array = Oyun.yenilen
	if not Oyun.yuklu:                                      # ana menüden: bütün kayıtlardaki zaferler
		yenilen = []
		for y in [1, 2, 3]: yenilen += Oyun.ozet(y).get("yenilen", [])
	for v: String in VARLIK:
		var acik: bool = v in yenilen
		liste.add_child(Kit.dugme(VARLIK[v][0] if acik else "???", func(): ac(VARLIK[v][0], VARLIK[v][1]), 380, acik, 23))
	var sk := ScrollContainer.new()
	sk.custom_minimum_size = Vector2(410, 560)
	sk.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sk.follow_focus = true
	sk.add_child(liste)
	koy(Kit.cerceve(sk), Vector2(50, 135))
	_govde = Kit.kutu(true, 16)
	_kay = ScrollContainer.new()
	_kay.custom_minimum_size = Vector2(860, 560)
	_kay.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_kay.add_child(_govde)
	koy(Kit.cerceve(_kay), Vector2(510, 135))
	koy(Kit.dugme("Geri", geri, 200, true, 28), Vector2(50, 746))
	if not ilk: ac("Kapalı sayfalar", "Kitap, aşağı indikçe açılır. Her katta mitin bir parçası var.")
	if ilk:
		ilk.pressed.emit()
		Kit.odakla(ilk)

## Markdown başlıklarından [başlık, metin] listesi; metin boşsa çağ adı.
static func bolumler() -> Array:
	var b: Array = []
	for s in FileAccess.get_file_as_string("res://lore/yeni-yaratilis.md").split("\n"):
		if s.begins_with("### "): b.append([s.substr(4).strip_edges(), ""])
		elif s.begins_with("## "): b.append([s.substr(3).strip_edges(), ""])
		elif s.strip_edges() != "" and not b.is_empty(): b[-1][1] += ("\n\n" if b[-1][1] != "" else "") + s.strip_edges()
	return b

func ac(ad: String, metin: String) -> void:
	Kit.bosalt(_govde)
	_govde.add_child(Kit.etiket(ad, 42, Kit.ALTIN, false, 830))
	_govde.add_child(Kit.etiket(metin, 29, Kit.KEMIK, false, 830))
	_kay.scroll_vertical = 0

func _process(d: float) -> void:                              # W/S ya da çubukla metni kaydır
	if _kay: _kay.scroll_vertical += int(Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y) * 700 * d) if absf(Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)) > 0.3 else 0
