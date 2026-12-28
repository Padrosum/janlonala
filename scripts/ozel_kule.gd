extends BossOzel
## Cokus: Kule titreyip yikilir, 6 surunen parcaya dagilir; ezilmeyenler uzak bir noktada yeniden kule olur.

const FAZ_YOK := 0
const FAZ_TITRE := 1
const FAZ_DAGIL := 2
const FAZ_SURUN := 3
const FAZ_TOPLAN := 4

const ADET := 6
const TITRE_SURE := 0.8
const DAGIL_SURE := 0.5
const SURUN_SURE := 2.5
const TOPLAN_SURE := 0.7
const SURUN_HIZ := 38.0
const EZ_MESAFE := 34.0
const DARBE_R := 44.0
const SERSEM_ESIK := 4

var faz: int = FAZ_YOK
var yikik: bool = false
var faz_t: float = 0.0
var ezilen: int = 0
var hedef_nokta: Vector2 = Vector2.ZERO
var parcalar: Array = []          # {n: Node2D, s: Sprite2D, p0: Vector2, p1: Vector2, vur_t: float, leke_t: float}

func kur() -> void:
	hamle = {cokus = {evre = 2, bekle = 20.0}}

func basla(_ad: String) -> void:
	iptal()
	boss._hazirlan()
	faz = FAZ_TITRE
	faz_t = 0.0
	ezilen = 0
	hedef_nokta = boss.global_position
	dunya.sars(3.5)
	Ses.cal("uyari", -6)
	var hiz: float = 1.2 if boss.evre == 2 else 1.0
	var t_yikil: float = TITRE_SURE
	var t_surun: float = t_yikil + DAGIL_SURE
	var t_toplan: float = t_surun + SURUN_SURE
	var t_dikil: float = t_toplan + TOPLAN_SURE
	boss._adim(t_yikil * hiz, _yikil)
	boss._adim(t_surun * hiz, _surun_basla)
	boss._adim(t_toplan * hiz, _toplan)
	boss._adim(t_dikil * hiz, _dikil)
	boss._bitir((t_dikil + 0.1) * hiz, 1.4)

func _yikil() -> void:
	faz = FAZ_DAGIL
	faz_t = 0.0
	yikik = true
	_govde_goster(false)
	var merkez: Vector2 = boss.global_position
	dunya.sars(6.5)
	dunya.parca(merkez + Vector2(0, -16), Color("a32c33"), 24, -30)
	dunya.gorsel.leke.ekle(merkez, 14.0, Leke.KAN)
	Ses.cal("agir", -2)
	var kay: float = randf() * TAU
	for i in ADET:
		var aci: float = kay + TAU * i / ADET
		var p1: Vector2 = _dagil_noktasi(merkez, aci)
		var n := Node2D.new()
		n.position = merkez
		dunya.varlik.add_child(n)
		var s: Sprite2D = dunya._sprite("arena/yigin", 1, Vector2(0, -8), n)
		dunya.tehlike(p1, 16.0, DAGIL_SURE, 10.0 * boss.guc)
		parcalar.append({n = n, s = s, p0 = merkez, p1 = p1, vur_t = 0.0, leke_t = randf_range(0.1, 0.35)})

func _surun_basla() -> void:
	faz = FAZ_SURUN
	faz_t = 0.0
	for p in parcalar:
		var n: Node2D = p.n
		var s: Sprite2D = p.s
		n.position = p.p1
		s.position.y = -8.0

func _toplan() -> void:
	faz = FAZ_TOPLAN
	faz_t = 0.0
	hedef_nokta = _yeni_nokta()
	for p in parcalar:
		var n: Node2D = p.n
		var s: Sprite2D = p.s
		p.p0 = n.position
		p.p1 = hedef_nokta
		s.position.y = -8.0
	dunya.tehlike(hedef_nokta, DARBE_R, TOPLAN_SURE, 20.0 * boss.guc)
	Ses.cal("uyari", -6)

