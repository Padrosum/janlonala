class_name Ekran
extends Control
## Tam ekran panellerin tabanı. Esc ile kapanır (kapanir = true ise).

var arayuz: CanvasLayer
var kapanir := true
var karart := 0.82

func _ready() -> void:
	size = Vector2(1440, 810)                  # içerik hep 1440x810; geniş ekranda ortada durur
	var z := ColorRect.new()
	z.color = Color(0.035, 0.025, 0.05, karart)
	add_child(z)
	_yerles()
	get_viewport().size_changed.connect(_yerles)
	kur_ekran()

func _yerles() -> void:
	var w := get_viewport_rect().size.x
	position.x = roundf((w - 1440) / 2)
	get_child(0).position.x = -position.x
	get_child(0).size = Vector2(w, 810)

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

func servet() -> String: return Dil.c("Souls %d     Ash %d") % [Oyun.ruh, Oyun.kul]
