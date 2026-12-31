extends "res://tests/akis.gd"
## Yapay zekâ rakibi (YzRakip).  godot --headless --fixed-fps 60 -- --yz            kurallar ve benzetimle eşlik
## --yz=mac --duzey=2 --raunt=40 --rakip=test|usta [--model=/yol.json]               oyunun gerçek kurallarıyla bot maçları

var _yuv := 0.0
var _kac := 0.0
var _gor := []

func _d() -> Duello: return ana.duello
func _y() -> YzRakip: return ana.duello.ag

func bekle(kosul: Callable, kare: int) -> bool:
	for i in kare:
		if kosul.call(): return true
		await get_tree().physics_frame
	return false

func _dovuste() -> bool: return _d() != null and _d().durum == Duello.DOVUS

func _kos() -> void:
	var yz := YzRakip.new().kur(int(Oyun.arg.get("duzey", "2")))
	if Oyun.arg.has("model"): yz.yukle(Oyun.arg.model)
	Oyun.isim = "Bot"
	ana.duello_baslat(yz, "kilic")
	bak("maç başladı", await bekle(_dovuste, 900))
	if Oyun.arg.yz == "mac": await _mac()
	elif Oyun.arg.yz == "eslik": _benzetim()
	elif Oyun.arg.yz == "iz": await _iz()
	else: await _sina()
	print("HATA %d" % hata if hata else "YZ: 0 hata")
	get_tree().quit(1 if hata else 0)

