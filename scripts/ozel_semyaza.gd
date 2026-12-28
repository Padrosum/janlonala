extends BossOzel
## Semyaza: zincirli gözcü melek. Zincir atışı (sütuna dolanınca sersemler), savurma, gözcü ışınları, kırık halkalar.

const ZINCIR_UZ := 190.0
const ZINCIR_HIZ := 760.0
const ZINCIR_UYARI := 0.6
const CEK_SURE := 0.3
const SAVURMA_UYARI := 0.7
const SAVURMA_SURE := 2.2
const SAVURMA_IC := 30.0
const SAVURMA_DIS := 95.0
const SAVURMA_BOY := 90.0
const GOZCU_ARA := 0.45
const GOZCU_UYARI := 0.7
const HALKA_UYARI := 0.65
const HALKA_ARA := 0.75
const HALKA_HIZ := 90.0
const HALKA_ACIK := deg_to_rad(50.0)
const HALKA_MAX_R := 260.0

var zincir_d: Dictionary = {}
var darbe_t: Tehlike = null
var savurma_d: Dictionary = {}
var gozcu_liste: Array = []          # {s: Sprite2D, p: Vector2, t: float, ates: bool}
var gozcu_plan: Dictionary = {}
var halkalar: Array = []             # {merkez: Vector2, r: float, acik: float, vurdu: bool}
var halka_plan: Dictionary = {}

func kur() -> void:
	material = dunya.parlak
	hamle = {
		zincir = {evre = 1, bekle = 7.0, uzak = [60, 400]},
		savurma = {evre = 1, bekle = 9.0},
		gozculer = {evre = 2, bekle = 16.0},
		kirik_halka = {evre = 2, bekle = 14.0},
	}

func basla(ad: String) -> void:
	match ad:
		"zincir": _b_zincir()
		"savurma": _b_savurma()
		"gozculer": _b_gozculer()
		"kirik_halka": _b_kirik_halka()

func _b_zincir() -> void:
	var bas: Vector2 = boss.merkez()
	var yon: Vector2 = boss._yon()
	var k: float = 1.2 if boss.evre == 2 else 1.0
	boss._hazirlan()
	dunya.cizgi_uyari(bas, bas + yon * ZINCIR_UZ, 16.0, ZINCIR_UYARI / k)
	zincir_d = {faz = "uyari", bas = bas, yon = yon, uz = 0.0, t = 0.0, hedef_p = Vector2.ZERO, cek_bas = Vector2.ZERO, darbe = false}
	boss._adim(ZINCIR_UYARI, func():
		if zincir_d.is_empty(): return
		boss.poz = 2
		Ses.cal("savur", -3)
		zincir_d.faz = "uzan"
		zincir_d.bas = boss.merkez()
		zincir_d.uz = 0.0
		zincir_d.t = 0.0)
	boss._bitir(2.3, 1.0)

func _b_savurma() -> void:
	var yon_isaret: float = -1.0 if randf() < 0.5 else 1.0
	var bas_aci: float = boss._yon().angle()
	boss._hazirlan()
	savurma_d = {faz = "uyari", t = 0.0, bas_aci = bas_aci, aci = bas_aci, yon = yon_isaret}
	boss._bitir(3.6, 1.1)

func _b_gozculer() -> void:
	boss._hazirlan()
	var a: Rect2 = dunya.boss_alani
	var o: Vector2 = a.get_center()
	var aday: Array = [
		Vector2(o.x, a.position.y + 28.0),
		Vector2(a.end.x - 24.0, o.y),
		Vector2(o.x, a.end.y - 24.0),
		Vector2(a.position.x + 24.0, o.y),
	]
	var noktalar: Array = []
	var bas_i: int = randi() % 4
	for i in 4:
		var p: Vector2 = aday[(bas_i + i) % 4]
		if dunya.duvar_mi(p): p = icerde(p, 40.0)
		noktalar.append(p)
	gozcu_plan = {sayac = 0, t = 0.25, noktalar = noktalar}
	boss._adim(0.6, func(): boss.poz = 2)
	boss._bitir(3.6, 1.1)

func _b_kirik_halka() -> void:
	boss._hazirlan()
	halka_plan = {faz = "uyari", sayac = 0, t = HALKA_UYARI, onceki_acik = boss._yon().angle(), merkez = boss.merkez()}
	boss._bitir(3.2, 1.2)

