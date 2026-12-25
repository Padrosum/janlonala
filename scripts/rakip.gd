class_name Rakip
extends Oyuncu
## Düellodaki öbür oyuncu. Yerini ve hamlelerini ağdan alır; "dusman" grubunda durduğu için bütün silahlar ona işler.
## Darbenin tutup tutmadığına vurulan taraf karar verir (Duello).

var duello: Duello
var silah_ad := "kilic"
var gor := {}
var yanma := 0.0                   # Dusman ile ortak alanlar; burada etkisiz
var donuk := 0.0
var _hedef := Vector2.ZERO
var _hiz := Vector2.ZERO
var _yas := 0.0
var _son_saldiri := -10000         # ms
var en_hasar := 0.0                # silahının tek vuruşta verebileceği en çok hasar
var en_uzak := 0.0

func _ready() -> void:
	add_to_group("dusman")
	collision_layer = 0
	collision_mask = 0
	_malzeme_kur(govde)
	govde.texture = Gorunus.doku(gor)
	silah_s.frame = silah().kare
	can = 100.0
	can_en = 100.0
	var s := silah()
	var carpan: float = s.agir[1]
	for k in s.kombo: carpan = maxf(carpan, k[1])
	en_hasar = s.hasar * carpan * 1.08 * 2.0 * 1.15 * Duello.HASAR              # sapma, kritik, silahın kendi payı
	var firlar: bool = s.agir[0] == "dalga" or s.kombo[0][0] in UZAKTAN or s.agir[0] in UZAKTAN
	en_uzak = maxf(s.menzil * 1.15, 185.0) + 130.0 if firlar else s.menzil * 1.75 + 90.0          # pay: gecikme ve yürüyüş

## Hileye karşı kaba denetim: az önce saldırmış ve silahının yetişeceği yerde olmalı.
func vurabilir(p: Vector2) -> bool:
	return Time.get_ticks_msec() - _son_saldiri < 3000 and _hedef.distance_to(p) < en_uzak

func _unhandled_input(_o: InputEvent) -> void: pass
func silah() -> Dictionary: return Esya.SILAH[silah_ad]
func menzil() -> float: return silah().menzil

func yeniden(p: Vector2) -> void:
	super(p)
	can = can_en
	_hedef = p
	_hiz = Vector2.ZERO

func durum_al(p: Vector2, h: Vector2, aci: float, d: int, c: float) -> void:
	if oldu: return
	_hedef = p
	_hiz = h
	_yas = 0.0
	can = c
	if durum == D.SALDIRI and d == D.SALDIRI: return            # saldırının zamanlaması saldiri_al'dan
	bakis = Vector2.from_angle(aci)
	if d == durum or d in [D.SALDIRI, D.OLU]: return
	_gec(d)
	if d == D.YUVARLAN:
		yuvarlan_yon = h.normalized() if h.length() > 1 else bakis
		dev.zipla(YUVARLAN_SURE * 0.9, 4)
		dunya.parca(global_position, Color("8f7d6c"), 5, 0)
	elif d == D.SERSEM: dev.vur(-0.2)

func saldiri_al(bicim: String, hizi: float, agir_: bool, aci: float, isaret: float) -> void:
	_son_saldiri = Time.get_ticks_msec()
	if oldu: return
	adim = [bicim, 1.0, hizi]
	agir = agir_
	bakis = Vector2.from_angle(aci)
	yon_isareti = isaret
	_gec(D.SALDIRI)

func _physics_process(delta: float) -> void:
	if durum == D.OLU: return
	t += delta
	_yas += delta
	var p := _hedef + _hiz * minf(_yas, 0.12)                  # iki ileti arasını hızla doldur
	position = p if position.distance_to(p) > 70 else position.lerp(p, 1.0 - exp(-18.0 * delta))
	velocity = _hiz
	if durum == D.SALDIRI:
		if t >= _hazir() and not vurdu:
			vurdu = true
			_vur(silah())
		if t >= _hazir() + silah().aktif + silah().toparla * (1.4 if agir else 1.0): _gec(D.NORMAL)
	elif durum == D.YUVARLAN and t >= YUVARLAN_SURE: _gec(D.NORMAL)
	_gorunum(_hiz.normalized() if _hiz.length() > 8 else Vector2.ZERO, delta)

## İkisi de aynı görünüşü seçmiş olabilir: rakibin ayağında kırmızı halka durur.
func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
	draw_arc(Vector2.ZERO, 11, 0, TAU, 28, Color("120c14"), 4.0)
	draw_arc(Vector2.ZERO, 11, 0, TAU, 28, Color("e0503f"), 2.0)

## Yalnız görüntü ve ses: hasarı kendi ekranındaki asıl oyuncu hesaplar.
func _vur(s: Dictionary) -> void:
	_vurus_pozu()
	if adim[0] in UZAKTAN:
		_firlat(s)
		return
	_iz(s)
	if adim[0] == "dalga": _gorsel(_dalga(0))

func _firlat(_s: Dictionary) -> void:
	for i in 3 if adim[0] == "ucok" else 1:
		var w := _gorsel(_mermi_yap(i))
		if adim[0] == "balta":
			w.genis = 5.0
			w.material = null
			ucan = w
		elif adim[0] == "kure": w.bitis = _kure_patla

func _gorsel(w: Mermi) -> Mermi:
	w.gorsel = true
	w.sahip = self
	return w

func vurul(n: float, itme: Vector2, _denge: float, kritik := false, _sessiz := false) -> void:
	if oldu: return
	parla()
	duello.vurdum(n, itme, kritik)

func ol(yon: float) -> void:
	durum = D.OLU
	oldu = true
	can = 0
	govde.frame = 15
	el.visible = false
	_yigil(yon)
