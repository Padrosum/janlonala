extends BossOzel
## Kardesinin Sesi: Habil'in golgesi topraktan kalkar, Kayin'in uc atilim/cekicini 0,5 sn geriden tekrarlar.
## Golgenin cekici Kayin'in ustune cekilirse Kayin sersemler ve golge dagilir.

const GECIKME: float = 0.5
const UYARI_SURE: float = 0.58
const VURUS_GOR: float = 0.22
const KAYIN_R: float = 30.0
const GOLGE_R: float = 30.0
const GOLGE_UZAK: float = 58.0
const GOLGE_ALFA: float = 0.55
const GOLGE_RENK := Color(0.52, 0.78, 1.0)
const YUKSEL_SURE: float = 0.45
const ERIME_SURE: float = 0.42
const OMUR_SINIR: float = 10.5
const ADIM_ARALIK: float = 1.4

var golge: Node2D = null
var golge_sprite: Sprite2D = null
var kuyruk: Array = []          # [{kalan: float, hedef_p: Vector2}]
var aktif_vurus: Dictionary = {} # {bas: Vector2, p: Vector2, t: float, vurdu: bool}
var _tehlikeler: Array = []
var _yuksel: float = 0.0
var _erime: float = 0.0
var _bitti: bool = false
var _omur: float = 0.0
var _golge_iz_t: float = 0.0

func kur() -> void:
	hamle = {ses = {evre = 2, bekle = 18.0}}

func basla(_ad: String) -> void:
	iptal()
	_omur = 0.0
	boss._hazirlan()
	Ses.cal("kukre", -12, 0.25)
	_golge_kaldir()
	for k: int in 3:
		var z: float = 0.65 + k * ADIM_ARALIK
		var yon_tut: Array = [Vector2.RIGHT]
		var hedef_tut: Array = [Vector2.ZERO]
		boss._adim(z, func() -> void:
			boss._hazirlan()
			var yon: Vector2 = boss._yon()
			if yon.length_squared() < 0.01:
				yon = Vector2.DOWN
			yon_tut[0] = yon
			var hedef_p: Vector2 = icerde(boss.merkez() + yon * minf(42.0, boss.merkez().distance_to(dunya.hedef())), 22.0)
			hedef_tut[0] = hedef_p
			dunya.cizgi_uyari(boss.merkez(), boss.merkez() + yon * 34.0, 22.0, 0.34)
			var th: Tehlike = dunya.tehlike(hedef_p, KAYIN_R, UYARI_SURE, 18.0 * boss.guc)
			_tehlikeler.append(th))
		boss._adim(z + 0.4, func() -> void:
			if boss.merkez().distance_to(dunya.hedef()) > 34.0:
				boss.atilma = yon_tut[0] * 110.0
				boss.atilma_h = 0.13
			Ses.cal("agir", -8))
		boss._adim(z + 0.7, func() -> void:
			boss.poz = 2
			dunya.kesik(boss, yon_tut[0].angle(), KAYIN_R + 8.0, 140.0, 1.0 if k % 2 == 0 else -1.0, Color("e8c49a"), Vector2(0, -16))
			_yanki_planla())
	boss._adim(5.65, func() -> void:
		_bitti = true
		_erime = 0.0)
	boss._bitir(5.65, 1.3)

func _golge_yeri(kayin_p: Vector2) -> Vector2:
	var oyuncu_yon: Vector2 = dunya.hedef() - (kayin_p + Vector2(0, -16))
	if oyuncu_yon.length_squared() < 1.0:
		oyuncu_yon = Vector2.DOWN
	var taban_aci: float = oyuncu_yon.angle()
	var acilar: Array[float] = [
		taban_aci + PI * 0.5,
		taban_aci - PI * 0.5,
		taban_aci + PI * 0.68,
		taban_aci - PI * 0.68,
		taban_aci + PI,
		taban_aci + PI * 0.33,
		taban_aci - PI * 0.33,
		taban_aci,
	]
	for a: float in acilar:
		var aday: Vector2 = icerde(kayin_p + Vector2.from_angle(a) * GOLGE_UZAK, 24.0)
		var u: float = aday.distance_to(kayin_p)
		if u >= 40.0 and u <= 70.0 and not dunya.duvar_mi(aday):
			return aday
	return icerde(kayin_p + Vector2.from_angle(taban_aci + PI * 0.5) * GOLGE_UZAK, 20.0)

