extends BekciHamle
## Taş taşıyan: taşını kaldırıp fırlatır, düştüğü yerde 6 taş mermisi saçar, sonra taşını alır.

const KALDIR_SURE := 0.8
const UCUS_SURE := 0.6
const AL_EN_COK := 2.0
const TEHLIKE_R := 26.0
const MERMI_SAYI := 6
const MERMI_HIZ := 105.0
const KAVIS_BOY := 38.0
const AL_MESAFE := 16.0
const KAY_EN_UZAK := 175.0

var _asama := 0              # 0 boş, 1 kaldır, 2 uçuş, 3 taşsız alma
var _kaya: Sprite2D
var _tehlike: Tehlike
var _firlat_bas := Vector2.ZERO
var _hedef := Vector2.ZERO
var _dustu_t := 0.0

func _init() -> void:
	bekle = 8.5

func uygun(uzak: float, gorur: bool) -> bool:
	return gorur and uzak >= 55.0 and uzak <= 170.0

func basla() -> void:
	_asama = 1
	_dustu_t = 0.0
	_firlat_bas = d.global_position
	_hedef = d.global_position
	_kaya = dunya._sprite("arena/kaya", 1, d.global_position + Vector2(0, -10.0), dunya.varlik)
	_kaya.offset.y = -_kaya.texture.get_height() / 2.0 + 2.0
	_kaya.z_index = 12
	_kaya.scale = Vector2(0.85, 0.85)
	d.dev.vur(-0.18)
	Ses.cal("agir", -12)
	Ses.cal("uyari", -14)

func isle(delta: float) -> bool:
	if _asama == 1:
		d.yuru(Vector2.ZERO, delta)
		var fark: Vector2 = dunya.hedef() - d.merkez()
		if fark.length() > 1.0:
			d.bakis = d.bakis.rotated(clampf(d.bakis.angle_to(fark), -3.5 * delta, 3.5 * delta))
		var k: float = clampf(t / KALDIR_SURE, 0.0, 1.0)
		if is_instance_valid(_kaya):
			_kaya.global_position = d.global_position + Vector2(0, -10.0 - 16.0 * k)
			_kaya.rotation = sin(k * PI) * -0.35 * signf(d.bakis.x + 0.01)
		if t >= KALDIR_SURE:
			_firlat()
		return true
	if _asama == 2:
		d.yuru(Vector2.ZERO, delta)
		var u: float = clampf((t - KALDIR_SURE) / UCUS_SURE, 0.0, 1.0)
		var yer: Vector2 = _firlat_bas.lerp(_hedef, u)
		var kavis: float = sin(u * PI) * KAVIS_BOY
		if is_instance_valid(_kaya):
			_kaya.global_position = yer + Vector2(0, -kavis)
			_kaya.rotation += delta * 10.0 * signf(d.bakis.x + 0.01)
		if t >= KALDIR_SURE + UCUS_SURE:
			_dusur()
		return true
	if _asama == 3:
		var fark: Vector2 = _hedef - d.global_position
		var uz: float = fark.length()
		if uz <= AL_MESAFE:
			d.yuru(Vector2.ZERO, delta)
			d.dev.vur(-0.22)
			dunya.parca(_hedef, Color("9a97a3"), 6, 0)
			Ses.cal("agir", -14)
			return false
		var yon: Vector2 = fark / uz
		d.bakis = yon
		d.yuru(yon * d.v.hiz * 1.45, delta)
		d.dev.yuru(d.velocity.length() * delta, 4.5)
		if t - _dustu_t >= AL_EN_COK:
			d.yuru(Vector2.ZERO, delta)
			Ses.cal("agir", -16)
			return false
		return true
	return false

func _firlat() -> void:
	_asama = 2
	_firlat_bas = d.global_position + Vector2(0, -26.0)
	_hedef = _hedef_bul()
	var fark: Vector2 = _hedef - d.global_position
	if fark.length() > 1.0:
		d.bakis = fark.normalized()
	_tehlike = dunya.tehlike(_hedef, TEHLIKE_R, UCUS_SURE, d.hasar * 0.9)
	d.dev.vur(0.28, signf(d.bakis.x + 0.01) * 0.38, d.bakis * 4.0)
	Ses.cal("savur", -8)

