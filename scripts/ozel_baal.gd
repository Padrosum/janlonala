extends BossOzel
## Bedel: Baal bir tarikatciyi alt koseden ocaga dogru cagirir; oyuncu yaninda durup kurtarirsa Baal sersemler.

const YURUME_SURE: float = 8.5
const KURTAR_R: float = 20.0
const KURTAR_SURE: float = 0.7
const OCAK_KAYMA: Vector2 = Vector2(168.0, 52.0)
const KOSE_SOL: Vector2 = Vector2(44.0, 204.0)
const KOSE_SAG: Vector2 = Vector2(276.0, 204.0)
const HASAR_ORAN: float = 0.05
const SIFA_ORAN: float = 0.08
const SERSEM_SURE: float = 2.2
const MERMI_SAYI: int = 12
const MERMI_HIZ: float = 82.0
const MERMI_HASAR: float = 13.0

var kurbanlar: Array = []          # {n: Node2D, s: Sprite2D, dolu: Polygon2D, bas: Vector2, hedef: Vector2, ilerle: float, kurtar: float, adim: float}

func kur() -> void:
	hamle = {bedel = {evre = 2, bekle = 24.0}}

func basla(_ad: String) -> void:
	boss._hazirlan()
	Ses.cal("kukre", -6)
	boss._adim(0.8, func():
		boss.poz = 2
		_kurban_cagir())
	boss._bitir(1.3, 1.0)

func _ocak_yeri() -> Vector2:
	return dunya.boss_alani.position + OCAK_KAYMA

func _kurban_cagir() -> void:
	var kose: Vector2 = KOSE_SOL if randf() < 0.5 else KOSE_SAG
	var bas: Vector2 = dunya.boss_alani.position + kose
	var hedef: Vector2 = _ocak_yeri()
	var n := Node2D.new()
	n.position = bas
	dunya.varlik.add_child(n)
	var golge := Polygon2D.new()
	golge.color = Color(0, 0, 0, 0.35)
	golge.polygon = PackedVector2Array([Vector2(-7, 0), Vector2(-5, -2), Vector2(5, -2), Vector2(7, 0), Vector2(5, 2), Vector2(-5, 2)])
	n.add_child(golge)
	var s: Sprite2D = dunya._sprite("kurbanci", 10, Vector2.ZERO, n)
	var boy: float = float(s.texture.get_height())
	s.offset.y = -boy * 0.5 + 2.0
	s.flip_h = hedef.x < bas.x
	dunya.isik_ekle(n, Vector2(0, -10), Color("ffb050"), 0.7, 0.45)
	var bar_y: float = -boy - 3.0
	var arka := Polygon2D.new()
	arka.polygon = PackedVector2Array([Vector2(-8, bar_y), Vector2(8, bar_y), Vector2(8, bar_y + 3), Vector2(-8, bar_y + 3)])
	arka.color = Color("120c14")
	arka.material = dunya.parlak
	n.add_child(arka)
	var dolu := Polygon2D.new()
	dolu.polygon = PackedVector2Array([Vector2(0, 0), Vector2(14, 0), Vector2(14, 1), Vector2(0, 1)])
	dolu.position = Vector2(-7, bar_y + 1)
	dolu.scale.x = 0.0
	dolu.color = Color("ffb040")
	dolu.material = dunya.parlak
	n.add_child(dolu)
	dunya.parca(bas + Vector2(0, -8), Color("ff9a40"), 14, -20)
	dunya.halka(bas, 20.0, Color("ff9a40"))
	Ses.cal("uyari", -6)
	kurbanlar.append({n = n, s = s, dolu = dolu, bas = bas, hedef = hedef, ilerle = 0.0, kurtar = 0.0, adim = 0.0})

