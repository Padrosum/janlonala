class_name Bolge
extends Node2D
## Bölge kuralları: her bölgenin sıradan katlarında dövüşü değiştiren tek bir kural. Boss odasında, eşikte ve geçitte yoktur.
## Yerler zindanın tohumundan türer; hiçbiri yolu kapatmaz.

const KURAL := [
	["TALL GRASS", "The grass hides you. The first blow on one that has not seen you strikes twice as hard."],
	["THE WIND", "The wind pushes you, them and every arrow. Feel it rise before it blows."],
	["THE FOG", "You see only what is near, and so do they. Torches open the fog."],
	["THE FALLING BONES", "The towers shed bones over every fight. What falls strikes them too."],
	["POOLS OF BLOOD", "The blood holds every foot, yours and theirs. Roll out of it, fight them in it."],
	["TWIN SEALS", "Stand on a seal to come out of its twin. It bursts behind you."],
	["THE BREATHING GRATES", "The grates breathe fire in turn. The fire does not choose whom it burns."],
	["THE LONG DARK", "In the dark your stamina returns slowly, near a light it returns quickly."],
	["THE FALLING STONES", "Stones rain on every fight and stay where they fall. Strike one and it flies at them."],
]
enum { OT, RUZGAR, SIS, KEMIK, KAN, MUHUR, IZGARA, KARANLIK, VADI }
const IZGARA_SURE := 3.6          # 1,7 sn soğuk, 0,9 sn uyarı, 1,0 sn alev
const ISIK_R := 66.0
const UCAN := ["karga", "kanat", "etimmu", "golge"]

var dunya: Dunya
var no := 0
var t := 0.0
var otlar := {}                   # hücre -> sprite
var _egik := {}                   # yatmış otlar
var kanlar := {}                  # hücre -> true
var izgaralar: Array = []         # {h: [hücreler], faz, yanan: []}
var muhurler: Array = []          # [[Vector2, Vector2], ...]
var isiklar: Array[Vector2] = []
var ruzgar_yon := Vector2.ZERO
var ruzgar_guc := 0.0             # 0..1
var _ruzgar_t := 5.0              # sonraki esintiye kalan
var _esinti := 99.0               # esinti başlayalı
var _kemik_t := 2.5               # kemik ve taş yağmuru
var _muhur_t := 0.0
var _muhur_kilit := false         # ışınlanınca mühürden bir kez inilmeli
var _sis: ColorRect
var _sis_guc := 1.0
var _ust: Node2D                  # oyuncunun üstüne çizilenler
var _r := RandomNumberGenerator.new()

static func kur(d: Dunya, n: int) -> Bolge:
	var b := Bolge.new()
	b.dunya = d
	b.no = n
	b.z_index = -4
	b.light_mask = Isik.ZEMIN
	return b

func _ready() -> void:
	_r.seed = Oyun.tohum + 17
	if no in [MUHUR, IZGARA, KARANLIK]: material = dunya.parlak
	for o in dunya.z.odalar:
		if o.tur not in ["savas", "me", "inis"]: continue
		match no:
			OT:
				for _i in _r.randi_range(1, 2):
					for h in _benek(o, _r.randi_range(14, 26)): _ot(h)
			KAN:
				for _i in _r.randi_range(1, 2):
					for h in _benek(o, _r.randi_range(16, 30)): kanlar[h] = true
			IZGARA:
				for i in _r.randi_range(2, 4): _izgara(o, i)
			MUHUR:
				if _r.randf() < 0.75: _muhur(o)
			KARANLIK:
				for _i in _r.randi_range(1, 2):
					var h := _yer(o)
					if h.x >= 0: _isik(dunya._p(h))
	if no in [SIS, KARANLIK]:
		for h in dunya.z.mesaleler: isiklar.append(dunya._p(h))
		for o in dunya.z.odalar: if o.tur in ["ocak", "me"]: isiklar.append(dunya._p(o.orta))
	_ust = Node2D.new()
	_ust.material = dunya.parlak
	_ust.draw.connect(_ust_ciz)
	dunya.ust.add_child(_ust)
	if no == SIS:
		_sis = ColorRect.new()
		_sis.z_index = 9
		_sis.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = preload("res://scripts/sis.gdshader")
		_sis.material = m
		dunya.add_child.call_deferred(_sis)
		_sis_guncelle()

