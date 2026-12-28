class_name Hava
extends Node2D
## Kameranın gördüğü yerde yaşayan küçük parçacıklar: alevden kıvılcım, ışıkta toz, bahçede ateş böceği, ocakta kül.

enum { KOR, TOZ, BOCEK, KUL }
const EN_COK := 130

var gorsel: Gorsel
var tane: Array = []           # {n, p, v, t, omur, f}
var bocek_isik: Array[Isik] = []
var _t := 0.0

func _ready() -> void:
	z_index = 9
	material = gorsel.dunya.parlak
	if gorsel.no == Bolge.OT:
		for i in 3: bocek_isik.append(gorsel.dunya.isik_ekle(self, Vector2.ZERO, Color("c8f070"), 0.0, 0.28))

func _ekle(n: int, p: Vector2, v: Vector2, omur: float) -> void:
	if tane.size() < (EN_COK / 2 if Kit.mobil else EN_COK): tane.append({n = n, p = p, v = v, t = 0.0, omur = omur, f = randf() * TAU})

func _process(d: float) -> void:
	_t += d
	var a := gorsel.gorunen()
	var pay := 0.5 if Kit.mobil else 1.0
	for l in gorsel.yakin:
		if is_instance_valid(l) and l.titrek and randf() < d * 3.0 * pay * minf(l.guc, 1.2): _ekle(KOR, l.global_position + Vector2(randf_range(-3, 3), 0), Vector2(randf_range(-7, 7), randf_range(-34, -18)), randf_range(0.6, 1.5))
	if randf() < d * 9.0 * pay: _ekle(TOZ, _yer(a), Vector2(randf_range(-4, 4), randf_range(-3, 3)), randf_range(4, 8))
	if gorsel.no == Bolge.OT and randf() < d * 2.2 * pay: _ekle(BOCEK, _yer(a), Vector2.from_angle(randf() * TAU) * 9, randf_range(6, 11))
	if gorsel.no in [Bolge.IZGARA, Bolge.VADI] and randf() < d * 9.0 * pay: _ekle(KUL, _yer(a), Vector2(randf_range(3, 10), randf_range(6, 14)), randf_range(3, 6))
	var ruz := gorsel.dunya.kural.ruzgar() * 46.0 if gorsel.dunya.kural else Vector2.ZERO
	var b := 0
	for i in range(tane.size() - 1, -1, -1):
		var x: Dictionary = tane[i]
		x.t += d
		if x.t > x.omur or not a.grow(24).has_point(x.p):
			tane.remove_at(i)
			continue
		if x.n == BOCEK: x.v = x.v.rotated(sin(_t * 2.0 + x.f) * d * 2.5)
		x.p += (x.v + ruz + (Vector2(sin(_t * 4.0 + x.f) * 6, 0) if x.n != TOZ else Vector2.ZERO)) * d
		if x.n == BOCEK and b < bocek_isik.size():
			bocek_isik[b].position = x.p
			bocek_isik[b].energy = 0.55 * _yanip(x)
			b += 1
	for i in range(b, bocek_isik.size()): bocek_isik[i].energy = 0.0
	queue_redraw()

func _yer(a: Rect2) -> Vector2: return a.position + Vector2(randf(), randf()) * a.size
func _yanip(x: Dictionary) -> float: return clampf(sin(x.t * 2.4 + x.f) * 1.6, 0, 1) * clampf(minf(x.t, x.omur - x.t), 0, 1)

func _draw() -> void:
	for x in tane:
		var k: float = x.t / x.omur
		var p: Vector2 = x.p.round()
		if x.n != KOR and not gorsel.dunya.z.yurunur(gorsel.dunya.hucre(p)): continue
		match x.n:
			KOR: draw_rect(Rect2(p, Vector2.ONE), Color("ffe08a").lerp(Color("d9541e"), k) * Color(1, 1, 1, 1.0 - k * k))
			TOZ:
				var s := 0.0
				for l in gorsel.yakin: if is_instance_valid(l): s = maxf(s, l.guc * (1.0 - l.global_position.distance_to(p) / (l.texture_scale * 110.0)))
				if s > 0.05: draw_rect(Rect2(p, Vector2.ONE), Color(1, 0.92, 0.75, minf(0.45, s * 0.6) * sin(k * PI)))
			BOCEK:
				var y := _yanip(x)
				if y > 0: draw_rect(Rect2(p, Vector2(1, 1) if y < 0.6 else Vector2(2, 2)), Color("e8ff90", y))
			KUL: draw_rect(Rect2(p, Vector2.ONE), Color(0.72, 0.68, 0.66, 0.5 * sin(k * PI)))
