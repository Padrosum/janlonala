extends Node
## Oyun akışı: başlık -> eşik -> zindan katları -> ölüm/zafer. Dünya 480x270, arayüz 1440x810 çizilir.

@onready var kap: SubViewportContainer = $Kap
@onready var gorunum: SubViewport = $Kap/Gorunum
@onready var arayuz: CanvasLayer = $Arayuz
var dunya: Dunya
var _gecis := false
var duello: Duello
var isilti := ShaderMaterial.new()
var _zaferden := false            # Yokluk'a Lucifer devrilince gelindi
var _sonsuz_eski := 0             # inişten önceki rekor
var _yavas := 0.0                 # kare hızının düşük kaldığı süre

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	arayuz.ana = self
	isilti.shader = preload("res://scripts/isilti.gdshader")
	add_to_group("isik_ayari")
	isik_uygula()
	_boyut()
	get_viewport().size_changed.connect(_boyut)
	if Oyun.arg.has("kat") or Oyun.arg.has("bot"):
		Oyun.yeni_oyun(1, "Bot", Oyun.arg.get("koken", "tas"), Gorunus.rastgele())
		if Oyun.arg.has("silah"): Oyun.silahlar[0] = Esya.silah(Oyun.arg.silah, 1)
		if Oyun.arg.has("tilsim"): Oyun.etkin = Esya.tilsim(Oyun.arg.tilsim, 2)
		Oyun.okunan = range(Oyun.KAT_SAYISI)
		Oyun.inise_basla()
		_kur(false)
	elif Oyun.arg.is_empty() or Oyun.arg.has("acilis"): arayuz.ekran_ac(Acilis.new())          # testler doğrudan menüden başlar
	else: ana_menu()
	if Oyun.arg.has("bot") or (Oyun.arg.has("foto") and not Oyun.arg.has("donus")):
		add_child(load("res://tests/bot.gd").new())
	if Oyun.arg.has("dokunma"): add_child(load("res://tests/dokunma_testi.gd").new())
	if Oyun.arg.has("tur"): add_child(load("res://tests/tur.gd").new())
	if Oyun.arg.has("donus"): add_child(load("res://tests/donus.gd").new())
	if Oyun.arg.has("akis"): add_child(load("res://tests/akis.gd").new())
	if Oyun.arg.has("dusmanlar"): add_child(load("res://tests/dusmanlar.gd").new())
	if Oyun.arg.has("devinim"): add_child(load("res://tests/devinim.gd").new())
	if Oyun.arg.has("bosslar"): add_child(load("res://tests/bosslar.gd").new())
	if Oyun.arg.has("bolgeler"): add_child(load("res://tests/bolgeler.gd").new())
	if Oyun.arg.has("doseme"): add_child(load("res://tests/doseme.gd").new())
	if Oyun.arg.has("karsilasma"): add_child(load("res://tests/karsilasma.gd").new())
	if Oyun.arg.has("duello"): add_child(load("res://tests/duello.gd").new())
	if Oyun.arg.has("ozel"): add_child(load("res://tests/ozel.gd").new())
	if Oyun.arg.has("ek"): add_child(load("res://tests/ek.gd").new())
	if Oyun.arg.has("sonsuz"): add_child(load("res://tests/sonsuz.gd").new())
	if Oyun.arg.has("bekci"): add_child(load("res://tests/bekci.gd").new())
	if Oyun.arg.has("ceviri"): add_child(load("res://tests/ceviri.gd").new())
	if Oyun.arg.has("sahne"): add_child(load("res://tests/sahne.gd").new())
	if Oyun.arg.has("isik"): add_child(load("res://tests/isik.gd").new())
	if Oyun.arg.has("yz"): add_child(load("res://tests/yz.gd").new())
	if Oyun.arg.has("npc_zeka"): add_child(load("res://tests/npc_zeka.gd").new())

const YAVAS_KARE := 40.0

## Zayıf telefon: kare hızı uzun süre düşük kalırsa ışıklandırma kapanır. Ayarı kendisi değiştirmiş oyuncuya karışmaz.
func _process(delta: float) -> void:
	if not Kit.mobil or not Oyun.ayar.isik or Oyun.ayar.isik_secildi or not is_instance_valid(dunya) or not arayuz.oynaniyor(): return
	isik_gozle(Engine.get_frames_per_second(), delta)