func _golge_kaldir() -> void:
	if is_instance_valid(golge):
		golge.queue_free()
	var yer: Vector2 = _golge_yeri(boss.global_position)
	golge = Node2D.new()
	golge.position = yer
	dunya.varlik.add_child(golge)
	golge_sprite = Sprite2D.new()
	golge_sprite.texture = boss.govde.texture
	golge_sprite.hframes = boss.govde.hframes
	golge_sprite.frame = boss.govde.frame
	golge_sprite.offset = boss.govde.offset
	golge_sprite.flip_h = boss.govde.flip_h
	golge_sprite.position = Vector2(0, 14.0)
	golge_sprite.scale = Vector2(1.0, 0.25)
	golge_sprite.modulate = Color(GOLGE_RENK.r, GOLGE_RENK.g, GOLGE_RENK.b, 0.0)
	golge.add_child(golge_sprite)
	dunya.isik_ekle(golge, Vector2(0, -20), Color("70b0ff"), 0.55, 0.9)
	dunya.parca(yer, Color("70a8e0"), 14, -25)
	dunya.halka(yer, 22.0, Color(0.45, 0.78, 1.0, 0.7))
	Ses.cal("buyu", -10)
	_yuksel = 0.0

func _yanki_planla() -> void:
	kuyruk.append({kalan = GECIKME})

func _yanki_baslat() -> void:
	if not is_instance_valid(golge):
		_golge_kaldir()
	var yer: Vector2 = _golge_yeri(boss.global_position)
	dunya.golge_iz(golge_sprite, golge.position)
	golge.position = yer
	var gm: Vector2 = yer + Vector2(0, -16)
	var hedef: Vector2 = dunya.hedef()
	var fark: Vector2 = hedef - gm
	var yon: Vector2 = fark.normalized() if fark.length_squared() > 1.0 else Vector2.DOWN
	var mesafe: float = minf(66.0, fark.length())
	var vurus_p: Vector2 = icerde(gm + yon * mesafe, 18.0)
	golge_sprite.flip_h = yon.x < 0.0
	golge_sprite.frame = 4
	golge_sprite.position = Vector2.ZERO
	golge_sprite.scale = Vector2(1.06, 0.94)
	golge_sprite.modulate = Color(GOLGE_RENK.r, GOLGE_RENK.g, GOLGE_RENK.b, GOLGE_ALFA)
	dunya.halka(yer, 18.0, Color(0.45, 0.78, 1.0, 0.55))
	Ses.cal("uyari", -10)
	aktif_vurus = {
		bas = yer,
		yon = yon,
		p = vurus_p,
		t = 0.0,
		vurdu = false,
	}

func isle(delta: float) -> void:
	_tehlikeler = _tehlikeler.filter(func(h): return is_instance_valid(h))
	if not is_instance_valid(golge) and kuyruk.is_empty() and aktif_vurus.is_empty():
		return
	_omur += delta
	if _omur >= OMUR_SINIR:
		iptal()
		return
	# golge yukselisi
	if is_instance_valid(golge) and _yuksel < 1.0 and not _bitti:
		_yuksel = minf(1.0, _yuksel + delta / YUKSEL_SURE)
		var e: float = 1.0 - pow(1.0 - _yuksel, 3.0)
		golge_sprite.position.y = lerpf(14.0, 0.0, e)
		golge_sprite.scale = Vector2(1.0, lerpf(0.25, 1.0, e))
		golge_sprite.modulate.a = GOLGE_ALFA * e
		golge_sprite.frame = boss.govde.frame
	# bekleme kuyrugu: 0,5 sn sonra baslat
	if aktif_vurus.is_empty() and not kuyruk.is_empty():
		var ilk: Dictionary = kuyruk[0]
		ilk.kalan = float(ilk.kalan) - delta
		if float(ilk.kalan) <= 0.0:
			kuyruk.pop_front()
			_yanki_baslat()
	elif not kuyruk.is_empty():
		for item: Dictionary in kuyruk:
			item.kalan = maxf(0.0, float(item.kalan) - delta)
	# aktif golge cekic vurusu
	if not aktif_vurus.is_empty():
		var vt: float = float(aktif_vurus.t) + delta
		aktif_vurus.t = vt
		var bas: Vector2 = aktif_vurus.bas
		var vurus_p: Vector2 = aktif_vurus.p
		var hedef_ayak: Vector2 = vurus_p + Vector2(0, 16)
		var atil_bas: Vector2 = bas.lerp(hedef_ayak, 0.35)
		if vt < UYARI_SURE:
			var k: float = clampf((vt - UYARI_SURE * 0.55) / (UYARI_SURE * 0.45), 0.0, 1.0)
			if is_instance_valid(golge):
				golge.position = bas.lerp(atil_bas, k)
				golge_sprite.frame = 4
				if k > 0.0:
					_golge_iz_t -= delta
					if _golge_iz_t <= 0.0:
						_golge_iz_t = 0.07
						dunya.golge_iz(golge_sprite, golge.position)
		else:
			if not bool(aktif_vurus.vurdu):
				aktif_vurus.vurdu = true
				_golge_vur(vurus_p)
				return
			if vt >= UYARI_SURE + VURUS_GOR:
				aktif_vurus.clear()
				if is_instance_valid(golge_sprite):
					golge_sprite.scale = Vector2.ONE
					golge_sprite.frame = boss.govde.frame
	elif is_instance_valid(golge) and _yuksel >= 1.0 and not _bitti:
		golge_sprite.frame = boss.govde.frame
		golge_sprite.position.y = sin(saat * 3.8) * 1.4
	# normal bitis erimesi
	if _bitti and kuyruk.is_empty() and aktif_vurus.is_empty() and is_instance_valid(golge):
		_erime += delta / ERIME_SURE
		golge_sprite.modulate.a = maxf(0.0, GOLGE_ALFA * (1.0 - _erime))
		golge_sprite.position.y = _erime * 8.0
		if _erime >= 1.0:
			dunya.parca(golge.position + Vector2(0, -16), Color("88b8ff"), 10, -20)
			golge.queue_free()
			golge = null
			golge_sprite = null
			_bitti = false

