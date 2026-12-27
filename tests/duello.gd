extends "res://tests/akis.gd"
## Düello: iki ayrı oyun süreci, gerçek aracı sunucu (node). Gerçek zaman ister, --fixed-fps verme.
## godot --headless -- --duello            kurallar: bağlanma, konum, hasar, kaçış, bozuk ileti, raunt, beraberlik, yeniden, ayrılma
## Canlı sunucuyla: --duello --sunucu=wss://...
## --harita=0..12 arenayı seçer (8 ve sonrası DuelloHarita). Görüntü (ekran ister): --duello=foto --foto2=/klasor
## godot --headless -- --duello=mac [--silah1=yay --silah2=gurz --gecikme=60 --can=25]     iki bot bir maç yapar

var surec := []
var emir := {}                     # eşin botuna verilen girdi
var rapor := {}
var foto := ""
var _dovus_t := 0
var _yuv := 0.0

func _bas(yol_: String, a: Array) -> void: surec.append(OS.create_process(yol_, a))
func _d() -> Duello: return ana.duello

func bekle(kosul: Callable, en: float) -> bool:
	var son := Time.get_ticks_msec() + int(en * 1000)
	while Time.get_ticks_msec() < son:
		if kosul.call(): return true
		await get_tree().process_frame
	return false

func _dovuste() -> bool: return _d() != null and _d().durum == Duello.DOVUS
func _baglan(kur: bool, kod: String, silah: String) -> DuelloEkrani:
	var e := DuelloEkrani.new()
	ana.arayuz.ekran_ac(e)
	e._sec(silah)
	e._baglan(kur, kod)
	return e

func _kos() -> void:
	foto = Oyun.arg.get("foto2", "")
	if Oyun.arg.has("oda"):
		await _es()
		return
	if Oyun.arg.duello == "foto":
		await _fotolar()
		return
	_haritalar()
	await _su()
	var disari: bool = Oyun.arg.has("sunucu")           # --sunucu=wss://...: çalışan bir sunucuyu sına
	if not disari: await _sunucu_ac()
	var kod := Ag.yeni_kod()
	bak("kod biçimi", kod.length() == 5 and Ag.kod_duzelt(kod.to_lower() + " ") == kod)
	if Oyun.arg.duello != "mac":
		var y := _baglan(false, "ZZZZZ", "kilic")
		bak("olmayan oda söyleniyor", await bekle(func(): return y.find_children("*", "Label", true, false).any(func(l): return l.text == Dil.c("No room with that code.")), 9))
	var e := _baglan(true, kod, Oyun.arg.get("silah1", "kilic"))
	bak("oda açıldı, kod ekranda", await bekle(func(): return e.find_children("*", "Label", true, false).any(func(l): return l.text == kod), 9))
	var ek := ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--audio-driver", "Dummy", "--", "--duello=" + Oyun.arg.duello, "--oda=" + kod, "--sunucu=" + Oyun.arg.sunucu, "--silah2=" + Oyun.arg.get("silah2", "mizrak")]
	if Oyun.arg.has("can"): ek.append("--can=" + Oyun.arg.can)
	_bas(OS.get_executable_path(), ek)
	if not await bekle(_dovuste, 20): return _bitti("maç başlamadı")
	if Oyun.arg.duello != "mac":
		var f := Ag.new()                              # üçüncü kişi
		var neden := []
		f.koptu.connect(func(n): neden.append(n))
		add_child(f)
		f.baglan(false, kod)
		bak("dolu oda söyleniyor", await bekle(func(): return neden == ["dolu"], 4))
		f.queue_free()
	_d().ag.geldi.connect(func(m): if m[0] == "rapor": rapor = m[1])
	if Oyun.arg.duello == "mac": await _mac()
	else: await _kurallar()
	_bitti("")

