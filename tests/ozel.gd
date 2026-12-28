extends "res://tests/akis.gd"
## Bir bossun özgün hareketleri (scripts/ozel_<tur>.gd) sözleşmeye uyuyor mu.
## godot --headless --fixed-fps 60 -- --ozel=<tur>|hepsi    Görüntü: pencereli çalıştır, -- --ozel=<tur> --foto2=/klasör

var w: Dunya
var b: Boss
var _kare := 0

func _kur_boss(tur: String) -> void:
	Oyun.dongu = 0
	Oyun.ek = -1
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	var ek := Oyun.EK.find_custom(func(e): return e.boss == tur)
	if ek >= 0: Oyun.eke_basla(ek)
	else:
		Oyun.en_derin = Oyun.KAT_SAYISI - 1
		Oyun.inise_basla(false, Oyun.SIRA.find(Oyun.KATLAR.find_custom(func(k): return k.boss == tur)) * 2 + 1)
	ana._kur(false)
	ana.arayuz.kapat()
	w = ana.dunya
	b = w.boss
	await sn(0.2)
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 60)
	await sn(1.7)
	b.plan = [[99999.0, func(): pass]]

func _sifirla(evre: int) -> void:
	b.ozel.iptal()
	for m in w.ust.get_children(): if m is Mermi: m.free()
	for m in w.alt.get_children(): if m is Tehlike: m.free()
	for d in get_tree().get_nodes_in_group("dusman"): if d is Dusman: d.free()
	b.evre = evre
	b.sersem = 0
	b.denge = 0
	b.atilma_h = 0
	b.korun = 0
	b.can = b.can_en * (0.9 if evre == 1 else 0.49)
	b.global_position = w.boss_alani.get_center() + Vector2(0, -30)
	b.poz = 0
	b.pt = 0
	b.plan = []
	b.velocity = Vector2.ZERO
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 50)
	w.oyuncu.bot = Callable()
	w.oyuncu.yenilmez = 0.0
	Oyun.can = Oyun.can_max()

func _basla(ad: String) -> void:
	b.son_saldiri = ad
	b.bekle = 99.0
	b.pt = 0
	b.plan = []
	b.ozel.sec(ad)

func _foto(ad: String, i: int) -> void:
	if not Oyun.arg.has("foto2"): return
	_kare += 1
	if _kare % 24: return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s-%s-%03d.png" % [Oyun.arg.foto2, b.tur, ad, i])

func _dene(tur: String) -> void:
	if not FileAccess.file_exists("res://scripts/ozel_%s.gd" % tur) and not ResourceLoader.exists("res://scripts/ozel_%s.gd" % tur):
		bak("%s: ozel dosyası yok" % tur, false)
		return
	await _kur_boss(tur)
	var o := b.ozel
	bak("%s: hamle tanımlı" % tur, not o.hamle.is_empty())
	for ad: String in o.hamle:
		for evre in range(2 if Oyun.arg.has("foto2") else int(o.hamle[ad].get("evre", 2)), 3):
			for kosu in range(1 if Oyun.arg.has("foto2") else 0, 2):                                    # 0: oyuncu durur, 1: çevrede koşar
				_sifirla(evre)
				if kosu: w.oyuncu.bot = func(p): return {yon = (p.position - w.boss_alani.get_center()).orthogonal().normalized(), nisan = Vector2.ZERO, eylem = ""}
				_basla(ad)
				var kare := 0
				var disari := false
				var iz := 0
				var yara := 0.0
				while kare < 60 * 16 and not b.plan.is_empty():
					await get_tree().physics_frame
					kare += 1
					yara += Oyun.can_max() - Oyun.can
					Oyun.can = Oyun.can_max()
					disari = disari or not w.boss_alani.grow(12).has_point(b.global_position) or w.duvar_mi(b.global_position)
					iz = maxi(iz, w.ust.get_children().filter(func(m): return m is Mermi).size() + w.alt.get_children().filter(func(m): return m is Tehlike).size() + get_tree().get_nodes_in_group("dusman").size() - 1 + (0 if o.temiz() else 1))
					await _foto(ad, kare)
				bak("%s/%s evre %d %s: bitti (%.1f sn), hasar %d" % [tur, ad, evre, "koşan" if kosu else "duran", kare / 60.0, yara], b.plan.is_empty() and kare > 20)
				if disari: bak("%s/%s: boss alanın dışına ya da duvara girdi" % [tur, ad], false)
				if iz == 0: bak("%s/%s: görünür bir şey yapmadı" % [tur, ad], false)
				for i in 60 * 14:                             # kalıcı etkiler de kendiliğinden bitmeli
					if o.temiz(): break
					await get_tree().physics_frame
					Oyun.can = Oyun.can_max()
				if not o.temiz(): bak("%s/%s: 14 sn sonra hâlâ kalıntı var" % [tur, ad], false)
			if Oyun.arg.has("foto2"): continue                 # çekimde yalnız hareketin kendisi
			for an: float in [0.3, 1.0, 1.9, 3.0]:             # her anda yarıda kesilebilir
				_sifirla(evre)
				w.oyuncu.yenilmez = 99.0                       # burada ölçülen hasar değil; ölürse sahne yenilenir
				_basla(ad)
				await sn(an)
				b.sersemle(0.5)
				b.bekle = 99.0
				await sn(0.1)
				if not o.temiz() or not b.govde.visible or b.govde.modulate.a < 0.3: bak("%s/%s: %.1f sn'de sersemleyince kalıntı ya da görünmez gövde" % [tur, ad, an], false)
				await sn(0.5)
				var c := b.can
				b.vurul(10, Vector2.ZERO, 0)
				if b.can >= c: bak("%s/%s: %.1f sn'de kesildikten sonra hasar almıyor" % [tur, ad, an], false)
	if Oyun.arg.has("foto2"): return
	_sifirla(2)
	var ozel_test := "res://tests/ozel_%s.gd" % tur
	b.plan = [[99999.0, func(): pass]]
	if ResourceLoader.exists(ozel_test): await load(ozel_test).new().dene(self, w, b)
	else: bak("%s: tests/ozel_%s.gd yok" % [tur, tur], false)
	# seçim döngüsü gerçekten kullanıyor mu
	_sifirla(2)
	o.goruldu = {}
	o._son = {}
	b.bekle = 0.0
	for i in 60 * 40:
		await get_tree().physics_frame
		Oyun.can = Oyun.can_max()
		b.can = b.can_en * 0.49
		if o.goruldu.size() == o.hamle.size(): break
	bak("%s: dövüşte bütün hareketler seçildi" % tur, o.goruldu.size() == o.hamle.size())
	# hamle ortasında ölüm
	_sifirla(2)
	_basla(o.hamle.keys()[0])
	await sn(1.0)
	b.korun = 0
	b.vurul(999999, Vector2.ZERO, 0)
	await sn(0.2)
	bak("%s: hamle ortasında ölünce temiz" % tur, b.oldu and o.temiz() and not w.oyuncu.kilit)
	await sn(3.0)
	bak("%s: yol açıldı" % tur, bul("merdiven") != null)

func _kos() -> void:
	Oyun.yeni_oyun(1, "Ozel", "tas", Gorunus.varsayilan())
	if Oyun.arg.has("foto2"): get_window().size = Vector2i(1440, 810)
	var liste: Array = Boss.BILGI.keys() if Oyun.arg.ozel == "hepsi" else [Oyun.arg.ozel]
	for t in liste: await _dene(t)
	print("ÖZEL: %d hata" % hata)
	get_tree().quit(1 if hata else 0)
