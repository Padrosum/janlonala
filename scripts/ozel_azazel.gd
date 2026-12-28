extends BossOzel
## Ders Tekrari: Azazel oyuncunun son silah saldirisini mor isiktan bir kopyayla uc kez tekrarlar.
## Ders sirasinda 70 px icinden farkli bicimde saldirmak dersi bozar ve Azazel'i 1,5 sn sersemletir.

const MOR := Color("c87aff")
const HAZIR := 0.84          # 2. evrede ~0,7 sn gercek sure
const UYARI := 0.6           # gercek saniye (Tehlike / cizgi_uyari)
const UYARI_P := 0.72        # plan suresi: 2. evrede 0,6 sn gercek sure
const ARALIK := 1.2          # plan suresi: tekrarlar arasi ~1,0 sn gercek sure
const BOZMA_MENZIL := 70.0
const SERSEM_SURE := 1.5
const ZINCIR_SURE := 0.28

var son_bicim: String = "savur"
var son_agir: bool = false
var son_kare: int = 7
var ders_bicim: String = "savur"
var ders_agir: bool = false
var ders_kare: int = 7
var aktif: bool = false
var el: Node2D = null
var silah_s: Sprite2D = null
var el_aci: float = 0.0
var el_uz: float = 12.0
var el_savur: float = 0.0
var el_saat: float = 0.0
var zincirler: Array = []    # {n: Node2D, t: float}
var _izlendi: bool = false

func kur() -> void:
	hamle = {ders = {evre = 2, bekle = 17.0}}

func basla(_ad: String) -> void:
	iptal()
	ders_bicim = son_bicim
	ders_agir = son_agir
	ders_kare = son_kare
	aktif = true
	el_aci = boss._yon().angle()
	el_uz = 12.0
	el_savur = 0.0
	el_saat = 0.0
	_el_olustur()
	boss._hazirlan()
	dunya.cakis(boss.merkez(), MOR, 1.8, 0.9, 0.5)
	dunya.parca(boss.merkez(), MOR, 16, -24)
	var carpan: float = 1.18 if ders_agir else 1.0
	for k in 3:
		var z: float = HAZIR + k * ARALIK
		_tekrar_yaz(k, z, carpan)
	var bitis: float = HAZIR + 3.0 * ARALIK + 0.15
	boss._adim(bitis, func() -> void: _kapat())
	boss._bitir(bitis + 0.05, 1.2)

func _el_olustur() -> void:
	el = Node2D.new()
	el.position = Vector2(0, -18)
	boss.add_child(el)
	silah_s = dunya._sprite("silahlar", 21, Vector2.ZERO, el)
	silah_s.frame = ders_kare
	silah_s.offset = Vector2(14, 0)
	silah_s.material = dunya.parlak
	silah_s.modulate = Color(0.85, 0.52, 1.0, 0.92)
	dunya.isik_ekle(el, Vector2(12, 0), Color("a050ff"), 0.85, 0.55)

