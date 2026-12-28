class_name Nesne
extends Node2D
## Etkileşimli nesneler: ocak, sunak, sandık, ganimet, merdiven, kalıntı; eşikte kapı, Yabancı, Semyaza, ağaç, ayna; ayrıca kırılan testi.

const BILGI := {
	ocak = ["Rest at the hearth", 4, 32], beden = ["Strengthen your body", 4, 32], sunak = ["Contemplate a first principle", 2, 32], merdiven = ["Descend", 1, 32], cikis = ["Return to the Threshold", 1, 32], kapi = ["Descend into nothingness", 1, 48],
	yabanci = ["Talk to Michael", 4, 28], semyaza = ["Semyaza's anvil", 4, 48], agac = ["The Forbidden Tree", 1, 64], ayna = ["Look in the mirror", 1, 24],
	sandik = ["Open the chest", 2, 24], depo = ["Your chest", 2, 32], ganimet = ["Take", 1, 32], kalinti = ["Reclaim your souls", 4, 16], testi = ["", 2, 16],
	lanetli = ["Look at the chained chest", 2, 28], tutsak = ["Break the lock", 4, 28], sakin = ["", 4, 28], iz = ["Read the trace", 2, 24],
	kup = ["", 2, 20], barikat = ["", 2, 20], devrik = ["", 2, 20], halat = ["", 2, 20], catlak = ["", 1, 32], atiltas = ["", 2, 20],
}
const KIRILAN := ["testi", "kup", "barikat", "devrik", "halat", "catlak", "atiltas"]
## İlk kez yaklaşınca çıkan ipucu.
const TANIT := {
	kup = "Oil jar: strike it and step back. The fire burns them too.", devrik = "The column is cracked. Strike it and it falls away from you.",
	halat = "This rope holds the chandelier. Cut it when they stand beneath.", barikat = "The barricade stops arrows, and breaks under a blow.", catlak = "This wall is cracked. Strike it.",
	atiltas = "The stones stay where they fall. Strike one and it flies at them.",
}
const SOGUK := Color(0.45, 0.5, 0.7)      # sönük ocak
var dunya: Dunya
var tur := "ocak"
var s: Sprite2D
var kullanildi := false
var esya := {}                  # ganimet için
var avize: Node2D               # halat için
var kim := ""                   # tutsak ve sakin için: Karsilasma.TUTSAK
var _kafes: Sprite2D

func _ready() -> void:
	s = Sprite2D.new()
	if tur == "ganimet":
		var sil: bool = esya.t == "silah"
		s.texture = load("res://assets/sprites/%s.png" % ("silah_ikon" if sil else "tilsimlar"))
		s.hframes = Kit.SILAH_KARE if sil else 22
		s.frame = Esya.kare(esya)
		if sil: s.scale = Vector2(0.75, 0.75)
	else:
		s.texture = load("res://assets/sprites/%s.png" % ("ocak" if tur == "beden" else "tutsak_" + kim if kim != "" else tur))
		s.hframes = BILGI[tur][1]
	if tur == "silahlik":
		s.frame = 1
		for i in 3:
			var w := Sprite2D.new()
			w.texture = load("res://assets/sprites/silahlar.png")
			w.hframes = 7
			w.frame = i
			w.rotation = -PI / 2
			w.position = Vector2(-9 + i * 9, -28)
			add_child(w)
	if tur == "ocak" and "ocak" in Oyun.lanetler: s.modulate = SOGUK
	s.offset.y = -s.texture.get_height() / 2.0 + (16 if tur in ["merdiven", "cikis"] else 4)
	add_child(s)
	if tur == "tutsak":
		_kafes = Sprite2D.new()
		_kafes.texture = load("res://assets/sprites/kafes.png")
		_kafes.offset.y = -_kafes.texture.get_height() / 2.0 + 5
		add_child(_kafes)
	if tur == "iz" and Oyun.parca_no() in Oyun.izler: s.frame = 1
	if tur == "ganimet": _hopla(0.2)                  # yere düşen eşya zıplayarak belirir
	if tur in ["merdiven", "cikis"]: z_index = -1
	if tur == "catlak": s.offset.y = -16
	add_to_group("kirilan" if tur in KIRILAN else "etkilesim")
	if tur in ["ocak", "beden", "sunak", "kalinti", "yabanci", "kapi", "semyaza", "agac", "ganimet", "cikis", "depo", "lanetli", "tutsak", "sakin", "iz"]:
		var renk: Color = {ocak = Color("ff9a40"), beden = Color("ff9a40"), sunak = Color("6a8fe0"), kalinti = Color("62bfae"), yabanci = Color("ffe6a0"), cikis = Color("ffe6a0"), kapi = Color("8a6fd0"), semyaza = Color("8fa0c8"), agac = Color("a8d070"), depo = Color("f3cf72"), lanetli = Color("d1406a"), tutsak = Color("ffc070"), sakin = Color("ffc070"), iz = Color("a8d8ff"), ganimet = Esya.renk(esya) if tur == "ganimet" else Color.WHITE}[tur]
		var ates := tur in ["ocak", "beden"]
		dunya.isik_ekle(self, Vector2(0, -12), renk, 1.1 if ates else 0.65, 1.15 if ates else 1.0, ates, ates)
	if tur in ["ocak", "beden", "sunak", "yabanci", "semyaza", "agac", "ayna", "sandik", "depo", "lanetli", "tutsak", "sakin", "iz"]:
		var g := StaticBody2D.new()
		var k := CollisionShape2D.new()
		k.shape = RectangleShape2D.new()
		k.shape.size = Vector2(20, 8)
		if tur in ["agac", "ayna", "sandik", "depo", "yabanci", "semyaza", "tutsak", "sakin"]: Isik.golgelik(self, 8)
		g.add_child(k)
		add_child(g)

