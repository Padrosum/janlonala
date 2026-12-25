class_name Devinim
extends RefCounted
## Gövdenin beden dili: esneme, eğilme ve itilme yayları ile gövdeye özgü saat ve adım sayacı.
## Yalnız Sprite2D'yi oynatır; çarpışma, menzil ve süre buradan etkilenmez.
## Eğilme `skew` ile yapılır: piksel satırları kayar, dönmedeki gibi bozulmaz.

const ESNE_EN := 0.45
const EGIM_EN := 0.6
const KAY_EN := 12.0

var g: Sprite2D
var saat := randf() * 10.0          # herkes aynı anda nefes almasın
var adim := randf() * 6.0           # yürüyüş karesi; gidilen yolla ilerler
var esne := 0.0                     # + uzun ve ince, - basık ve geniş
var egim := 0.0                     # + sağa
var kay := Vector2.ZERO
var esne_h := 0.0                   # yayların gittiği yer
var egim_h := 0.0
var kay_h := Vector2.ZERO
var boy := 1.0
var bat := 0.0                      # 1: toprağın altında
var yuksek := 0.0                   # yerden yükseklik
var _ev := 0.0
var _gv := 0.0
var _kv := Vector2.ZERO
var _zip_t := 0.0
var _zip_sure := 0.0
var _zip_boy := 0.0

func _init(govde: Sprite2D) -> void: g = govde

## Anlık poz: yay oradan hedefe döner.
func vur(e: float, eg := 0.0, k := Vector2.ZERO) -> void:
	esne = clampf(esne + e, -ESNE_EN, ESNE_EN)
	egim = clampf(egim + eg, -EGIM_EN, EGIM_EN)
	kay = (kay + k).limit_length(KAY_EN)
	_ev = 0.0
	_gv = 0.0
	_kv = Vector2.ZERO

func hedef(e := 0.0, eg := 0.0, k := Vector2.ZERO) -> void:
	esne_h = e
	egim_h = eg
	kay_h = k

func zipla(sure: float, tepe: float) -> void:
	_zip_t = 0.0
	_zip_sure = sure
	_zip_boy = tepe

func yuru(yol: float, kare_yolu: float) -> void: adim = fposmod(adim + yol / kare_yolu, 12.0)

func ilerle(delta: float) -> void:
	saat += delta
	var n := maxi(1, ceili(delta * 120.0))
	var d := minf(delta / n, 1 / 60.0)
	for _i in n:
		_ev += ((esne_h - esne) * 1100.0 - _ev * 24.0) * d
		_gv += ((egim_h - egim) * 620.0 - _gv * 28.0) * d
		_kv += ((kay_h - kay) * 760.0 - _kv * 38.0) * d
		esne = clampf(esne + _ev * d, -ESNE_EN, ESNE_EN)
		egim = clampf(egim + _gv * d, -EGIM_EN, EGIM_EN)
		kay = (kay + _kv * d).limit_length(KAY_EN)
	var h := 0.0
	if _zip_t < _zip_sure:
		_zip_t += delta
		h = sin(minf(1.0, _zip_t / _zip_sure) * PI) * _zip_boy
	var e := 0.0 if absf(esne) < 0.012 else esne          # durulan gövdede satır titremesin
	g.scale = Vector2(1.0 / (1.0 + e), (1.0 + e) * (1.0 - bat)) * boy
	g.skew = 0.0 if absf(egim) < 0.012 else egim
	g.position = kay + Vector2(0, -h - yuksek)

## Ölüm: insansı olan darbe yönüne devrilir, öbürü yere yayılır.
func yikil(yon: float, devril: bool) -> void:
	var t := g.create_tween().set_parallel()
	t.tween_property(g, "skew", 0.0, 0.08)
	t.tween_property(g, "position:x", yon * 8.0, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	if devril:
		t.tween_property(g, "scale", Vector2.ONE * boy, 0.1)
		t.tween_property(g, "rotation", yon * PI * 0.48, 0.26).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_property(g, "position:y", -4.0, 0.26)
		t.tween_property(g, "scale:x", 0.72 * boy, 0.05).set_delay(0.26)          # yere değince ezilir
		t.tween_property(g, "scale:x", 1.0 * boy, 0.12).set_delay(0.31)
	else:
		t.tween_property(g, "position:y", 0.0, 0.1)
		t.tween_property(g, "scale", Vector2(0.8, 1.25) * boy, 0.07)
		t.tween_property(g, "scale", Vector2(1.5, 0.3) * boy, 0.18).set_delay(0.07).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
