extends BossOzel
## Taşlayın!: kenarda toplanan kalabalık sırayla taş atar; taşlar Baba'ya da değer, onu araya al.
## Sunu: kundağı ateşe verir. Ayin bitmeden canı yeterince yanarsa kundağın içini görür ve sersemler.

const KISI := 14
const TAS_HIZ := 225.0
const UYARI := 0.55
const TAS_DENGE := 0.08           # Baba'ya değen taş gardının bu kadarını doldurur
const SUNU_SURE := 5.0
const SUNU_KIR := 0.028           # ayini bozan hasar, canının payı

var _kisiler: Array[Vector2] = []
var _belir := 0.0
var _kalabalik := false
var _atis: Array = []             # {p, yon, t}: atılmak üzere olan taşlar
var _taslar: Array = []           # uçan Mermi'ler
var _sunu := -1.0                 # ayin başlayalı; <0 yok
var _sunak := Vector2.ZERO
var _alinan := 0.0
var _kor_t := 0.0

func kur() -> void:
	hamle = {tasla = {evre = 1, bekle = 15.0}, sunu = {evre = 2, bekle = 24.0}}

func _hiz() -> float: return 1.2 if boss.evre == 2 else 1.0

func basla(ad: String) -> void:
	iptal()
	if ad == "tasla": _tasla()
	else: _sun()

# --- Taşlayın! ---
func _tasla() -> void:
	boss._hazirlan()
	Ses.cal("kukre", -8, 0.2)
	_toplan()
	var n := 11 if boss.evre == 2 else 8
	for i in n: boss._adim(1.0 + i * 0.42, func(): _nisan(i))
	boss._adim(1.0, func(): boss.poz = 2)
	boss._bitir(1.0 + n * 0.42 + 0.9, 0.9)
	boss._adim(1.0 + n * 0.42 + 0.8, func(): _kalabalik = false)
	boss.plan.sort_custom(func(x, y): return x[0] < y[0])

## Kalabalık, odanın kenarında yürünür yerlere dizilir.
func _toplan() -> void:
	_kisiler.clear()
	_kalabalik = true
	var orta := dunya.boss_alani.get_center()
	for i in KISI:
		var y := Vector2.from_angle(TAU * (i + 0.5) / KISI) * Vector2(1.0, 0.78)
		var u := 156.0
		while u > 60.0 and (dunya.duvar_mi(orta + y * u) or not dunya.boss_alani.grow(-8).has_point(orta + y * u)): u -= 6.0
		_kisiler.append(orta + y * u)

func _nisan(_i: int) -> void:
	if _kisiler.is_empty(): return
	var uygun := _kisiler.filter(func(p): return p.distance_to(dunya.hedef()) > 70.0 and _atis.all(func(a): return a.p != p))
	if uygun.is_empty(): return
	var p: Vector2 = uygun.pick_random()
	_atis.append({p = p, yon = (dunya.hedef() - p - Vector2(0, -10)).normalized(), t = 0.0})

# --- Sunu ---
func _sun() -> void:
	_sunak = icerde(dunya.boss_alani.position + Vector2(168, 62), 16.0)
	boss._hazirlan()
	dunya.cizgi_uyari(boss.merkez(), _sunak + Vector2(0, -16), 24, 0.5)
	boss._adim(0.55, func():
		var f := _sunak - boss.global_position
		boss.atilma_h = 0.4
		boss.atilma = f / 0.4
		boss.dev.zipla(0.4, 18)
		Ses.cal("agir", -4))
	boss._adim(1.15, func():
		boss.atilma_h = 0.0
		boss.atilma = Vector2.ZERO
		boss.poz = 1
		_sunu = 0.0
		_alinan = 0.0
		_kor_t = 0.6
		dunya.arayuz.soz(Dil.c("\"Take him, and give us rain.\""))
		Ses.cal("uyari", -4))
	boss._bitir(1.2 + (SUNU_SURE + 0.4) * _hiz(), 1.0)

func _sunu_isle(delta: float) -> void:
	_sunu += delta
	_kor_t -= delta
	if _kor_t <= 0:                                           # beklerken de ateş oyuncuyu arar
		_kor_t = 1.15
		dunya.tehlike(dunya.hedef(), 21, 0.8, 12.0 * boss.guc, null, 0.0, true)
	if _alinan >= boss.can_en * SUNU_KIR:
		_sunu = -1.0
		dunya.arayuz.soz(Dil.c("\"It is stone. He was never... it is STONE!\""))
		dunya.parca(_sunak + Vector2(0, 14), Color("a8a4b4"), 30, -30)
		dunya.halka(_sunak + Vector2(0, 14), 40, Color("dcd8e2"))
		dunya.sars(7)
		Ses.cal("kritik", -2)
		dunya.tas_birak(_sunak + Vector2(0, 26))
		boss.sersemle(3.0)
	elif _sunu >= SUNU_SURE:                                  # kabul oldu: ateş halka halka yayılır
		_sunu = -1.0
		boss.poz = 2
		dunya.sars(9)
		Ses.cal("kukre", -4)
		dunya.cakis(_sunak, Color("ffb050"), 1.8, 2.4, 0.5)
		var kay := randf() * TAU
		for h in 4:
			var n := 6 + h * 3
			var bos := randi() % n
			for i in n:
				if i == bos or i == (bos + 1) % n: continue      # her halkada bir geçit
				var p := _sunak + Vector2.from_angle(kay + TAU * i / n) * (46.0 + h * 44.0)
				if dunya.boss_alani.grow(-6).has_point(p) and not dunya.duvar_mi(p): dunya.tehlike(p, 19, 0.7 + h * 0.4, 20.0 * boss.guc, null, 0.0, true)