# --- yerleştirme ---
func _uygun(h: Vector2i) -> bool:
	return dunya.z.yurunur(h) and dunya.z._dolu.get(h, "") in ["", "dokuntu", "dusman"] and not otlar.has(h) and not kanlar.has(h) and not izgaralar.any(func(g): return h in g.h)

func _yer(o: Dictionary) -> Vector2i:
	var a: Rect2i = o.alan.grow(-2)
	for _i in 30:
		var h := Vector2i(_r.randi_range(a.position.x, a.end.x - 1), _r.randi_range(a.position.y, a.end.y - 1))
		if _uygun(h): return h
	return Vector2i(-1, -1)

## Bir hücreden yayılan düzensiz leke.
func _benek(o: Dictionary, n: int) -> Array[Vector2i]:
	var bas := _yer(o)
	var c: Array[Vector2i] = []
	if bas.x < 0: return c
	c.append(bas)
	for _i in n * 6:
		if c.size() >= n: break
		var h: Vector2i = c[_r.randi_range(0, c.size() - 1)] + Zindan.YONLER[_r.randi_range(0, 3)]
		if h not in c and o.alan.has_point(h) and _uygun(h): c.append(h)
	return c

func _ot(h: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = preload("res://assets/sprites/ot.png")
	s.hframes = 4
	s.frame = _r.randi_range(0, 3)
	s.flip_h = _r.randf() < 0.5
	s.offset.y = -9
	s.position = dunya._p(h) + Vector2(0, 8)
	dunya.varlik.add_child(s)
	otlar[h] = s

func _izgara(o: Dictionary, i: int) -> void:
	var h := _yer(o)
	if h.x < 0: return
	var k: Array[Vector2i] = []
	for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]: if _uygun(h + d): k.append(h + d)
	if k.size() == 4: izgaralar.append({h = k, faz = i * IZGARA_SURE / 3.0, yanan = []})

func _muhur(o: Dictionary) -> void:
	var a := _yer(o)
	for _i in 30:
		var b := _yer(o)
		if a.x >= 0 and b.x >= 0 and Vector2(a - b).length() >= 8 and dunya.z.pusu_kapilari().all(func(k): return k != a and k != b):
			muhurler.append([dunya._p(a), dunya._p(b)])
			return

func _isik(p: Vector2) -> void:
	isiklar.append(p)
	var n := Node2D.new()
	n.position = p
	add_child(n)
	dunya.isik_ekle(n, Vector2(0, -6), Color("b8c8ff"), 0.85, 0.85, true, true)

# --- sorular ---
func bossta() -> bool: return dunya.z.bosslu and dunya.boss_alani.has_point(dunya.oyuncu.position)
func gizli() -> bool: return no == OT and otlar.has(dunya.hucre(dunya.oyuncu.position))
func fark_etme() -> float: return 34.0 if gizli() else 85.0 if no == SIS else 125.0          # uyuyan düşman kaç pikselden görür
func gorus() -> float: return 115.0 if no == SIS else 170.0
func aydinlik(p: Vector2) -> bool: return isiklar.any(func(i): return i.distance_to(p) < ISIK_R)
func dayan_hizi() -> float: return 1.0 if no != KARANLIK or bossta() else 1.5 if aydinlik(dunya.oyuncu.position) else 0.6
func ruzgar() -> Vector2: return ruzgar_yon * ruzgar_guc
static func hasar(n: float) -> float: return n * (1.0 + 0.2 * Oyun.derinlik() + 0.3 * Oyun.seviye())
static func dusman_hasari(n: float) -> float: return n * (1.0 + 0.4 * Oyun.derinlik()) * (1.0 + 0.5 * Oyun.seviye())