## Bakışım, başlangıç yerleri ve her zeminin yürünerek ulaşılır oluşu.
func _haritalar() -> void:
	for b in DuelloHarita.HARITA:
		var m: Array = b.harita
		var z := Zindan.uret_duello(1, m)
		var o: Dictionary = z.odalar[0]
		var ters := m.duplicate()
		ters.reverse()
		var acik := 0
		for h in z.g * z.y: if z.yurunur(Vector2i(h % z.g, h / z.g)) and not z._dolu.get(Vector2i(h % z.g, h / z.g), "") in ["su", "sutun"]: acik += 1
		var gor := {}
		var sira: Array = [o.orta + Vector2i(-7, 0)]
		while not sira.is_empty():
			var h: Vector2i = sira.pop_back()
			if gor.has(h) or not z.yurunur(h) or z._dolu.get(h, "") in ["su", "sutun"]: continue
			gor[h] = true
			for y in Zindan.YONLER: sira.append(h + y)
		bak("%s: bakışımlı, başlangıçlar boş, her yer ulaşılır" % b.tur, m == ters and m.all(func(s): return s == s.reverse() and s.length() == m[0].length()) and gor.has(o.orta + Vector2i(7, 0)) and gor.size() == acik)

## Su yürüyeni durdurur, oku geçirir.
func _su() -> void:
	Oyun.duelloya_gir("yay", Oyun.KATLAR.size() + 1, 1)
	ana.arayuz.kapat()
	ana._kur(false)
	var w: Dunya = ana.dunya
	var orta := w.boss_alani.get_center()
	w.oyuncu.position = orta + Vector2(-80, 0)
	w.oyuncu.bot = func(_o): return {yon = Vector2.RIGHT, nisan = Vector2(50, 0), eylem = ""}
	var m := w.mermi(orta + Vector2(-80, 0), Vector2(200, 0), 1, "ok", true)
	var en := [-INF]
	m.tree_exiting.connect(func(): en[0] = m.position.x)
	for i in 100: await get_tree().physics_frame          # duvar saati değil: yoğun makinede ok yolda kalıyordu
	bak("su yürüyeni durdurur", w.oyuncu.position.x < orta.x - 50 and w.oyuncu.position.x > orta.x - 75)
	bak("ok suyun üstünden geçer", (m.position.x if is_instance_valid(m) else en[0]) > orta.x + 70)
	Oyun.duellodan_cik()
	ana.ana_menu()

func _fotolar() -> void:
	for i in Duello.harita_sayisi():
		ana.arayuz.kapat()
		Oyun.duelloya_gir("kilic", i, 1)
		ana._kur(false)
		var w: Dunya = ana.dunya
		w.oyuncu.position = w.boss_alani.get_center() + Vector2(-112, 0)
		w.oyuncu.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2(50, 0), eylem = ""}
		w.set_physics_process(false)
		w.set_process(false)
		await sn(0.6)
		w.kamera.position = w.boss_alani.get_center()
		await sn(0.2)
		get_viewport().get_texture().get_image().save_png("%s/%02d-%s.png" % [foto, i, w.arena.tur])
	get_tree().quit()

func _sunucu_ac() -> void:
	var port := 20000 + OS.get_process_id() % 20000
	Oyun.arg.sunucu = "ws://127.0.0.1:%d" % port
	OS.set_environment("PORT", str(port))
	OS.set_environment("GECIKME", Oyun.arg.get("gecikme", "0"))
	_bas("node", [ProjectSettings.globalize_path("res://sunucu/yerel.js")])
	var acik := false
	for i in 50:                                       # sunucu dinlemeye başlayana dek
		var t := StreamPeerTCP.new()
		t.connect_to_host("127.0.0.1", port)
		await sn(0.1)
		t.poll()
		acik = t.get_status() == StreamPeerTCP.STATUS_CONNECTED
		t.disconnect_from_host()
		if acik: break
	bak("sunucu açık", acik)

func _bitti(neden: String) -> void:
	if neden != "": bak(neden, false)
	for p in surec: if OS.is_process_running(p): OS.kill(p)
	print("HATA %d" % hata if hata else "DÜELLO: 0 hata")
	get_tree().quit(1 if hata else 0)

func _iste(x: Dictionary) -> void: _d().ag.yolla(["emir", x])
## Eşin denetiminden geçecek vuruş: yakına gel, savur, vur.
func _vur(n: float) -> void:
	ana.dunya.oyuncu.position = _d().rakip.position + Vector2(-24, 0)
	await sn(0.15)
	_d().ag.yolla(["s", "savur", 1.0, false, 0.0, 1])
	_d().vurdum(n, Vector2(50, 0), false)

func _rapor() -> Dictionary:
	rapor = {}
	_iste({rapor = true})
	await bekle(func(): return not rapor.is_empty(), 3)
	return rapor

