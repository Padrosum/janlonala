class_name Gorsel
extends Node2D
## Işığın üstüne binen her şey: sıvı yansıması, ışık huzmesi, ısı ve patlama bükülmesi, bölgenin renk tonu. Yalnız görüntü; kurala karışmaz.
## Ayarlardan kapanınca (telefonda başta kapalı) yalnız hava parçacıkları ve lekeler kalır.

## Bölge başına [gölgenin tonu, ışığın tonu].
const TON := [
	[Color(0.82, 1.0, 1.02), Color(1.08, 1.05, 0.88)], [Color(0.94, 0.9, 1.08), Color(1.1, 1.0, 0.86)],
	[Color(0.84, 1.0, 1.1), Color(1.0, 1.04, 0.98)], [Color(1.0, 0.86, 1.02), Color(1.1, 0.98, 0.9)],
	[Color(0.98, 0.82, 1.08), Color(1.1, 0.95, 0.94)], [Color(0.86, 0.86, 1.16), Color(1.05, 0.97, 1.06)],
	[Color(0.88, 1.0, 1.0), Color(1.12, 1.02, 0.84)], [Color(0.82, 0.9, 1.18), Color(1.0, 1.02, 1.08)],
	[Color(1.0, 0.94, 0.98), Color(1.1, 1.02, 0.92)],
]
const ISLAK := [0.35, 0.0, 0.7, 0.3, 0.7, 0.3, 0.2, 0.6, 0.0]
const HUZME := {Bolge.OT: ["d8e88a", 0.17], Bolge.SIS: ["a8d0c8", 0.13]}
## Boss ikinci evreye geçince dünyanın kaydığı renk.
const EVRE := {fisilti = "ff80c0", kayin = "ff7030", canavar = "ff5040", nephilim = "ff4848", kule = "ff3060", azazel = "d060ff", baal = "ff8020", baba = "ff5a30", lucifer = "6078ff", nefes = "ff4050", semyaza = "90a8ff", tufan = "40a0d0", yokluk = "e0e0ff"}

var dunya: Dunya
var no := -1                       # Bolge sırası; eşikte ve düello arenasında -1
var hava: Hava
var leke: Leke
var yakin: Array = []              # kameraya yakın kalıcı ışıklar
var sivi_var := false
var evre_renk := Color.WHITE
var evre_k := 0.0
var _maske: ImageTexture
var maske: Image
var _sivi: ColorRect
var _huzme: ColorRect
var _yansi: Array[Sprite2D] = []
var _dalga: Array = []             # {p, r, t}
var _t := 0.0

static func kur(d: Dunya) -> Gorsel:
	var g := Gorsel.new()
	g.dunya = d
	if not d.esik and Oyun.duello_harita < 0: g.no = Oyun.bolge()
	return g

func _ready() -> void:
	leke = Leke.new()
	leke.dunya = dunya
	add_child(leke)
	hava = Hava.new()
	hava.gorsel = self
	add_child(hava)
	maskele()
	if sivi_var or Oyun.ek_tur() == "tufan":          # su orada dövüş sırasında yükselir
		_sivi = _ortu(preload("res://scripts/sivi.gdshader"), -3)
		for i in 10:
			var s := Sprite2D.new()
			s.z_index = -3
			s.material = _malzeme(preload("res://scripts/yansima.gdshader"))
			s.material.set_shader_parameter("renk", Vector3(0.85, 0.45, 0.45) if no == Bolge.KAN else Vector3(0.6, 0.8, 0.85))
			s.visible = false
			add_child(s)
			_yansi.append(s)
	if HUZME.has(no):
		_huzme = _ortu(preload("res://scripts/huzme.gdshader"), 8)
		_huzme.material.set_shader_parameter("renk", Color(HUZME[no][0]))
		_huzme.material.set_shader_parameter("guc", HUZME[no][1])
	add_to_group("isik_ayari")
	isik_uygula()

func _malzeme(s: Shader) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = s
	m.set_shader_parameter("maske", _maske)
	m.set_shader_parameter("boy", Vector2(dunya.z.g, dunya.z.y))
	return m

func _ortu(s: Shader, kat: int) -> ColorRect:
	var c := ColorRect.new()
	c.z_index = kat
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.material = _malzeme(s)
	add_child(c)
	return c

