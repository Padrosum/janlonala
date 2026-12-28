extends RefCounted
func dene(t: Node, w: Dunya, b: Boss) -> void:
	var o: BossOzel = b.ozel
	var bas: Vector2 = Vector2(w.arena.bas) * 16.0
	var ada_p: Vector2 = bas + Vector2(9.5, 7.5) * 16.0
	var su_p: Vector2 = bas + Vector2(6.5, 6.5) * 16.0
	# suyu tam yüksekliğe çıkar: ada kuru, kenar ıslak ve yavaş
	o.su_faz = 4.5
	o.su = 1.0
	await t.sn(0.2)
	w.oyuncu.position = ada_p
	var ada_hiz: float = o.yuruyus()
	var ada_sulu: bool = o.sulu(w.hucre(ada_p))
	w.oyuncu.position = su_p
	var su_hiz: float = o.yuruyus()
	var su_sulu: bool = o.sulu(w.hucre(su_p))
	t.bak("ada kuru, su ıslak ve yavaş", (not ada_sulu) and ada_hiz == 1.0 and su_sulu and is_equal_approx(su_hiz, 0.6))
	# yıldırım adada hasar vermez ve Tufan'ı sersemletir
	Oyun.can = Oyun.can_max()
	w.oyuncu.yenilmez = 0.0
	w.oyuncu.position = ada_p
	b.sersem = 0.0
	b.plan = []
	o.basla("yildirim")
	await t.sn(1.1)
	t.bak("yıldırım kuruda vurmaz, Tufan sersemler", Oyun.can == Oyun.can_max() and b.sersem > 0.0)
	# yıldırım suda hasar verir
	Oyun.can = Oyun.can_max()
	w.oyuncu.yenilmez = 0.0
	w.oyuncu.position = su_p
	b.sersem = 0.0
	b.plan = []
	o.su_faz = 4.5
	o.su = 1.0
	o.basla("yildirim")
	await t.sn(1.1)
	t.bak("yıldırım suda hasar verir", Oyun.can < Oyun.can_max())
	# girdap oyuncuyu merkeze çeker (46 px/sn sınırı içinde)
	b.sersem = 0.0
	b.plan = []
	o.iptal()
	var merkez: Vector2 = w.boss_alani.get_center()
	w.oyuncu.position = merkez + Vector2(55.0, 0.0)
	o.girdaplar.append({p = merkez, t = 0.85, hasar_t = 9.0})
	var onceki_uzak: float = w.oyuncu.position.distance_to(merkez)
	await t.sn(0.4)
	t.bak("girdap oyuncuyu merkeze çeker", w.oyuncu.position.distance_to(merkez) < onceki_uzak - 5.0 and w.oyuncu.itilme.length() <= 46.1)