func _kurallar() -> void:
	var w: Dunya = ana.dunya
	var o := w.oyuncu
	var r := _d().rakip
	o.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	bak("eşit güç: 100 can, bir testi, sade silah", Oyun.can_max() == 100 and Oyun.testi == 1 and Oyun.silah().ad == "kilic" and r.silah_ad == "mizrak")
	bak("boss ve düşman yok", w.boss == null and get_tree().get_nodes_in_group("dusman") == [r])
	bak("oyun durmuyor", not get_tree().paused)
	# konum
	var x := r.position.x
	_iste({yon = [-1, 0]})
	await sn(0.8)
	_iste({yon = [0, 0]})
	await sn(0.5)
	var p := await _rapor()
	bak("rakibin yürüyüşü görünüyor", r.position.x < x - 30 and r.position.distance_to(Vector2(p.x, p.y)) < 3)
	# gerçek kılıç darbesi
	var yan := 1 if [-12, -24].any(func(x): return w.duvar_mi(r.position + Vector2(x, 0))) else -1      # solunda heykel olabilir
	o.position = r.position + Vector2(24 * yan, 0)
	o.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2(-50 * yan, 0), eylem = "hafif"}
	await sn(0.35)
	o.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2(-50 * yan, 0), eylem = ""}
	await sn(0.4)
	p = await _rapor()
	bak("darbe işledi, iki taraf aynı canı görüyor (%.0f)" % p.can, p.can < 100 and absf(r.can - p.can) < 0.2)
	# yuvarlanan kurtulur
	await sn(0.4)
	_iste({eylem = "yuvarlan"})
	bak("rakip yuvarlanıyor görünüyor", await bekle(func(): return r.durum == Oyuncu.D.YUVARLAN, 2))
	var c: float = p.can
	_d().ag.yolla(["s", "savur", 1.0, false, 0.0, 1])
	_d().vurdum(40, Vector2(50, 0), false)
	await sn(0.4)
	p = await _rapor()
	bak("yuvarlanırken hasar yok", p.can == c)
	# rakibin saldırısı burada oynar ve bana işler
	_iste({eylem = "hafif"})
	bak("rakibin savuruşu görünüyor", await bekle(func(): return r.durum == Oyuncu.D.SALDIRI, 2))
	# bozuk iletiler
	o.position = r.position + Vector2(-90, 40)
	await sn(0.6)
	var can := Oyun.can
	_iste({bozuk = true})
	await sn(0.8)
	bak("bozuk iletiler oyunu düşürmedi, hasar sınırlı", _dovuste() and Oyun.can >= can - r.en_hasar - 1 and is_finite(r.position.x) and w.boss_alani.grow(30).has_point(r.position))
	# hile: saldırmadan ya da uzaktan vurmak, abartılı hasar
	await sn(3.1)
	Oyun.can = 100
	o.yenilmez = 0
	var red := _d().red
	_iste({hile = "saldırmadan"})
	await sn(0.4)
	bak("saldırmadan gelen vuruş sayılmaz", Oyun.can == 100 and _d().red == red + 1)
	o.position = w.boss_alani.position + Vector2(30, 60) if r.position.x > w.boss_alani.get_center().x else Vector2(w.boss_alani.end.x - 30, w.boss_alani.position.y + 60)
	await sn(0.2)
	_iste({hile = "uzaktan"})
	await sn(0.4)
	bak("menzil dışından vuruş sayılmaz (%.0f > %.0f)" % [o.position.distance_to(r.position), r.en_uzak], Oyun.can == 100 and _d().red == red + 2)
	o.position = r.position + Vector2(-40, 0)
	await sn(0.2)
	_iste({hile = "abartılı"})
	await sn(0.4)
	bak("abartılı hasar silahın sınırına iner", Oyun.can < 100 and Oyun.can >= 100 - r.en_hasar - 0.1)
	# panel açıkken dokunulmaz değilim
	ana.arayuz.duraklat_paneli()
	Oyun.can = 100
	o.yenilmez = 0
	_iste({vur = 10})
	await sn(0.4)
	bak("panel açıkken de vurulur, oyun durmaz", Oyun.can < 100 and not get_tree().paused)
	ana.arayuz.kapat()
	# rauntlar: 1-0, 1-1, berabere, 2-1
	await _oldur()
	bak("ilk raunt benim", _d().skor == [1, 0])
	p = await _rapor()
	bak("karşı taraf da aynı sayıyı görüyor", p.skor == [0.0, 1.0])
	bak("ikinci raunt başladı, canlar dolu", await bekle(_dovuste, 8) and Oyun.can == 100 and Oyun.testi == 1 and not o.oldu)
	_iste({oldur = true})
	bak("ikinci raunt rakibin", await bekle(func(): return _d().skor == [1, 1], 8) and o.oldu)
	bak("üçüncü raunt", await bekle(_dovuste, 8) and not o.oldu)
	_iste({kendini = true})
	o.yenilmez = 0
	o.hasar_al(500, o.position + Vector2(5, 0))
	await sn(2.0)
	bak("aynı anda düşünce berabere", _d().skor == [1, 1])
	bak("dördüncü raunt", await bekle(_dovuste, 8))
	await _oldur()
	bak("maç bitti 2-1", await bekle(func(): return _d().durum == Duello.BITTI and ana.arayuz.panel != null, 6) and _d().skor == [2, 1])
	# yeniden
	_iste({yeniden = true})
	ana.arayuz.panel.find_children("*", "Button", true, false)[0].pressed.emit()
	bak("yeniden maç 0-0", await bekle(func(): return _dovuste() and _d().skor == [0, 0], 12) and is_instance_valid(_d().rakip) and ana.arayuz.panel == null)
	# ayrılma
	_iste({ayril = true})
	bak("rakibin ayrıldığı söyleniyor", await bekle(func(): return ana.arayuz.panel != null, 6))
	ana.duellodan_cik()
	await sn(1.5)
	bak("ana menüye dönüldü, düello izi kalmadı", ana.arayuz.panel is AnaMenu and not Oyun.duello and not Oyun.gecit and ana.duello == null and ana.dunya == null)
	Oyun.arg.sunucu = "ws://127.0.0.1:9"
	await sn(0.3)
	var e := _baglan(true, "AAAAA", "kilic")
	bak("kapalı sunucu söyleniyor", await bekle(func(): return e.find_children("*", "Label", true, false).any(func(l): return l.text == Dil.c("The server could not be reached.")), 10))
	e.geri()
	Oyun.yeni_oyun(1, "D", "tas", Gorunus.varsayilan())
	bak("sonrasında normal oyun kendi silahıyla", Oyun.testi_max() >= 3 and not Oyun.duello and Oyun.silah().ad == Oyun.KOKEN.tas.silah)

