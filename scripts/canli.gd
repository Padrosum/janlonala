class_name Canli
extends CharacterBody2D
## Oyuncu, düşman ve bossların ortak tabanı: can, itilme, parlama, erime.

var dunya: Dunya
var can := 10.0
var can_en := 10.0
var yaricap := 6.0
var itilme := Vector2.ZERO
var malzeme: ShaderMaterial
var oldu := false

func _malzeme_kur(s: Sprite2D) -> void:
	malzeme = ShaderMaterial.new()
	malzeme.shader = preload("res://scripts/parlama.gdshader")
	s.material = malzeme

## Gövdenin ortası (düğüm konumu ayak hizasıdır).
func merkez() -> Vector2:
	return global_position + Vector2(0, -yaricap)

func parla(renk := Color.WHITE, sure := 0.12) -> void:
	malzeme.set_shader_parameter("renk", renk)
	malzeme.set_shader_parameter("parla", 0.9)
	create_tween().tween_method(_parla_ayar, 0.9, 0.0, sure).set_delay(0.04)

func _parla_ayar(k: float) -> void: malzeme.set_shader_parameter("parla", k)
func _erime_ayar(k: float) -> void: malzeme.set_shader_parameter("erime", k)

func eri(sure: float, sonra: Callable) -> void:
	var t := create_tween()
	t.tween_method(_erime_ayar, 0.0, 1.0, sure)
	t.tween_callback(sonra)

func yuru(hiz: Vector2, delta: float) -> void:
	var b: Bolge = dunya.kural if dunya else null
	velocity = hiz + itilme
	if b: velocity = hiz * b.zemin_hizi(self) + itilme + b.ruzgar() * (36.0 if self is Oyuncu else 22.0)
	itilme = itilme.move_toward(Vector2.ZERO, 620.0 * delta)
	move_and_slide()
