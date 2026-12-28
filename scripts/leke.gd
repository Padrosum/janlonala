class_name Leke
extends Node2D
## Yerde bir süre kalan kan ve yanık izleri. Hepsi tek düğümde çizilir; kurala ve çarpışmaya karışmaz.

const EN_COK := 48
const OMUR := 26.0
const KAN := Color("4a0f18")
const YANIK := Color("0c0809")
const KURU := ["asker", "okcu", "rahip", "etimmu", "korkuluk", "golge", "kor", "yansi", "tasci", "sarmasik", "kok", "mantar", "tasbebek", "putparca"]          # kanı olmayanlar

var dunya: Dunya
var izler: Array = []          # {p, renk, r, t, parca: [Rect2]}
var _bekle := 0.0

func _init() -> void:
	z_index = -3
	light_mask = Isik.ZEMIN

func ekle(p: Vector2, r: float, renk: Color) -> void:
	if not dunya.z.yurunur(dunya.hucre(p)): return
	var c: Array[Rect2] = []
	for i in int(6 + r * 1.3):
		var u := sqrt(randf()) * r
		var q := (p + Vector2.from_angle(randf() * TAU) * Vector2(u, u * 0.62)).round()
		var b := (Vector2(4, 2) if u < r * 0.5 else Vector2(2, 1)) + Vector2(randi() % 3, randi() % 2)
		if dunya.z.yurunur(dunya.hucre(q)) and dunya.z.yurunur(dunya.hucre(q + b)): c.append(Rect2(q, b))
	izler.append({p = p, renk = renk, t = 0.0, parca = c})
	if izler.size() > EN_COK: izler.pop_front()
	queue_redraw()

func _process(d: float) -> void:
	if izler.is_empty(): return
	for i in izler: i.t += d
	_bekle -= d
	if _bekle > 0: return
	_bekle = 0.25
	izler = izler.filter(func(i): return i.t < OMUR)
	queue_redraw()

func _draw() -> void:
	for i in izler:
		var c := Color(i.renk, 0.6 * clampf((OMUR - i.t) / 8.0, 0, 1))
		for r: Rect2 in i.parca: draw_rect(r, c)