func _oldur() -> void:
	for i in 14:
		if not _dovuste(): break
		await _vur(200)
		await sn(0.4)
	await bekle(func(): return _d().skor[0] + _d().skor[1] > 0 and _d().durum in [Duello.SONUC, Duello.BITTI], 4)
	await sn(1.7)

# --- öbür süreç ---
func _es() -> void:
	var yol_: bool = Oyun.arg.duello == "mac"
	_baglan(false, Oyun.arg.oda, Oyun.arg.silah2)
	if not await bekle(func(): return _d() != null, 10): return get_tree().quit(3)
	if not yol_: _d().ag.geldi.connect(func(m): if m[0] == "emir": _emir(m[1]))
	while true:                                        # öbür süreç kapanınca ya da oda dağılınca biter
		await get_tree().process_frame
		if ana.duello == null or not _d().ag.bagli: return get_tree().quit()
		if is_instance_valid(ana.dunya) and Oyun.duello and not ana.dunya.oyuncu.bot.is_valid(): ana.dunya.oyuncu.bot = _bot if yol_ else _emirli

func _emirli(_o: Oyuncu) -> Dictionary:
	var g := {yon = Vector2.ZERO, nisan = Vector2(-50, 0), eylem = emir.get("eylem", "")}
	if emir.has("yon"): g.yon = Vector2(emir.yon[0], emir.yon[1])
	emir.erase("eylem")
	return g