func isik_uygula() -> void:
	var a: bool = Oyun.ayar.isik
	dunya.zemin_malzeme.set_shader_parameter("kabart", 0.95 if a else 0.0)
	dunya.zemin_malzeme.set_shader_parameter("islak", (ISLAK[no] if no >= 0 else 0.0) if a else 0.0)
	for c in [_sivi, _huzme]: if c: c.visible = a
	for s in _yansi: s.visible = false
	_ton()

## Hücre haritası: kırmızı sıvı, yeşil yürünür zemin. Gizli oda açılınca yenilenir.
func maskele() -> void:
	var g := dunya.z.g
	var v := PackedByteArray()
	v.resize(g * dunya.z.y * 2)
	for i in g * dunya.z.y: v[i * 2 + 1] = 255 if dunya.z.zemin[i] else 0
	var aday: Array = dunya.kural.kanlar.keys() if dunya.kural else []
	if dunya.arena: for y in dunya.arena.boy.y: for x in dunya.arena.boy.x: aday.append(dunya.arena.bas + Vector2i(x, y))
	for h: Vector2i in aday:
		if h.x >= 0 and h.y >= 0 and h.x < g and h.y < dunya.z.y and sivi(h):
			v[(h.y * g + h.x) * 2] = 255
			sivi_var = true
	var m := Image.create_from_data(g, dunya.z.y, false, Image.FORMAT_RG8, v)
	maske = m
	if _maske: _maske.update(m)
	else: _maske = ImageTexture.create_from_image(m)

func sivi(h: Vector2i) -> bool:
	if dunya.kural and dunya.kural.kanlar.has(h): return true
	if not dunya.arena: return false
	if dunya.boss and dunya.boss.ozel and dunya.boss.ozel.sulu(h): return true
	if dunya.arena.tur == "havuz": return dunya.z._dolu.get(h, "") == "su"
	var a := h - dunya.arena.bas
	return dunya.arena.tur == "kule" and a.x in [4, 5, 14, 15] and a.y >= 0 and a.y < dunya.arena.boy.y and (a.y < 6 or a.y > 8)

func gorunen() -> Rect2:
	var b := Vector2(dunya.ana.gorunum.size)
	return Rect2(dunya.kamera.get_screen_center_position() - b / 2, b)

func _process(d: float) -> void:
	_t -= d
	var a := gorunen()
	if _t <= 0:
		_t = 0.25
		yakin = get_tree().get_nodes_in_group("isik").filter(func(l): return not l.tasiyan and l.guc > 0 and l.get_parent() != hava and a.grow(70).has_point(l.global_position))
		var o := a.get_center()
		yakin.sort_custom(func(x, y): return x.global_position.distance_squared_to(o) < y.global_position.distance_squared_to(o))
		yakin = yakin.slice(0, 12)
	for i in range(_dalga.size() - 1, -1, -1):
		_dalga[i].t += d
		if _dalga[i].t > 0.4: _dalga.remove_at(i)
	if not Oyun.ayar.isik: return
	for c in [_sivi, _huzme]:
		if not c: continue
		c.position = a.position.floor() - Vector2(8, 8)
		c.size = a.size + Vector2(16, 16)
		c.material.set_shader_parameter("kose", c.position)
		c.material.set_shader_parameter("alan", c.size)
	if _sivi: _sivi_guncelle(a)
	_bukulme(a)

func _sivi_guncelle(a: Rect2) -> void:
	var yer := PackedVector4Array()
	var renk := PackedVector3Array()
	for l in yakin:
		if yer.size() == 8: break
		if not is_instance_valid(l): continue
		yer.append(Vector4(l.global_position.x, l.global_position.y, minf(l.energy, 1.4), 0))
		renk.append(Vector3(l.color.r, l.color.g, l.color.b))
	_sivi.material.set_shader_parameter("adet", yer.size())
	yer.resize(8)
	renk.resize(8)
	_sivi.material.set_shader_parameter("isik", yer)
	_sivi.material.set_shader_parameter("renk", renk)
	var n := 0
	for c in [dunya.oyuncu] + get_tree().get_nodes_in_group("dusman"):
		if n == _yansi.size(): break
		if c.oldu or not c.govde.visible or not a.has_point(c.position): continue
		var h := dunya.hucre(c.position)
		if not (sivi(h) or sivi(h + Vector2i.DOWN) or sivi(h + Vector2i(0, 2))): continue
		var s := _yansi[n]
		var g: Sprite2D = c.govde
		n += 1
		s.visible = true
		s.texture = g.texture
		s.hframes = g.hframes
		s.vframes = g.vframes
		s.frame = g.frame
		s.offset = g.offset
		s.flip_h = g.flip_h
		s.transform = Transform2D(Vector2.RIGHT, Vector2.UP, Vector2(0, c.position.y * 2.0)) * g.global_transform          # ayak çizgisinde ayna
		s.material.set_shader_parameter("ayak", c.position.y)
	for i in range(n, _yansi.size()): _yansi[i].visible = false