func _dikil() -> void:
	var sayi: int = ezilen
	var yer: Vector2 = hedef_nokta
	_temizle()
	boss.global_position = yer
	_govde_goster(true)
	boss.poz = 2
	dunya.sars(6.0)
	dunya.halka(yer, DARBE_R, Color("a32c33"))
	dunya.parca(yer + Vector2(0, -10), Color("a32c33"), 20, -35)
	dunya.gorsel.leke.ekle(yer, 12.0, Leke.KAN)
	Ses.cal("agir", -2)
	if sayi > 0:
		boss.vurul(sayi * boss.can_en * 0.012, Vector2.ZERO, 0.0, false, true)
	if not boss.oldu and sayi >= SERSEM_ESIK:
		boss.sersemle(1.8)

func isle(delta: float) -> void:
	if faz == FAZ_YOK: return
	faz_t += delta
	match faz:
		FAZ_TITRE:
			if int(faz_t * 14.0) != int((faz_t - delta) * 14.0):
				dunya.parca(boss.global_position + Vector2(randf_range(-12, 12), -6), Color("8f7d6c"), 2, 0)
		FAZ_DAGIL:
			var k: float = clampf(faz_t / DAGIL_SURE, 0.0, 1.0)
			for p in parcalar:
				var n: Node2D = p.n
				var s: Sprite2D = p.s
				var p0: Vector2 = p.p0
				var p1: Vector2 = p.p1
				n.position = p0.lerp(p1, k)
				s.position.y = -8.0 - sin(k * PI) * 26.0
			_ezme_kontrol()
		FAZ_SURUN:
			_surun_isle(delta)
			_ezme_kontrol()
		FAZ_TOPLAN:
			var k: float = clampf(faz_t / TOPLAN_SURE, 0.0, 1.0)
			var e: float = k * k
			for p in parcalar:
				var n: Node2D = p.n
				var p0: Vector2 = p.p0
				n.position = p0.lerp(hedef_nokta, e)
				p.leke_t -= delta
				if p.leke_t <= 0.0:
					p.leke_t = 0.25
					dunya.gorsel.leke.ekle(n.position, 4.0, Leke.KAN)
			_ezme_kontrol()

func _surun_isle(delta: float) -> void:
	var o: Oyuncu = dunya.oyuncu
	var hedef: Vector2 = o.position
	for p in parcalar:
		var n: Node2D = p.n
		var s: Sprite2D = p.s
		p.vur_t = maxf(0.0, p.vur_t - delta)
		var yon: Vector2 = (hedef - n.position)
		if yon.length() > 1.0: yon = yon.normalized()
		for q in parcalar:
			if q == p: continue
			var qn: Node2D = q.n
			var fark: Vector2 = n.position - qn.position
			var uz: float = fark.length()
			if uz > 0.1 and uz < 14.0:
				yon += fark.normalized() * 0.65
		var adim: Vector2 = yon.normalized() * SURUN_HIZ * delta if yon.length() > 0.05 else Vector2.ZERO
		n.position = _kaydir(n.position, adim)
		s.scale = Vector2(1.0 + sin(saat * 12.0 + p.p0.x) * 0.08, 1.0 - sin(saat * 12.0 + p.p0.x) * 0.08)
		p.leke_t -= delta
		if p.leke_t <= 0.0:
			p.leke_t = 0.35
			dunya.gorsel.leke.ekle(n.position, 4.0, Leke.KAN)
		if p.vur_t <= 0.0 and n.position.distance_to(o.position) < 13.0:
			o.hasar_al(10.0 * boss.guc, n.position, 140.0)
			p.vur_t = 0.8

func _ezme_kontrol() -> void:
	var o: Oyuncu = dunya.oyuncu
	if o.durum != Oyuncu.D.SALDIRI or not o.vurdu: return
	for p in parcalar.duplicate():
		var n: Node2D = p.n
		var fark: Vector2 = n.position - o.position
		var uz: float = fark.length()
		if uz > EZ_MESAFE: continue
		if uz >= 8.0 and o.bakis.dot(fark.normalized()) <= 0.2: continue
		_ez(p)