func isle(delta: float) -> void:
	_belir = move_toward(_belir, 1.0 if _kalabalik else 0.0, delta * 2.2)
	if _belir <= 0.0 and not _kalabalik: _kisiler.clear()
	for i in range(_atis.size() - 1, -1, -1):
		var a: Dictionary = _atis[i]
		a.t += delta
		if a.t < UYARI: continue
		_atis.remove_at(i)
		var m := dunya.mermi(a.p + Vector2(0, -10), a.yon * TAS_HIZ, 16.0 * boss.guc, "tas", false)
		m.omur = 2.4
		_taslar.append(m)
		Ses.cal("savur", -13)
	for i in range(_taslar.size() - 1, -1, -1):
		var m = _taslar[i]
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			_taslar.remove_at(i)
			continue
		if m.position.distance_to(boss.merkez()) < boss.yaricap + 3.0:
			_taslar.remove_at(i)
			m.queue_free()
			dunya.parca(m.position, Color("a8a4b4"), 12, -10)
			boss.vurul(Bolge.dusman_hasari(12), m.hiz.normalized() * 30, boss.denge_esik * TAS_DENGE)
			if boss.oldu or boss.sersem > 0: return
	if _sunu >= 0.0: _sunu_isle(delta)

func hasar(n: float, _sessiz: bool) -> float:
	if _sunu >= 0.0: _alinan += n
	return n

func gorunum(govde: Sprite2D) -> void:
	if _sunu >= 0.0: govde.modulate = Color(1.0, 0.86, 0.78).lerp(Color(1.7, 0.95, 0.6), _sunu / SUNU_SURE)

func iptal() -> void:
	_kalabalik = false
	_belir = 0.0
	_kisiler.clear()
	_atis.clear()
	for m in _taslar: if is_instance_valid(m): m.queue_free()
	_taslar.clear()
	_sunu = -1.0

func temiz() -> bool: return _kisiler.is_empty() and _atis.is_empty() and _taslar.is_empty() and _sunu < 0.0

func _draw() -> void:
	for i in _kisiler.size():
		var p := _kisiler[i]
		var s := sin(saat * 5.0 + i * 1.7)
		var kaldirdi := _atis.any(func(a): return a.p == p)
		var c := Color(0.05, 0.03, 0.05, 0.86 * _belir)
		draw_set_transform(p, 0, Vector2(1, 0.45))
		draw_circle(Vector2.ZERO, 8, Color(0, 0, 0, 0.35 * _belir))
		draw_set_transform(p + Vector2(0, s))
		draw_colored_polygon(PackedVector2Array([Vector2(-6, 0), Vector2(-4, -12), Vector2(4, -12), Vector2(6, 0)]), c)
		draw_circle(Vector2(0, -15), 4.5, c)
		draw_line(Vector2(4, -11), Vector2(8, -20) if kaldirdi else Vector2(8, -6), c, 2.0)
		if kaldirdi: draw_circle(Vector2(8, -22), 3.5, Color(0.6, 0.58, 0.66, _belir))
		for x: int in [-2, 1]: draw_rect(Rect2(x, -16, 1, 1), Color(1, 0.65, 0.25, _belir))
		draw_set_transform(Vector2.ZERO)
	for a: Dictionary in _atis:
		var k: float = a.t / UYARI
		var b: Vector2 = a.p + Vector2(0, -10)
		draw_line(b, b + a.yon * 330.0, Color(1, 0.22, 0.12, 0.1 + 0.16 * k), 9.0)
		draw_line(b, b + a.yon * 330.0 * k, Color(1, 0.35, 0.2, 0.5), 1.0)
	if _sunu >= 0.0:
		var m := _sunak + Vector2(0, 14)
		var k := _sunu / SUNU_SURE
		draw_circle(m, 17.0, Color(1, 0.4, 0.1, 0.18 + 0.1 * sin(saat * 9)))
		for i in 9:
			var q := m + Vector2.from_angle(TAU * i / 9) * Vector2(15, 8)
			var u := 6.0 + 9.0 * k + 3.0 * sin(saat * 12 + i * 2.1)
			draw_colored_polygon(PackedVector2Array([q + Vector2(-3, 0), q + Vector2(0, -u), q + Vector2(3, 0)]), Color("f7a52b") if i % 2 else Color("ffe08a"))
		draw_circle(m + Vector2(0, -3), 6, Color("120c14"))
		draw_circle(m + Vector2(0, -3), 5, Color("ad9c7e"))
		draw_circle(m + Vector2(2, -4), 3, Color("77748a"))
		draw_arc(m, 25, -PI / 2, -PI / 2 + TAU * k, 32, Color("ff6a30"), 2.0)
		draw_arc(m, 29, -PI / 2, -PI / 2 + TAU * clampf(_alinan / (boss.can_en * SUNU_KIR), 0, 1), 32, Color("dcd8e2"), 2.0)
