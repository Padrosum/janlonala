extends RefCounted

func dene(t: Node, w: Dunya) -> void:
	var d: Dusman = t._koy("yigin", 65.0)
	t.bak("yigin: hamle başladı", await t.bekle_hamle(d))
	var h: BekciHamle = d.hamle
	await t.sn(0.9)
	var mermi_sayisi: int = 0
	for n: Node in w.ust.get_children():
		if n is Mermi and not n.dost and n.ne == "kan":
			mermi_sayisi += 1
	t.bak("yigin: 7 kan mermisi fırlattı (%d)" % mermi_sayisi, mermi_sayisi == 7)
	var golcuk_sayisi: int = h._golcukler.size()
	t.bak("yigin: 3 kan gölcüğü bıraktı (%d)" % golcuk_sayisi, golcuk_sayisi == 3)
	if golcuk_sayisi > 0:
		for n: Node in w.ust.get_children():
			if n is Mermi:
				n.free()
		var ilk_p: Vector2 = h._golcukler[0].p
		var once_can: float = Oyun.can
		w.oyuncu.position = ilk_p
		await t.sn(0.6)
		t.bak("yigin: gölcük hamle sonrası hasarsız yavaşlatıyor", h._golcukler.size() == 3 and w.oyuncu.yavas > 0.0 and Oyun.can == once_can)
