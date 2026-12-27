extends RefCounted
func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o := b.ozel
	w.oyuncu.position = w.boss_alani.get_center() + Vector2(0, 40)
	o._dusur(w.oyuncu.position + Vector2(60, 0), true)
	o._dusur(w.oyuncu.position + Vector2(-60, 0), false)
	Oyun.can = 30
	await t.sn(0.6)
	w.oyuncu.position += Vector2(60, 0)
	await t.sn(0.1)
	t.bak("iyi meyve iyileştirir", Oyun.can > 30 and o.meyveler.size() == 1)
	Oyun.can = Oyun.can_max()
	w.oyuncu.yenilmez = 0
	w.oyuncu.position += Vector2(-120, 0)
	await t.sn(1.1)
	t.bak("kötü meyve patlar ve yaralar", Oyun.can < Oyun.can_max() and o.temiz())