## Kan gölcüğündeki düşmanın hızı (oyuncununki _physics_process'te, ağdaki gibi).
func zemin_hizi(d: Canli) -> float:
	return 0.5 if no == KAN and d is Dusman and d.tur not in UCAN and not d.gomulu() and kanlar.has(dunya.hucre(d.position)) else 1.0

# --- döngü ---
func _physics_process(delta: float) -> void:
	t += delta
	var o := dunya.oyuncu
	if t > 3.0 and t - delta <= 3.0 and Oyun.tani("kural%d" % no): dunya.arayuz.bildir(Dil.c(KURAL[no][0]) + ": " + Dil.c(KURAL[no][1]), Color("f3cf72"), 8.0)
	if o.oldu: return
	match no:
		OT:
			var h := dunya.hucre(o.position)
			for d: Vector2i in [Vector2i.ZERO, Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i(0, 2), Vector2i(0, -2), Vector2i(2, 0), Vector2i(-2, 0)]:
				if otlar.has(h + d): otlar[h + d].modulate.a = move_toward(otlar[h + d].modulate.a, 0.6 if d in [Vector2i.ZERO, Vector2i.DOWN] else 1.0, delta * 5)
			_otlari_eg(delta)
		RUZGAR: _ruzgar(delta)
		SIS: _sis_guncelle()
		KEMIK, VADI: _kemik(delta)
		KAN: if kanlar.has(dunya.hucre(o.position)): o.yavas = maxf(o.yavas, 0.08)
		MUHUR: _muhurler(delta)
		IZGARA: _izgaralar(delta)
	if no in [MUHUR, IZGARA, KARANLIK]: queue_redraw()
	if no == RUZGAR: _ust.queue_redraw()

## Yürüyen gövdenin iki yanındaki ot dışa yatar, geçince doğrulur. Gömülü olan otu kıpırdatmaz: yeri belli olmasın.
func _otlari_eg(delta: float) -> void:
	var hedef := {}
	for c in [dunya.oyuncu] + get_tree().get_nodes_in_group("dusman"):
		if c is Dusman and (c.durum == Dusman.D.UYKU or c.gomulu()) or c.position.distance_to(dunya.oyuncu.position) > 280: continue
		var h := dunya.hucre(c.position)
		for y in range(0, 2):
			for x in range(-1, 2):
				var k := h + Vector2i(x, y)
				if otlar.has(k): hedef[k] = clampf((otlar[k].position.x - c.position.x) / 10.0 + c.velocity.x * 0.004, -1, 1) * 0.55
	for k in hedef: _egik[k] = true
	for k in _egik.keys():
		var s: Sprite2D = otlar[k]
		s.skew = lerpf(s.skew, -hedef.get(k, 0.0), 1.0 - exp(-(14.0 if hedef.has(k) else 4.0) * delta))
		if not hedef.has(k) and absf(s.skew) < 0.01:
			s.skew = 0.0
			_egik.erase(k)

## 1 sn yükselir (çizgiler, ses), 2,2 sn eser, diner; sonra 5-8 sn sakin.
func _ruzgar(delta: float) -> void:
	_esinti += delta
	_ruzgar_t -= delta
	if _ruzgar_t <= 0:
		_ruzgar_t = randf_range(8.5, 11.5)
		_esinti = 0.0
		ruzgar_yon = Vector2.from_angle(randf_range(-0.5, 0.5) + (PI if randf() < 0.5 else 0.0))
		if not bossta(): Ses.cal("savur", -13, 0.02)
	ruzgar_guc = 0.0 if bossta() else clampf((_esinti - 0.9) / 0.4, 0, 1) * clampf((3.5 - _esinti) / 0.5, 0, 1)