func isle(delta: float) -> void:
	for k in kurbanlar.duplicate():
		var n: Node2D = k.n
		var s: Sprite2D = k.s
		var dolu: Polygon2D = k.dolu
		var hedef: Vector2 = k.hedef
		var bas: Vector2 = k.bas
		var yakin: bool = not dunya.oyuncu.oldu and n.position.distance_to(dunya.oyuncu.position) <= KURTAR_R
		if yakin:
			k.kurtar = float(k.kurtar) + delta
		else:
			k.kurtar = maxf(0.0, float(k.kurtar) - delta)
		if float(k.kurtar) >= KURTAR_SURE:
			_kurtar(k)
			return
		var hiz_carpan: float = 0.25 if yakin else 1.0
		k.ilerle = minf(1.0, float(k.ilerle) + delta * hiz_carpan / YURUME_SURE)
		n.position = bas.lerp(hedef, float(k.ilerle))
		k.adim = float(k.adim) + delta * (2.5 if yakin else 5.5)
		s.frame = 4 + int(float(k.adim)) % 6
		s.flip_h = hedef.x < bas.x
		dolu.scale.x = clampf(float(k.ilerle), 0.0, 1.0)
		dolu.color = Color("a3e080") if yakin else Color("ffb040")
		if float(k.ilerle) >= 1.0:
			_ocaga_vardi(k)

func _kurtar(k: Dictionary) -> void:
	var p: Vector2 = (k.n as Node2D).position
	var s: Sprite2D = k.s
	dunya.golge_iz(s, p)
	dunya.halka(p, 26.0, Color("a3e080"))
	dunya.cakis(p + Vector2(0, -10), Color("c5f5dc"), 1.6, 0.7, 0.35)
	dunya.parca(p + Vector2(0, -8), Color("c5f5dc"), 18, -28)
	Ses.cal("me", -6)
	_sil(k)
	boss.vurul(boss.can_en * HASAR_ORAN, Vector2.ZERO, 0, false, true)
	if not boss.oldu:
		boss.sersemle(SERSEM_SURE)

func _ocaga_vardi(k: Dictionary) -> void:
	var p: Vector2 = k.hedef
	_sil(k)
	dunya.halka(p, 42.0, Color("ff8a30"))
	dunya.cakis(p, Color("ffa040"), 2.6, 1.4, 0.45)
	dunya.gorsel.dalga(p, 40.0)
	dunya.gorsel.leke.ekle(p, 24.0, Leke.YANIK)
	dunya.parca(p, Color("ff8a30"), 28, -35)
	dunya.sars(7.0)
	Ses.cal("sarsinti", -4)
	var eski: float = boss.can
	var tavan: float = maxf(boss.can, boss.can_en * 0.5)
	boss.can = minf(tavan, boss.can + boss.can_en * SIFA_ORAN)
	var kazanilan: float = boss.can - eski
	if kazanilan > 0.0:
		dunya.sayi(boss.merkez() + Vector2(0, -24), "+%d" % int(round(kazanilan)), Color("ff9a50"))
	boss._halka(MERMI_SAYI, MERMI_HIZ, MERMI_HASAR, "alev", randf() * TAU)

func _sil(k: Dictionary) -> void:
	kurbanlar.erase(k)
	var n: Node2D = k.n
	if is_instance_valid(n):
		n.queue_free()

func iptal() -> void:
	for k in kurbanlar.duplicate():
		_sil(k)
	boss.govde.visible = true
	boss.govde.modulate.a = 1.0

func temiz() -> bool:
	return kurbanlar.is_empty()

func _draw() -> void:
	for k in kurbanlar:
		var p: Vector2 = (k.n as Node2D).position
		var hedef: Vector2 = k.hedef
		var kurtar_oran: float = clampf(float(k.kurtar) / KURTAR_SURE, 0.0, 1.0)
		var ilerle: float = clampf(float(k.ilerle), 0.0, 1.0)
		draw_line(p, hedef, Color(1.0, 0.6, 0.25, 0.28), 1.0)
		draw_arc(hedef, 10.0, -PI * 0.5, -PI * 0.5 + TAU * ilerle, 24, Color(1.0, 0.55, 0.2, 0.65), 1.5)
		var nabiz: float = sin(saat * 5.0) * 1.0
		draw_arc(p, KURTAR_R + nabiz, 0.0, TAU, 28, Color(0.65, 0.92, 0.55, 0.45), 1.0)
		if kurtar_oran > 0.0:
			draw_circle(p, KURTAR_R * kurtar_oran, Color(0.65, 0.95, 0.55, 0.28))
			draw_arc(p, KURTAR_R, -PI * 0.5, -PI * 0.5 + TAU * kurtar_oran, 28, Color("c5f5dc"), 1.5)