func _tekrar_yaz(k: int, z: float, carpan: float) -> void:
	var bicim: String = ders_bicim
	match bicim:
		"don":
			boss._adim(z, func() -> void:
				boss.poz = 1
				Ses.cal("uyari", -10)
				dunya.tehlike(boss.merkez(), 58.0, UYARI, 20.0 * boss.guc * carpan, boss))
			boss._adim(z + UYARI_P, func() -> void:
				boss.poz = 2
				el_savur = 0.25
				Ses.cal("agir" if ders_agir else "savur", -4)
				dunya.kesik(boss, el_aci, 60.0, 350.0, 1.0, MOR, Vector2(0, -16)))
		"sapla", "atil":
			var yon_k: Array = [Vector2.RIGHT]
			boss._adim(z, func() -> void:
				boss.poz = 1
				Ses.cal("uyari", -10)
				var uz: float = 125.0 if bicim == "atil" else 95.0
				var hedef_p: Vector2 = icerde(boss.merkez() + boss._yon() * uz, 22.0)
				yon_k[0] = hedef_p - boss.merkez()
				el_aci = yon_k[0].angle()
				dunya.cizgi_uyari(boss.merkez(), hedef_p, 24.0, UYARI))
			boss._adim(z + UYARI_P, func() -> void:
				boss.poz = 2
				var v: Vector2 = yon_k[0]
				var d: float = maxf(v.length(), 20.0)
				var dir: Vector2 = v / d
				el_aci = dir.angle()
				el_savur = 0.16
				var hiz_a: float = clampf(d / 0.24, 220.0, 380.0)
				boss.atilma = dir * hiz_a
				boss.atilma_h = clampf(d / hiz_a, 0.12, 0.36)
				Ses.cal("agir", -3)
				dunya.kesik(boss, dir.angle(), 56.0 if bicim == "atil" else 48.0, 42.0, 1.0, MOR, Vector2(0, -16)))
		"cek":
			var aci_k: Array = [0.0]
			boss._adim(z, func() -> void:
				boss.poz = 1
				Ses.cal("uyari", -10)
				var yon: Vector2 = boss._yon()
				aci_k[0] = yon.angle()
				el_aci = aci_k[0]
				dunya.cizgi_uyari(boss.merkez(), boss.merkez() + yon * 160.0, 20.0, UYARI))
			boss._adim(z + UYARI_P, func() -> void:
				boss.poz = 2
				var yon: Vector2 = Vector2.from_angle(float(aci_k[0]))
				var bas: Vector2 = boss.merkez()
				var son: Vector2 = bas + yon * 160.0
				_zincir_ciz(yon, 160.0)
				Ses.cal("savur", -3)
				var o: Oyuncu = dunya.oyuncu
				var yakin_p: Vector2 = Geometry2D.get_closest_point_to_segment(o.merkez(), bas, son)
				if yakin_p.distance_to(o.merkez()) < 16.0:
					if o.hasar_al(16.0 * boss.guc * carpan, bas, 0.0):
						var cek_yon: Vector2 = (bas - o.merkez()).normalized()
						var mesafe: float = maxf(0.0, o.merkez().distance_to(bas) - boss.yaricap - 18.0)
						o.itilme = cek_yon * clampf(sqrt(1240.0 * mesafe), 120.0, 320.0)
						dunya.parca(o.merkez(), MOR, 12, 0))
		"ez":
			var yer_k: Array = [Vector2.ZERO]
			boss._adim(z, func() -> void:
				boss.poz = 1
				Ses.cal("uyari", -10)
				yer_k[0] = icerde(dunya.hedef(), 28.0)
				el_aci = (yer_k[0] - boss.merkez()).angle()
				dunya.tehlike(yer_k[0], 46.0, UYARI, 22.0 * boss.guc * carpan))
			boss._adim(z + UYARI_P, func() -> void:
				boss.poz = 2
				var p: Vector2 = yer_k[0]
				dunya.halka(p, 48.0, MOR)
				dunya.sars(5.0)
				Ses.cal("sarsinti", -6)
				var adet: int = 10 if ders_agir else 8
				for j in adet:
					var m: Mermi = dunya.mermi(p, Vector2.from_angle(TAU * j / adet + k * 0.35) * 92.0, 14.0 * boss.guc, "buyu", false)
					m.modulate = Color("d8a8ff"))
		"ok", "ucok", "buyu", "kure", "balta", "dalga":
			var aci_k: Array = [0.0]
			boss._adim(z, func() -> void:
				boss.poz = 1
				Ses.cal("uyari", -10)
				var yon: Vector2 = boss._yon()
				aci_k[0] = yon.angle()
				el_aci = aci_k[0]
				var gen: float = 12.0 if bicim in ["ok", "buyu"] else 20.0
				dunya.cizgi_uyari(boss.merkez(), boss.merkez() + yon * 110.0, gen, UYARI)
				dunya.cakis(boss.merkez() + yon * 14.0, MOR, 1.3, 0.45, UYARI))
			boss._adim(z + UYARI_P, func() -> void:
				boss.poz = 2
				_uzak_at(bicim, float(aci_k[0])))
		_:
			var yon_k: Array = [Vector2.RIGHT]
			boss._adim(z, func() -> void:
				boss.poz = 1
				Ses.cal("uyari", -10)
				var yon: Vector2 = boss._yon()
				yon_k[0] = yon
				el_aci = yon.angle()
				dunya.tehlike(icerde(boss.merkez() + yon * 32.0, 20.0), 44.0, UYARI, 18.0 * boss.guc * carpan))
			boss._adim(z + UYARI_P, func() -> void:
				boss.poz = 2
				var yon: Vector2 = yon_k[0]
				el_aci = yon.angle()
				el_savur = 0.22
				boss.atilma = yon * 200.0
				boss.atilma_h = 0.16
				Ses.cal("agir" if ders_agir else "savur", -4)
				dunya.kesik(boss, yon.angle(), 54.0, 150.0, 1.0 if k % 2 == 0 else -1.0, MOR, Vector2(0, -16)))

