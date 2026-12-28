extends "res://tests/akis.gd"
## Ara sahneler: hepsi çizilir, bir kez oynar, geçilir ve dövüş ancak sahneden sonra başlar.  godot --headless -- --sahne[=/klasör]
## Klasör verilirse her sahnenin birkaç anını kaydeder. --grup=0..3 yalnız o bölümü koşar (0 hikâye, 1-2 bosslar, 3 oyun akışı).

func _foto(ad: String) -> void:
	if str(Oyun.arg.sahne).begins_with("/") and DisplayServer.get_name() != "headless":
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [Oyun.arg.sahne, ad])

func _kos() -> void:
	var ar = ana.arayuz
	Oyun.yeni_oyun(1, "Deneme", "tas", Gorunus.varsayilan())
	ana._kur(true)
	var grup := int(Oyun.arg.get("grup", -1))
	for e: Onsoz in [] if grup > 0 else [Onsoz.new(), SonEkrani.new(), DususEkrani.new()]:
		ar.ekran_ac(e)
		for k in e.sayfa.size():
			for an in [1.2, 1.8, 1.6]:
				await sn(an)
				_foto("%s-%d-%s-%.1f" % [e.get_script().get_global_name(), k, e.sayfa[k][0], e.sahne.bt])
			if e.sahne.bt < 4.0: bak("%s çizildi" % e.sayfa[k][0], false)
			if k < e.sayfa.size() - 1: e.ileri()
		ar.kapat()
	for tur: String in Boss.BILGI:
		if grup in [0, 3] or grup > 0 and Boss.BILGI.keys().find(tur) % 2 != grup - 1: continue
		var bitti := [false]
		ar.ekran_ac(BossSahnesi.new().kur(tur, func(): bitti[0] = true))
		for an in [1.3, 0.9, 0.6, 1.2]:
			await sn(an)
			_foto("boss-%s-%.1f" % [tur, ar.panel.t])
		await sn(1.8)
		bak("%s kendiliğinden bitti" % tur, bitti[0] and ar.panel == null and not get_tree().paused)
	if grup < 0 or grup == 3: await _akis(ar)
	print("SAHNE %s: %d hata" % ["TAMAM" if hata == 0 else "BİTTİ", hata])
	get_tree().quit(1 if hata else 0)

## Oyunun içinde: ilk karşılaşmada bir kez oynar, geçilir, dövüş ondan sonra başlar.
func _akis(ar) -> void:
	ar.kapat()
	Oyun.inise_basla()
	Oyun.kat = 1
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	ana._kur(false)
	await sn(0.3)
	var w: Dunya = ana.dunya
	var tur := w.boss.tur
	Oyun.sahneler = []
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 60)
	await sn(0.4)
	bak("ilk karşılaşmada sahne açıldı, boss bekliyor", ar.panel is BossSahnesi and not w.boss.uyanik and get_tree().paused)
	var tus := InputEventKey.new()
	tus.physical_keycode = KEY_SPACE
	tus.pressed = true
	Input.parse_input_event(tus)
	await sn(0.1)
	bak("ilk anda basılan tuş geçmez", ar.panel is BossSahnesi)
	await sn(0.6)
	Input.parse_input_event(tus.duplicate())
	await sn(0.2)
	bak("tuş geçer, dövüş başlar", ar.panel == null and w.boss.uyanik and not get_tree().paused)
	Oyun.kaydet()
	bak("izlendiği kayda geçti", Oyun.yukle(1) and Oyun.sahneler == [tur])
	bak("ikinci kez oynamaz", not ar.boss_sahnesi(tur, func(): pass) and ar.panel == null)
	Oyun.sahneler = []
	Oyun.gecit = true
	bak("geçitte oynamaz", not ar.boss_sahnesi(tur, func(): pass))
	Oyun.gecit = false
	Oyun.yenilen = [tur]
	bak("eskiden yenilmiş bossta oynamaz", not ar.boss_sahnesi(tur, func(): pass))
	ar.zafer()
	bak("ilk zaferde düşüş sahnesi", ar.panel is DususEkrani)
	ar.panel.geri()
	bak("ardından zafer paneli", ar.panel != null and not ar.panel is DususEkrani)
	ar.zafer()
	bak("sonraki zaferde doğrudan panel", not ar.panel is DususEkrani)
