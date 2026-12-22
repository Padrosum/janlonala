class_name Gorunus
extends RefCounted
## Karakter kişileştirme: baş çeşidi + beş renk. Sprite'taki anahtar renkler seçilenlerle değiştirilir.

const BASLAR := ["Kukuleta", "Uzun saç", "Kısa saç", "Miğfer", "Boynuzlu maske"]
const PARCALAR := [["bas", "Baş"], ["pelerin", "Pelerin"], ["atki", "Atkı"], ["ten", "Ten"], ["sac", "Saç"], ["goz", "Göz"]]
const ANAHTAR := {
	pelerin = ["3d1220", "6e1b2a", "a32c33", "d1503f"], atki = ["151a45", "22307a", "3452b4", "6a8fe0"],
	ten = ["6b3f2e", "96603f", "c48a5c", "e6b98a"], sac = ["1c1410", "33241b", "4d3828", "6b5038"], goz = ["f3cf73"],
}
const KUMAS := [
	["Kan", "3d1220", "6e1b2a", "a32c33", "d1503f"], ["Gökyüzü", "151a45", "22307a", "3452b4", "6a8fe0"],
	["Kül", "232129", "3c3a45", "5f5c69", "8d8996"], ["Bahçe", "16281c", "28482c", "42713c", "77a354"],
	["Kemik", "5a4a48", "8f7d6c", "c9b795", "f0e4c3"], ["Alaca", "221430", "432457", "6f3d86", "a368b4"],
	["Güneş", "4f2c12", "8a4f1a", "cd8a2c", "f5c95c"], ["Gece", "0f0c16", "1c1826", "2d2839", "494257"],
]
const RENK := {
	pelerin = KUMAS, atki = KUMAS,
	ten = [["Bakır", "6b3f2e", "96603f", "c48a5c", "e6b98a"], ["Açık", "8a5a4a", "bd8a70", "e2b698", "f8dcc4"], ["Kumral", "5a3424", "805036", "ab7650", "cf9d74"],
		["Koyu", "2e1a16", "4a2c22", "6b4433", "8f6249"], ["Toprak", "42261c", "633c2a", "8a5a3e", "b07e5a"], ["Solgun", "4c4654", "787080", "a8a0ae", "d6d0da"]],
	sac = [["Kestane", "1c1410", "33241b", "4d3828", "6b5038"], ["Kömür", "0c0a10", "18141e", "292430", "413a4a"], ["Kızıl", "4a160c", "7a2a14", "ab4622", "d87440"],
		["Buğday", "6a4a1c", "9c7430", "cfa650", "f0d488"], ["Kır", "55525e", "85828f", "b5b2bc", "e4e2e8"], ["Kan", "3a0a14", "6a1220", "9c1f2c", "cc3a40"]],
	goz = [["Altın", "f3cf73"], ["Buz", "9fe6ff"], ["Köz", "ff6a30"], ["Zümrüt", "7dfc8a"], ["Kan", "ff3048"], ["Ak", "ffffff"]],
}
static var _bellek := {}

static func varsayilan() -> Dictionary:
	return {bas = 0, pelerin = 0, atki = 1, ten = 0, sac = 0, goz = 0}

static func secenek_sayisi(parca: String) -> int:
	return BASLAR.size() if parca == "bas" else RENK[parca].size()

static func ad(parca: String, i: int) -> String:
	return BASLAR[i] if parca == "bas" else RENK[parca][i][0]

static func rastgele() -> Dictionary:
	var g := {}
	for p in PARCALAR: g[p[0]] = randi() % secenek_sayisi(p[0])
	return g

static func duzelt(g: Dictionary) -> Dictionary:
	var c := varsayilan()
	for p: String in c: c[p] = clampi(int(g.get(p, c[p])), 0, secenek_sayisi(p) - 1)
	return c

static func doku(g: Dictionary) -> Texture2D:
	var k := str(g)
	if _bellek.has(k): return _bellek[k]
	var asil: Texture2D = load("res://assets/sprites/oyuncu_%d.png" % g.bas)
	var im := asil.get_image()
	if im == null: return asil
	if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	var harita := {}
	for p: String in ANAHTAR:
		for i in ANAHTAR[p].size(): harita[Color(ANAHTAR[p][i]).to_rgba32()] = Color(RENK[p][g[p]][i + 1])
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y).to_rgba32()
			if harita.has(c): im.set_pixel(x, y, harita[c])
	_bellek[k] = ImageTexture.create_from_image(im)
	return _bellek[k]