func _ez(p: Dictionary) -> void:
	var n: Node2D = p.n
	var pos: Vector2 = n.position
	parcalar.erase(p)
	n.queue_free()
	ezilen += 1
	dunya.parca(pos + Vector2(0, -4), Color("a32c33"), 12, -20)
	dunya.gorsel.leke.ekle(pos, 6.0, Leke.KAN)
	dunya.sars(2.0)
	Ses.cal("testi", -8)

func hasar(n: float, _sessiz: bool) -> float:
	return 0.0 if yikik else n

func gorunum(g: Sprite2D) -> void:
	if yikik:
		g.modulate.a = 0.0
	elif faz == FAZ_TITRE:
		g.position.x += sin(saat * 65.0) * 3.0

func _govde_goster(acik: bool) -> void:
	boss.govde.visible = acik
	if acik: boss.govde.modulate.a = 1.0
	var golge: Node = boss.get_node_or_null("Golge")
	if golge and golge is CanvasItem:
		golge.visible = acik

func _kaydir(p: Vector2, adim: Vector2) -> Vector2:
	var yeni: Vector2 = icerde(p + adim, 10.0)
	if not dunya.duvar_mi(yeni): return yeni
	var x_yeni: Vector2 = icerde(p + Vector2(adim.x, 0.0), 10.0)
	if not dunya.duvar_mi(x_yeni): return x_yeni
	var y_yeni: Vector2 = icerde(p + Vector2(0.0, adim.y), 10.0)
	if not dunya.duvar_mi(y_yeni): return y_yeni
	return p

func _dagil_noktasi(merkez: Vector2, aci: float) -> Vector2:
	for r: float in [46.0, 34.0, 22.0]:
		var p: Vector2 = icerde(merkez + Vector2.from_angle(aci) * r, 16.0)
		if not dunya.duvar_mi(p): return p
	return icerde(merkez, 16.0)

func _bos_nokta(p: Vector2) -> bool:
	if dunya.duvar_mi(p): return false
	var h: Vector2i = dunya.hucre(p)
	if h in dunya.z.sutunlar: return false
	for o: Vector2 in [Vector2(-12, 0), Vector2(12, 0), Vector2(0, -12), Vector2(0, 12)]:
		if dunya.duvar_mi(p + o): return false
	return true

func _yeni_nokta() -> Vector2:
	var alan: Rect2 = dunya.boss_alani.grow(-40.0)
	var op: Vector2 = dunya.oyuncu.position
	for _i in 60:
		var p: Vector2 = Vector2(randf_range(alan.position.x, alan.end.x), randf_range(alan.position.y, alan.end.y))
		p = icerde(p, 40.0)
		if p.distance_to(op) >= 90.0 and _bos_nokta(p): return p
	var en_iyi: Vector2 = icerde(boss.global_position, 40.0)
	var en_uzak: float = -1.0
	var y: float = alan.position.y
	while y <= alan.end.y:
		var x: float = alan.position.x
		while x <= alan.end.x:
			var p: Vector2 = icerde(Vector2(x, y), 40.0)
			if _bos_nokta(p):
				var uz: float = p.distance_to(op)
				if uz > en_uzak:
					en_uzak = uz
					en_iyi = p
			x += 16.0
		y += 16.0
	return en_iyi

func _temizle() -> void:
	for p in parcalar:
		var n: Node2D = p.n
		if is_instance_valid(n): n.queue_free()
	parcalar.clear()
	yikik = false
	faz = FAZ_YOK
	faz_t = 0.0
	ezilen = 0

func iptal() -> void:
	_temizle()
	if is_instance_valid(boss):
		_govde_goster(true)

func temiz() -> bool:
	return parcalar.is_empty() and not yikik and faz == FAZ_YOK

func _draw() -> void:
	if faz == FAZ_TOPLAN:
		draw_arc(hedef_nokta, DARBE_R, 0.0, TAU, 32, Color(0.85, 0.25, 0.25, 0.55), 1.5)
		for p in parcalar:
			var n: Node2D = p.n
			draw_line(n.position, hedef_nokta, Color(0.7, 0.15, 0.2, 0.35), 1.0)
