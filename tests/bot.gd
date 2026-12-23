extends Node
## Oyunu kendi kendine oynayan duman testi.  godot -- --bot [--kat=1..8] [--tohum=N] [--foto=/klasor] [--olumsuz] [--tekkat] [--boss] [--silah=orak|mizrak|gurz]
## Boss'a kadar yürür, dövüşür, tableti alır, merdiveni iner. Son katı bitirince çıkar.

var ana: Node
var t := 0.0
var foto_t := 2.0
var foto_n := 0
var kat := -1
var kat_t := 0.0
var son_yer := Vector2.ZERO
var takildi := 0.0
var kovala := 0.0
var yol := PackedInt32Array()
var pusu_d := 0
var hedef_h := Vector2i(-1, -1)

func _ready() -> void:
	ana = get_parent()

func _process(d: float) -> void:
	t += d
	foto_t -= d
	if Oyun.arg.has("foto") and foto_t <= 0:
		foto_t = float(Oyun.arg.get("aralik", "4"))
		get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [Oyun.arg.foto, foto_n])
		foto_n += 1
		if not Oyun.arg.has("bot"):                       # arayüz turu
			var ar = ana.arayuz
			_tur(ar)
	if not Oyun.arg.has("bot"):
		if foto_n > 12: get_tree().quit()
		return
	var a = ana.arayuz
	if a.panel:                                       # panelde ilk seçeneği seç
		if randf() < 0.05:
			var b: Array = a.panel.find_children("*", "Button", true, false).filter(func(x): return not x.disabled)
			if not Oyun.iniste:
				print("BOT: oyun bitti, süre %.0f sn, ölüm %d" % [t, Oyun.olum])
				get_tree().quit()
			else: b[0].pressed.emit()
		return
	var o: Oyuncu = ana.dunya.oyuncu
	if not o.bot.is_valid():
		o.bot = _oyna
		if Oyun.arg.has("boss"): o.position = ana.dunya.boss_alani.get_center() + Vector2(0, 60)
	if Oyun.arg.has("olumsuz"): Oyun.can = maxf(Oyun.can, 90)
	if not Oyun.iniste and not ana._gecis:
		print("BOT: öldü, kat %d, süre %.0f" % [kat + 1, t])
		get_tree().quit()
	if Oyun.kat != kat:
		if kat >= 0:
			print("BOT: kat %d bitti, %.0f sn" % [kat + 1, kat_t])
			if Oyun.arg.has("tekkat"):
				get_tree().quit()
				return
		kat = Oyun.kat
		kat_t = 0
	kat_t += d
	if int(kat_t / 30) != int((kat_t - d) / 30):
		var dd: Canli = ana.dunya.en_yakin_dusman(o.merkez(), 190.0)
		print("  iz %3.0f sn boss %d konum %s can %d durum %d düşman %s" % [kat_t, ana.dunya.boss.can if is_instance_valid(ana.dunya.boss) else 0, ana.dunya.hucre(o.position), Oyun.can, o.durum, [dd.tur, ana.dunya.hucre(dd.position), dd.durum if dd is Dusman else -1] if dd else "yok"])
	if kat_t > 700:
		print("BOT: TAKILDI kat %d tohum %d konum %s" % [kat + 1, Oyun.tohum, o.position])
		get_tree().quit(2)

func _yol_yon(o: Oyuncu, hedef: Vector2) -> Vector2:
	var w: Dunya = ana.dunya
	var h := w.hucre(hedef)
	var z := w.z
	if w.pusu_durum != pusu_d:                        # kapılar kapanır, açılır: yol yeniden
		pusu_d = w.pusu_durum
		hedef_h = Vector2i(-1, -1)
	if h != hedef_h or yol.size() != z.g * z.y:
		hedef_h = h
		yol.resize(z.g * z.y)
		yol.fill(-1)
		yol[h.y * z.g + h.x] = 0
		var k: Array[Vector2i] = [h]
		var i := 0
		while i < k.size():
			for d: Vector2i in Zindan.YONLER:
				var n := k[i] + d
				if z.gecilir(n) and not z.kati.has(n) and yol[n.y * z.g + n.x] < 0:
					yol[n.y * z.g + n.x] = yol[k[i].y * z.g + k[i].x] + 1
					k.append(n)
			i += 1
	var c := w.hucre(o.position)
	var en := yol[c.y * z.g + c.x] if z.yurunur(c) else 0
	for d: Vector2i in Zindan.YONLER:
		var n := c + d
		if z.gecilir(n) and yol[n.y * z.g + n.x] >= 0 and yol[n.y * z.g + n.x] < en: return (w._p(n) + Vector2(0, 4) - o.position).normalized()
	return (hedef - o.position).normalized()