func _emir(x: Dictionary) -> void:
	var d := _d()
	var o: Oyuncu = ana.dunya.oyuncu
	if x.has("rapor"): d.ag.yolla(["rapor", {x = o.position.x, y = o.position.y, can = Oyun.can, skor = d.skor}])
	elif x.has("bozuk"):
		for m in [["d"], ["d", "x", null, [], {}], ["d", 1e30, -1e30, 1e30, 0, 0, 99, -5], ["s"], ["s", 5], ["s", "yokboyle"], ["s", "savur", 0, 1, 1e30, 0], ["v"], ["v", 1e9, 1e9, 1e9, 1], ["v", "çok"], ["y"], ["b", 3, 4], ["p", 1, 1], ["t"], ["m", 9], ["hiç"], ["h"]]: d.ag.yolla(m)
	elif x.has("vur"):
		d.ag.yolla(["s", "sapla", 1.0, false, 3.1, 1])
		d.vurdum(x.vur, Vector2(-50, 0), false)
	elif x.has("hile"):
		if x.hile != "saldırmadan": d.ag.yolla(["s", "sapla", 1.0, false, 3.1, 1])
		d.vurdum(9999, Vector2(-50, 0), false)
	elif x.has("oldur"):
		for i in 8:
			o.position = d.rakip.position + Vector2(24, 0)
			await sn(0.15)
			d.ag.yolla(["s", "sapla", 1.0, false, 3.1, 1])
			d.vurdum(200, Vector2(-60, 0), false)
			await sn(0.5)
	elif x.has("kendini"):
		o.yenilmez = 0
		o.hasar_al(500, o.position + Vector2(5, 0))
	elif x.has("yeniden"):
		await bekle(func(): return ana.arayuz.panel != null, 5)
		ana.arayuz.panel.find_children("*", "Button", true, false)[0].pressed.emit()
	elif x.has("ayril"): ana.duellodan_cik()
	else: emir.merge(x, true)

# --- botların maçı ---
func _bot(o: Oyuncu) -> Dictionary:
	var r := _d().rakip
	var g := {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	if not is_instance_valid(r) or _d().durum != Duello.DOVUS: return g
	if Oyun.arg.has("can"): Oyun.can = minf(Oyun.can, float(Oyun.arg.can))      # kısa raunt
	var f := r.merkez() - o.merkez()
	g.nisan = f
	_yuv -= get_physics_process_delta_time()
	if Oyun.can < 40 and Oyun.testi > 0 and f.length() > 70: g.eylem = "ic"
	elif r.durum == Oyuncu.D.SALDIRI and f.length() < r.menzil() + 14 and _yuv <= 0 and randf() < 0.12:
		_yuv = 0.7
		g.eylem = "yuvarlan"
		g.yon = f.orthogonal().normalized() * (1 if randf() < 0.5 else -1)
	elif f.length() < o.menzil() * 0.95:
		if o.dayan > 24: g.eylem = "agir" if randf() < 0.12 else "hafif"
		else: g.yon = -f.normalized()
	else: g.yon = f.normalized().rotated(0.3 * sin(Time.get_ticks_msec() * 0.002))
	return g

func _mac() -> void:
	ana.dunya.oyuncu.bot = _bot
	var bas := Time.get_ticks_msec()
	var sureler := []
	var n := 0
	var dusen := [false, false]
	while _d() and _d().durum != Duello.BITTI and Time.get_ticks_msec() - bas < 150000:
		if _d()._oldu != dusen:
			dusen = _d()._oldu.duplicate()
			print("  %d ms düşen %s can %.1f / %.1f skor %s" % [Time.get_ticks_msec() - bas, dusen, Oyun.can, _d().rakip.can if is_instance_valid(_d().rakip) else -1.0, _d().skor])
		if _dovuste() and _dovus_t == 0: _dovus_t = Time.get_ticks_msec()
		elif not _dovuste() and _dovus_t > 0:
			sureler.append(snappedf((Time.get_ticks_msec() - _dovus_t) / 1000.0, 0.1))
			_dovus_t = 0
			print("  raunt %s, %.1f sn" % [_d().skor, sureler[-1]])
		if foto != "" and n < 40 and Time.get_ticks_msec() - bas > n * 700:
			ana.get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [foto, n])
			n += 1
		await get_tree().process_frame
	bak("maç sonuçlandı", _d() != null and _d().durum == Duello.BITTI and _d().skor.max() == Duello.HEDEF)
	if _d(): bak("dürüst vuruşların hiçbiri reddedilmedi", _d().red == 0)
	if _d(): print("MAC %s-%s skor %s raunt süreleri %s" % [Oyun.arg.get("silah1", "kilic"), Oyun.arg.get("silah2", "mizrak"), _d().skor, sureler])