# --- bükülme ---
func dalga(p: Vector2, r: float) -> void:
	_dalga.append({p = p, r = r, t = 0.0})
	if _dalga.size() > 4: _dalga.pop_front()

func _bukulme(a: Rect2) -> void:
	var m: ShaderMaterial = dunya.ana.isilti
	var v := PackedVector4Array()
	for x in _dalga:
		var k: float = x.t / 0.4
		var q: Vector2 = x.p - a.position
		v.append(Vector4(q.x, q.y, x.r * 1.5 * sqrt(k), 5.0 * (1.0 - k) * Oyun.ayar.sarsinti))
	m.set_shader_parameter("dalga_n", v.size())
	v.resize(4)
	m.set_shader_parameter("dalga", v)
	v = PackedVector4Array()
	for s in _sicaklar():
		var q: Vector2 = s[0] - a.position
		if v.size() < 8 and a.grow(s[1]).has_point(s[0]): v.append(Vector4(q.x, q.y, s[1], s[2]))
	m.set_shader_parameter("isi_n", v.size())
	v.resize(8)
	m.set_shader_parameter("isi", v)

## Sıcak yerler: [dünya noktası, yarıçap, şiddet].
func _sicaklar() -> Array:
	var c := []
	if dunya.arena and dunya.arena.tur == "baal":
		c.append([dunya.arena.position + Vector2(168, 26), 58.0, 1.1])
		if not dunya.arena.bitti and dunya.boss_basladi:
			for g in 2:
				if dunya.arena.alev(g) == 2: for y: int in [60, 176]: c.append([dunya.arena.position + Vector2(84 if g == 0 else 236, y), 44.0, 1.2])
	if dunya.kural:
		for g in dunya.kural.izgaralar: if dunya.kural.izgara_ani(g) > 2.3: c.append([dunya._p(g.h[0]) + Vector2(8, 0), 30.0, 1.2])
	for l in yakin:
		if is_instance_valid(l) and l.titrek and l.guc >= 0.9 and l.get_parent() is Nesne: c.append([l.global_position, 20.0, 0.8])
	for t in dunya.alt.get_children(): if t is Tehlike and t.alev and t.t > t.sure: c.append([t.global_position, t.r * 1.3, 1.1])
	return c

# --- renk ---
func _ton() -> void:
	var m: ShaderMaterial = dunya.ana.isilti
	var g: Color = TON[no][0] if no >= 0 else Color(0.94, 0.94, 1.08)
	var i: Color = TON[no][1] if no >= 0 else Color(1.05, 1.0, 0.94)
	var e := evre_renk.lerp(Color.WHITE, 0.25)
	g = g.lerp(g * e, evre_k)
	i = i.lerp(i * e, evre_k * 0.45)
	m.set_shader_parameter("golge_ton", Vector3(g.r, g.g, g.b))
	m.set_shader_parameter("isik_ton", Vector3(i.r, i.g, i.b))
	dunya.ortam_kaydir(evre_renk, evre_k * 0.3)

func _evre_ayar(k: float) -> void:
	evre_k = k
	_ton()

## Boss evre değiştirdi: dalga yayılır, dünya onun rengine kayar. Boş ad eski renge döndürür.
func evre(ad: String, p := Vector2.ZERO) -> void:
	if ad != "":
		evre_renk = Color(EVRE[ad])
		dalga(p, 150)
	create_tween().tween_method(_evre_ayar, evre_k if ad == "" else 0.0, 0.0 if ad == "" else 1.0, 1.4)
