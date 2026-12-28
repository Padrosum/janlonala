extends Node
## Dokunmatik kontrol testi.  godot --headless --fixed-fps 60 -- --dokunmatik --dokunma
var ana: Node
var hata := 0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ana = get_parent()
	_kos.call_deferred()
func bak(ne: String, dogru: bool) -> void:
	print(("  tamam  " if dogru else "  HATA   ") + ne)
	if not dogru: hata += 1
func sn(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func dokun(i: int, p: Vector2, bas: bool) -> void:
	var o := InputEventScreenTouch.new()
	o.index = i
	o.position = p
	o.pressed = bas
	get_viewport().push_input(o, true)
func surukle(i: int, p: Vector2) -> void:
	var o := InputEventScreenDrag.new()
	o.index = i
	o.position = p
	get_viewport().push_input(o, true)
func _kos() -> void:
	var ar = ana.arayuz
	Oyun.yeni_oyun(1, "Dokunma", "tas", Gorunus.varsayilan())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.silahlar[1] = Esya.silah("mizrak")
	Oyun.etkin = Esya.tilsim("a_sifa")
	Oyun.hesapla()
	ar.kapat()
	Oyun.inise_basla()
	ana._kur(false)
	for d in get_tree().get_nodes_in_group("dusman"): d.free()
	await sn(0.2)
	var o: Oyuncu = ana.dunya.oyuncu
	var dk: Dokunma = ar.dokunma
	var l := dk.dugmeler()
	var adlar := l.keys()
	bak("düğmeler tam", adlar.size() == 8)
	var cakisma := false
	for i in adlar.size():
		for j in i:
			if l[adlar[i]][0].distance_to(l[adlar[j]][0]) < l[adlar[i]][1] + l[adlar[j]][1]: cakisma = true
	bak("düğmeler çakışmıyor, ekranda", not cakisma and l.values().all(func(b): return b[0].x + b[1] <= ar.W and b[0].y + b[1] <= 810 and b[0].x - b[1] > ar.W * 0.5))
	# çubuk
	var bas := o.position
	dokun(0, Vector2(250, 600), true)
	await sn(0.05)
	bak("dokunmak tek başına yürütmez", dk.yon == Vector2.ZERO)
	surukle(0, Vector2(330, 600))
	await sn(0.4)
	bak("çubuk sağa yürütür", o.position.x > bas.x + 10 and absf(o.position.y - bas.y) < 2)
	surukle(0, Vector2(500, 600))
	await sn(0.05)
	bak("parmak uzaklaşınca taban izler", dk.cubuk._base.global_position.x + Dokunma.CUBUK > 380 and dk.yon.x > 0.99)
	# çubuk basılıyken ikinci parmakla yuvarlan
	await sn(0.1)
	dokun(1, l.yuvarlan[0], true)
	await sn(0.08)
	bak("yürürken yuvarlanma", o.durum == Oyuncu.D.YUVARLAN and o.yuvarlan_yon.x > 0.9)
	dokun(1, l.yuvarlan[0], false)
	dokun(0, Vector2(500, 600), false)
	await sn(0.05)
	bak("bırakınca durur", dk.yon == Vector2.ZERO)
	await sn(1.2)
	# düşman yokken vuruş yürünen yöne gider
	for y: Vector2 in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2(-1, 1).normalized()]:
		dokun(0, Vector2(300, 600), true)
		surukle(0, Vector2(300, 600) + y * 60)
		await sn(0.1)
		dokun(2, l.hafif[0], true)
		dokun(2, l.hafif[0], false)
		await sn(0.08)
		bak("savuruş yönü %s" % y, o.durum == Oyuncu.D.SALDIRI and o.bakis.dot(y) > 0.97)
		dokun(0, Vector2(300, 600), false)
		await sn(0.9)
	dk.kumanda = true
	for y: Array in [["sol", Vector2.LEFT], ["asagi", Vector2.DOWN]]:
		Input.action_press(y[0])
		await sn(0.1)
		bak("kumanda: bakış yürünen yöne döner (%s)" % y[0], o.bakis.dot(y[1]) > 0.97)
		Input.action_release(y[0])
	dk.kumanda = false
	await sn(0.2)
	# nişan ve saldırı
	var d: Dusman = ana.dunya.dusman_ekle("ceset", o.position + Vector2(-24, 0), false)
	var can := d.can
	await sn(0.1)
	dokun(2, l.hafif[0], true)
	await sn(1.6)
	bak("nişan yakındaki düşmana döner, basılı tutmak kombo sürdürür", o.bakis.x < 0 and (not is_instance_valid(d) or d.can < can - Esya.silah_hasari(Oyun.silah())))
	dokun(2, l.hafif[0], false)
	bak("nişan alınan düşman işaretlenir", not is_instance_valid(d) or d.oldu or dk.hedef == d)
	await sn(0.9)
	# saldırı düğmesinden sürükleyince nişan elle: düşman solda, vuruş yukarı
	d = ana.dunya.dusman_ekle("ceset", o.position + Vector2(-30, 0), false)
	dokun(2, l.hafif[0], true)
	surukle(2, l.hafif[0] + Vector2(0, -70))
	await sn(0.6)
	bak("saldırı düğmesinden sürüklemek elle nişan alır", dk.nisan == Vector2.UP and o.bakis.dot(Vector2.UP) > 0.97)
	dokun(2, l.hafif[0] + Vector2(0, -70), false)
	bak("bırakınca kendiliğinden nişana döner", dk.nisan == Vector2.ZERO)
	for x in get_tree().get_nodes_in_group("dusman"): x.free()
	await sn(1.5)
	# boş yerde kaydırınca o yöne yuvarlan; yavaş sürükleme sayılmaz
	dokun(4, Vector2(760, 330), true)
	surukle(4, Vector2(760, 250))
	await sn(0.06)
	bak("kaydırınca o yöne yuvarlanır", o.durum == Oyuncu.D.YUVARLAN and o.yuvarlan_yon.dot(Vector2.UP) > 0.97)
	dokun(4, Vector2(760, 250), false)
	await sn(1.2)
	dokun(2, l.agir[0], true)
	await sn(0.08)
	bak("ağır saldırı", o.durum == Oyuncu.D.SALDIRI and o.agir)
	dokun(2, l.agir[0], false)
	await sn(1.5)
	var t := Oyun.testi
	dokun(2, l.ic[0], true)
	dokun(2, l.ic[0], false)
	await sn(1.0)
	bak("iksir", Oyun.testi == t - 1)
	dokun(2, l.degistir[0], true)
	dokun(2, l.degistir[0], false)
	await sn(0.1)
	bak("silah değişir", Oyun.silah().ad == "mizrak")
	Oyun.can = 40
	dokun(2, l.tilsim[0], true)
	dokun(2, l.tilsim[0], false)
	await sn(0.3)
	bak("tılsım", o.buyu_t > 0)
	# paneller
	dokun(3, l.canta[0], true)
	await sn(0.05)
	bak("çanta basınca değil", ar.panel == null)
	dokun(3, l.canta[0], false)
	bak("bırakınca açılır", ar.panel is Envanter)
	dokun(0, Vector2(200, 600), true)
	surukle(0, Vector2(300, 600))
	bak("panel açıkken kontroller ölü", dk.yon == Vector2.ZERO)
	ana.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	bak("geri tuşu paneli kapatır", ar.panel == null)
	ana.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	bak("geri tuşu duraklatır", ar.panel != null and get_tree().paused)
	ar.kapat()
	ana.notification(NOTIFICATION_APPLICATION_PAUSED)
	bak("arka plana geçince durur ve kaydeder", get_tree().paused and Oyun.dolu(1))
	ar.kapat()
	# etkileşim düğmesi: girişteki çıkış merdiveni
	for n in get_tree().get_nodes_in_group("etkilesim"):
		if n.tur == "cikis": o.position = n.position + Vector2(0, 10)
	await sn(0.2)
	var k := dk.ipucu_kutusu()
	bak("etkileşim düğmesi çıkar", k.has_area())
	dokun(1, k.get_center(), true)
	dokun(1, k.get_center(), false)
	await sn(0.2)
	bak("etkileşim çalışır", ar.panel != null)
	ar.kapat()
	# ağaçta yanlışlıkla satın alma yok
	Oyun.ruh = 5000
	ar.ekran_ac(AgacEkrani.new())
	ar.panel.al(1, 0)
	bak("ağaç: ilk dokunuş yalnız gösterir", Oyun.ruh == 5000)
	ar.panel.al(1, 0)
	bak("ağaç: ikincisi alır", Oyun.ruh < 5000)
	ar.kapat()
	# düğme düzeni: taşı, çakışanı geri al, sol el, kayıt biçimi
	ar.ekran_ac(DugmeDuzeni.new().kur(ar.kapat))
	await sn(0.05)
	var ilk: Vector2 = dk.dugmeler(true).ic[0]
	dokun(0, ilk, true)
	surukle(0, ilk + Vector2(-90, -60))
	dokun(0, ilk + Vector2(-90, -60), false)
	bak("düğme taşınır", dk.dugmeler(true).ic[0].distance_to(ilk + Vector2(-90, -60)) < 1)
	var yeni: Vector2 = dk.dugmeler(true).ic[0]
	dokun(0, yeni, true)
	surukle(0, dk.dugmeler(true).agir[0])
	dokun(0, dk.dugmeler(true).agir[0], false)
	bak("üst üste bırakılan düğme geri döner", dk.dugmeler(true).ic[0].distance_to(yeni) < 1)
	Oyun.ayar.solak = true
	bak("sol el: düğmeler sola geçer", dk.dugmeler(true).values().all(func(b): return b[0].x < ar.W / 2 and b[0].x - b[1] >= 0))
	ar.kapat()
	await sn(0.1)
	dokun(0, Vector2(1200, 600), true)
	surukle(0, Vector2(1100, 600))
	await sn(0.05)
	bak("sol el: çubuk sağda çalışır", dk.yon.x < -0.99)
	dokun(0, Vector2(1100, 600), false)
	Oyun.ayar = JSON.parse_string(JSON.stringify(Oyun.ayar))
	bak("düzen kayıttan aynı döner", dk.dugmeler(true).ic[0].x < ar.W / 2 and Dokunma.yeri("ic").distance_to(dk.koseye(dk.dugmeler(true).ic[0])) < 1)
	Oyun.ayar.merge({solak = false, yer = {}, dugme = 1.3}, true)
	l = dk.dugmeler()
	bak("en büyük boyda ekranda ve çakışmıyor", l.values().all(func(b): return b[0].x + b[1] <= ar.W and b[0].x - b[1] > ar.W * 0.46) and l.keys().all(func(p): return l.keys().all(func(q): return p == q or l[p][0].distance_to(l[q][0]) >= l[p][1] + l[q][1])))
	Oyun.ayar.dugme = 1.0
	# kumanda
	var j := InputEventJoypadButton.new()
	j.pressed = true
	get_viewport().push_input(j, true)
	await sn(0.1)
	bak("kumanda kullanılınca düğmeler gizlenir", not dk.visible)
	dokun(0, Vector2(700, 300), true)
	dokun(0, Vector2(700, 300), false)
	await sn(0.1)
	bak("dokununca geri gelir", dk.visible)
	print("DOKUNMA %s: %d hata" % ["TAMAM" if hata == 0 else "BİTTİ", hata])
	get_tree().quit(1 if hata else 0)
