class_name BossOzel
extends Node2D
## Bir bossa özgü hareketler. Her boss için `scripts/ozel_<tur>.gd` bundan türer; Boss onu kendisi yükler.
## Düğüm dünyanın başlangıcında durur: `_draw` ve konumlar dünya koordinatıyladır.

var boss: Boss
var dunya: Dunya
## ad -> {evre = 1 ya da 2 (hangi evreden sonra), bekle = yeniden seçilene kadar saniye, uzak = [en az, en çok] (isteğe bağlı)}
var hamle := {}
var _son := {}                    # ad -> son kullanıldığı an
var goruldu := {}
var saat := 0.0

## `hamle` tablosunu ve kalıcı düğümleri kurar.
func kur() -> void: pass

## Hamleyi başlatır: Boss'un saldırıları gibi `boss._adim(...)` yazar ve `boss._bitir(...)` ile kapatır.
func basla(_ad: String) -> void: pass

## Boss uyanıkken her fizik karesinde (sersemken de) çalışır.
func isle(_delta: float) -> void: pass

## Bossa gelen hasarı değiştirir. 0 dönerse vuruş işlemez.
func hasar(n: float, _sessiz: bool) -> float: return n

## Saldırı yarıda kesildi (sersemleme, evre geçişi, ölüm): bütün geçici düğümleri ve durumu hemen toplar.
func iptal() -> void: pass

## Boss kendi görüntüsünü kurduktan sonra çağrılır; gövdeyi gizlemek ya da boyamak için.
func gorunum(_govde: Sprite2D) -> void: pass

## Oyuncunun yürüme çarpanı.
func yuruyus() -> float: return 1.0

## Bu harita hücresi suyla kaplı mı (yansıma için). Değişince `dunya.gorsel.maskele()` çağrılır.
func sulu(_h: Vector2i) -> bool: return false

## Geçici bir şey kaldı mı; `iptal`den sonra true olmalı.
func temiz() -> bool: return true

func secenek(uzak: float) -> Array:
	return hamle.keys().filter(func(a):
		var h: Dictionary = hamle[a]
		return boss.evre >= h.get("evre", 2) and saat - _son.get(a, -999.0) >= h.get("bekle", 12.0) and uzak >= h.get("uzak", [0, 9999])[0] and uzak <= h.get("uzak", [0, 9999])[1])

func sec(ad: String) -> void:
	_son[ad] = saat
	goruldu[ad] = true
	basla(ad)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(boss) or not boss.uyanik or boss.oldu: return
	saat += delta
	isle(delta)
	queue_redraw()

## Boss alanının içinde, kenardan `pay` kadar uzak en yakın nokta.
func icerde(p: Vector2, pay := 24.0) -> Vector2:
	var a := dunya.boss_alani.grow(-pay)
	return p.clamp(a.position, a.end)
