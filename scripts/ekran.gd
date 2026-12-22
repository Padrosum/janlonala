class_name Ekran
extends Control
## Tam ekran panellerin tabanı. Esc ile kapanır (kapanir = true ise).

var arayuz: CanvasLayer
var kapanir := true
var karart := 0.82

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_deferred("size", Vector2(1440, 810))
	var z := ColorRect.new()
	z.color = Color(0.035, 0.025, 0.05, karart)
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(z)
	kur_ekran()

func kur_ekran() -> void: pass
func geri() -> void: arayuz.kapat()

func baslik(yazi: String, alt := "") -> void:
	var l := Kit.etiket(yazi, 64, Kit.ALTIN)
	l.position = Vector2(60, 24)
	add_child(l)
	if alt != "":
		var a := Kit.etiket(alt, 26, Kit.SOLUK)
		a.position = Vector2(62, 90)
		add_child(a)

func koy(c: Control, p: Vector2) -> Control:
	c.position = p
	add_child(c)
	return c

func servet() -> String: return "Ruh %d     Kül %d" % [Oyun.ruh, Oyun.kul]
