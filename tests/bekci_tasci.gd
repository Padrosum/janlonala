extends RefCounted

func dene(t: Node, w: Dunya) -> void:
	var d: Dusman = t._koy("tasci", 110.0)
	var basladi: bool = await t.bekle_hamle(d)
	t.bak("tasci: uzaktan taş fırlatmayı başlatıyor", basladi)
	if not basladi:
		return
	await t.sn(0.25)
	var onceki_can: float = d.can
	d.vurul(100.0, -d.bakis * 100.0, 0.0)
	t.bak("tasci: kaldırırken önü açık", onceki_can - d.can >= 99.0)
	var uyari_ok: bool = false
	var mermi_ok: bool = false
	var kare: int = 0
	while d.durum == Dusman.D.HAMLE and kare < 60 * 5:
		await t.get_tree().physics_frame
		Oyun.can = Oyun.can_max()
		kare += 1
		if not uyari_ok:
			for n in w.alt.get_children():
				if n is Tehlike and absf(n.r - 26.0) < 0.5:
					uyari_ok = true
					break
		if not mermi_ok:
			var tas_sayi: int = 0
			for m in w.ust.get_children():
				if m is Mermi and m.ne == "tas":
					tas_sayi += 1
			if tas_sayi >= 6:
				mermi_ok = true
	t.bak("tasci: düştüğü yerde r=26 uyarı dairesi çıkıyor", uyari_ok)
	t.bak("tasci: düştüğünde 6 taş mermisi saçıyor", mermi_ok)
	t.bak("tasci: taşını alıp bitiriyor", d.durum != Dusman.D.HAMLE and d.hamle.temiz())
