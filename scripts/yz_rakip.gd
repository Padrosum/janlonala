class_name YzRakip
extends Ag
## Çevrimdışı düello rakibi: ağın öbür ucu gibi davranır, Duello onu gerçek oyuncudan ayırmaz.
## Kararı küçük bir sinir ağı verir (düello deposundaki egitim/ ile Colab'da, kendiyle oynayarak eğitildi).
## Hile yapmaz: can, dayanıklılık ve hamle süreleri Oyuncu ile aynı; seni 0,2 sn geç görür, saniyede 10 karar verir.
## Gözlem sırası ve sayılar egitim/ortam.py ile birebir aynı olmalı; tests/yz.gd bunu sınar.

const ARENA := 12                  # kum halkası: eğitildiği tek yer
const KARE := 6
const GECIKME := 2
const ONE := [0.0, 0.15, 0.3]
const EYLEM := [9, 5, 3]
const TUS := ["", "hafif", "agir", "yuvarlan", "ic"]
const KOMBO := [["savur", 1.0, 1.0], ["savur", 1.0, 1.0], ["sapla", 1.5, 1.2]]
const DUZEY := [
	{ad = "Apprentice", model = "cirak"},
	{ad = "Master", model = "usta"},
	{ad = "Legend", model = "efsane"},
]
enum { NORMAL, SALDIRI, YUVARLAN, IC, SERSEM, OLU }

var duzey := 1
var sicak := 1.0
var duello: Duello
var dunya: Dunya
var kat := []                      # [{w, b, n}]
var durum := NORMAL
var t := 0.0
var p := Vector2.ZERO
var v := Vector2.ZERO
var itil := Vector2.ZERO
var bak := Vector2.LEFT
var yuv_yon := Vector2.LEFT
var can := 100.0
var dayan := 90.0
var bekle := 0.0
var yenil := 0.0
var kombo := 0
var kombo_t := 0.0
var adim := 0
var agir := false
var vurdu := false
var testi := 1
var tampon := 0
var tampon_t := 0.0
var isaret := 1.0
var dalga := []                    # [{p, v, t, vurdu}]
var son := [0, 0]
var alis := PackedFloat32Array([0, 0, 0, 0, 0])
var sure := 0.0
var gec := []                      # oyuncunun son görüntüleri, yeniden eskiye
var _k := 0
var _yon := Vector2.ZERO
var _nis := Vector2.ZERO
var _u := Vector2.RIGHT
var _basladi := false

func kur(duzey_: int) -> YzRakip:
	duzey = clampi(duzey_, 0, DUZEY.size() - 1)
	kurucu = true
	bagli = true
	harita = ARENA
	yukle("res://assets/ai/duello_%s.json" % DUZEY[duzey].model)
	return self

func yukle(yol: String) -> void:
	var m = JSON.parse_string(FileAccess.get_file_as_string(yol))
	kat = []
	sicak = m.sicak
	for k in m.kat: kat.append({w = PackedFloat32Array(k.w), b = PackedFloat32Array(k.b)})

func kapat() -> void: bagli = false
func _process(_d: float) -> void: pass

func _de(m: Array) -> void: if bagli: geldi.emit(m)

func yolla(m: Array) -> void:
	if not bagli: return
	match m[0]:
		"m": _de.call_deferred(["m", Duello.SURUM, Dil.c(DUZEY[duzey].ad), {bas = 3, pelerin = 6, atki = 0, ten = 2, sac = 1, goz = 1}, "kilic"])
		"h": _de.call_deferred(["h"])
		"t": sifirla()
		"r": _de.call_deferred(["r"])
		"v": _vuruldum(float(m[1]), Vector2(m[2], m[3]), bool(m[4]))