func _oyna(o: Oyuncu) -> Dictionary:
	var w: Dunya = ana.dunya
	var g := {yon = Vector2.ZERO, nisan = Vector2.ZERO, eylem = ""}
	takildi = takildi + get_physics_process_delta_time() if o.position.distance_to(son_yer) < 1.5 else 0.0
	if takildi == 0.0: son_yer = o.position
	if takildi > 2.5:
		takildi = 0
		o.bakis = Vector2.from_angle(randf() * TAU)
		return {yon = o.bakis, nisan = o.bakis, eylem = "yuvarlan"}
	if Oyun.can < Oyun.can_max() * 0.45 and Oyun.testi > 0: g.eylem = "ic"
	var d := w.en_yakin_dusman(o.merkez(), 190.0)
	kovala -= get_physics_process_delta_time()              # hedefe sadık kal: görüş gidip gelince kararsız kalma
	if d and w.gorus(o.merkez(), d.merkez()): kovala = 4.0
	if d and kovala > 0:
		var f := d.merkez() - o.merkez()
		g.nisan = f
		if o.buyu_t <= 0 and Oyun.etkin != null and f.length() < 60 and randf() < 0.1: g.eylem = "tilsim"
		var tehlikede := false
		for m in w.ust.get_children():
			if m is Mermi and not m.dost and m.position.distance_to(o.merkez()) < 26: tehlikede = true
		for m in w.alt.get_children():
			if m is Tehlike and m.t > m.sure - 0.2 and m.t < m.sure and m.global_position.distance_to(o.merkez()) < m.r + 12: tehlikede = true
		if d is Dusman and d.durum == Dusman.D.HAZIR and d.t > d.v.hazir - 0.12 and f.length() < d.v.menzil + 14: tehlikede = true
		if tehlikede and o.dayan > 5 and randf() < 0.5:
			g.eylem = "yuvarlan"
			g.yon = f.orthogonal().normalized() * (1 if randf() < 0.5 else -1)
		elif f.length() < o.menzil() + d.yaricap - 5:
			if o.dayan > 25 and g.eylem == "": g.eylem = "agir" if randf() < 0.15 else "hafif"
		else: g.yon = f.normalized() if f.length() < 40 else _yol_yon(o, d.global_position)
		return g
	var hedef := w.boss_alani.get_center()
	for n in get_tree().get_nodes_in_group("etkilesim"):       # açık tablet ya da merdiven varsa ona git
		if n.etkin() and (n.tur == "merdiven" and get_tree().get_nodes_in_group("etkilesim").all(func(q): return q.tur != "sunak" or not q.etkin() or not w.boss_alani.has_point(q.position)) or n.tur in ["sunak", "sandik", "ganimet", "kalinti"] and not (n.tur == "ganimet" and Oyun.canta_dolu())): hedef = n.global_position
	if hedef.distance_to(o.position) < 26:
		g.eylem = "etkiles"
	else: g.yon = _yol_yon(o, hedef)
	return g

func _tur(ar: CanvasLayer) -> void:                # arayüz turu: her karede sıradaki ekran
	match foto_n:
		1: ar.panel.yuvalar(true)
		2: ar.panel.yarat(1)
		3:
			seed(4)
			ar.panel._isim.text = "Padros"
			ar.panel.koken_sec("melez")
			ar.panel.bitir()
		4: pass
		5:
			ar.kapat()
			Oyun.ruh = 1840
			Oyun.kul = 96
			for i in 13: Oyun.canta.append(Esya.rastgele(2.0, 1.0, i % 3 == 0))
			Oyun.canta += [Esya.silah("michael"), Esya.silah("surgun"), Esya.tilsim("ates", 2), Esya.tilsim("kan", 2)]
			Oyun.silahlar[1] = Esya.silah("ana_kemigi")
			Oyun.etkin = Esya.tilsim("a_korkma")
			Oyun.agac = {"0.0": 5, "0.1": 2, "1.0": 3, "1.1": 1, "2.0": 2, "3.0": 2, "3.1": 1}
			Oyun.hesapla()
		6:
			ar.ekran_ac(Envanter.new())
			ar.panel._sec(13)
			Oyun.dongu = 0
		7: ar.ekran_ac(Ors.new())
		8:
			ar.panel._kip(1)
			ar.panel._sec(Oyun.canta.size() - 2)
			ar.panel._sec(Oyun.canta.size() - 1)
		9: ar.ekran_ac(AgacEkrani.new())
		10: ar.ekran_ac(Kitap.new().kur(ar.kapat))
		11: ar.yabanci()
		12: ar.ekran_ac(Ayarlar.new().kur(ar.kapat))
