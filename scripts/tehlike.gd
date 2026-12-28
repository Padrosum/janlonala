class_name Tehlike
extends Node2D
## Yerde uyarı gösteren gecikmeli alan saldırısı (daire ya da ışın).

var dunya: Dunya
var r := 20.0
var sure := 0.8
var hasar := 15.0
var takip: Node2D            # verilirse onunla birlikte hareket eder
var alev := false            # söndükten sonra bir süre yanmayı sürdürür
var ag := false              # örümcek ağı: bir süre kalır, içinde yürüyen yavaşlar
var zehir := 0.0
var dusmana := 0.0          # >0: altında kalan uyanık düşmana da işler
var kemik := false          # tavandan düşen kemik
var tas := false            # atılan ya da yağan taş; `atan` verilirse oradan kavisle gelir
var atan := Vector2.INF
var birak := true           # düşen taş yerde kalır (Dunya.tas_birak)
var kirar := false          # Dunya.vurgun: uyuyanı da vurur, testileri ve küpleri de kırar
var moloz := false          # devrilen sütun: ışın gibi çizilmez
var patlar := false         # yağ küpü: alev topu
var uzunluk := 0.0           # >0 ise ışın
var sadece_uyari := false
var t := 0.0
var _yak := 0.4

func _physics_process(delta: float) -> void:
	t += delta
	if is_instance_valid(takip):
		global_position = takip.merkez()
		if takip.oldu or takip.sersem > 0: queue_free()
	queue_redraw()
	if t >= sure and t - delta < sure: _patla()
	if alev and t > sure:
		_yak -= delta
		if _yak <= 0 and dunya.oyuncu.merkez().distance_to(global_position) < r:
			_yak = 0.7
			dunya.oyuncu.hasar_al(7, global_position, 20)
	if ag and t > sure and dunya.oyuncu.merkez().distance_to(global_position) < r: dunya.oyuncu.yavas = 0.15
	if t >= sure + (5.0 if ag else 3.0 if alev else 0.18): queue_free()

func _patla() -> void:
	if sadece_uyari:
		queue_free()
		return
	if dusmana > 0:
		for d in get_tree().get_nodes_in_group("dusman"):
			if d is Dusman and (kirar or d.durum != Dusman.D.UYKU) and _icinde(d.merkez(), d.yaricap): d.vurul(dusmana, (d.merkez() - global_position).normalized() * 70, 14)
	if kirar:
		for n in get_tree().get_nodes_in_group("kirilan"): if _icinde(n.global_position + Vector2(0, -4), 5): n.kiril()
	var o := dunya.oyuncu
	if _icinde(o.merkez(), 3) and o.hasar_al(hasar, global_position, 20 if ag else 170) and zehir > 0: o.zehir = zehir
	if alev or patlar: dunya.gorsel.leke.ekle(global_position, r * 0.7, Leke.YANIK)
	if alev: dunya.isik_ekle(self, Vector2(0, -6), Color("ff8a30"), 0.9, r / 45.0, true)
	if patlar:
		dunya.cakis(global_position, Color("ffb050"), 1.6, r / 30.0, 0.45)
		dunya.gorsel.dalga(global_position, r)
		dunya.parca(global_position, Color("f7a52b"), 40, -50)
		dunya.halka(global_position, r, Color("ffe08a"))
	if uzunluk <= 0 or moloz:
		dunya.sars(3.5)
		Ses.cal("sarsinti", -11)
		dunya.parca(global_position, Color("a3b956") if zehir > 0 else Color("a3633f"), 12, -30)
	else: Ses.cal("buyu", -14)
	if tas and birak: dunya.tas_birak(global_position)

func _icinde(q: Vector2, pay: float) -> bool:
	var p := to_local(q)
	return absf(p.y) < r + pay and p.x > 0 and p.x < uzunluk if uzunluk > 0 else p.length() < r + pay

func _draw() -> void:
	var c := Color(0.55, 0.85, 0.2) if zehir > 0 else Color(1, 0.22, 0.12)
	var k := minf(1, t / sure)
	if uzunluk > 0:
		if t >= sure:
			if not moloz: draw_rect(Rect2(0, -r, uzunluk, r * 2), Color(0.8, 1, 0.95, 0.9 - (t - sure) * 4))
		else:
			draw_rect(Rect2(0, -r, uzunluk, r * 2), Color(c, 0.13))
			draw_rect(Rect2(0, -r * k, uzunluk, r * 2 * k), Color(c, 0.2))
	elif t >= sure and alev:
		draw_circle(Vector2.ZERO, r, Color(0.85, 0.25, 0.08, 0.35))
		for i in 9:
			var p := Vector2.from_angle(i * 2.4) * r * (0.25 + 0.08 * i)
			var b := 6.0 + 3.0 * sin(t * 11 + i * 1.7)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-3, 0), p + Vector2(0, -b), p + Vector2(3, 0)]), Color("f7a52b") if i % 2 else Color("ffe08a"))
	elif t >= sure and ag:
		var a := minf(0.75, (sure + 5.0 - t) * 0.8)
		draw_circle(Vector2.ZERO, r, Color(0.8, 0.85, 0.8, a * 0.2))
		for i in 8:
			var y := Vector2.from_angle(i * TAU / 8 + 0.2)
			draw_line(Vector2.ZERO, y * r, Color(0.92, 0.94, 0.88, a), 1.0)
			for u: float in [0.35, 0.65, 0.95]: draw_line(y * r * u, y.rotated(TAU / 8) * r * u, Color(0.92, 0.94, 0.88, a * 0.8), 1.0)
	elif t >= sure: draw_circle(Vector2.ZERO, r, Color(1, 0.9, 0.6, 0.8 - (t - sure) * 4))
	else:
		draw_circle(Vector2.ZERO, r, Color(c, 0.14))
		draw_circle(Vector2.ZERO, r * k, Color(c, 0.22))
		draw_arc(Vector2.ZERO, r, 0, TAU, 32, Color(c, 0.75), 1.0)
	if tas and t < sure:
		var u := t / sure
		var p := Vector2(0, -210.0 * (sure - t) / 0.5) if atan == Vector2.INF else to_local(atan) * (1.0 - u) + Vector2(0, -46.0 * sin(u * PI))
		if p.y > -230:
			draw_circle(p + Vector2(0, -4), 6, Color("120c14"))
			draw_circle(p + Vector2(0, -4), 5, Color("77748a"))
			draw_circle(p + Vector2(-1, -5), 3, Color("a8a4b4"))
			draw_rect(Rect2(p + Vector2(-3, -8), Vector2(2, 2)), Color("dcd8e2"))
	if kemik and t < sure + 0.05:                                        # son yarım saniyede düşerken görünür
		var y := -190.0 * maxf(0, sure - t) / 0.45
		if y > -200:
			draw_circle(Vector2(0, y - 6), 6, Color("120c14"))
			draw_circle(Vector2(0, y - 6), 5, Color("e8d5a8"))
			draw_rect(Rect2(-3, y - 3, 6, 4), Color("c9b795"))
			for x: int in [-3, 1]: draw_rect(Rect2(x, y - 8, 2, 3), Color("120c14"))
