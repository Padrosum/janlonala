class_name Isik
extends PointLight2D
## Oyundaki bütün ışıklar. Gölgeli ışık iki katmanlı çalışır: kendisi ayakta duranları (katman 1), `_zemin` yeri (katman 2) aydınlatır.
## Böylece sütun ve gövde yere gölge düşürür ama kendi resmini karartmaz; duvar ikisini de keser.
## Ayarlardaki gelişmiş ışık kapalıyken tek, gölgesiz ışığa iner (telefonda başlangıç hâli).

const DOKU := preload("res://assets/sprites/isik.png")
const DUVAR := 1                # gölge düşüren katmanlar
const ESYA := 2
const OYUNCU := 4
const ZEMIN := 2                # yere ait resimlerin light_mask değeri
const GOLGE := Color(0, 0, 0, 0.85)      # tam kara değil: gölgedeki düşman seçilmeli

@export var golgeli := false
var titrek := false
@export var tasiyan := false          # oyuncunun kendi ışığı: kendi gövdesi gölge düşürmez
var guc := 1.0
var _zemin: PointLight2D
var _kat := 1.0
var _faz := randf() * 100.0

func _ready() -> void:
	texture = DOKU
	guc = energy
	shadow_color = GOLGE
	shadow_item_cull_mask = DUVAR
	add_to_group("isik")
	set_process(titrek)
	uygula()

func uygula() -> void:
	var g: bool = golgeli and Oyun.ayar.isik
	shadow_enabled = g
	_kat = 1.3 if g else 1.0        # kısılan ortamı gölgeli ışıklar karşılar
	energy = guc * _kat
	range_item_cull_mask = 1 if g else 1 | ZEMIN
	if g and not _zemin:
		_zemin = PointLight2D.new()
		_zemin.texture = DOKU
		_zemin.color = color
		_zemin.energy = energy
		_zemin.texture_scale = texture_scale
		_zemin.range_item_cull_mask = ZEMIN
		_zemin.shadow_enabled = true
		_zemin.shadow_color = GOLGE
		_zemin.shadow_item_cull_mask = DUVAR | ESYA | (0 if tasiyan else OYUNCU)
		add_child(_zemin)
	elif not g and _zemin:
		_zemin.queue_free()
		_zemin = null

## Alev: iki yavaş dalga ve küçük bir çıtırtı.
func _process(_d: float) -> void:
	var t := Time.get_ticks_msec() * 0.001 + _faz
	energy = guc * _kat * (1.0 + 0.07 * sin(t * 7.3) + 0.05 * sin(t * 12.7) + 0.04 * sin(t * 31.0))
	if _zemin: _zemin.energy = energy

## Yerde duran şeyin gölgesi: ayak hizasında yassı sekizgen.
static func golgelik(n: Node2D, en: float, katman := ESYA) -> LightOccluder2D:
	var p := PackedVector2Array()
	for i in 8: p.append(Vector2.from_angle(TAU * i / 8 + PI / 8) * Vector2(en, en * 0.45))
	var o := LightOccluder2D.new()
	o.occluder = OccluderPolygon2D.new()
	o.occluder.polygon = p
	o.occluder_light_mask = katman
	o.position.y = -2
	n.add_child(o)
	return o