func isle(delta: float) -> void:
	_isle_zincir(delta)
	_isle_savurma(delta)
	_isle_gozcu(delta)
	_isle_halka(delta)

func _giris_mesafe(bas: Vector2, yon: Vector2, hedef: Vector2, r: float, min_d: float, max_d: float) -> float:
	var fark: Vector2 = hedef - bas
	var proj: float = fark.dot(yon)
	var dik: float = absf(fark.cross(yon))
	if dik > r: return -1.0
	var yarim: float = sqrt(maxf(0.0, r * r - dik * dik))
	var giris: float = proj - yarim
	var cikis: float = proj + yarim
	if cikis < min_d or giris > max_d: return -1.0
	return maxf(min_d, giris)

func _isle_zincir(delta: float) -> void:
	if zincir_d.is_empty(): return
	var faz: String = zincir_d.faz
	if faz == "uyari":
		zincir_d.bas = boss.merkez()
		return
	if faz == "uzan":
		var bas: Vector2 = boss.merkez()
		var yon: Vector2 = zincir_d.yon
		zincir_d.bas = bas
		var eski: float = zincir_d.uz
		var yeni: float = minf(ZINCIR_UZ, eski + ZINCIR_HIZ * delta)
		var min_d: float = maxf(10.0, eski)
		# Önce sütun kontrolü: oyuncudan önce denk gelirse sersemler
		var sutun_d: float = 99999.0
		var sutun_p: Vector2 = Vector2.ZERO
		for h: Vector2i in dunya.z.sutunlar:
			var sm: Vector2 = Vector2(h) * 16.0 + Vector2(8.0, 8.0)
			var g: float = _giris_mesafe(bas, yon, sm, 12.0, min_d, yeni)
			if g >= 0.0 and g < sutun_d:
				sutun_d = g
				sutun_p = sm
		var o: Oyuncu = dunya.oyuncu
		var oyuncu_d: float = _giris_mesafe(bas, yon, o.merkez(), 12.0, min_d, yeni)
		if sutun_d < 99999.0 and (oyuncu_d < 0.0 or sutun_d <= oyuncu_d):
			dunya.parca(sutun_p, Color("e8d5a8"), 18, -20)
			dunya.halka(sutun_p, 18.0, Color("ffe08a"))
			dunya.sars(5.0)
			Ses.cal("agir", -3)
			boss.sersemle(2.0)
			return
		if oyuncu_d >= 0.0:
			if o.hasar_al(12.0 * boss.guc, bas, 0.0):
				var cek_yon: Vector2 = (o.global_position - boss.global_position).normalized()
				if cek_yon.length_squared() < 0.01: cek_yon = yon
				var hedef_p: Vector2 = icerde(boss.global_position + cek_yon * 32.0, 20.0)
				zincir_d.faz = "cek"
				zincir_d.t = 0.0
				zincir_d.cek_bas = o.position
				zincir_d.hedef_p = hedef_p
				zincir_d.uz = oyuncu_d
				dunya.sars(4.0)
				Ses.cal("agir", -6)
				return
		zincir_d.uz = yeni
		if yeni >= ZINCIR_UZ or dunya.duvar_mi(bas + yon * yeni):
			zincir_d.faz = "geri"
		return
	if faz == "cek":
		zincir_d.t += delta
		var k: float = clampf(float(zincir_d.t) / CEK_SURE, 0.0, 1.0)
		var o: Oyuncu = dunya.oyuncu
		if not o.oldu:
			var cek_bas: Vector2 = zincir_d.cek_bas
			var hedef_p: Vector2 = zincir_d.hedef_p
			var istenen: Vector2 = cek_bas.lerp(hedef_p, k)
			if not dunya.duvar_mi(istenen):
				o.position = istenen
		zincir_d.bas = boss.merkez()
		if k >= 1.0:
			var darbe_p: Vector2 = zincir_d.hedef_p
			darbe_t = dunya.tehlike(darbe_p, 36.0, 0.55, 16.0 * boss.guc)
			zincir_d = {}
		return
	if faz == "geri":
		zincir_d.bas = boss.merkez()
		zincir_d.uz = maxf(0.0, float(zincir_d.uz) - ZINCIR_HIZ * 0.9 * delta)
		if zincir_d.uz <= 2.0:
			zincir_d = {}