func sifirla() -> void:
	duello = get_parent()
	dunya = duello.ana.dunya
	durum = NORMAL
	t = 0.0
	v = Vector2.ZERO
	itil = Vector2.ZERO
	can = 100.0
	dayan = 90.0
	bekle = 0.0
	yenil = 0.0
	kombo = 0
	kombo_t = 0.0
	adim = 0
	agir = false
	vurdu = false
	testi = 1
	tampon = 0
	tampon_t = 0.0
	dalga.clear()
	son = [0, 0]
	alis.fill(0)
	sure = 0.0
	gec.clear()
	_k = 0
	_basladi = false

func _vuruldum(n: float, itme: Vector2, kritik: bool) -> void:
	if durum == OLU or not _basladi: return
	var kacti := durum == YUVARLAN
	if yenil > 0:
		_de(["y", 0.0, kritik, kacti])
		return
	yenil = 0.45
	can = maxf(0, can - n)
	itil = itme
	_gec(SERSEM)
	_de(["y", ceilf(n), kritik, kacti])
	if can <= 0:
		durum = OLU
		_de.call_deferred(["o"])

func _gec(d: int) -> void:
	durum = d
	t = 0.0
	vurdu = false

func _physics_process(delta: float) -> void:
	if not is_instance_valid(dunya) or not bagli: return
	if duello.durum != Duello.DOVUS:
		if not _basladi and is_instance_valid(duello.rakip): p = duello.rakip.position
		if _basladi and durum != OLU:                    # raunt bitti: olduğu yerde dursun
			v = Vector2.ZERO
			_konum()
		return
	if durum == OLU: return
	_basladi = true
	if _k % KARE == 0: _karar()
	_kare(delta, son[0] if _k % KARE == 0 else 0)
	if _k % 2 == 0: _konum()
	_k += 1

func _konum() -> void: _de(["d", p.x, p.y, v.x, v.y, bak.angle(), durum, can])

# --- karar ---
func _gor() -> PackedFloat32Array:
	var o: Oyuncu = dunya.oyuncu
	var r := PackedFloat32Array([o.position.x, o.position.y, o.velocity.x, o.velocity.y, o.bakis.x, o.bakis.y, 0, 0, 0, 0, 0, minf(o.t, 1.5), float(o.agir and o.durum == SALDIRI), Oyun.can, Oyun.testi, 0, 0, 0, 0])
	r[6 + mini(o.durum, 4)] = 1
	var en: Mermi
	for m in dunya.ust.get_children():
		if m is Mermi and m.ne == "dalga" and not m.gorsel and not m.is_queued_for_deletion() and m.omur > 0 and (en == null or m.omur > en.omur): en = m
	if en:                                               # dalga gövde hizasında uçar, konumlar ayak hizasında
		var d := en.position + Vector2(0, 6) - o.position
		r[15] = d.x
		r[16] = d.y
		r[17] = 1
		r[18] = en.omur
	return r

func _karar() -> void:
	var g := _gor()
	if gec.is_empty(): for i in GECIKME + 3: gec.append(g)
	else:
		sure = minf(sure + KARE / 60.0, 50)      # eğitimde raunt 60 sn idi; uzayan raunt tanıdık kalsın
		gec.push_front(g)
		gec.pop_back()
		for i in 5: alis[i] = alis[i] * 0.985 + 0.06 * gec[GECIKME][6 + i] * (0.25 if i == 0 else 1.0)
	var y := ileri(gozlem())
	var e := []
	var bas := 0
	for n: int in EYLEM:
		e.append(_sec(y, bas, n))
		bas += n
	_uygula(e)

func _uygula(e: Array) -> void:
	var o: PackedFloat32Array = gec[GECIKME]
	_yon = _u.rotated((e[0] - 1) * PI / 4) if e[0] > 0 else Vector2.ZERO
	_nis = Vector2(o[0], o[1]) + Vector2(o[2], o[3]) * ONE[e[2]] - p
	son = [e[1], son[0]]

