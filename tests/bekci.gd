extends "res://tests/akis.gd"
## Bir düşman türünün ikinci hareketi (scripts/bekci_<tur>.gd) sözleşmeye uyuyor mu.
## godot --headless --fixed-fps 60 -- --bekci=<tur>|hepsi

const TURLER := ["kok", "tasci", "agci", "emici", "yigin", "yansi", "davulcu", "kanat"]
var w: Dunya
var orta: Vector2

func _temizle() -> void:
	for d in get_tree().get_nodes_in_group("dusman"): d.free()
	for m in w.ust.get_children(): if m is Mermi: m.free()
	for m in w.alt.get_children(): if m is Tehlike: m.free()
	w.oyuncu.position = orta
	Oyun.can = Oyun.can_max()

func _koy(tur: String, uzak := 60.0) -> Dusman:
	_temizle()
	var d := w.dusman_ekle(tur, orta + Vector2(uzak, 0), false)
	d.uyandir()
	d._bekle = 0.0
	d.can_en = 9999.0
	d.can = 9999.0
	if tur in ["davulcu", "emici"]:                       # yardımcıların yanında bir yoldaş olsun
		var y := w.dusman_ekle("asker", orta + Vector2(uzak, 40), false)
		y.uyandir()
		y.can_en = 9999.0
		y.can = 5000.0
	return d

func _foto(ad: String, i: int) -> void:
	if not Oyun.arg.has("foto2") or i % 24: return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s-%03d.png" % [Oyun.arg.foto2, ad, i])

## Hamle başlayana kadar bekler.
func bekle_hamle(d: Dusman, sinir := 20.0) -> bool:
	d.hamle.kalan = 0.0
	for i in int(sinir * 60):
		await get_tree().physics_frame
		Oyun.can = Oyun.can_max()
		if d.durum == Dusman.D.HAMLE: return true
	return false

func _dene(tur: String) -> void:
	if not ResourceLoader.exists("res://scripts/bekci_%s.gd" % tur):
		bak("%s: bekci dosyası yok" % tur, false)
		return
	var d := _koy(tur)
	bak("%s: kendi kendine başlatıyor" % tur, await bekle_hamle(d))
	var kare := 0
	while d.durum == Dusman.D.HAMLE and kare < 60 * 10:
		await get_tree().physics_frame
		await _foto(tur, kare)
		kare += 1
		Oyun.can = Oyun.can_max()
		if w.duvar_mi(d.position): bak("%s: duvara girdi" % tur, false)
	bak("%s: %.1f sn'de bitti" % [tur, kare / 60.0], d.durum != Dusman.D.HAMLE and kare > 15 and not d.hamle.surer)
	for i in 60 * 10:
		if d.hamle.temiz(): break
		await get_tree().physics_frame
		Oyun.can = Oyun.can_max()
	bak("%s: kalıntı kalmadı" % tur, d.hamle.temiz())
	for an: float in [0.2, 0.7, 1.4]:
		d = _koy(tur)
		if not await bekle_hamle(d): continue
		await sn(an)
		d._gec(Dusman.D.SERSEM)
		await sn(0.1)
		if not d.hamle.temiz() or d.hamle.surer or (not d.govde.visible) or d.govde.modulate.a < 0.3: bak("%s: %.1f sn'de sersemleyince kalıntı ya da görünmez gövde" % [tur, an], false)
	d = _koy(tur)
	if await bekle_hamle(d):
		var h := d.hamle
		await sn(0.5)
		d.vurul(999999, Vector2.ZERO, 0)
		bak("%s: hamle ortasında ölünce temiz" % tur, d.oldu and h.temiz())
	var y := "res://tests/bekci_%s.gd" % tur
	_temizle()
	if ResourceLoader.exists(y): await load(y).new().dene(self, w)
	else: bak("%s: tests/bekci_%s.gd yok" % [tur, tur], false)

func _kos() -> void:
	Oyun.yeni_oyun(1, "Bekci", "tas", Gorunus.varsayilan())
	if Oyun.arg.has("foto2"): get_window().size = Vector2i(1440, 810)
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.tohum = 7
	Oyun.inise_basla()
	Oyun.tohum = 7
	ana._kur(false)
	ana.arayuz.kapat()
	w = ana.dunya
	await sn(0.2)
	orta = w._p(w.z.odalar[0].orta)                       # giriş odası: düşmansız ve geniş
	for t in TURLER if Oyun.arg.bekci == "hepsi" else [Oyun.arg.bekci]: await _dene(t)
	print("BEKÇİ: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
