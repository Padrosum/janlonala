extends BossOzel
## Pusu: karanliga karisir, yalniz iki gozu oyuncunun cevresinde dolanir; gozler parlayinca ustune atlar.

enum D { YOK, SOL, DOLAN, PARLA, ATIL, ARA }

const SOL_SURE := 0.5
const DOLAN_SURE_1 := 1.2
const DOLAN_SURE_2 := 1.1
const GIZLI_UST := 2.4
const PARLA_SURE := 0.55
const ATIL_SURE := 0.3
const ARA_SURE := 0.25
const SERSEM_SURE := 1.4
const HASAR := 22.0
const VURUS_R := 34.0
const DOLAN_MIN := 70.0
const DOLAN_MAX := 90.0

var durum := D.YOK
var govde_a := 1.0
var faz_t := 0.0
var gizli_t := 0.0
var yaprak_t := 0.0
var dolan_sure := DOLAN_SURE_1
var dolan_r := 80.0
var dolan_yon := 1.0
var sira := 0
var toplam := 1
var hedef_p := Vector2.ZERO
var _tehlike: Tehlike

func kur() -> void:
	hamle = {pusu = {evre = 2, bekle = 16.0}}
	material = dunya.parlak
	z_index = 5                       # gözler ağaçların üstünde: nerede olduğu hep okunur

func basla(_ad: String) -> void:
	sira = 0
	toplam = 2 if boss.evre >= 2 else 1
	_pusu_baslat()
	boss._bitir(8.5, 1.3)

func _pusu_baslat() -> void:
	durum = D.SOL
	faz_t = 0.0
	gizli_t = 0.0
	yaprak_t = 0.2
	govde_a = 1.0
	dolan_r = randf_range(DOLAN_MIN, DOLAN_MAX)
	dolan_yon = -1.0 if randf() < 0.5 else 1.0
	dolan_sure = DOLAN_SURE_2 if sira == 1 else DOLAN_SURE_1
	boss._hazirlan()
	dunya.parca(boss.merkez(), Color("4e6b3a"), 10, -20)

func isle(delta: float) -> void:
	if durum == D.YOK or boss.donuk > 0.0: return
	faz_t += delta
	match durum:
		D.SOL:
			gizli_t += delta
			govde_a = clampf(1.0 - faz_t / SOL_SURE, 0.0, 1.0)
			if faz_t >= SOL_SURE:
				durum = D.DOLAN
				faz_t = 0.0
				govde_a = 0.0
				yaprak_t = 0.35
		D.DOLAN:
			gizli_t += delta
			govde_a = 0.0
			_dolan(delta)
			yaprak_t -= delta
			if yaprak_t <= 0.0:
				yaprak_t = 0.38
				dunya.parca(boss.global_position + Vector2(randf_range(-6.0, 6.0), -4.0), Color("5b7a3d"), 4, -18)
				Ses.cal("savur", -19.0, 0.25)
			if faz_t >= dolan_sure or gizli_t >= GIZLI_UST:
				_parla_baslat()
		D.PARLA:
			govde_a = 0.0
			if faz_t >= PARLA_SURE:
				_atil_baslat()
		D.ATIL:
			govde_a = 1.0
			if faz_t >= ATIL_SURE:
				sira += 1
				if sira < toplam:
					durum = D.ARA
					faz_t = 0.0
					boss.poz = 0
				else:
					_bitis()
		D.ARA:
			govde_a = 1.0
			if faz_t >= ARA_SURE:
				_pusu_baslat()

func _dolan(delta: float) -> void:
	var oyuncu_p: Vector2 = dunya.oyuncu.position
	var fark: Vector2 = boss.global_position - oyuncu_p
	var cur_aci: float = fark.angle() if fark.length_squared() > 1.0 else 0.0
	var yeni_aci: float = cur_aci
	if sira == 1:
		var bakis: Vector2 = dunya.oyuncu.bakis
		var arka: Vector2 = -bakis if bakis.length_squared() > 0.01 else Vector2.DOWN
		var df: float = angle_difference(cur_aci, arka.angle())
		yeni_aci = cur_aci + clampf(df, -4.8 * delta, 4.8 * delta)
	else:
		yeni_aci = cur_aci + dolan_yon * 2.0 * delta
	var hedef_konum: Vector2 = _uygun_nokta(oyuncu_p, yeni_aci, dolan_r)
	boss.global_position = boss.global_position.lerp(hedef_konum, 1.0 - exp(-9.0 * delta))

func _parla_baslat() -> void:
	durum = D.PARLA
	faz_t = 0.0
	govde_a = 0.0
	boss.velocity = Vector2.ZERO
	hedef_p = icerde(dunya.hedef(), 24.0)
	dunya.cizgi_uyari(boss.merkez(), hedef_p, 24.0, PARLA_SURE)
	_tehlike = dunya.tehlike(hedef_p, VURUS_R, PARLA_SURE + ATIL_SURE, HASAR * boss.guc)
	Ses.cal("uyari", -8.0, 0.1)
	dunya.parca(boss.merkez() + Vector2(0, -4), Color("ffaa33"), 6, -24)

