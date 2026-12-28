extends BossOzel
## Kan Icme: uyarili kisa kapma atilimi. Yakalarsa can ceker ve iyilesir; vurus tutusu kirar ve 2 sn sersemletir.

const UYARI_SURE := 0.72
const ATILIM_SURE := 0.30
const ATILIM_HIZ := 270.0
const KAPMA_R := 34.0
const TUTUS_SURE := 1.6
const TUTUS_UZAK := 22.0
const EMME_ARALIK := 0.4
const EMME_HASAR := 4.0
const FIRLAT_HIZ := 240.0
const SERSEM_SURE := 2.0
const YORGUN_SURE := 1.0

const D_YOK := 0
const D_UYARI := 1
const D_ATILIM := 2
const D_TUTUS := 3
const D_YORGUN := 4

var _durum := D_YOK
var _yon := Vector2.DOWN
var _t := 0.0
var _emme_t := 0.0
var _damla_t := 0.0
var _kirildi := false
var _damlalar: Array = []          # {p0: Vector2, p1: Vector2, t: float, sure: float, yay: float}

func kur() -> void:
	hamle = {kan = {evre = 2, bekle = 16.0, uzak = [0, 170]}}
	material = dunya.parlak

func basla(_ad: String) -> void:
	var k: float = 1.2 if boss.evre == 2 else 1.0
	var y: Vector2 = boss._yon()
	_yon = y if y.length() > 0.01 else Vector2.DOWN
	_durum = D_UYARI
	_t = 0.0
	_emme_t = 0.0
	_damla_t = 0.0
	_kirildi = false
	_damlalar.clear()
	boss._hazirlan()
	boss._adim(UYARI_SURE * k, _atilim_basla)
	boss._adim((UYARI_SURE + ATILIM_SURE) * k, _iskala_kontrol)
	boss._bitir((UYARI_SURE + ATILIM_SURE + YORGUN_SURE) * k, 1.0)

func _atilim_basla() -> void:
	if _durum != D_UYARI: return
	_durum = D_ATILIM
	_t = 0.0
	boss.poz = 2
	boss.atilma = _yon * ATILIM_HIZ
	boss.atilma_h = ATILIM_SURE
	Ses.cal("agir", -2)

func _iskala_kontrol() -> void:
	if _durum != D_ATILIM: return
	_yorgun_basla()

func _yorgun_basla() -> void:
	_durum = D_YORGUN
	_t = 0.0
	boss.atilma_h = 0.0
	boss.atilma = Vector2.ZERO
	boss.poz = 0
	boss.dev.vur(-0.16)
	Ses.cal("savur", -8)

func _tutus_basla() -> void:
	var k: float = 1.2 if boss.evre == 2 else 1.0
	_durum = D_TUTUS
	_t = 0.0
	_emme_t = 0.0
	_damla_t = 0.0
	_kirildi = false
	boss.atilma_h = 0.0
	boss.atilma = Vector2.ZERO
	boss.poz = 1
	dunya.sars(4.0)
	dunya.halka(dunya.oyuncu.merkez(), 18.0, Color("b82430"))
	dunya.parca(dunya.oyuncu.merkez(), Color("a32c33"), 10, -20)
	Ses.cal("agir", -4)
	boss.plan = []
	boss.pt = 0.0
	boss._bitir((TUTUS_SURE + 0.25) * k, 1.0)

func isle(delta: float) -> void:
	for i in range(_damlalar.size() - 1, -1, -1):
		var d: Dictionary = _damlalar[i]
		d.t = float(d.t) + delta
		if float(d.t) >= float(d.sure): _damlalar.remove_at(i)
	if _kirildi:
		_kirildi = false
		if _durum == D_TUTUS:
			dunya.sars(6.0)
			dunya.parca(boss.merkez(), Color("ffd84a"), 14, -20)
			dunya.halka(boss.merkez(), 28.0, Color("ffd84a"))
			Ses.cal("kritik", -2)
			boss.sersemle(SERSEM_SURE)
			return
	if _durum == D_YOK: return
	_t += delta
	match _durum:
		D_ATILIM:
			var o: Oyuncu = dunya.oyuncu
			if not o.oldu and o.yenilmez <= 0.0 and o.merkez().distance_to(boss.merkez()) <= KAPMA_R:
				_tutus_basla()
			elif boss.atilma_h <= 0.0 or _t >= ATILIM_SURE:
				_yorgun_basla()
		D_TUTUS:
			_tutus_isle(delta)
		D_YORGUN:
			if _t >= YORGUN_SURE: _durum = D_YOK