func _sec(y: PackedFloat32Array, bas: int, n: int) -> int:
	var en := -INF
	var hangi := 0
	for i in n:
		var d := y[bas + i] / sicak - log(-log(clampf(randf(), 1e-9, 1 - 1e-7)))
		if d > en:
			en = d
			hangi = i
	return hangi

func _acik(q: Vector2) -> bool: return not dunya.duvar_mi(q)

func gozlem() -> PackedFloat32Array:
	var o: PackedFloat32Array = gec[GECIKME]
	var e: PackedFloat32Array = gec[GECIKME + 2]
	var op := Vector2(o[0], o[1])
	var uz := op.distance_to(p)
	_u = (op - p) / maxf(uz, 1e-6)
	var x := PackedFloat32Array([uz / 100, minf(uz / 40, 2)])
	var c := func(a: Vector2) -> void:
		x.append(a.dot(_u))
		x.append(_u.cross(a))
	c.call(v / 100)
	c.call(bak)
	for i in 5: x.append(float(durum == i))
	var kw := 0.0
	for d in dalga: kw = maxf(kw, d.t)
	x.append_array([minf(t, 1), float(agir and durum == SALDIRI), float(vurdu), can / 100, dayan / 90, float(dayan <= 0), clampf(bekle, 0, 1), yenil * 2, testi, maxf(kombo_t, 0), float(kombo == 0), float(kombo == 1), float(kombo == 2), kw])
	c.call(Vector2(o[2], o[3]) / 100)
	c.call(Vector2(o[4], o[5]))
	x.append_array(o.slice(6, 13))
	x.append_array([o[13] / 100, o[14]])
	c.call((op - Vector2(e[0], e[1])) / 30)
	x.append_array(e.slice(6, 12))
	c.call((op + Vector2(o[15], o[16]) - p) / 100 * o[17])
	x.append_array([o[17], o[18]])
	for i in 8:
		var y := _u.rotated(i * PI / 4)
		x.append(0.5 * float(_acik(p + y * 24)) + 0.5 * float(_acik(p + y * 56)))
	for k in 2: for i in 5: x.append(float(son[k] == i))
	x.append_array(alis)
	x.append(sure / 60)
	c.call((dunya.boss_alani.get_center() - p) / 150)
	x.append((o[13] - can) / 100)
	return x

func ileri(x: PackedFloat32Array) -> PackedFloat32Array:
	for i in kat.size():
		var w: PackedFloat32Array = kat[i].w
		var y: PackedFloat32Array = kat[i].b.duplicate()
		var n := x.size()
		var h := 0
		for j in y.size():
			var s := 0.0
			for q in n: s += w[h + q] * x[q]
			h += n
			y[j] = tanh(y[j] + s) if i < kat.size() - 1 else y[j] + s
		x = y
	return x

# --- kurallar: Oyuncu'nun kılıçlı hali ---
func _bos(q: Vector2) -> bool:
	return _acik(q + Vector2(-4.5, -8.5)) and _acik(q + Vector2(4.5, -8.5)) and _acik(q + Vector2(-4.5, 0.5)) and _acik(q + Vector2(4.5, 0.5))

func _yuru(h: Vector2, d: float) -> void:
	v = h + itil
	itil = itil.move_toward(Vector2.ZERO, 620 * d)
	if _bos(p + Vector2(v.x * d, 0)): p.x += v.x * d
	if _bos(p + Vector2(0, v.y * d)): p.y += v.y * d