func isik_gozle(kare: float, delta: float) -> void:
	_yavas = _yavas + delta if kare < YAVAS_KARE else maxf(0.0, _yavas - delta * 2.0)
	if _yavas < 5.0: return
	_yavas = 0.0
	Oyun.ayar.isik = false
	Oyun.ayar.isik_secildi = true
	Oyun.ayar_kaydet()
	arayuz.bildir(Dil.c("Shadows and glow turned off to keep the game smooth. You can turn it on in Settings."), Color("f3cf72"), 7.0)

## Işıma yalnız dünya görüntüsüne uygulanır; ayar değişince Oyun çağırır.
func isik_uygula() -> void: kap.material = isilti if Oyun.ayar.isik else null

func _boyut() -> void: kap.size = Vector2(get_viewport().get_visible_rect().size.x, 810)

## Android geri tuşu ve arka plana geçiş.
func _notification(ne: int) -> void:
	if not Kit.mobil or not is_node_ready(): return
	if ne == NOTIFICATION_WM_GO_BACK_REQUEST: arayuz.geri_tusu(true, false)
	elif ne == NOTIFICATION_APPLICATION_PAUSED or ne == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if arayuz.oynaniyor(): arayuz.duraklat_paneli()
		Oyun.kaydet()

func ana_menu() -> void:
	Engine.time_scale = 1.0
	_duello_kapat()
	Oyun.kaydet()
	Oyun.yuklu = false
	Oyun.iniste = false
	Oyun.gecit = false
	Oyun.sonsuz = false
	Oyun.ek = -1
	if dunya:
		gorunum.remove_child(dunya)
		dunya.queue_free()
		dunya = null
	arayuz.dunya = null
	arayuz.boss_goster(null)
	Ses.muzik("muzik_esik")
	arayuz.ekran_ac(AnaMenu.new())

## Yüklenmiş ya da yeni yaratılmış karakterle eşiğe gir.
func oyuna_gir(yeni := false) -> void:
	_gec(func():
		arayuz.kapat()
		_kur(true)
		if yeni: arayuz.ekran_ac(Onsoz.new()))

func menuye_don() -> void:
	_gec(func():
		arayuz.kapat()
		ana_menu())

func fare_ekran() -> Vector2: return get_viewport().get_mouse_position() / 3.0

func _unhandled_input(o: InputEvent) -> void:
	if o is InputEventMouse and is_instance_valid(dunya) and arayuz.oynaniyor():          # Kap fareyi geçirmez, oyuncuya buradan ulaşır
		dunya.oyuncu._unhandled_input(o)
	if o is InputEventKey and o.pressed and o.physical_keycode == KEY_F11:
		var tam := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		Oyun.ayar.tamekran = not tam
		Oyun.ayar_kaydet()

func _kur(esik: bool) -> void:
	Engine.time_scale = 1.0
	if dunya:
		gorunum.remove_child(dunya)
		dunya.queue_free()
	dunya = Dunya.new()
	dunya.esik = esik
	dunya.ana = self
	dunya.arayuz = arayuz
	if Oyun.duello: dunya.duello = duello
	dunya.process_mode = Node.PROCESS_MODE_PAUSABLE
	arayuz.dunya = dunya
	arayuz.boss_goster(null)
	gorunum.add_child(dunya)
	Ses.muzik("muzik_esik" if esik else "muzik_boss" if Oyun.duello else Oyun.kat_bilgi().muzik)
	if Oyun.duello: return
	if not esik:
		arayuz.duyuru(Dil.c(Oyun.kat_bilgi().ad), Color("e8d5a8"), 2.6, Dil.c(Oyun.kat_bilgi().alt) if Oyun.ek >= 0 else (Dil.c("Boss Gauntlet   ·   %d / 9") % Oyun.gecit_boss(true)) if Oyun.gecit else Dil.c("Floor %d%s   ·   %s") % [Oyun.kat + 1, Dil.c("   ·   New Game+%d") % Oyun.dongu if Oyun.dongu else "", Oyun.kat_alt()])
		Oyun.kata_ulas(Oyun.kat)
	Oyun.kaydet()
	if not esik and not Oyun.gecit and Oyun.parca_no() not in Oyun.okunan: arayuz.ekran_ac(Lore.new())

func _gec(is_: Callable, renk := Color.BLACK) -> void:
	if _gecis: return
	_gecis = true
	if is_instance_valid(dunya) and is_instance_valid(dunya.oyuncu): dunya.oyuncu.kilit = true
	await arayuz.karart(1.0, 0.45, renk)
	is_.call()
	await arayuz.karart(0.0, 0.6, renk)
	_gecis = false

func esige_don() -> void:
	Ses.cal("ocak")
	var b: bool = dunya.kat_bitti
	_gec(func():
		if Oyun.sonsuz:
			_sonsuz_sonu(false)
			return
		Oyun.esige_don(b)
		_kur(true), Color("f0e4c3"))