func _tutus_isle(delta: float) -> void:
	var o: Oyuncu = dunya.oyuncu
	if o.oldu:
		_tutusu_bitir(false)
		return
	var hedef_p: Vector2 = icerde(boss.global_position + _yon * TUTUS_UZAK, 18.0)
	if dunya.duvar_mi(hedef_p): hedef_p = icerde(boss.global_position, 18.0)
	var yeni_p: Vector2 = o.position.lerp(hedef_p, 1.0 - exp(-16.0 * delta))
	if not dunya.duvar_mi(yeni_p): o.position = yeni_p
	o.yavas = 0.15
	_damla_t -= delta
	if _damla_t <= 0.0:
		_damla_t = 0.06
		_damlalar.append({
			p0 = o.merkez() + Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0)),
			p1 = boss.merkez() + Vector2(randf_range(-5.0, 5.0), randf_range(-6.0, 2.0)),
			t = 0.0,
			sure = randf_range(0.24, 0.38),
			yay = randf_range(-12.0, 12.0)
		})
	_emme_t += delta
	while _emme_t >= EMME_ARALIK:
		_emme_t -= EMME_ARALIK
		_em()
		if _durum != D_TUTUS: return
	if _t >= TUTUS_SURE: _tutusu_bitir(true)

func _em() -> void:
	var o: Oyuncu = dunya.oyuncu
	var eski_durum: Oyuncu.D = o.durum
	var eski_t: float = o.t
	var eski_vurdu: bool = o.vurdu
	var hasar_miktari: float = EMME_HASAR * boss.guc
	var vurdu: bool = o.hasar_al(hasar_miktari, boss.merkez(), 0.0)
	if o.oldu:
		_tutusu_bitir(false)
		return
	if vurdu:
		o.itilme = Vector2.ZERO
		if o.yenilmez > 0.5:
			_tutusu_bitir(true)
			return
		o.yenilmez = 0.25
		if o.durum == Oyuncu.D.SERSEM and eski_durum != Oyuncu.D.SERSEM:
			o.durum = eski_durum
			o.t = eski_t
			o.vurdu = eski_vurdu
		var sinir: float = boss.can_en * 0.5
		if boss.can < sinir:
			var eski_can: float = boss.can
			boss.can = minf(sinir, boss.can + hasar_miktari * 6.0)
			var kazanc: float = boss.can - eski_can
			if kazanc >= 1.0: dunya.sayi(boss.merkez() + Vector2(0, -24), "+%d" % int(round(kazanc)), Color("d1503f"))
		dunya.parca(boss.merkez(), Color("b82430"), 6, -15)
		dunya.sars(1.5)

func _tutusu_bitir(firlat: bool) -> void:
	if firlat and is_instance_valid(dunya.oyuncu) and not dunya.oyuncu.oldu:
		var o: Oyuncu = dunya.oyuncu
		var fark: Vector2 = o.merkez() - boss.merkez()
		var it_yon: Vector2 = fark.normalized() if fark.length() > 1.0 else _yon
		o.itilme = it_yon * FIRLAT_HIZ
		dunya.sars(4.0)
		dunya.parca(o.merkez(), Color("a32c33"), 10, 0)
		Ses.cal("agir", -4)
	_durum = D_YOK
	_damlalar.clear()
	boss.poz = 0
	boss.plan = []
	boss.bekle = 1.0 * (0.7 if boss.evre == 2 else 1.0)

func hasar(n: float, sessiz: bool) -> float:
	if _durum == D_TUTUS and not sessiz: _kirildi = true
	return n

func gorunum(govde: Sprite2D) -> void:
	match _durum:
		D_UYARI:
			govde.modulate = Color(1.4, 0.72, 0.68)
		D_TUTUS:
			govde.modulate = Color(1.35, 0.55, 0.6)
		D_YORGUN:
			govde.modulate = Color(0.82, 0.78, 0.9)
			boss.dev.hedef(-0.14, sin(saat * 4.5) * 0.08)

