extends BossOzel
## Tufan: yükselen ve çekilen su, beş yüksek taş adası, süpüren dalga, girdap ve suyu yakan yıldırım.

const ADALAR: Array[Rect2i] = [
	Rect2i(8, 6, 4, 3),
	Rect2i(2, 2, 3, 3),
	Rect2i(15, 2, 3, 3),
	Rect2i(2, 10, 3, 3),
	Rect2i(15, 10, 3, 3),
]
const KAL: float = 3.0
const DONGU_1: float = 14.0
const DONGU_2: float = 11.0
const DALGA_UYARI: float = 0.9
const DALGA_HIZ: float = 130.0
const DALGA_KALIN: float = 16.0
const DALGA_ACIK: float = 60.0
const GIRDAP_UYARI: float = 0.8
const GIRDAP_SURE: float = 3.0
const GIRDAP_R: float = 80.0
const GIRDAP_CEK: float = 46.0
const YILDIRIM_UYARI: float = 0.9

var su: float = 0.0
var su_faz: float = 0.0
var _yukseliyor: bool = true
var _son_evre: int = 1
var _esik: Dictionary = {}
var _sulu_kume: Dictionary = {}
var _uyari_kume: Dictionary = {}
var _maske_kirli: bool = false
var _maske_bekle: float = 0.0
var _tam_suda_t: float = 0.0
var dalgalar: Array = []
var girdaplar: Array = []
var _yildirim_durum: int = 0
var _yildirim_t: float = 0.0

func kur() -> void:
	hamle = {
		dalga = {evre = 1, bekle = 9.0},
		girdap = {evre = 1, bekle = 12.0},
		yildirim = {evre = 2, bekle = 13.0},
	}

func basla(ad: String) -> void:
	match ad:
		"dalga":
			boss._hazirlan()
			_dalga_kur()
			boss._adim(DALGA_UYARI, func():
				boss.poz = 2
				Ses.cal("agir", -4)
				dunya.sars(4.0))
			boss._bitir(DALGA_UYARI + 1.8, 1.0)
		"girdap":
			boss._hazirlan()
			var p: Vector2 = icerde(dunya.hedef() + Vector2.from_angle(randf() * TAU) * randf_range(16.0, 36.0), 32.0)
			girdaplar.append({p = p, t = 0.0, hasar_t = 0.0})
			boss._adim(GIRDAP_UYARI, func():
				boss.poz = 2
				Ses.cal("buyu", -6))
			boss._bitir(2.2, 1.1)
		"yildirim":
			boss._hazirlan()
			Ses.cal("kukre", -4, 0.05)
			if su < 0.3:
				_yildirim_durum = 1
			else:
				_yildirim_durum = 2
				_yildirim_t = YILDIRIM_UYARI
			boss._bitir(2.6, 1.2)

func _ada_mi(a: Vector2i) -> bool:
	for r: Rect2i in ADALAR:
		if r.has_point(a): return true
	return false

func _esik_kur() -> void:
	if not _esik.is_empty() or not dunya.arena: return
	var boy: Vector2i = dunya.arena.boy
	for y: int in boy.y:
		for x: int in boy.x:
			var a: Vector2i = Vector2i(x, y)
			if _ada_mi(a): continue
			if not dunya.z.yurunur(dunya.arena.bas + a): continue
			var kenar: int = mini(mini(x, boy.x - 1 - x), mini(y, boy.y - 1 - y))
			_esik[a] = (float(kenar) + 0.5) / 8.0

func sulu(h: Vector2i) -> bool:
	if not is_instance_valid(boss) or boss.oldu or not is_instance_valid(dunya) or not dunya.arena:
		return false
	return _sulu_kume.has(h - dunya.arena.bas)

func yuruyus() -> float:
	if not is_instance_valid(boss) or boss.oldu or not dunya.oyuncu:
		return 1.0
	return 0.6 if sulu(dunya.hucre(dunya.oyuncu.position)) else 1.0

func isle(delta: float) -> void:
	_esik_kur()
	_su_guncelle(delta)
	_dalgalar_isle(delta)
	_girdaplar_isle(delta)
	_yildirim_isle(delta)

