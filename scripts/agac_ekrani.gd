class_name AgacEkrani
extends Ekran
## Yasak Ağaç: dört dal, aşağıdan yukarı büyür.

var _dugme := {}
var _bilgi: Label
var _ust: Label
var _cizim: Control
var _sifir := false
var _bakilan := ""              # dokunmatikte ilk dokunuş gösterir, ikincisi alır

func kur_ekran() -> void:
	baslik(Dil.c("THE FORBIDDEN TREE"), Dil.c("\"He does not want you to be wise.\"  Feed it with your souls and let its branches grow."))
	_ust = koy(Kit.etiket("", 30), Vector2(1130, 50))
	_cizim = Control.new()
	_cizim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cizim.draw.connect(_ciz)
	add_child(_cizim)
	for d in 4:
		var l := Kit.etiket(Agac.DAL[d].ad + "\n" + Dil.c(Agac.DAL[d].alt), 26, Color(Agac.DAL[d].renk), true)
		l.custom_minimum_size.x = 240
		koy(l, Vector2(_yer(d, 0).x - 120, 690))
		for i in 5:
			var b := Kit.dugme("", func(): al(d, i), 210, true, 24)
			b.custom_minimum_size.y = 74
			b.focus_entered.connect(func(): bak(d, i))
			koy(b, _yer(d, i) - Vector2(105, 37))
			_dugme[Agac.kimlik(d, i)] = b
	_bilgi = Kit.etiket("", 27, Kit.KEMIK, false, 300)
	koy(Kit.cerceve(_bilgi, Vector2(340, 330)), Vector2(1050, 130))
	koy(Kit.dugme(Dil.c("Take back all souls"), sifirla, 340, true, 28), Vector2(1050, 480))
	koy(Kit.dugme(Dil.c("Leave"), geri, 340, true, 28), Vector2(1050, 566 if Kit.mobil else 545))
	tazele()
	Kit.odakla(_dugme["0.0"])

func _yer(d: int, i: int) -> Vector2: return Vector2(165 + d * 245, 640 - i * 112)

func _ciz() -> void:
	for d in 4:
		var r := Color(Agac.DAL[d].renk)
		for i in range(1, 5): _cizim.draw_line(_yer(d, i - 1), _yer(d, i), r if int(Oyun.agac.get(Agac.kimlik(d, i), 0)) > 0 else Color("3a3238"), 8)

func bak(d: int, i: int) -> void:
	_sifir = false
	var n: Dictionary = Agac.DAL[d].dugum[i]
	var r := int(Oyun.agac.get(Agac.kimlik(d, i), 0))
	var y: String = Dil.c(n.ad) + Dil.c("\nRank %d / %d\n\n") % [r, n.en]
	for k: String in n.st: y += Esya.stat_yazi(k, n.st[k]) + "\n"
	if n.has("yuva"): y += Dil.c("Opens one more talisman slot\n")
	if r >= n.en: y += Dil.c("\nComplete")
	elif not Agac.acik(Oyun.agac, d, i): y += Dil.c("\nLocked: take the node below first") + (Dil.c(" (rank 2)") if i == 1 else "")
	else: y += Dil.c("\nCost: %d souls") % Agac.bedel(d, i, r) + (Dil.c("\nTap again to take it") if Kit.mobil else "")
	_bilgi.text = y

func tazele() -> void:
	_ust.text = Dil.c("Souls %d") % Oyun.ruh
	for d in 4:
		for i in 5:
			var n: Dictionary = Agac.DAL[d].dugum[i]
			var r := int(Oyun.agac.get(Agac.kimlik(d, i), 0))
			var acik := Agac.acik(Oyun.agac, d, i)
			var b: Button = _dugme[Agac.kimlik(d, i)]
			b.text = Dil.c(n.ad) + "\n" + ("%d / %d" % [r, n.en] if acik else Dil.c("locked"))
			var renk := Color(Agac.DAL[d].renk)
			b.add_theme_stylebox_override("normal", Kit.stil(renk.darkened(0.72 if r else 0.86), renk if r == n.en else (renk.darkened(0.35) if acik else Color("2b2936")), 6))
			b.add_theme_color_override("font_color", Kit.KEMIK if acik else Color("6d6a7a"))
	_cizim.queue_redraw()

func al(d: int, i: int) -> void:
	if Kit.mobil and _bakilan != Agac.kimlik(d, i):
		_bakilan = Agac.kimlik(d, i)
		bak(d, i)
		return
	if Oyun.agac_al(d, i): Ses.cal("me", -6)
	else: Ses.cal("red")
	tazele()
	bak(d, i)

func sifirla() -> void:
	if not _sifir:
		_sifir = true
		_bilgi.text = Dil.c("The tree is stripped bare and all %d souls you spent return.\n\nPress once more to confirm.") % Agac.harcanan(Oyun.agac)
		return
	Oyun.agac_sifirla()
	_sifir = false
	_bilgi.text = Dil.c("The branches withered. Your souls are yours.")
	tazele()