func _isle_savurma(delta: float) -> void:
	if savurma_d.is_empty(): return
	savurma_d.t += delta
	var m: Vector2 = boss.merkez()
	if savurma_d.faz == "uyari":
		if savurma_d.t >= SAVURMA_UYARI:
			savurma_d.faz = "don"
			savurma_d.t = 0.0
			boss.poz = 2
			Ses.cal("savur", -2)
		return
	var once_t: float = float(savurma_d.t) - delta
	var k: float = minf(1.0, float(savurma_d.t) / SAVURMA_SURE)
	var bas_aci: float = savurma_d.bas_aci
	var yon: float = savurma_d.yon
	savurma_d.aci = bas_aci + yon * TAU * 2.0 * k
	if int(once_t * 2.2) != int(float(savurma_d.t) * 2.2):
		Ses.cal("savur", -6)
	var o: Oyuncu = dunya.oyuncu
	var op: Vector2 = o.merkez()
	var uzak: float = op.distance_to(m)
	if uzak > SAVURMA_IC and uzak < SAVURMA_DIS:
		var a_fark: float = absf(angle_difference((op - m).angle(), float(savurma_d.aci)))
		if a_fark < 0.22:
			o.hasar_al(15.0 * boss.guc, m, 220.0)
	if k >= 1.0:
		savurma_d = {}

func _isle_gozcu(delta: float) -> void:
	if not gozcu_plan.is_empty():
		gozcu_plan.t -= delta
		if float(gozcu_plan.t) <= 0.0:
			var idx: int = gozcu_plan.sayac
			var noktalar: Array = gozcu_plan.noktalar
			var p: Vector2 = noktalar[idx]
			_gozcu_cikar(p)
			gozcu_plan.sayac = idx + 1
			if gozcu_plan.sayac >= noktalar.size():
				gozcu_plan = {}
			else:
				gozcu_plan.t = GOZCU_ARA
	for g: Dictionary in gozcu_liste.duplicate():
		g.t += delta
		var s: Sprite2D = g.s
		if not is_instance_valid(s):
			gozcu_liste.erase(g)
			continue
		var t: float = g.t
		if t < 0.25:
			s.modulate.a = 0.4 * (t / 0.25)
		elif t < GOZCU_UYARI + 0.35:
			s.modulate.a = 0.4
		else:
			s.modulate.a = maxf(0.0, 0.4 * (1.0 - (t - GOZCU_UYARI - 0.35) / 0.4))
		if t >= GOZCU_UYARI + 0.75:
			s.queue_free()
			gozcu_liste.erase(g)

