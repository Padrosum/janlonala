extends SceneTree
## godot --headless -s tests/test_zindan.gd
## 600 zindan üretir; her zemin hücresi ulaşılabilir, boss odası tek girişli mi bakar.

func _init() -> void:
	var hata := 0
	var imza := {}
	var pusu := 0
	var gizli := 0
	var dolu := 0
	var lanetli := 0
	var sayi := []
	sayi.resize(16)
	sayi.fill(0)
	for i in 600:
		var kat := i % 16
		var z := Zindan.uret(i * 7919 + 13, kat)
		var ne := ""
		if z.boss_oda < 0 or z.odalar[z.boss_oda].bag.size() != 1: ne = "boss odası"
		if z.oda_tur("ocak") < 0 or z.oda_tur("me") < 0: ne = "ocak/me yok"
		var bas: Vector2i = z.odalar[0].orta
		if _gez(z, bas, {}) != Array(z.zemin).count(1) - z.sutunlar.size(): ne = "ulaşılamayan hücre"
		# sis kapısı kapanınca boss odası gerçekten yalıtılıyor mu
		var kapi := {}
		for k in range(-1, 2): kapi[z.sis_hucre + (Vector2i(0, k) if z.sis_dikey else Vector2i(k, 0))] = true
		var g := {}
		_gez(z, z.odalar[z.boss_oda].orta, kapi, g)
		if g.has(bas): ne = "boss kapısı sızdırıyor"
		# pusu kapıları kapanınca oda gerçekten kapanıyor, iki dalga dolu
		if z.pusu_oda < 0 or z.pusu_dalga.size() != 2: ne = "pusu yok"
		else:
			var pk := {}
			for h in z.pusu_kapilari(): pk[h] = true
			var pg := {}
			_gez(z, z.odalar[z.pusu_oda].orta, pk, pg)
			if pg.has(bas): ne = "pusu odası sızdırıyor"
			var yabanci := func(d): return z.odalar[z.pusu_oda].alan.has_point(d.hucre)
			if z.dusmanlar.any(yabanci): ne = "pusu odası boş değil"
			pusu += z.pusu_dalga[0].size() + z.pusu_dalga[1].size()
		if z.sutunlar.any(func(h): return z.yol.has(h) and z.oda_bul(h) != z.boss_oda): ne = "eşya koridor hattında"
		var tek := {}
		for h in z.sutunlar: tek[h] = true
		if tek.size() != z.sutunlar.size(): ne = "üst üste eşya"
		for o in z.odalar: if not z.gecilir(o.orta) and o.tur != "boss": ne = "oda ortası dolu"
		dolu += z.sutunlar.size()
		if not z.gizli.is_empty():                # gizli oda önce duvardır; açılınca odaya bağlanır, başka yere açılmaz
			gizli += 1
			if z.gizli.hucre.any(func(h): return z.yurunur(h)): ne = "gizli oda baştan açık"
			var once := _gez(z, bas, {})
			for h in z.gizli.hucre: z._ac(h)
			if _gez(z, bas, {}) != once + z.gizli.hucre.size(): ne = "gizli odaya girilmiyor"
			var gk := {z.gizli.kapi: true, z.gizli.kapi + Vector2i.RIGHT: true}
			var gg := {}
			_gez(z, z.gizli.alan.position, gk, gg)
			if gg.has(bas): ne = "gizli oda sızdırıyor"
			for h in z.gizli.hucre: z.zemin[h.y * z.g + h.x] = 0
		var yerler := [z.iz, z.tutsak, z.lanetli].filter(func(h): return h.x >= 0)
		if z.iz.x < 0 or (kat % 2 == 0) != (z.tutsak.x >= 0) or (kat == 0 and z.lanetli.x >= 0): ne = "iz/tutsak/sandık düzeni"
		for h in yerler: if not z.gecilir(h) or z.oda_bul(h) == z.pusu_oda or yerler.count(h) > 1: ne = "iz/tutsak/sandık yeri"
		if z.lanetli.x >= 0: lanetli += 1
		if z.dusmanlar.size() < 10: ne = "az düşman"
		if z.bosslu != (kat % 2 == 1) or z.dusmanlar.filter(func(x): return x.get("bekci", false)).size() != (0 if z.bosslu else 1): ne = "boss/bekçi düzeni"
		if z.bosslu:                     # arena: kapı üstten değil; doğuş, ganimet, merdiven ve oyuncu yerleri açık
			var o: Vector2i = z.odalar[z.boss_oda].orta
			if not z.sis_dikey and z.sis_hucre.y < o.y: ne = "arena kapısı üstte"
			for h: Vector2i in [Vector2i(-7, 0), Vector2i(-3, 0), Vector2i.ZERO, Vector2i(7, 0), Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, -1)]:
				if not z.gecilir(o + h): ne = "arena %d: %s kapalı" % [z.bolge, h]
		sayi[kat] += z.dusmanlar.size()
		imza[hash(z.zemin)] = true
		if hash(Zindan.uret(i * 7919 + 13, kat).zemin) != hash(z.zemin): ne = "tohum tekrarlanmıyor"
		if ne != "":
			hata += 1
			if hata < 10: print("HATA tohum=%d kat=%d: %s" % [i * 7919 + 13, kat, ne])
	if gizli < 510:
		hata += 1
		print("HATA gizli oda az")
	print("lanetli sandık %d/600" % lanetli)
	print("gizli oda %d/600, kat başına dolu eşya karesi %.0f" % [gizli, dolu / 600.0])
	print("600 zindan, %d farklı, %d hata; kat başına ort. düşman %s, pusuda ort. %.1f" % [imza.size(), hata, sayi.map(func(s): return s / 37), pusu / 600.0])
	quit(1 if hata or imza.size() < 600 else 0)

func _gez(z: Zindan, bas: Vector2i, engel: Dictionary, g := {}) -> int:
	var k: Array[Vector2i] = [bas]
	g[bas] = true
	while not k.is_empty():
		var h: Vector2i = k.pop_back()
		for d: Vector2i in Zindan.YONLER:
			var n := h + d
			if not g.has(n) and z.gecilir(n) and not engel.has(n):
				g[n] = true
				k.append(n)
	return g.size()