func _kemik(delta: float) -> void:
	_kemik_t -= delta
	if _kemik_t > 0 or bossta(): return
	_kemik_t = randf_range(2.6, 4.2)
	var o := dunya.oyuncu
	if not get_tree().get_nodes_in_group("dusman").any(func(d): return d is Dusman and d.durum != Dusman.D.UYKU and d.position.distance_to(o.position) < 170): return
	for _i in 2:
		var p := o.position + Vector2.from_angle(randf() * TAU) * randf_range(0, 62)
		if dunya.duvar_mi(p) or not dunya.gorus(o.merkez(), p): continue
		var h := dunya.tehlike(p, 17, 1.05, hasar(11))
		h.dusmana = dusman_hasari(20)
		h.kemik = no == KEMIK
		h.tas = no == VADI
		return

func _muhurler(delta: float) -> void:
	var o := dunya.oyuncu
	for m in muhurler:
		for i in 2:
			if m[i].distance_to(o.position) > 11: continue
			if _muhur_kilit or o.kilit: return
			_muhur_t += delta
			if _muhur_t < 0.4: return
			_muhur_t = 0.0
			_muhur_kilit = true
			var eski: Vector2 = o.position
			o.position = m[1 - i]
			o.yenilmez = maxf(o.yenilmez, 0.3)
			dunya.patlat(eski, 36, 16 * Oyun.hasar_carpani(), false, Color("c5b0ff"))
			dunya.halka(o.merkez(), 24, Color("c5b0ff"))
			dunya.parca(o.merkez(), Color("c5b0ff"), 18, -30)
			Ses.cal("buyu", -6)
			return
	_muhur_t = 0.0
	_muhur_kilit = false

func izgara_ani(g: Dictionary) -> float: return fmod(t + g.faz, IZGARA_SURE)

func _izgaralar(delta: float) -> void:
	var o := dunya.oyuncu
	for g in izgaralar:
		var an := izgara_ani(g)
		if an < 2.6:
			g.yanan = []
			continue
		if an - delta < 2.6 and dunya._p(g.h[0]).distance_to(o.position) < 130: Ses.cal("ocak", -22)
		if dunya.hucre(o.position) in g.h and o.yenilmez <= 0: o.hasar_al(hasar(11), o.merkez() + Vector2(randf_range(-1, 1), 1), 60)
		for d in get_tree().get_nodes_in_group("dusman"):
			if d is Dusman and d.durum != Dusman.D.UYKU and d.tur != "kor" and not d.gomulu() and d not in g.yanan and dunya.hucre(d.position) in g.h:
				g.yanan.append(d)
				d.vurul(dusman_hasari(16), Vector2.ZERO, 6)

func _sis_guncelle() -> void:
	var boy := Vector2(dunya.ana.gorunum.size) + Vector2(32, 32)
	var orta := dunya.kamera.get_screen_center_position() if dunya.kamera and dunya.kamera.is_inside_tree() else dunya._p(dunya.z.odalar[0].orta)
	_sis.size = boy
	_sis.position = (orta - boy / 2).floor()
	var m: ShaderMaterial = _sis.material
	m.set_shader_parameter("boy", boy)
	m.set_shader_parameter("kose", _sis.position)
	if dunya.oyuncu:
		m.set_shader_parameter("oyuncu", dunya.oyuncu.merkez())
		_sis_guc = move_toward(_sis_guc, 0.0 if bossta() else 1.0, 0.02)
	m.set_shader_parameter("guc", _sis_guc)
	var yakin := isiklar.filter(func(i): return i.distance_to(orta) < 330)
	yakin.sort_custom(func(a, b): return a.distance_to(orta) < b.distance_to(orta))
	yakin = yakin.slice(0, 8)
	m.set_shader_parameter("adet", yakin.size())
	while yakin.size() < 8: yakin.append(Vector2.ZERO)
	m.set_shader_parameter("isik", PackedVector2Array(yakin))