func _su_guncelle(delta: float) -> void:
	var dongu: float = DONGU_2 if boss.evre == 2 else DONGU_1
	var cikis: float = (dongu - KAL) * 0.5
	if _son_evre != boss.evre:
		var eski: float = DONGU_2 if _son_evre == 2 else DONGU_1
		su_faz = su_faz * (dongu / eski)
		_son_evre = boss.evre
	var hiz_yuksel: float = 0.0
	if _yildirim_durum == 1:
		su = move_toward(su, 0.5, 1.2 * delta)
		_yukseliyor = true
		hiz_yuksel = 1.2
		if su >= 0.5:
			su_faz = su * cikis
			_yildirim_durum = 2
			_yildirim_t = YILDIRIM_UYARI
			Ses.cal("uyari", -6)
	elif boss.evre == 1 and saat < 5.0:
		su = 0.0
		su_faz = 0.0
		_yukseliyor = false
	else:
		su_faz = fmod(su_faz + delta, dongu)
		if su_faz < cikis:
			su = su_faz / cikis
			_yukseliyor = true
			hiz_yuksel = 1.0 / cikis
		elif su_faz < cikis + KAL:
			su = 1.0
			_yukseliyor = false
		else:
			su = 1.0 - (su_faz - cikis - KAL) / cikis
			_yukseliyor = false
	var uyari_su: float = su + hiz_yuksel
	var ilk_uyari: bool = boss.evre == 1 and saat >= 4.0 and saat < 5.0 and _yildirim_durum != 1
	if ilk_uyari: uyari_su = 1.0 / cikis
	var yeni_kume: Dictionary = {}
	var degisti: bool = false
	_uyari_kume.clear()
	for a: Vector2i in _esik:
		var e: float = _esik[a]
		if su >= e:
			yeni_kume[a] = true
			if not _sulu_kume.has(a): degisti = true
		elif (_yukseliyor or ilk_uyari) and e <= uyari_su:
			_uyari_kume[a] = true
	if not degisti and yeni_kume.size() != _sulu_kume.size():
		degisti = true
	_sulu_kume = yeni_kume
	if degisti: _maske_kirli = true
	_maske_bekle = maxf(0.0, _maske_bekle - delta)
	if _maske_kirli and _maske_bekle <= 0.0:
		_maske_kirli = false
		_maske_bekle = 0.2
		if dunya.gorsel: dunya.gorsel.maskele()
	# tam yükseklikte suda 2 sn sonra her 1 sn hasar
	if dunya.oyuncu and not dunya.oyuncu.oldu and su >= 0.999 and sulu(dunya.hucre(dunya.oyuncu.position)):
		_tam_suda_t += delta
		if _tam_suda_t > 2.0:
			if dunya.oyuncu.hasar_al(5.0 * boss.guc, dunya.oyuncu.merkez() + Vector2(randf_range(-1.0, 1.0), 1.0), 20.0):
				_tam_suda_t = 1.0
	else:
		_tam_suda_t = 0.0

func _dalga_kur() -> void:
	var alan: Rect2 = dunya.boss_alani
	var yonler: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]
	var yon: Vector2 = yonler.pick_random()
	var yatay: bool = absf(yon.x) > 0.5
	var uzunluk: float = alan.size.x if yatay else alan.size.y
	var cap_bas: float = alan.position.y if yatay else alan.position.x
	var cap_son: float = alan.end.y if yatay else alan.end.x
	var acik: float = randf_range(cap_bas + 64.0, cap_son - 64.0)
	dalgalar.append({yon = yon, konum = 0.0, uzunluk = uzunluk, cap_bas = cap_bas, cap_son = cap_son, acik = acik, t = 0.0, vurdu = false})

func _dalga_band(d: Dictionary) -> Array:
	var alan: Rect2 = dunya.boss_alani
	var yon: Vector2 = d.yon
	var k: float = DALGA_KALIN if d.t < DALGA_UYARI else float(d.konum)
	if yon.x > 0.5: return [alan.position.x + k - DALGA_KALIN, alan.position.x + k, true]
	if yon.x < -0.5: return [alan.end.x - k, alan.end.x - k + DALGA_KALIN, true]
	if yon.y > 0.5: return [alan.position.y + k - DALGA_KALIN, alan.position.y + k, false]
	return [alan.end.y - k, alan.end.y - k + DALGA_KALIN, false]