func _gozcu_cikar(p: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = boss.govde.texture
	s.hframes = boss.govde.hframes
	s.frame = 4
	s.offset = boss.govde.offset
	s.position = p
	s.modulate = Color(0.45, 0.72, 1.0, 0.0)
	var kaynak: Vector2 = p + Vector2(0.0, -16.0)
	var hedef_p: Vector2 = dunya.hedef()
	s.flip_h = hedef_p.x < p.x
	dunya.varlik.add_child(s)
	gozcu_liste.append({s = s, p = p, t = 0.0})
	dunya.isin(kaynak, (hedef_p - kaynak).angle(), 420.0, 9.0, GOZCU_UYARI, 16.0 * boss.guc)
	Ses.cal("uyari", -10)

func _isle_halka(delta: float) -> void:
	if not halka_plan.is_empty():
		halka_plan.merkez = boss.merkez()
		halka_plan.t -= delta
		if float(halka_plan.t) <= 0.0:
			if halka_plan.faz == "uyari":
				halka_plan.faz = "yay"
				boss.poz = 2
			_yeni_halka()
			halka_plan.sayac += 1
			if int(halka_plan.sayac) >= 3:
				halka_plan = {}
			else:
				halka_plan.t = HALKA_ARA
	var o: Oyuncu = dunya.oyuncu
	var op: Vector2 = o.merkez()
	for h: Dictionary in halkalar.duplicate():
		h.r += HALKA_HIZ * delta
		var hr: float = h.r
		var hm: Vector2 = h.merkez
		if not h.vurdu and o.yenilmez <= 0.0:
			var fark: Vector2 = op - hm
			var uzak: float = fark.length()
			if absf(uzak - hr) <= 7.0:
				if absf(angle_difference(fark.angle(), float(h.acik))) > HALKA_ACIK * 0.5:
					h.vurdu = true
					o.hasar_al(13.0 * boss.guc, hm, 140.0)
		if hr >= HALKA_MAX_R:
			halkalar.erase(h)

func _yeni_halka() -> void:
	var m: Vector2 = halka_plan.merkez
	var onceki: float = halka_plan.onceki_acik
	var acik: float = onceki
	if int(halka_plan.sayac) == 0:
		acik = boss._yon().angle() + randf_range(-0.9, 0.9)
	else:
		var sapma: float = randf_range(1.4, 2.7) * (-1.0 if randf() < 0.5 else 1.0)
		acik = wrapf(onceki + sapma, -PI, PI)
	halka_plan.onceki_acik = acik
	halkalar.append({merkez = m, r = 14.0, acik = acik, vurdu = false})
	Ses.cal("sarsinti", -5)
	dunya.sars(5.0)
	dunya.parca(m, Color("e8d5a8"), 14, -20)
	dunya.gorsel.dalga(m, 34.0)

func iptal() -> void:
	zincir_d = {}
	if is_instance_valid(darbe_t):
		darbe_t.queue_free()
	darbe_t = null
	savurma_d = {}
	for g: Dictionary in gozcu_liste:
		var s: Sprite2D = g.s
		if is_instance_valid(s): s.queue_free()
	gozcu_liste.clear()
	gozcu_plan = {}
	halkalar.clear()
	halka_plan = {}
	if is_instance_valid(boss) and is_instance_valid(boss.govde):
		boss.govde.visible = true
		boss.govde.modulate.a = 1.0
	queue_redraw()

func temiz() -> bool:
	return zincir_d.is_empty() and savurma_d.is_empty() and gozcu_liste.is_empty() and gozcu_plan.is_empty() and halkalar.is_empty() and halka_plan.is_empty()

func _zincir_ciz(bas: Vector2, son: Vector2) -> void:
	var fark: Vector2 = son - bas
	var uz: float = fark.length()
	if uz < 2.0: return
	var yon: Vector2 = fark / uz
	var aci: float = yon.angle()
	var n: int = int(uz / 7.0)
	for i in n:
		var p: Vector2 = bas + yon * (4.0 + i * 7.0)
		var kalin: bool = (i % 2) == 0
		var yari_u: float = 3.5 if kalin else 2.5
		var yari_g: float = 2.6 if kalin else 1.5
		var dik: Vector2 = yon.orthogonal()
		var pts := PackedVector2Array([
			p - yon * yari_u - dik * yari_g,
			p + yon * yari_u - dik * yari_g,
			p + yon * yari_u + dik * yari_g,
			p - yon * yari_u + dik * yari_g,
		])
		draw_colored_polygon(pts, Color("120c14"))
		var ic := PackedVector2Array([
			p - yon * (yari_u - 1.0) - dik * (yari_g - 0.8),
			p + yon * (yari_u - 1.0) - dik * (yari_g - 0.8),
			p + yon * (yari_u - 1.0) + dik * (yari_g - 0.8),
			p - yon * (yari_u - 1.0) + dik * (yari_g - 0.8),
		])
		draw_colored_polygon(ic, Color("d2c3a4") if kalin else Color("9893a2"))
	# Zincir ucu: kanca
	var ucu := PackedVector2Array([
		son + yon * 6.0,
		son - yon * 3.0 + Vector2.from_angle(aci + PI * 0.5) * 4.5,
		son - yon * 1.0,
		son - yon * 3.0 - Vector2.from_angle(aci + PI * 0.5) * 4.5,
	])
	draw_colored_polygon(ucu, Color("120c14"))
	draw_circle(son, 3.0, Color("f0e4c3"))

func _draw() -> void:
	if not is_instance_valid(boss): return
	# 1. Zincir
	if not zincir_d.is_empty():
		var faz: String = zincir_d.faz
		var bas: Vector2 = zincir_d.bas
		if faz == "uzan" or faz == "geri":
			var yon: Vector2 = zincir_d.yon
			_zincir_ciz(bas, bas + yon * float(zincir_d.uz))
		elif faz == "cek":
			_zincir_ciz(bas, dunya.oyuncu.merkez())
	# 2. Savurma
	if not savurma_d.is_empty():
		var m: Vector2 = boss.merkez()
		var orta_r: float = (SAVURMA_IC + SAVURMA_DIS) * 0.5
		var band_en: float = SAVURMA_DIS - SAVURMA_IC
		if savurma_d.faz == "uyari":
			var k: float = clampf(float(savurma_d.t) / SAVURMA_UYARI, 0.0, 1.0)
			draw_arc(m, orta_r, 0.0, TAU, 48, Color(1.0, 0.25, 0.14, 0.12 + 0.18 * k), band_en)
			draw_arc(m, SAVURMA_IC, 0.0, TAU, 32, Color(0.85, 0.95, 0.85, 0.55), 1.2)
			draw_arc(m, SAVURMA_DIS, 0.0, TAU, 48, Color(1.0, 0.3, 0.2, 0.8), 1.2)
			var ba: float = savurma_d.bas_aci
			var sy: float = savurma_d.yon
			draw_line(m + Vector2.from_angle(ba) * SAVURMA_IC, m + Vector2.from_angle(ba) * SAVURMA_BOY, Color(1.0, 0.9, 0.6, 0.85), 2.5)
			for i in 3:
				var a0: float = ba + sy * (0.25 + i * TAU / 3.0)
				var a1: float = a0 + sy * 0.95
				draw_arc(m, orta_r, a0, a1, 14, Color(1.0, 0.9, 0.55, 0.75), 2.0)
				var uc: Vector2 = m + Vector2.from_angle(a1) * orta_r
				var t_yon: Vector2 = Vector2.from_angle(a1 + sy * PI * 0.5)
				var ok_pts := PackedVector2Array([
					uc + t_yon * 6.0,
					uc - t_yon * 3.0 + t_yon.orthogonal() * 4.0,
					uc - t_yon * 3.0 - t_yon.orthogonal() * 4.0,
				])
				draw_colored_polygon(ok_pts, Color(1.0, 0.9, 0.55, 0.9))
		else:
			var aci: float = savurma_d.aci
			var sy: float = savurma_d.yon
			draw_arc(m, SAVURMA_IC, 0.0, TAU, 32, Color(0.85, 0.95, 0.85, 0.35), 1.0)
			draw_arc(m, SAVURMA_DIS, 0.0, TAU, 48, Color(1.0, 0.3, 0.2, 0.45), 1.0)
			for i in 10:                                   # sönerek uzayan iz
				var a0: float = aci - sy * 0.085 * i
				var a1: float = a0 - sy * 0.085
				draw_colored_polygon(PackedVector2Array([m + Vector2.from_angle(a0) * SAVURMA_IC, m + Vector2.from_angle(a0) * SAVURMA_DIS, m + Vector2.from_angle(a1) * SAVURMA_DIS, m + Vector2.from_angle(a1) * SAVURMA_IC]), Color(1.0, 0.7, 0.35, 0.3 * (1.0 - i / 10.0)))
			var y: Vector2 = Vector2.from_angle(aci)
			_zincir_ciz(m + y * 10.0, m + y * SAVURMA_BOY)
			draw_circle(m + y * SAVURMA_BOY, 5.5, Color("120c14"))
			draw_circle(m + y * SAVURMA_BOY, 4.0, Color("f0d8a0"))
	# 3. Kırık halkalar
	if not halka_plan.is_empty() and halka_plan.faz == "uyari":
		var m: Vector2 = halka_plan.merkez
		var k: float = 1.0 - clampf(float(halka_plan.t) / HALKA_UYARI, 0.0, 1.0)
		draw_circle(m, 34.0, Color(1.0, 0.3, 0.15, 0.14))
		draw_circle(m, 34.0 * k, Color(1.0, 0.4, 0.2, 0.25))
		draw_arc(m, 34.0, 0.0, TAU, 32, Color(1.0, 0.35, 0.2, 0.85), 1.5)
	for h: Dictionary in halkalar:
		var m: Vector2 = h.merkez
		var r: float = h.r
		var acik: float = h.acik
		var yari: float = HALKA_ACIK * 0.5
		var bas_a: float = acik + yari
		var son_a: float = acik + TAU - yari
		draw_arc(m, r, bas_a, son_a, 48, Color("120c14"), 5.5)
		draw_arc(m, r, bas_a, son_a, 48, Color("f2683a"), 3.0)
		draw_arc(m, r, bas_a, son_a, 48, Color("ffe6b0"), 1.0)
		for uc_a: float in [bas_a, son_a]:
			var uc: Vector2 = m + Vector2.from_angle(uc_a) * r
			draw_circle(uc, 3.0, Color("ffe6b0"))