# --- çizim ---
func _yakin(p: Vector2) -> bool: return dunya.oyuncu == null or p.distance_to(dunya.oyuncu.position) < 420

func _draw() -> void:
	match no:
		KAN: for h: Vector2i in kanlar: _kan_ciz(h)
		MUHUR: for m in muhurler: for p: Vector2 in m: if _yakin(p): _muhur_ciz(p)
		IZGARA: for g in izgaralar: if _yakin(dunya._p(g.h[0])): _izgara_ciz(g)
		KARANLIK: for p in isiklar: if _yakin(p): _isik_ciz(p)

func _kan_ciz(h: Vector2i) -> void:
	var p := Vector2(h) * 16
	var u := kanlar.has(h + Vector2i.UP)
	var a := kanlar.has(h + Vector2i.DOWN)
	var so := kanlar.has(h + Vector2i.LEFT)
	var sa := kanlar.has(h + Vector2i.RIGHT)
	for kat: Array in [[0.0, Color("3a0f1a")], [2.0, Color("7a1c2a")]]:          # kıyı, sonra kan; köşeler yuvarlak
		var k: float = kat[0]
		var r := Rect2(p + Vector2(0 if so else k, 0 if u else k), Vector2.ZERO)
		r.end = p + Vector2(16 if sa else 16 - k, 16 if a else 16 - k)
		var c := 4.0
		var n := PackedVector2Array()
		n.append_array([r.position + Vector2(0, c), r.position + Vector2(c, 0)] if not u and not so else [r.position])
		n.append_array([Vector2(r.end.x - c, r.position.y), Vector2(r.end.x, r.position.y + c)] if not u and not sa else [Vector2(r.end.x, r.position.y)])
		n.append_array([Vector2(r.end.x, r.end.y - c), Vector2(r.end.x - c, r.end.y)] if not a and not sa else [r.end])
		n.append_array([Vector2(r.position.x + c, r.end.y), Vector2(r.position.x, r.end.y - c)] if not a and not so else [Vector2(r.position.x, r.end.y)])
		draw_colored_polygon(n, kat[1])
	var s := absi(hash(h))
	if s % 3 == 0: draw_rect(Rect2(p + Vector2(4 + s % 5, 5 + s % 6), Vector2(5, 1)), Color("c04550"))
	if s % 7 == 0: draw_rect(Rect2(p + Vector2(8, 10), Vector2(2, 2)), Color("a32c33"))

func _muhur_ciz(p: Vector2) -> void:
	var ustunde: bool = dunya.oyuncu != null and p.distance_to(dunya.oyuncu.position) <= 11
	var renk := Color("c5b0ff") if not (ustunde and _muhur_kilit) else Color("6a5a90")
	draw_set_transform(p, 0, Vector2(1, 0.72))
	draw_circle(Vector2.ZERO, 13, Color(0.35, 0.22, 0.6, 0.35 + 0.1 * sin(t * 3)))
	draw_arc(Vector2.ZERO, 13, 0, TAU, 24, renk, 1.5)
	draw_arc(Vector2.ZERO, 9, 0, TAU, 20, Color(renk, 0.6), 1.0)
	for i in 6:
		var y := Vector2.from_angle(TAU * i / 6 + t * 0.5)
		draw_line(y * 9, y * 13, renk, 1.5)
	for i in 3: draw_line(Vector2.from_angle(TAU * i / 3 - PI / 2) * 8, Vector2.from_angle(TAU * (i + 1) / 3 - PI / 2) * 8, Color(renk, 0.7), 1.0)
	if ustunde and _muhur_t > 0: draw_arc(Vector2.ZERO, 16, -PI / 2, -PI / 2 + TAU * _muhur_t / 0.4, 24, Color.WHITE, 2.0)
	draw_set_transform(Vector2.ZERO)

