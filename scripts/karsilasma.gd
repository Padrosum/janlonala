class_name Karsilasma
extends RefCounted
## Zindandaki rastlantılar: lanetli sandık, tutsaklar ve okunan izler. Yerlerini Zindan seçer, sahnesini Nesne kurar.

## Kuyudaki sesin peşinden inenler. Bölgesinin bosssuz katında, kurtarılana dek bekler; sonra eşiğe yerleşir.
const TUTSAK := {
	haritaci = {bolge = 0, ad = "The Mapmaker", st = {}, esik = Vector2i(7, 14),
		kurtul = "I followed my brother's voice. He has been dead nine years.\nI drew every wall down here so that I would not have to look at it.",
		soz = "The walls move, but whoever seals a room always leaves a trace. Read it, and I will know where to draw.",
		katki = "Once you read the trace on a floor, its sealed chamber appears on your map."},
	otaci = {bolge = 2, ad = "The Herbalist", st = {testi_g = 0.15}, esik = Vector2i(11, 15),
		kurtul = "They kept me alive because I could close wounds.\nI closed them. I am not proud of whose.",
		soz = "Drink slowly. No, you will not drink slowly. I put something in it for that.",
		katki = "Your flask heals 15% more."},
	demirci = {bolge = 3, ad = "The Smith's Daughter", st = {hasar = 0.04}, esik = Vector2i(14, 15),
		kurtul = "They wanted bars for the cages. I made them badly, on purpose.\nThis one I made well. I was tired that day.",
		soz = "The one in chains forges better than I do. He does not sharpen, though. He thinks it is beneath him.",
		katki = "You deal 4% more damage."},
	ozan = {bolge = 5, ad = "The Singer", st = {ruh = 0.1}, esik = Vector2i(18, 13),
		kurtul = "The teacher asked for my name and I sang him a false one.\nHe has been calling it for a month.",
		soz = "I am making a song about you. It has a great many verses about falling down.",
		katki = "You gain 10% more souls."},
}
## Kat başına bir yazı: Oyun.parca_no() sırasıyla. Aşağıya oyuncudan önce inenler bıraktı.
const IZ := [
	"My mother's voice said the fruit was sweet.\nMy mother never saw this garden.", "It asks before it bites. Do not answer.",
	"I sowed here for a week.\nWhat came up had fingers.", "He will not put the stone down. I asked him twice.",
	"The tracks go in a circle. They are mine.", "I waited for it to eat its fill. It has no fill.",
	"Here they count us by weight, not by name.", "At night he calls for his mother.\nNo one dares to tell him.",
	"I drank. It was warm. I will not drink again.", "The tower stood up and walked away.\nWe are what it dropped.",
	"The first lesson is to forget your name.\nI wrote mine here. I cannot read it any more.", "The teacher praised me today.\nI must be gone before tomorrow.",
	"The drums are loud so that we will not hear.\nI heard.", "He asked one child for a year of rain.\nWe had rain for many years.",
	"Something down there is learning to stand.", "If you can read this, you still breathe.\nThat is what he is waiting for.",
	"I threw one too. A small one.\nI tell myself it missed.", "He asks everyone who comes down whether they have seen his son.\nSay no.",
]
const YON := ["east", "southeast", "south", "southwest", "west", "northwest", "north", "northeast"]

## Bu katta bekleyen tutsak; yoksa boş.
static func bekleyen() -> String:
	if Oyun.gecit or Oyun.kat % 2 == 1: return ""
	for k: String in TUTSAK: if TUTSAK[k].bolge == Oyun.bolge() and k not in Oyun.kurtarilan: return k
	return ""

## İzden gizli odaya yön; gizli oda yoksa ya da açıldıysa boş.
static func yon(z: Zindan) -> String:
	if z.gizli.is_empty() or z.gizli.acik: return ""
	var f := Vector2(z.gizli.kapi - z.iz)
	return YON[posmod(roundi(f.angle() / (PI / 4)), 8)]

## Sandığın laneti tohumdan gelir: kapatıp yeniden bakınca değişmez.
static func lanet(d: Dunya) -> String:
	var l: Array = Oyun.LANETLER.keys().filter(func(k): return k not in Oyun.lanetler and (k != "evre" or (d.z.bosslu and not d.boss_basladi)))
	return l[Oyun.tohum % l.size()]

static func odul() -> Dictionary:
	var e := {}
	while e.is_empty() or (e.nadir if e.t == "silah" else e.rutbe) < 2: e = Esya.rastgele(Oyun.derinlik(), Oyun.stat("bulma") + 1.0, true)
	return e
