extends BossOzel
## Yalancı Meyve: üç meyve düşer. Biri şifalıdır ve usulca parlar, öteki ikisi yaklaşınca ya da süresi dolunca patlar.

const SURE := 4.6
const R := 34.0
var meyveler: Array = []             # {n: Node2D, iyi: bool, t: float}

func kur() -> void:
	hamle = {meyve = {evre = 2, bekle = 15.0}}

func basla(_ad: String) -> void:
	boss._hazirlan()
	var kay := randf() * TAU
	var iyi := randi() % 3
	for i in 3:
		boss._adim(0.4 + i * 0.18, func(): _dusur(icerde(dunya.hedef() + Vector2.from_angle(kay + TAU * i / 3) * 58, 26), i == iyi))
	boss._adim(1.0, func(): boss.poz = 2)
	boss._bitir(1.6, 1.4)

func _dusur(p: Vector2, iyi: bool) -> void:
	var n := Node2D.new()
	n.position = p
	dunya.varlik.add_child(n)
	var s := dunya._sprite("arena/meyve", 1, Vector2(0, -90), n)
	s.create_tween().tween_property(s, "position:y", -7.0, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
	if iyi: dunya.isik_ekle(n, Vector2(0, -7), Color("ffe0a0"), 0.9, 0.5)
	Ses.cal("testi", -16)
	meyveler.append({n = n, iyi = iyi, t = -0.4})

func isle(delta: float) -> void:
	for m in meyveler.duplicate():
		m.t += delta
		if m.t < 0.0: continue
		var yakin: bool = m.n.position.distance_to(dunya.oyuncu.position) < 15
		if m.iyi and yakin:
			var n := Oyun.can_max() * 0.2
			Oyun.can = minf(Oyun.can_max(), Oyun.can + n)
			dunya.sayi(m.n.position + Vector2(0, -14), "+%d" % n, Color("a3e080"))
			dunya.parca(m.n.position, Color("ffe0a0"), 14, -30)
			Ses.cal("me", -8)
			_sil(m)
		elif not m.iyi and (yakin or m.t >= SURE - 0.8):
			dunya.tehlike(m.n.position, R, 0.7, 20 * boss.guc, null, 2.0).patlar = true
			_sil(m)
		elif m.t >= SURE:
			dunya.parca(m.n.position, Color("9a97a3"), 8, 0)
			_sil(m)

func _sil(m: Dictionary) -> void:
	meyveler.erase(m)
	m.n.queue_free()

func iptal() -> void:
	for m in meyveler.duplicate(): _sil(m)

func temiz() -> bool: return meyveler.is_empty()

func _draw() -> void:
	for m in meyveler:
		if m.t < 0: continue
		var p: Vector2 = m.n.position
		if m.iyi:                                          # ipucu: sıcak, yavaş soluyan bir halka
			draw_arc(p, 11 + sin(m.t * 4.0), 0, TAU, 24, Color(1, 0.88, 0.6, 0.45), 1.0)
		else: draw_circle(p, 9, Color(0.4, 0.1, 0.15, 0.25))