func _dusur() -> void:
	_asama = 3
	_dustu_t = t
	_tehlike = null
	if is_instance_valid(_kaya):
		_kaya.global_position = _hedef
		_kaya.z_index = 0
		_kaya.rotation = 0.0
	var bas_aci: float = d.bakis.angle()
	for i in MERMI_SAYI:
		var aci: float = bas_aci + TAU * i / float(MERMI_SAYI)
		var m: Mermi = dunya.mermi(_hedef + Vector2(0, -6.0), Vector2.from_angle(aci) * MERMI_HIZ, d.hasar * 0.6, "tas", false)
		m.omur = 1.6
	dunya.halka(_hedef, TEHLIKE_R, Color("d09058"))
	dunya.parca(_hedef, Color("9a97a3"), 14, -20.0)
	dunya.sars(4.0)
	Ses.cal("sarsinti", -8)

func _hedef_bul() -> Vector2:
	var bas: Vector2 = d.global_position
	var ham: Vector2 = dunya.hedef() + Vector2(0, 6.0)
	var fark: Vector2 = ham - bas
	var uz: float = minf(fark.length(), KAY_EN_UZAK)
	if uz < 1.0:
		return bas
	var yon: Vector2 = fark.normalized()
	var son: Vector2 = bas
	var mes: float = 8.0
	while mes <= uz:
		var aday: Vector2 = bas + yon * mes
		if dunya.duvar_mi(aday):
			return son
		son = aday
		mes += 8.0
	var uc: Vector2 = bas + yon * uz
	if not dunya.duvar_mi(uc):
		return uc
	return son

func gorunum() -> void:
	var s: float = signf(d.bakis.x + 0.01)
	if _asama == 1:
		var k: float = clampf(t / KALDIR_SURE, 0.0, 1.0)
		d.dev.hedef(-0.18 * k, -s * 0.2 * k, Vector2(0, -2.0 * k))
		d.govde.modulate = Color(1.25, 1.1, 1.0)
	elif _asama == 2:
		d.dev.hedef(0.08, s * 0.28, d.bakis * 3.0)
		d.govde.modulate = Color.WHITE
	elif _asama == 3:
		d.dev.hedef(-0.04, clampf(d.velocity.x / 420.0, -0.2, 0.2))
		d.govde.modulate = Color(0.9, 0.9, 1.0)

func iptal() -> void:
	_asama = 0
	if is_instance_valid(_kaya):
		_kaya.queue_free()
	_kaya = null
	if is_instance_valid(_tehlike):
		_tehlike.queue_free()
	_tehlike = null
	d.govde.visible = true
	d.govde.modulate = Color.WHITE

func temiz() -> bool:
	return _asama == 0 and _kaya == null and _tehlike == null

func _draw() -> void:
	if not surer:
		return
	if _asama == 1:
		var k: float = clampf(t / KALDIR_SURE, 0.0, 1.0)
		draw_arc(d.global_position + Vector2(0, -2.0), 10.0 + 6.0 * (1.0 - k), 0.0, TAU, 20, Color(1.0, 0.72, 0.35, 0.35 + 0.35 * k), 1.0)
		if k > 0.35:
			draw_line(d.merkez(), dunya.hedef(), Color(1.0, 0.45, 0.25, 0.25 * k), 1.0)
	elif _asama == 2:
		var u: float = clampf((t - KALDIR_SURE) / UCUS_SURE, 0.0, 1.0)
		var yer: Vector2 = _firlat_bas.lerp(_hedef, u)
		var r: float = lerpf(5.0, 8.0, 1.0 - sin(u * PI) * 0.5)
		draw_circle(yer, r, Color(0.07, 0.05, 0.08, 0.45))
	elif _asama == 3:
		draw_arc(_hedef, 9.0 + sin(t * 9.0), 0.0, TAU, 20, Color(0.95, 0.8, 0.45, 0.35), 1.0)
		draw_line(d.global_position, _hedef, Color(0.95, 0.8, 0.45, 0.2), 1.0)