func _izgara_ciz(g: Dictionary) -> void:
	var an := izgara_ani(g)
	var isi := clampf((an - 1.7) / 0.9, 0, 1) if an < 2.6 else 1.0
	var k := Vector2(g.h[0]) * 16
	draw_rect(Rect2(k + Vector2(1, 1), Vector2(30, 30)), Color("1a1013"))
	draw_rect(Rect2(k + Vector2(3, 3), Vector2(26, 26)), Color("2b1a20").lerp(Color("ff6a20"), isi * 0.8))
	for i in 5: draw_rect(Rect2(k + Vector2(4 + i * 5, 2), Vector2(3, 28)), Color("4a4048").lerp(Color("8a3a20"), isi))
	draw_rect(Rect2(k + Vector2(1, 1), Vector2(30, 30)), Color("6a5a5c").lerp(Color("ffb060"), isi), false, 1.0)
	if an < 2.6: return
	var sonme := minf(1, (IZGARA_SURE - an) / 0.2)
	for i in 9:
		var p := k + Vector2(5 + (i * 11) % 23, 10 + (i * 7) % 19)
		var b := (12.0 + 6.0 * sin(t * 15 + i * 1.9)) * sonme
		draw_colored_polygon(PackedVector2Array([p + Vector2(-4, 0), p + Vector2(-2, -b * 0.6), p + Vector2(0, -b - 1), p + Vector2(2, -b * 0.6), p + Vector2(4, 0)]), Color("f7a52b") if i % 2 else Color("e0601e"))
		if i % 2: draw_colored_polygon(PackedVector2Array([p + Vector2(-2, 0), p + Vector2(0, -b * 0.6 - 1), p + Vector2(2, 0)]), Color("ffe08a"))

func _isik_ciz(p: Vector2) -> void:
	var ic: bool = dunya.oyuncu != null and p.distance_to(dunya.oyuncu.position) < ISIK_R
	draw_circle(p, ISIK_R, Color(0.6, 0.7, 1.0, 0.07 if ic else 0.035))
	for i in 24: draw_arc(p, ISIK_R, TAU * i / 24 + t * 0.05, TAU * (i + 0.45) / 24 + t * 0.05, 3, Color(0.75, 0.83, 1.0, 0.55 if ic else 0.22), 1.0)
	if dunya.duvar_mi(p) or dunya.z._dolu.has(dunya.hucre(p)): return          # meşale, ocak: resmi zaten var
	var b := 7.0 + 1.5 * sin(t * 9 + p.x)
	draw_rect(Rect2(p + Vector2(-4, -1), Vector2(8, 3)), Color("3a3850"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-3, 0), p + Vector2(-2, -b * 0.6), p + Vector2(0, -b), p + Vector2(2, -b * 0.6), p + Vector2(3, 0)]), Color("8fa8ff"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-1.5, 0), p + Vector2(0, -b * 0.6), p + Vector2(1.5, 0)]), Color("eef2ff"))

## Rüzgârın çizgileri: yükselirken seyrek, eserken sık.
func _ust_ciz() -> void:
	if no != RUZGAR or _esinti > 3.6 or bossta() or dunya.kamera == null: return
	var orta := dunya.kamera.get_screen_center_position()
	var a := maxf(ruzgar_guc * 0.55, 0.22 if _esinti < 1.3 else 0.0)
	var dik := ruzgar_yon.orthogonal()
	for i in 34 if ruzgar_guc > 0.2 else 12:
		var x := fposmod(i * 97.0 + _esinti * (300 + (i % 5) * 50), 620.0) - 310.0
		var p := orta + ruzgar_yon * x + dik * (fposmod(i * 61.0, 320.0) - 160.0 + 4 * sin(_esinti * 5 + i))
		_ust.draw_line(p, p - ruzgar_yon * (12 + (i % 4) * 7), Color(0.93, 0.85, 0.65, a * (0.5 + 0.5 * ((i * 7) % 5) / 4.0)), 1.0)