func _process(_d: float) -> void:
	if tur == "ganimet": s.position.y = sin(Time.get_ticks_msec() * 0.004) * 2 - 2
	if tur == "depo": s.frame = 1 if dunya.arayuz.panel is DepoEkrani else 0
	if BILGI[tur][1] == 4: s.frame = int(Time.get_ticks_msec() / 130.0) % 4

## Basılıp geri açılma: eşya düşünce, sandık açılınca, testi kırılınca.
func _hopla(bas: float) -> void:
	var asil := s.scale
	s.scale = Vector2(asil.x * (2.0 - bas), asil.y * bas)
	s.create_tween().tween_property(s, "scale", asil, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)

func ipucu() -> String:
	if tur == "merdiven" and Oyun.son_kat(): return Dil.c("Leave the shadow behind")
	if tur == "ocak" and "ocak" in Oyun.lanetler: return Dil.c("A cold hearth: strengthen your body")
	if tur == "sakin": return Dil.c(Karsilasma.TUTSAK[kim].ad)
	return Esya.ad(esya) if tur == "ganimet" else Dil.c(BILGI[tur][0])
func etkin() -> bool: return not kullanildi

func kiril() -> void:
	if kullanildi: return
	kullanildi = true
	remove_from_group("kirilan")
	if tur == "catlak":
		dunya.parca(global_position + Vector2(0, -10), Color("9a97a3"), 34, -10)
		dunya.gizli_ac.call_deferred()
		queue_free()
		return
	if tur == "atiltas":
		_firla()
		return
	s.frame = 1
	_hopla(0.5)
	z_index = -1
	Ses.cal("testi")
	dunya.parca(global_position + Vector2(0, -5), Color("a3633f"), 10, 0)
	match tur:
		"kup":
			dunya.vurgun(global_position, 36, 0.6, 15, 36).patlar = true
			return
		"halat":
			if is_instance_valid(avize): dunya.avize_dusur(avize)
			return
		"barikat", "devrik":
			for c in get_children(): if c is StaticBody2D: c.queue_free()
			Doseme.ac(dunya.z, dunya.hucre(global_position))
			if tur == "devrik": _devril()
			return
	var z := randf()
	if z < 0.45: dunya.ruh_uc(global_position, int(randi_range(4, 12) * (1 + Oyun.derinlik())))
	elif z < 0.55 and Oyun.testi < Oyun.testi_max():
		Oyun.testi += 1
		dunya.sayi(global_position, Dil.c("+1 FLASK"), Color("f7a52b"))

## Yerdeki taş, bakılan yöndeki en yakın düşmana uçar; değdiğinin gardını sarsar.
func _firla() -> void:
	var o := dunya.oyuncu
	var h := dunya.nisan_hedefi(global_position + Vector2(0, -8), o.bakis, 210.0)
	var yon := (h.merkez() - global_position - Vector2(0, -8)).normalized() if h else o.bakis.normalized()
	var m := dunya.mermi(global_position + Vector2(0, -8), yon * 290.0, 0, "tas", true)
	m.omur = 1.2
	m.vurus = dunya.tas_vurdu                      # nesne hemen silinir, isabet dünyada kalmalı
	Ses.cal("agir", -9)
	dunya.parca(global_position + Vector2(0, -5), Color("9a97a3"), 6, 0)
	queue_free()

