class_name BossSahnesi
extends Ekran
## Bossla ilk karşılaşma: yaklaşık beş saniyelik giriş. Bir tuş, tıklama ya da dokunma geçer; bitince `sonra` çağrılır.

const SURE := 5.2
const BEKLE := 0.7               # dövüşe koşarken basılan tuş sahneyi hemen kapatmasın
var tur := ""
var sonra: Callable
var sahne: Sahne
var t := 0.0
var _yazi: VBoxContainer
var _bitti := false

func kur(tur_: String, sonra_: Callable) -> BossSahnesi:
	tur = tur_
	sonra = sonra_
	return self

func kur_ekran() -> void:
	kapanir = false
	get_child(0).color = Color.BLACK
	Ses.muzik("")
	sahne = Sahne.new()
	add_child(sahne)
	sahne.oyna(tur)
	_yazi = Kit.kutu(true, 0)
	_yazi.size.x = 1440
	var b: Dictionary = Boss.BILGI[tur]
	_yazi.add_child(Kit.etiket(Dil.c(b.ad), 60, Kit.ALTIN, true))
	_yazi.add_child(Kit.etiket(Dil.c(b.sozler[0]), 34, Kit.KEMIK, true))
	_yazi.modulate.a = 0
	koy(_yazi, Vector2(0, 660))

func _process(d: float) -> void:
	t += d
	_yazi.modulate.a = smoothstep(2.3, 2.8, t)
	if t > SURE: geri()

func _input(o: InputEvent) -> void:
	var bas: bool = o is InputEventMouseButton or o is InputEventScreenTouch or o is InputEventJoypadButton or (o is InputEventKey and not o.echo and o.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE, KEY_E])
	if not bas or not o.is_pressed(): return
	get_viewport().set_input_as_handled()
	if t > BEKLE: geri()

func geri() -> void:
	if _bitti: return
	_bitti = true
	arayuz.kapat()
	sonra.call()