func _dalgalar_isle(delta: float) -> void:
	for d: Dictionary in dalgalar.duplicate():
		d.t += delta
		if d.t < DALGA_UYARI: continue
		d.konum += DALGA_HIZ * delta
		var band: Array = _dalga_band(d)
		if dunya.oyuncu and not dunya.oyuncu.oldu and not d.vurdu:
			var p: Vector2 = dunya.oyuncu.position
			var eksen: float = p.x if band[2] else p.y
			var cap: float = p.y if band[2] else p.x
			if eksen >= band[0] - 4.0 and eksen <= band[1] + 4.0 and absf(cap - float(d.acik)) > DALGA_ACIK * 0.5:
				if dunya.oyuncu.hasar_al(16.0 * boss.guc, dunya.oyuncu.merkez() - d.yon * 20.0, 240.0):
					d.vurdu = true
		if d.konum > float(d.uzunluk) + DALGA_KALIN:
			dalgalar.erase(d)

func _girdaplar_isle(delta: float) -> void:
	for g: Dictionary in girdaplar.duplicate():
		g.t += delta
		if g.t >= GIRDAP_UYARI + GIRDAP_SURE:
			girdaplar.erase(g)
			continue
		if g.t < GIRDAP_UYARI: continue
		g.hasar_t -= delta
		if not dunya.oyuncu or dunya.oyuncu.oldu: continue
		var fark: Vector2 = g.p - dunya.oyuncu.position
		var uzak: float = fark.length()
		if uzak < GIRDAP_R and uzak > 3.0:
			var yon: Vector2 = fark / uzak
			if dunya.oyuncu.itilme.length() <= GIRDAP_CEK:
				dunya.oyuncu.itilme = (dunya.oyuncu.itilme + yon * 900.0 * delta).limit_length(GIRDAP_CEK)
		if uzak < 18.0 and g.hasar_t <= 0.0:
			if dunya.oyuncu.hasar_al(14.0 * boss.guc, g.p, 160.0):
				g.hasar_t = 0.7

func _yildirim_isle(delta: float) -> void:
	if _yildirim_durum != 2: return
	_yildirim_t -= delta
	if _yildirim_t <= 0.0:
		_yildirim_cak()

func _yildirim_cak() -> void:
	_yildirim_durum = 0
	_yildirim_t = 0.0
	Ses.cal("sarsinti", -2)
	dunya.sars(8.0)
	dunya.cakis(boss.merkez(), Color("fff4a8"), 2.8, 2.6, 0.35)
	dunya.halka(boss.merkez(), 96.0, Color("fff4a8"))
	dunya.parca(boss.merkez(), Color("fff8d0"), 24, -40)
	if dunya.oyuncu and not dunya.oyuncu.oldu and sulu(dunya.hucre(dunya.oyuncu.position)):
		dunya.oyuncu.hasar_al(22.0 * boss.guc, boss.merkez(), 120.0)
	if dunya.arena:
		var ornek: Array = _sulu_kume.keys()
		var bas: Vector2 = Vector2(dunya.arena.bas) * 16.0
		for i: int in mini(10, ornek.size()):
			var a: Vector2i = ornek.pick_random()
			dunya.parca(bas + Vector2(a) * 16.0 + Vector2(8.0, 8.0), Color("fff6b0"), 4, -50)
	boss.sersemle(1.2)

func iptal() -> void:
	dalgalar.clear()
	girdaplar.clear()
	_yildirim_durum = 0
	_yildirim_t = 0.0
	if is_instance_valid(boss):
		if boss.govde:
			boss.govde.visible = true
			boss.govde.modulate.a = 1.0
		if boss.oldu:
			su = 0.0
			su_faz = 0.0
			_sulu_kume.clear()
			_uyari_kume.clear()
			_tam_suda_t = 0.0
			_maske_kirli = false
			if is_instance_valid(dunya) and dunya.gorsel:
				dunya.gorsel.maskele()

func temiz() -> bool:
	return dalgalar.is_empty() and girdaplar.is_empty() and _yildirim_durum == 0