## Sütun, vuranın karşı yönüne devrilir.
func _devril() -> void:
	var yon := (global_position - dunya.oyuncu.position).normalized()
	if yon == Vector2.ZERO: yon = Vector2.RIGHT
	var h := dunya.vurgun(global_position, 11, 0.5, 18, 52)
	h.rotation = yon.angle()
	h.uzunluk = 58
	h.moloz = true
	var d := Sprite2D.new()
	d.texture = preload("res://assets/sprites/sutun.png")
	d.offset.y = -20
	d.z_index = 2
	add_child(d)
	var t := d.create_tween()
	t.tween_property(d, "rotation", wrapf(yon.angle() + PI / 2, -PI, PI), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_callback(func():
		for i in 4: dunya.parca(global_position + yon * (12 + i * 14), Color("a3633f"), 8, -20)
		dunya.sars(8))
	t.tween_interval(0.5)
	t.tween_property(d, "modulate:a", 0.0, 0.5)
	t.tween_callback(d.queue_free)

func kullan() -> void:
	match tur:
		"ocak":
			dunya.dinlen(self)
			dunya.arayuz.ekran_ac(BedenEkrani.new())
		"beden": dunya.arayuz.ekran_ac(BedenEkrani.new())
		"sunak":
			kullanildi = true
			dunya.arayuz.ilke_paneli(func():
				s.frame = 1)
		"merdiven":
			kullanildi = true
			dunya.ana.sonraki_kat()
		"kapi": dunya.arayuz.kapi_paneli()
		"cikis": dunya.arayuz.cikis_paneli()
		"yabanci": dunya.arayuz.yabanci()
		"semyaza": dunya.arayuz.ekran_ac(Ors.new())
		"agac": dunya.arayuz.ekran_ac(AgacEkrani.new())
		"ayna": dunya.arayuz.ekran_ac(Yaratici.new().kur(Oyun.yuva, true))
		"depo":
			Ses.cal("kapi", -10)
			dunya.arayuz.ekran_ac(DepoEkrani.new())
		"sandik":
			kullanildi = true
			s.frame = 1
			_hopla(0.6)
			Ses.cal("kapi", -8)
			dunya.parca(global_position + Vector2(0, -10), Color("f3cf72"), 22, -30)
			Oyun.kul += 5 + 3 * (Oyun.kat / 2)
			dunya.ganimet(global_position + Vector2(0, 14), Esya.rastgele(Oyun.derinlik(), Oyun.stat("bulma") + 0.5))
		"lanetli": dunya.arayuz.lanetli_paneli(self)
		"tutsak":
			if dunya.odada_dusman(global_position):
				dunya.arayuz.bildir(Dil.c("The lock will not give while they stand."), Color("d1503f"))
				Ses.cal("red")
				return
			kurtar()
		"sakin": dunya.arayuz.panel_ac(Dil.c(Karsilasma.TUTSAK[kim].ad), Dil.c(Karsilasma.TUTSAK[kim].soz) + "\n\n" + Dil.c(Karsilasma.TUTSAK[kim].katki), [{ad = Dil.c("Leave"), sec = func(): pass}])
		"iz":
			s.frame = 1
			dunya.arayuz.iz_paneli()
		"ganimet":
			if not Oyun.esya_al(esya):
				dunya.arayuz.bildir(Dil.c("The bag is full. Break something down."), Color("d1503f"))
				Ses.cal("red")
				return
			kullanildi = true
			Ses.cal("me", -10)
			dunya.arayuz.bildir(Esya.ad(esya) + Dil.c(" taken") + ("" if Kit.mobil else Dil.c("   [Tab] bag")), Esya.renk(esya))
			queue_free()
		"kalinti":
			kullanildi = true
			Ses.cal("me")
			dunya.sayi(global_position, Dil.c("%d SOULS RECLAIMED") % Oyun.kalinti.ruh, Color("c5f5dc"))
			dunya.parca(global_position, Color("62bfae"), 30, -40)
			Oyun.ruh += Oyun.kalinti.ruh
			Oyun.kalinti = {}
			queue_free()

func lanetli_ac() -> void:
	kullanildi = true
	s.frame = 1
	_hopla(0.6)
	dunya.parca(global_position + Vector2(0, -10), Color("d1406a"), 34, -40)
	Oyun.kul += 10 + 4 * (Oyun.kat / 2)
	dunya.ganimet(global_position + Vector2(0, 16), Karsilasma.odul())
	dunya.lanetle(Karsilasma.lanet(dunya))

## Kafes açılır; tutsak teşekkür edip eşiğe çıkar.
func kurtar() -> void:
	kullanildi = true
	Oyun.kurtarilan.append(kim)
	Oyun.hesapla()
	Oyun.kaydet()
	Ses.cal("kapi", -4)
	dunya.parca(global_position + Vector2(0, -14), Color("9a97a3"), 26, -20)
	dunya.sars(4)
	_kafes.queue_free()
	var t: Dictionary = Karsilasma.TUTSAK[kim]
	dunya.arayuz.panel_ac(Dil.c(t.ad), Dil.c(t.kurtul) + "\n\n" + Dil.c("Waits for you at the Threshold.") + " " + Dil.c(t.katki), [{ad = Dil.c("Go. The stairs are clear."), sec = func(): pass}])
	var w := create_tween()                             # panel kapanınca yürür: oyun o sırada duruyor
	w.tween_interval(0.4)
	w.tween_property(self, "modulate:a", 0.0, 1.0)
	w.tween_callback(func():
		dunya.z.kati.erase(dunya.hucre(global_position))
		queue_free())