func _golge_vur(vurus_p: Vector2) -> void:
	if is_instance_valid(golge_sprite):
		golge_sprite.frame = 5
		golge_sprite.scale = Vector2(1.12, 0.88)
	var yon: Vector2 = aktif_vurus.yon
	if is_instance_valid(golge):
		dunya.kesik(golge, yon.angle(), GOLGE_R + 8.0, 150.0, -1.0, Color(0.65, 0.88, 1.0, 0.85), Vector2(0, -16))
	dunya.halka(vurus_p, GOLGE_R, Color(0.55, 0.84, 1.0, 0.9))
	dunya.parca(vurus_p, Color("80c0ff"), 16, -24)
	dunya.cakis(vurus_p, Color("70b0ff"), 1.0, 0.9, 0.25)
	dunya.sars(4.5)
	Ses.cal("agir", -4)
	var o := dunya.oyuncu
	if o.merkez().distance_to(vurus_p) < GOLGE_R + 3.0:
		o.hasar_al(16.0 * boss.guc, vurus_p, 190.0)
	# karsi hamle: golgenin cekici Kayin'in govdesine degerse sersemler ve golge dagilir
	if boss.merkez().distance_to(vurus_p) <= GOLGE_R:
		dunya.halka(boss.merkez(), 42.0, Color("b8e0ff"))
		dunya.parca(boss.merkez(), Color("90c8ff"), 28, -28)
		Ses.cal("kritik", -2)
		boss.sersemle(1.6)

func iptal() -> void:
	for h in _tehlikeler:
		if is_instance_valid(h):
			h.queue_free()
	_tehlikeler.clear()
	kuyruk.clear()
	aktif_vurus.clear()
	_yuksel = 0.0
	_erime = 0.0
	_bitti = false
	_omur = 0.0
	if is_instance_valid(golge):
		golge.queue_free()
	golge = null
	golge_sprite = null
	if is_instance_valid(boss) and is_instance_valid(boss.govde):
		boss.govde.visible = true
		boss.govde.modulate.a = 1.0

func temiz() -> bool:
	return not is_instance_valid(golge) and kuyruk.is_empty() and aktif_vurus.is_empty() and _tehlikeler.is_empty()

func _draw() -> void:
	if is_instance_valid(golge):
		var ga: float = golge_sprite.modulate.a if is_instance_valid(golge_sprite) else GOLGE_ALFA
		draw_circle(golge.position, 12.0, Color(0.35, 0.65, 1.0, ga * 0.4))
		draw_arc(golge.position, 13.0 + sin(saat * 4.0) * 1.2, 0.0, TAU, 24, Color(0.6, 0.85, 1.0, ga * 0.7), 1.0)
	if not aktif_vurus.is_empty():
		var p: Vector2 = aktif_vurus.p
		var bas: Vector2 = aktif_vurus.bas
		var vt: float = float(aktif_vurus.t)
		if vt < UYARI_SURE:
			var k: float = clampf(vt / UYARI_SURE, 0.0, 1.0)
			draw_line(bas + Vector2(0, -16), p, Color(0.55, 0.82, 1.0, 0.35), 2.0)
			draw_circle(p, GOLGE_R, Color(0.45, 0.78, 1.0, 0.14))
			draw_circle(p, GOLGE_R * k, Color(0.45, 0.78, 1.0, 0.24))
			draw_arc(p, GOLGE_R, 0.0, TAU, 32, Color(0.65, 0.9, 1.0, 0.85), 1.2)
		else:
			var solma: float = maxf(0.0, 1.0 - (vt - UYARI_SURE) / VURUS_GOR)
			draw_circle(p, GOLGE_R, Color(0.75, 0.93, 1.0, 0.55 * solma))