func _sina() -> void:
	var y := _y()
	var w: Dunya = ana.dunya
	bak("kum halkası, iki kılıç, eşit can", w.arena.tur == "kum" and Oyun.silah().ad == "kilic" and _d().rakip.silah_ad == "kilic" and Oyun.can == 100 and y.can == 100)
	# maç akışı: oyuncu durur, yapay zekâ iki raunt alır; sonra yeniden maç
	w.oyuncu.bot = func(_o): return {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	bak("duran oyuncuyu yeniyor", await bekle(func(): return _d().durum == Duello.BITTI, 5400) and _d().skor == [0, 2])
	bak("dürüst vuruşları reddedilmiyor", _d().red == 0)
	await bekle(func(): return ana.arayuz.panel != null, 200)
	ana.arayuz.panel.find_children("*", "Button", true, false)[0].pressed.emit()
	bak("yeniden maç", await bekle(func(): return _dovuste() and _d().skor == [0, 0], 1200))
	w = ana.dunya
	# yaralanır, ölür, raunt oyuncunun olur
	for i in 2: await get_tree().physics_frame         # rakip ilk karesini görsün
	y.yenil = 0
	y.yolla(["v", 30.0, 50.0, 0.0, false])
	bak("darbe işler", is_equal_approx(y.can, 70) and y.durum == YzRakip.SERSEM)
	y.yolla(["v", 30.0, 50.0, 0.0, false])
	bak("sersemken yeniden vurulmaz", is_equal_approx(y.can, 70))
	y.yenil = 0
	y.yolla(["v", 200.0, 50.0, 0.0, false])
	bak("ölünce raunt oyuncunun", await bekle(func(): return _d().skor == [1, 0], 300))
	bak("ikinci raunt dolu canla", await bekle(_dovuste, 600) and y.can == 100 and y.testi == 1 and y.dayan == 90)
	_benzetim()
	ana.duellodan_cik()
	bak("ana menüye dönülür", await bekle(func(): return ana.duello == null and ana.dunya == null, 300))

func _benzetim() -> void:
	var y := _y()
	y.set_physics_process(false)
	if FileAccess.file_exists("res://tests/yz_parite.json"): _eslik(JSON.parse_string(FileAccess.get_file_as_string("res://tests/yz_parite.json")))
	else: bak("eşlik verisi var", false)
	y.gec = []
	y._karar()
	var bas := Time.get_ticks_usec()
	var g := y.gozlem()
	for i in 50: y.ileri(g)
	print("  karar süresi %.2f ms" % ((Time.get_ticks_usec() - bas) / 50000.0))

func _eslik(m: Dictionary) -> void:
	var y := _y()
	var ofs: Vector2 = ana.dunya.boss_alani.position
	y.yukle("res://assets/ai/duello_efsane.json")
	var fx := 0.0
	var fy := 0.0
	for s in m.durumlar:
		for k in ["durum", "t", "agir", "vurdu", "can", "dayan", "bekle", "yenil", "testi", "kombo", "kombo_t", "sure"]: y.set(k, int(s[k]) if k in ["durum", "testi", "kombo"] else s[k])
		y.p = Vector2(s.p[0], s.p[1]) + ofs
		y.v = Vector2(s.v[0], s.v[1])
		y.bak = Vector2(s.bak[0], s.bak[1])
		y.dalga = [{p = Vector2.ZERO, v = Vector2.ZERO, t = s.dalga, vurdu = true}]
		y.son = [int(s.son[0]), int(s.son[1])]
		y.alis = PackedFloat32Array(s.alis)
		y.gec = []
		for g in s.gec:
			var q := PackedFloat32Array(g)
			q[0] += ofs.x
			q[1] += ofs.y
			y.gec.append(q)
		var x := y.gozlem()
		if x.size() != s.x.size(): return bak("gözlem boyu %d / %d" % [x.size(), s.x.size()], false)
		for i in x.size():
			if absf(x[i] - s.x[i]) > 0.01 and fx <= 0.01: print("  ilk ayrılan gözlem %d: %f / %f" % [i, x[i], s.x[i]])
			fx = maxf(fx, absf(x[i] - s.x[i]))
		var c := y.ileri(PackedFloat32Array(s.x))
		for i in c.size(): fy = maxf(fy, absf(c[i] - s.y[i]))
	bak("gözlem benzetimle aynı (en büyük fark %.4f)" % fx, fx < 0.01)
	bak("ağın çıktısı aynı (en büyük fark %.4f)" % fy, fy < 0.02)
	var fp := 0.0
	var fd := 0.0
	var ayri := 0
	for iz in m.izler:
		_d().durum = Duello.DOVUS
		y.sifirla()
		ana.dunya.oyuncu.position = ofs + Vector2(72, 120)
		y.p = ofs + Vector2(296, 120)
		y.bak = Vector2.LEFT
		for a in iz:
			y._yon = Vector2(a[0][0], a[0][1])
			y._nis = Vector2(a[1][0], a[1][1])
			for k in 6: y._kare(1 / 60.0, int(a[2]) if k == 0 else 0)
			fp = maxf(fp, y.p.distance_to(Vector2(a[3][0], a[3][1]) + ofs))
			fd = maxf(fd, absf(y.dayan - a[4]))
			if y.durum != int(a[5]): ayri += 1
	bak("hareket ve hamleler benzetimle aynı (konum %.2f px, dayanıklılık %.2f, ayrılan hal %d)" % [fp, fd, ayri], fp < 0.5 and fd < 0.1 and ayri == 0)

# --- bot maçları ---
func _bot(o: Oyuncu) -> Dictionary:
	var r := _d().rakip
	var g := {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	if not is_instance_valid(r) or not _dovuste(): return g
	var usta: bool = Oyun.arg.get("rakip", "test") == "usta"
	if Oyun.arg.get("rakip", "") == "dur": return g
	_gor.push_front([r.durum, r.agir])                    # usta, insan gibi 0,2 sn geç görür
	if _gor.size() > 13: _gor.pop_back()
	var rd: int = _gor[-1][0] if usta else r.durum
	var ra: bool = _gor[-1][1]
	var f := r.merkez() - o.merkez()
	var L := f.length()
	var u := f.normalized()
	var dt := get_physics_process_delta_time()
	g.nisan = f
	_yuv -= dt
	_kac -= dt
	if Oyun.can < (50 if usta else 40) and Oyun.testi > 0 and L > 70: g.eylem = "ic"
	elif rd == Oyuncu.D.SALDIRI and L < (110.0 if usta and ra else r.menzil() + 14) and _yuv <= 0 and randf() < (0.35 if usta else 0.12):
		_yuv = 0.7
		g.eylem = "yuvarlan"
		g.yon = f.orthogonal().normalized() * (1 if randf() < 0.5 else -1)
	elif usta:
		if o.durum == Oyuncu.D.SALDIRI and o.vurdu and _kac <= 0 and o.dayan > 5:                # vur ve çekil
			_kac = 0.6
			g.eylem = "yuvarlan"
			g.yon = -u
		elif _kac > 0 or o.dayan < 40: g.yon = (-u if L < 60 else Vector2.ZERO) + u.orthogonal() * 0.7
		elif rd == Oyuncu.D.IC and L < 130: g.eylem = "agir"
		elif L < 37:
			g.eylem = "hafif"
			g.yon = u
		else: g.yon = u
	elif L < o.menzil() * 0.95:
		if o.dayan > 24: g.eylem = "agir" if randf() < 0.12 else "hafif"
		else: g.yon = -u
	else: g.yon = u.rotated(0.3 * sin(Engine.get_physics_frames() * 0.033))
	return g

## Raundun gidişi: saniye, uzaklık, canlar, dayanıklılık, son saniyedeki hamleler.
func _iz() -> void:
	ana.dunya.oyuncu.bot = _bot
	var h := {}
	for i in 60 * int(Oyun.arg.get("saniye", "90")):
		await get_tree().physics_frame
		if Oyun.arg.has("foto3") and i % 60 == 30: ana.get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [Oyun.arg.foto3, i / 60])
		if not _dovuste(): break
		var o: Oyuncu = ana.dunya.oyuncu
		for q in [["o", o.durum, o.t], ["y", _y().durum, _y().t]]: if q[2] < 0.017 and q[1] > 0: h[q[0] + str(q[1])] = h.get(q[0] + str(q[1]), 0) + 1
		if i % 300 == 299:
			print("%3d sn uzak %3.0f can %3.0f/%3.0f dayan %3.0f/%3.0f %s" % [(i + 1) / 60, o.position.distance_to(_y().p), Oyun.can, _y().can, o.dayan, _y().dayan, h])
			h = {}

func _mac() -> void:
	var top := [0, 0]
	var kalan := 0.0
	var kare := 0
	var hedef := int(Oyun.arg.get("raunt", "20"))
	while top[0] + top[1] < hedef:
		ana.dunya.oyuncu.bot = _bot
		if not await bekle(_dovuste, 1500): return bak("raunt başlamadı", false)
		ana.dunya.oyuncu.bot = _bot
		var bas := Engine.get_physics_frames()
		if not await bekle(func(): return not _dovuste(), 60 * 180): return bak("raunt bitmedi", false)
		kare += Engine.get_physics_frames() - bas
		var once: Array = _d().skor.duplicate()
		var o: Array = _d()._oldu
		if o[1] and not o[0]: top[0] += 1
		elif o[0] and not o[1]:
			top[1] += 1
			kalan += _y().can
		_d().skor = [0, 0]                       # maç bitmesin, raunt raunt sürsün
	print("SONUC %s duzey %s  bot %d  yz %d  ort raunt %.1f sn  yz kalan can %.0f  red %d" % [Oyun.arg.get("rakip", "test"), Oyun.arg.get("duzey", "2"), top[0], top[1], kare / 60.0 / hedef, kalan / maxi(1, top[1]), _d().red])
