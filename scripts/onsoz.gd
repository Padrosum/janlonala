class_name Onsoz
extends Ekran
## Yeni karakterin önsözü. Yeni Yaratılış mitine dayanır; oyuncunun ölümü ve eşik oyunun kendi çerçevesidir.

const SAYFA := [
	"İlklerde Janlon vardı.\nJanlon varlıktı.\n\nHer varlığın bir karşıtı olur.\nOnunkinin adı Janlonala'ydı: yokluk.",
	"Göklerde kan yağdı.\nLucifer sürüldü, gölgeye atıldı\nve yokluğun içinde kendine bir yurt kurdu.",
	"Gözcüler indi, sevdi ve düştü.\nOğulları cesetlerden kuleler dikti.\nSonra Baal geldi, bereket sattı.\nKarşılığında çocukları istedi.",
	"Sen de öldün.\n\nKalbini Janlonala'ya bağlamamıştın,\nama düşerken kimse sormadı.",
	"Karanlıkta ayak sesleri.\nBastığı yerde çiçek açan biri eğildi:\n\n\"Korkma!\"",
]
var i := 0
var _y: Label

func kur_ekran() -> void:
	karart = 1.0
	get_child(0).color = Color("07050a")
	kapanir = false
	_y = Kit.etiket("", 46, Kit.KEMIK, true)
	_y.set_anchors_preset(Control.PRESET_FULL_RECT)
	_y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_y)
	koy(Kit.dugme("Geç", geri, 140, true, 26), Vector2(1260, 730))
	var d: Button = koy(Kit.dugme("Devam", ileri, 200), Vector2(620, 690))
	Kit.odakla(d)
	goster()

func goster() -> void:
	_y.text = SAYFA[i]
	_y.modulate.a = 0
	create_tween().tween_property(_y, "modulate:a", 1.0, 0.8)

func ileri() -> void:
	i += 1
	if i >= SAYFA.size(): geri()
	else: goster()

func geri() -> void:
	arayuz.kapat()
	arayuz.duyuru("EŞİK", Kit.ALTIN, 2.4, "Kapı aşağıya açılıyor. Yukarı bir yol yok.")