func _uzak_at(bicim: String, aci: float) -> void:
	match bicim:
		"ok", "ucok":
			Ses.cal("ok", -6)
			var aralik: float = 0.26 if bicim == "ucok" else 0.16
			for i in 3:
				var m: Mermi = dunya.mermi(boss.merkez(), Vector2.from_angle(aci + (i - 1) * aralik) * 165.0, 14.0 * boss.guc, "ok", false)
				m.modulate = Color("d8a8ff")
		"buyu":
			Ses.cal("buyu", -6)
			for i in 3:
				var m: Mermi = dunya.mermi(boss.merkez(), Vector2.from_angle(aci + (i - 1) * 0.28) * 135.0, 14.0 * boss.guc, "buyu", false)
				m.gudum = 0.7
				m.omur = 2.8
				m.modulate = Color("d8a8ff")
		"kure":
			Ses.cal("buyu", -4)
			var m: Mermi = dunya.mermi(boss.merkez(), Vector2.from_angle(aci) * 95.0, 16.0 * boss.guc, "kure", false)
			m.gudum = 1.6
			m.omur = 2.4
			m.modulate = Color("d8a8ff")
			m.bitis = func(p: Vector2) -> void:
				if not is_instance_valid(dunya) or not is_instance_valid(boss) or boss.oldu:
					return
				dunya.halka(p, 34.0, MOR)
				dunya.parca(p, Color("c5b0ff"), 14, 0)
				Ses.cal("sarsinti", -11)
				for j in 6:
					var b_m: Mermi = dunya.mermi(p, Vector2.from_angle(TAU * j / 6.0) * 80.0, 12.0 * boss.guc, "buyu", false)
					b_m.modulate = Color("d8a8ff")
		"balta":
			Ses.cal("agir", -5)
			var m: Mermi = dunya.mermi(boss.merkez(), Vector2.from_angle(aci) * 175.0, 17.0 * boss.guc, "balta", false)
			m.sahip = boss
			m.omur = 0.75
			m.modulate = Color("d090ff")
		"dalga":
			Ses.cal("buyu", -5)
			for i in 3:
				var m: Mermi = dunya.mermi(boss.merkez(), Vector2.from_angle(aci + (i - 1) * 0.2) * 160.0, 18.0 * boss.guc, "dalga", false)
				m.genis = 14.0
				m.omur = 0.95
				m.modulate = Color("d090ff")

