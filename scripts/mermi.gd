class_name Mermi
extends Node2D
## Ok, büyü, yılan, taş (düşman) ve çivi (oyuncu) mermileri.

const RENK := {ok = ["c9b795", "87502a"], buyu = ["c5f5dc", "3452b4"], yilan = ["a3b956", "2f7f80"], tas = ["d09058", "6d3e30"], kan = ["ff6a50", "6e1b2a"], alev = ["fff0a0", "d9541e"], dalga = ["fff0c0", "f7a52b"], tuy = ["f0e4c3", "6f55c8"], civi = ["ff8a70", "a32c33"],
	avci = ["fff0c0", "c98a3c"], asa = ["e8fff4", "2f9f8f"], kure = ["e8fff4", "2f9f8f"], balta = ["e4e2e6", "6a6875"]}
var dunya: Dunya
var hiz := Vector2.ZERO
var hasar := 10.0
var ne := "ok"
var dost := false
var omur := 4.0
var _vurulan := []
var gudum := 0.0          # >0 ise oyuncuya döner (radyan/sn)
var vurus := Callable()   # oyuncu silahından: hasar, kritik ve özler silahtaki gibi işler (düşman, yön)
var bitis := Callable()   # kaybolurken bir kez (küre patlar)
var donus := false        # balta geri geliyor
var genis := 0.0          # >0 ise dalga: geniş ve delip geçer
var gorsel := false       # düelloda rakibinki: kimseye işlemez, vurduğu yerde söner
var sahip: Canli          # balta kime döner; boşsa oyuncuya

const ISIK := {buyu = "7fd8ff", kan = "ff5040", alev = "ff9a40", dalga = "ffd070", asa = "60e0c0", kure = "60e0c0"}
const ISIK_EN := 10       # aynı anda en çok bu kadar mermi ışır

func _ready() -> void:
	if not ISIK.has(ne) or get_tree().get_node_count_in_group("mermi_isik") >= ISIK_EN: return
	dunya.isik_ekle(self, Vector2.ZERO, Color(ISIK[ne]), 1.2, 0.55).add_to_group("mermi_isik")

func _physics_process(delta: float) -> void:
	if gudum > 0: hiz = hiz.rotated(clampf(hiz.angle_to(dunya.hedef() - position), -gudum * delta, gudum * delta))
	position += hiz * delta
	if dunya.kural and ne != "balta": position += dunya.kural.ruzgar() * 60.0 * delta
	omur -= delta
	queue_redraw()
	if ne == "balta":
		if not donus and (omur <= 0 or dunya.duvar_mi(position + Vector2(0, 4))):
			donus = true
			_vurulan.clear()                         # dönerken yeniden keser
		if donus:                                    # dönüşte duvar durdurmaz, hep ele gelir
			var kime: Canli = sahip if sahip else dunya.oyuncu
			hiz = (kime.merkez() - position).normalized() * 330.0
			if position.distance_to(kime.merkez()) < 9 or kime.oldu:
				queue_free()
				return
	elif omur <= 0 or dunya.duvar_mi(position + Vector2(0, 4)):
		if bitis.is_valid(): bitis.call(position)
		if dost and not gorsel:                      # barikat ve çatlak sütun okla da kırılır
			for n in get_tree().get_nodes_in_group("kirilan"): if (n.global_position + Vector2(0, -5)).distance_to(position) < 16: n.kiril()
		dunya.parca(position, Color(RENK[ne][0]), 4, 0)
		queue_free()
		return
	if gorsel:
		if genis == 0 and dunya.oyuncu.yenilmez <= 0 and dunya.oyuncu.merkez().distance_to(position) < 10:
			if bitis.is_valid(): bitis.call(position)
			queue_free()
	elif dost:
		for d in get_tree().get_nodes_in_group("dusman"):
			if d not in _vurulan and d.merkez().distance_to(position) < d.yaricap + 4 + genis:
				_vurulan.append(d)
				if vurus.is_valid():
					vurus.call(d, hiz.normalized())
					if ne == "balta": continue
					if bitis.is_valid(): bitis.call(position)
					queue_free()
					return
				d.vurul(hasar, hiz.normalized() * 60, 5)
		if vurus.is_valid():
			for n in get_tree().get_nodes_in_group("kirilan"):
				if n.global_position.distance_to(position) < 11: n.kiril()
	elif dunya.oyuncu.merkez().distance_to(position) < 8 and dunya.oyuncu.yenilmez <= 0:
		dunya.oyuncu.hasar_al(hasar, position - hiz * 0.1, 90)
		queue_free()

func _draw() -> void:
	var y := hiz.normalized()
	var a := Color(RENK[ne][0])
	var k := Color(RENK[ne][1])
	if genis > 0 and ne != "balta":
		var p := PackedVector2Array()
		for i in 9: p.append(y.rotated((i - 4) * 0.27) * genis)
		for i in 9: p.append(y.rotated((4 - i) * 0.27) * genis * 0.72 - y * 2)
		draw_colored_polygon(p, Color(a, minf(1, omur * 4)))
		return
	if ne == "balta":
		draw_set_transform(Vector2.ZERO, Time.get_ticks_msec() * 0.028)
		draw_texture_rect_region(preload("res://assets/sprites/silahlar.png"), Rect2(-14, -7, 26, 16), Rect2(20 * 40 + 1, 0, 26, 16))
		return
	if ne == "kure":
		var n := 7.0 + sin(Time.get_ticks_msec() * 0.03)
		draw_circle(Vector2.ZERO, n + 3, Color(k, 0.35))
		draw_circle(Vector2.ZERO, n, k)
		draw_circle(Vector2.ZERO, n * 0.55, a)
		return
	if ne in ["ok", "civi", "avci", "tuy"]:
		draw_line(-y * 6, y * 6, Color("120c14"), 4.0)
		draw_line(-y * 6, y * 5, k, 2.0)
		draw_line(y, y * 6, a, 2.0)
	else:
		var s := sin(Time.get_ticks_msec() * 0.02)
		draw_circle(-y * 7, 1.5, Color(k, 0.5))
		draw_circle(-y * 4, 3, Color(k, 0.8))
		draw_circle(Vector2.ZERO, 5, Color("120c14"))
		draw_circle(Vector2.ZERO, 4, k)
		draw_circle(Vector2.ZERO, 2.4 + s * 0.4, a)