func _draw() -> void:
	if not is_instance_valid(dunya) or not dunya.arena: return
	var bas: Vector2 = Vector2(dunya.arena.bas) * 16.0
	# su hücreleri ve köpük uyarıları
	if not boss.oldu:
		var su_renk: Color = Color(0.12, 0.3, 0.42, 0.45)
		var yildirim_uyari: bool = _yildirim_durum == 2
		var titrek: float = 0.35 + 0.35 * sin(saat * 38.0)
		for a: Vector2i in _sulu_kume:
			var r: Rect2 = Rect2(bas + Vector2(a) * 16.0, Vector2(16.0, 16.0))
			draw_rect(r, su_renk)
			var kay: float = 2.0 * sin(saat * 2.6 + float(a.x) * 1.1 + float(a.y) * 0.7)
			draw_line(r.position + Vector2(2.0 + kay, 5.0), r.position + Vector2(7.0 + kay, 5.0), Color(0.85, 0.94, 1.0, 0.32), 1.0)
			if yildirim_uyari:
				draw_rect(r, Color(1.0, 0.96, 0.65, 0.12 + titrek * (0.55 + 0.45 * sin(saat * 9.0 + a.x * 0.8 - a.y * 0.6))))
		var kopuk_a: float = 0.45 + 0.3 * sin(saat * 10.0)
		for a: Vector2i in _uyari_kume:
			var p: Vector2 = bas + Vector2(a) * 16.0
			draw_rect(Rect2(p, Vector2(16.0, 16.0)), Color(0.55, 0.85, 1.0, kopuk_a * 0.28))
			for i in 3:                                    # suyun gireceği yerde köpük
				var kx: float = fposmod(a.x * 7.3 + a.y * 5.1 + i * 5.7 + sin(saat * 2.0 + i + a.x) * 1.5, 15.0)
				var ky: float = fposmod(a.x * 3.7 + a.y * 9.1 + i * 6.3, 15.0)
				draw_rect(Rect2(p + Vector2(kx, ky).floor(), Vector2(2.0, 1.0)), Color(0.9, 0.98, 1.0, kopuk_a + 0.2))
	# beş yüksek taş adasının kenarları
	var ada_renk: Color = Color(0.84, 0.91, 0.96, 0.15 + 0.45 * su)
	for ada: Rect2i in ADALAR:
		var r: Rect2 = Rect2(bas + Vector2(ada.position) * 16.0, Vector2(ada.size) * 16.0)
		draw_rect(r, ada_renk, false, 1.0)
	# girdaplar
	for g: Dictionary in girdaplar:
		var gp: Vector2 = g.p
		if g.t < GIRDAP_UYARI:
			var o: float = 0.25 + 0.2 * sin(saat * 18.0)
			draw_circle(gp, GIRDAP_R, Color(0.25, 0.65, 0.85, 0.14))
			draw_arc(gp, GIRDAP_R, 0.0, TAU, 36, Color(0.7, 0.92, 1.0, o + 0.25), 1.5)
			draw_circle(gp, 14.0, Color(0.1, 0.3, 0.5, 0.35))
		else:
			draw_circle(gp, GIRDAP_R, Color(0.08, 0.28, 0.45, 0.2))
			draw_arc(gp, GIRDAP_R, 0.0, TAU, 36, Color(0.65, 0.9, 1.0, 0.5), 1.0)
			for i: int in 4:
				var aci: float = saat * 5.0 + TAU * float(i) / 4.0
				draw_arc(gp, 24.0 + float(i) * 14.0, aci, aci + 1.9, 18, Color(0.85, 0.95, 1.0, 0.58), 1.5)
			draw_circle(gp, 16.0, Color(0.04, 0.1, 0.2, 0.7))
	# dalgalar
	for d: Dictionary in dalgalar:
		var band: Array = _dalga_band(d)
		var b0: float = band[0]
		var b1: float = band[1]
		var yatay: bool = band[2]
		var acik_bas: float = float(d.acik) - DALGA_ACIK * 0.5
		var acik_son: float = float(d.acik) + DALGA_ACIK * 0.5
		var parcalar: Array = [
			[float(d.cap_bas), acik_bas],
			[acik_son, float(d.cap_son)],
		]
		var uyari: bool = d.t < DALGA_UYARI
		var govde_r: Color = Color(0.6, 0.9, 1.0, 0.28 + 0.18 * sin(saat * 18.0)) if uyari else Color(0.12, 0.42, 0.65, 0.78)
		var kenar_r: Color = Color(0.95, 0.99, 1.0, 0.85)
		for pr: Array in parcalar:
			var c0: float = pr[0]
			var c1: float = pr[1]
			if c1 <= c0: continue
			var rect: Rect2 = Rect2(b0, c0, b1 - b0, c1 - c0) if yatay else Rect2(c0, b0, c1 - c0, b1 - b0)
			draw_rect(rect, govde_r)
			if uyari:
				draw_rect(rect, kenar_r, false, 1.0)
			else:
				var yon: Vector2 = d.yon
				if yatay:
					var lx: float = b1 if yon.x > 0.0 else b0
					draw_line(Vector2(lx, c0), Vector2(lx, c1), kenar_r, 2.5)
				else:
					var ly: float = b1 if yon.y > 0.0 else b0
					draw_line(Vector2(c0, ly), Vector2(c1, ly), kenar_r, 2.5)