func _kare(d: float, tus: int) -> void:
	t += d
	yenil = maxf(0, yenil - d)
	tampon_t -= d
	kombo_t -= d
	bekle -= d
	if bekle <= 0 and durum != SALDIRI: dayan = minf(90, dayan + 42 * d)
	if tus > 0:
		tampon = tus
		tampon_t = 0.22
	var nb := _nis.normalized() if _nis.length() > 2 else bak
	match durum:
		NORMAL:
			bak = nb
			_yuru(_yon * 88, d)
			if not _basla(nb) and tampon == 4 and tampon_t > 0:
				tampon = 0
				if testi > 0:
					testi -= 1
					_gec(IC)
		SALDIRI:
			var hazir: float = 0.09 * (2.4 if agir else KOMBO[adim][2])
			_yuru(_yon * 88 * 0.28 + (bak * (150.0 if agir else 95.0) if t > hazir and t < hazir + 0.09 else Vector2.ZERO), d)
			if t >= hazir and not vurdu:
				vurdu = true
				_vur()
			if t >= hazir + 0.12 and _basla(nb): pass
			elif t >= hazir + 0.12 + 0.15 * (1.4 if agir else 1.0): _gec(NORMAL)
		YUVARLAN:
			_yuru(yuv_yon * Oyuncu.YUVARLAN_HIZ * (1 - 0.55 * t / Oyuncu.YUVARLAN_SURE), d)
			if t >= Oyuncu.YUVARLAN_SURE: _gec(NORMAL)
		IC:
			_yuru(_yon * 88 * 0.35, d)
			if t >= 0.75: _gec(NORMAL)
			elif t >= 0.45 and not vurdu:
				vurdu = true
				can = minf(100, can + 45)
				dunya.parca(p + Vector2(0, -6), Color("fff0a0"), 14, -30)
				dunya.sayi(p + Vector2(0, -6), "+45", Color("9fe07a"))
		SERSEM:
			_yuru(Vector2.ZERO, d)
			if t > 0.28: _gec(NORMAL)
	_dalgalar(d)

func _basla(nb: Vector2) -> bool:
	if tampon_t <= 0 or tampon not in [1, 2, 3]: return false
	var ne := tampon
	tampon = 0
	if dayan <= 0: return false
	bekle = 0.5
	if ne == 3:
		yuv_yon = _yon if _yon != Vector2.ZERO else -bak
		dayan = maxf(-15, dayan - 22)
		yenil = Oyuncu.YUVARLAN_SURE * 0.78
		_gec(YUVARLAN)
		_konum()
		return true
	bak = nb
	agir = ne == 2
	if not agir:
		kombo = (kombo + 1) % 3 if kombo_t > 0 else 0
		adim = kombo
	else: adim = 0
	dayan = maxf(-15, dayan - (25.2 if agir else 14.0))
	isaret = -isaret
	_gec(SALDIRI)
	_konum()
	_de(["s", "dalga" if agir else KOMBO[adim][0], 1.0 if agir else KOMBO[adim][2], agir, bak.angle(), isaret])
	return true

func _vur() -> void:
	kombo_t = 0.75
	if agir: dalga.append({p = p, v = bak * 250, t = 0.65, vurdu = false})
	var o: Oyuncu = dunya.oyuncu
	var f := o.position - p
	var L := f.length()
	var sap := not agir and adim == 2
	if L - 6 > 32 * (1.15 if agir or sap else 1.0): return
	if L > 10 and absf(rad_to_deg(bak.angle_to(f))) > (44.0 if sap else 115.0) * 0.5 + rad_to_deg(asin(clampf(6 / maxf(L, 0.1), 0, 1))): return
	_isabet(15 * (1.7 if agir else KOMBO[adim][1]) * randf_range(0.92, 1.08), f.normalized() * (135 if agir else 90))

func _isabet(n: float, itme: Vector2) -> void:
	if duello.durum == Duello.DOVUS: _de(["v", snappedf(n * Duello.HASAR, 0.1), itme.x, itme.y, false])

func _dalgalar(d: float) -> void:
	for w in dalga.duplicate():
		w.p += w.v * d
		w.t -= d
		if w.t <= 0 or not _acik(w.p + Vector2(0, -2)): dalga.erase(w)
		elif not w.vurdu and w.p.distance_to(dunya.oyuncu.position) < 30:
			w.vurdu = true
			_isabet(17.85, w.v.normalized() * 60)