func inise_basla(kaldigin_yerden := false, k := 0) -> void:
	Ses.cal("kapi")
	_gec(func():
		Oyun.inise_basla(kaldigin_yerden, k)
		_kur(false))

func duello_baslat(ag: Ag, silah: String) -> void:
	duello = Duello.new().kur(self, ag, silah)
	duello.add_child(ag)
	add_child(duello)

func _duello_kapat() -> void:
	if duello: duello.queue_free()
	duello = null
	if Oyun.duello: Oyun.duellodan_cik()

func duellodan_cik() -> void:
	if duello: duello.ag.kapat()
	menuye_don()

func gecide_basla() -> void:
	Ses.cal("kapi")
	_gec(func():
		Oyun.gecide_basla()
		_kur(false))

func sonsuza_basla() -> void:
	Ses.cal("kapi")
	_sonsuz_eski = Oyun.sonsuz_en
	_gec(func():
		Oyun.sonsuza_basla()
		_kur(false))

## Sonsuz İniş bitti: ölünce aşağıda toplananın yarısı, çıkıştan dönünce hepsi kalır.
func _sonsuz_sonu(oldu_: bool) -> void:
	var derin := Oyun.kat + 1
	if oldu_: Oyun.oldu()
	else: Oyun.esige_don(false)
	_kur(true)
	arayuz.sonsuz_paneli(derin, derin > _sonsuz_eski, oldu_)

func eke_basla(i: int) -> void:
	Ses.cal("kapi")
	_gec(func():
		Oyun.eke_basla(i)
		_kur(false))

## Yan dövüş bitti. Yokluk'a Lucifer'den gelindiyse zafer yine zaferdir.
func _ek_sonu(kazandi: bool) -> void:
	var i := Oyun.ek
	Oyun.gecit_bitir()
	_kur(true)
	if _zaferden: arayuz.zafer()
	else: arayuz.ek_sonu(i, kazandi)
	_zaferden = false

## Geçit bitti: dereceyi yaz, eşiğe dön, sonucu göster.
func _gecit_sonu(boss: int) -> void:
	var sure := Oyun.gecit_sure
	var rekor := Oyun.gecit_yaz(boss)
	Oyun.gecit_bitir()
	_kur(true)
	arayuz.gecit_paneli(boss, sure, rekor)

func sonraki_kat() -> void:
	Ses.cal("kapi")
	if Oyun.ek >= 0: _gec(func(): _ek_sonu(true), Color("f0e4c3"))
	elif Oyun.gecit and Oyun.son_kat(): _gec(func(): _gecit_sonu(Oyun.KATLAR.size()), Color("f0e4c3"))
	elif Oyun.gecit:
		_gec(func():
			Oyun.kat += 2
			Oyun.yeni_tohum()
			_kur(false))
	elif Oyun.son_kat():
		var yokluk := Oyun.dongu >= 1                    # Yeni Oyun+: Lucifer'in altında bir şey daha var
		_gec(func():
			var ilkeler := Oyun.ilkeler.duplicate()
			Oyun.dongu += 1
			Oyun.en_derin = 0
			Oyun.inisi_bitir()
			_zaferden = yokluk
			if yokluk:
				Oyun.ilkeler = ilkeler
				Oyun.eke_basla(2, true)
			_kur(not yokluk)
			if not yokluk: arayuz.zafer(), Color("f0e4c3"))
	else:
		_gec(func():
			Oyun.kat_laneti_kalk()
			Oyun.kat += 1
			Oyun.yeni_tohum()
			_kur(false))

func oldu() -> void:
	var kayip := 0 if Oyun.gecit else Oyun.ruh
	await get_tree().create_timer(0.9, true, false, true).timeout
	arayuz.duyuru(Dil.c("YOU DIED"), Color("b02a2a"), 3.2, Dil.c("Endless Descent   ·   floor %d") % (Oyun.kat + 1) if Oyun.sonsuz else Dil.c("%d souls remain on floor %d") % [kayip, Oyun.kat + 1] if kayip else "")
	await get_tree().create_timer(3.0, true, false, true).timeout
	vazgec()

func vazgec() -> void:
	_gec(func():
		if Oyun.ek >= 0: _ek_sonu(dunya.kat_bitti)
		elif Oyun.gecit: _gecit_sonu(Oyun.gecit_boss(dunya.kat_bitti))
		elif Oyun.sonsuz: _sonsuz_sonu(true)
		else:
			Oyun.oldu()
			_kur(true))