func _zincir_ciz(yon: Vector2, uz: float) -> void:
	var n := Node2D.new()
	n.position = Vector2(0, -16)
	n.rotation = yon.angle()
	var adet: int = int(uz / 6.0)
	for i in adet:
		var h := Polygon2D.new()
		h.polygon = PackedVector2Array([Vector2(-3, -1.5), Vector2(3, -1.5), Vector2(3, 1.5), Vector2(-3, 1.5)] if i % 2 == 0 else [Vector2(-2, -0.8), Vector2(2, -0.8), Vector2(2, 0.8), Vector2(-2, 0.8)])
		h.color = MOR if i % 2 == 0 else Color("f0d8ff")
		h.material = dunya.parlak
		h.position.x = 10.0 + i * 6.0
		n.add_child(h)
	boss.add_child(n)
	zincirler.append({n = n, t = 0.0})

func isle(delta: float) -> void:
	var o: Oyuncu = dunya.oyuncu
	if o.durum == Oyuncu.D.SALDIRI and o.vurdu:
		if not _izlendi:
			_izlendi = true
			var bicim: String = str(o.adim[0])
			var agir_mi: bool = o.agir
			var kare: int = int(o.silah().kare)
			if aktif and bicim != ders_bicim and o.merkez().distance_to(boss.merkez()) < BOZMA_MENZIL:
				son_bicim = bicim
				son_agir = agir_mi
				son_kare = kare
				_boz()
				return
			son_bicim = bicim
			son_agir = agir_mi
			son_kare = kare
	else:
		_izlendi = false
	if aktif and is_instance_valid(el):
		el_saat += delta
		if el_savur > 0.0:
			el_savur = maxf(0.0, el_savur - delta)
		var a: float = el_aci
		if el_savur > 0.0 and ders_bicim not in ["ok", "ucok", "buyu", "kure", "balta", "dalga", "cek", "sapla", "atil"]:
			a += sin(el_savur * 28.0) * 1.1
		var nabiz: float = 0.78 + 0.2 * sin(el_saat * 12.0)
		el.position = Vector2(0, -18) + Vector2.from_angle(a) * el_uz
		el.rotation = a
		el.scale = Vector2(1.2, 1.2 * (-1.0 if absf(wrapf(a, -PI, PI)) > PI / 2.0 else 1.0))
		if is_instance_valid(silah_s):
			silah_s.modulate = Color(0.85, 0.52, 1.0, nabiz)
	for z_kayit in zincirler.duplicate():
		z_kayit.t += delta
		var n: Node2D = z_kayit.n
		if not is_instance_valid(n):
			zincirler.erase(z_kayit)
			continue
		var k: float = float(z_kayit.t) / ZINCIR_SURE
		if k >= 1.0:
			n.queue_free()
			zincirler.erase(z_kayit)
		elif k > 0.25:
			n.scale.x = lerpf(1.0, 0.08, (k - 0.25) / 0.75)

func _boz() -> void:
	dunya.parca(boss.merkez(), MOR, 22, -20)
	dunya.halka(boss.merkez(), 46.0, Color("c5f5dc"))
	dunya.sars(6.0)
	Ses.cal("kritik", -4)
	dunya.sayi(boss.merkez() + Vector2(0, -48), Dil.c("LESSON BROKEN"), Color("c5f5dc"))
	boss.sersemle(SERSEM_SURE)

func _kapat() -> void:
	aktif = false
	el_savur = 0.0
	if is_instance_valid(el):
		el.queue_free()
	el = null
	silah_s = null

func iptal() -> void:
	_kapat()
	for z_kayit in zincirler:
		var n: Node2D = z_kayit.n
		if is_instance_valid(n):
			n.queue_free()
	zincirler.clear()
	boss.govde.visible = true
	boss.govde.modulate.a = 1.0

func temiz() -> bool:
	return not aktif and not is_instance_valid(el) and zincirler.is_empty()

func _draw() -> void:
	if not aktif:
		return
	var p: Vector2 = boss.global_position
	draw_arc(p, BOZMA_MENZIL, 0, TAU, 36, Color(0.78, 0.48, 1.0, 0.16 + 0.05 * sin(el_saat * 6.0)), 1.0)
	draw_arc(p, 22.0 + sin(el_saat * 8.0) * 2.0, 0, TAU, 24, Color(0.78, 0.48, 1.0, 0.42), 1.5)