func iptal() -> void:
	_durum = D_YOK
	_t = 0.0
	_emme_t = 0.0
	_damla_t = 0.0
	_kirildi = false
	_damlalar.clear()
	if is_instance_valid(boss):
		boss.atilma_h = 0.0
		boss.atilma = Vector2.ZERO
		if is_instance_valid(boss.govde):
			boss.govde.visible = true
			boss.govde.modulate.a = 1.0

func temiz() -> bool:
	return _durum == D_YOK and _damlalar.is_empty()

func _draw() -> void:
	var bas: Vector2 = boss.merkez()
	var aci: float = _yon.angle()
	match _durum:
		D_UYARI:
			var k: float = clampf(_t / UYARI_SURE, 0.0, 1.0)
			var menzil: float = ATILIM_HIZ * ATILIM_SURE
			var son: Vector2 = bas + _yon * menzil
			draw_line(bas, son, Color(0.9, 0.14, 0.18, 0.15), KAPMA_R * 1.1)
			draw_line(bas, bas + _yon * (menzil * k), Color(0.95, 0.2, 0.22, 0.24), KAPMA_R * 1.1 * k)
			draw_circle(son, KAPMA_R * 0.72, Color(0.9, 0.12, 0.16, 0.14))
			draw_arc(son, KAPMA_R * 0.72, 0, TAU, 28, Color(1.0, 0.25, 0.25, 0.55 + 0.3 * k), 1.0)
			var koni := PackedVector2Array([bas])
			for i in 11:
				var a: float = aci + lerpf(-0.68, 0.68, float(i) / 10.0)
				koni.append(bas + Vector2.from_angle(a) * (menzil * k + 18.0))
			draw_colored_polygon(koni, Color(0.95, 0.18, 0.2, 0.18))
			for s: float in [-1.0, 1.0]:
				var kol_aci: float = aci + s * lerpf(1.35, 0.55, k)
				draw_arc(bas, 24.0 + 6.0 * k, kol_aci - 0.32, kol_aci + 0.32, 10, Color(1.0, 0.35, 0.3, 0.8), 2.0)
		D_ATILIM:
			draw_line(bas - _yon * 18.0, bas + _yon * 24.0, Color(1.0, 0.25, 0.22, 0.32), KAPMA_R)
			draw_arc(bas, KAPMA_R, aci - 1.1, aci + 1.1, 18, Color(1.0, 0.32, 0.28, 0.85), 2.0)
		D_TUTUS:
			var o: Oyuncu = dunya.oyuncu
			var nabiz: float = 0.5 + 0.5 * sin(_t * 16.0)
			draw_circle(o.position, 12.0, Color(0.75, 0.1, 0.15, 0.25))
			draw_arc(o.position, 12.0 + 2.0 * nabiz, 0, TAU, 20, Color(1.0, 0.28, 0.28, 0.65), 1.0)
			draw_arc(boss.position, 22.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - clampf(_t / TUTUS_SURE, 0.0, 1.0)), 28, Color(1.0, 0.35, 0.3, 0.75), 1.5)
			draw_line(o.merkez(), bas, Color(0.85, 0.12, 0.18, 0.35 + 0.2 * nabiz), 3.0)
		D_YORGUN:
			var k: float = 1.0 - clampf(_t / YORGUN_SURE, 0.0, 1.0)
			draw_arc(boss.position, 20.0 + 4.0 * sin(_t * 6.0), 0, TAU, 24, Color(0.65, 0.75, 0.95, 0.45 * k), 1.0)
	for d: Dictionary in _damlalar:
		var u: float = clampf(float(d.t) / float(d.sure), 0.0, 1.0)
		var p0: Vector2 = d.p0
		var p1: Vector2 = d.p1
		var dik: Vector2 = (p1 - p0).orthogonal().normalized()
		var orta: Vector2 = p0.lerp(p1, 0.5) + dik * float(d.yay)
		var q: Vector2 = p0.lerp(orta, u).lerp(orta.lerp(p1, u), u)
		draw_circle(q, 2.4, Color("3b0910"))
		draw_circle(q, 1.6, Color("d82838"))