func _atil_baslat() -> void:
	durum = D.ATIL
	faz_t = 0.0
	govde_a = 1.0
	boss.poz = 2
	var fark: Vector2 = hedef_p - boss.merkez()
	boss.atilma = fark / ATIL_SURE
	boss.atilma_h = ATIL_SURE
	boss.dev.zipla(ATIL_SURE, 22.0)
	Ses.cal("agir", -2.0)
	Ses.cal("kukre", -7.0, 0.12)
	dunya.parca(boss.merkez(), Color("4e6b3a"), 14, -20)
	dunya.sars(4.0)

func _bitis() -> void:
	durum = D.YOK
	govde_a = 1.0
	gizli_t = 0.0
	boss.poz = 0
	boss.bekle = 1.3 * (0.45 if boss.son_nefes else (0.7 if boss.evre == 2 else 1.0))
	boss.plan = []
	_golge_guncelle()

func hasar(n: float, sessiz: bool) -> float:
	if durum == D.DOLAN: return 0.0
	if durum == D.SOL and govde_a <= 0.2: return 0.0
	if durum == D.PARLA and not sessiz and n > 0.0:
		boss.sersemle(SERSEM_SURE)
	return n

func gorunum(govde: Sprite2D) -> void:
	govde.modulate.a = govde_a
	_golge_guncelle()

func _golge_guncelle() -> void:
	var golge: CanvasItem = boss.get_node_or_null("Golge")
	if golge: golge.modulate.a = govde_a

func iptal() -> void:
	durum = D.YOK
	govde_a = 1.0
	faz_t = 0.0
	gizli_t = 0.0
	yaprak_t = 0.0
	sira = 0
	toplam = 1
	if is_instance_valid(_tehlike): _tehlike.queue_free()
	_tehlike = null
	if is_instance_valid(boss) and is_instance_valid(boss.govde):
		boss.govde.visible = true
		boss.govde.modulate.a = 1.0
		_golge_guncelle()

func temiz() -> bool:
	return durum == D.YOK and not is_instance_valid(_tehlike)

func _bos_mu(p: Vector2) -> bool:
	if not dunya.boss_alani.grow(-24.0).has_point(p): return false
	if dunya.duvar_mi(p): return false
	for d: Vector2 in [Vector2(11, 0), Vector2(-11, 0), Vector2(0, 11), Vector2(0, -11)]:
		if dunya.duvar_mi(p + d): return false
	return true

func _uygun_nokta(merkez: Vector2, aci: float, r: float) -> Vector2:
	for kay: float in [0.0, 0.35, -0.35, 0.75, -0.75, 1.2, -1.2, 1.7, -1.7, PI]:
		for mes: float in [r, DOLAN_MIN, DOLAN_MAX]:
			var p: Vector2 = icerde(merkez + Vector2.from_angle(aci + kay) * mes, 24.0)
			if _bos_mu(p): return p
	return icerde(boss.global_position, 24.0)

func _draw() -> void:
	if durum != D.DOLAN and durum != D.PARLA: return
	var goz_m: Vector2 = boss.merkez() + Vector2(0, -4)
	var yon: Vector2 = (dunya.oyuncu.merkez() - goz_m).normalized()
	var sag: Vector2 = yon.orthogonal() * 5.0
	var parlak_mi: bool = durum == D.PARLA
	var nabiz: float = 0.5 + 0.5 * sin(saat * (28.0 if parlak_mi else 6.0))
	if parlak_mi:
		var k: float = clampf(faz_t / PARLA_SURE, 0.0, 1.0)
		draw_arc(goz_m, 10.0 + (1.0 - k) * 10.0, 0.0, TAU, 20, Color(1.0, 0.35, 0.15, 0.35 + 0.45 * k), 1.0)
	for s: float in [-1.0, 1.0]:
		var p: Vector2 = goz_m + sag * s
		if parlak_mi:
			draw_circle(p, 10.0 + nabiz * 2.0, Color(1.0, 0.3, 0.1, 0.22))
			draw_circle(p, 4.4 + nabiz * 1.2, Color(1.0, 0.22, 0.12, 0.7))
			draw_circle(p, 2.8, Color(1.0, 0.92, 0.45, 1.0))
			draw_line(p - Vector2(8, 0), p + Vector2(8, 0), Color(1.0, 0.9, 0.35, 0.9), 1.0)
		else:
			draw_circle(p, 7.0 + nabiz, Color(1.0, 0.3, 0.1, 0.16))
			draw_circle(p, 3.4 + nabiz * 0.5, Color(0.95, 0.25, 0.12, 0.6))
			draw_circle(p, 2.0, Color(1.0, 0.8, 0.3, 1.0))
