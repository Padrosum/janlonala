class_name BekciHamle
extends Node2D
## Bir düşman türünün ikinci hareketi. `scripts/bekci_<tur>.gd` bundan türer; Dusman onu kendisi yükler.
## Düğüm dünyanın başlangıcında durur: `_draw` dünya koordinatıyladır.

var d: Dusman
var dunya: Dunya
var bekle := 8.0                  # iki kullanım arasında saniye
var kalan := 3.0
var surer := false
var t := 0.0

## Şimdi başlanabilir mi? `uzak` oyuncuya uzaklık, `gorur` arada duvar yok demek.
func uygun(_uzak: float, _gorur: bool) -> bool: return false

func basla() -> void: pass

## Hamle sürerken her fizik karesinde. false dönünce düşman toparlanmaya geçer. Yürümeyi de bu sürer: `d.yuru(hız, delta)`.
func isle(_delta: float) -> bool: return false

## Hamle bitti ya da yarıda kesildi (sersem, ölüm): bütün geçici düğümleri ve durumu toplar.
func iptal() -> void: pass

## Beden duruşu: d.dev.hedef(ezilme, eğim, kayma) ya da d.govde.modulate.
func gorunum() -> void: pass

func temiz() -> bool: return true

func dene(uzak: float, gorur: bool) -> bool:
	if kalan > 0 or not uygun(uzak, gorur): return false
	kalan = bekle
	surer = true
	t = 0.0
	basla()
	return true

func kapat() -> void:
	if not surer: return
	surer = false
	iptal()
	queue_redraw()

func ilerle(delta: float) -> bool:
	t += delta
	queue_redraw()
	return isle(delta)
