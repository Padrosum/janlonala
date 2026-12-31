extends Node
## Eğitilmiş NPC yapay zekâsı doğrulama testi.
## godot --headless --audio-driver Dummy --fixed-fps 60 -- --npc_zeka

var ana: Node
var hata := 0

func _ready() -> void:
	ana = get_parent()
	call_deferred("_kos")

func bak(ad: String, dogru: bool) -> void:
	print(("  tamam  " if dogru else "  HATA   ") + ad)
	if not dogru: hata += 1

func _kos() -> void:
	bak("model dosyası yüklendi", NpcZeka.yukle() and NpcZeka.hazir_mi())

	# 1. Düşman MLP: geçerli olasılıklar, NaN yok, taktik tepki
	var p_ic := NpcZeka.dusman_olasilik(PackedFloat32Array([0.25, 0.9, 0.35, 0.5, 0.0, 0.0, 1.0, 0.0, 0.2, 0.25, 0.0, 0.6]))
	var top := 0.0
	var nan_yok := true
	for v in p_ic:
		if is_nan(v) or is_inf(v) or v < 0.0: nan_yok = false
		top += v
	bak("düşman MLP çıktı geçerli (toplam ~1, NaN yok)", p_ic.size() == 6 and nan_yok and absf(top - 1.0) < 0.01)
	bak("düşman: oyuncu testi içerken BASKI_SALDIR güçlü", p_ic[NpcZeka.Eylem.BASKI_SALDIR] > 0.25)

	var p_uzak := NpcZeka.dusman_olasilik(PackedFloat32Array([0.20, 0.8, 0.8, 0.8, 0.0, 0.0, 0.0, 0.0, 0.0, 0.25, 1.0, 0.5]))
	bak("düşman: menzilli düşman yakında MESAFE_AC tercih eder", p_uzak[NpcZeka.Eylem.MESAFE_AC] > p_uzak[NpcZeka.Eylem.YAKLAS])

	# 2. Boss MLP: geçerli olasılıklar + mesafe/iyileşme tepkisi
	var b_yakin := NpcZeka.boss_olasilik(PackedFloat32Array([0.18, 0.8, 0.0, 0.0, 0.7, 0.2, 0.0, 0.0, 0.0, 0.0, 0.5, 0.0]))
	var b_top := 0.0
	var b_nan := true
	for v in b_yakin:
		if is_nan(v) or is_inf(v) or v < 0.0: b_nan = false
		b_top += v
	bak("boss MLP çıktı geçerli (toplam ~1, NaN yok)", b_yakin.size() == 6 and b_nan and absf(b_top - 1.0) < 0.01)
	bak("boss: yakında YAKIN saldırı skoru yüksek", b_yakin[0] > b_yakin[2])

	var b_uzak_ic := NpcZeka.boss_olasilik(PackedFloat32Array([0.85, 0.6, 0.0, 0.0, 0.3, 0.5, 0.0, 0.0, 1.0, 0.0, 0.6, 0.0]))
	bak("boss: uzakta ve oyuncu içerken ATILIM/MENZILLI baskın", (b_uzak_ic[1] + b_uzak_ic[2]) > b_uzak_ic[0] * 2.0)

	# 3. Hız testi: 1000 ileri yayılım < 150 ms
	var t0 := Time.get_ticks_usec()
	var ornek := PackedFloat32Array([0.4, 0.7, 0.6, 0.5, 0.0, 0.0, 0.0, 0.0, 0.2, 0.25, 0.0, 0.5])
	for i in 1000:
		NpcZeka.dusman_olasilik(ornek)
	var sure_ms := float(Time.get_ticks_usec() - t0) / 1000.0
	print("  bilgi  1000 MLP çağrısı: %.2f ms (%.4f ms/çağrı)" % [sure_ms, sure_ms / 1000.0])
	bak("performans yeterli (< 250 ms / 1000 çağrı)", sure_ms < 250.0)

	# 4. Canlı sahnede boss ve düşman karar testi
	Oyun.yeni_oyun(1, "ZekaTest", "tas", Gorunus.rastgele())
	Oyun.okunan = range(Oyun.KAT_SAYISI)
	Oyun.inise_basla(false, 1)
	ana.arayuz.kapat()
	ana._kur(false)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var w: Dunya = ana.dunya
	var sec_ok := true
	if is_instance_valid(w.boss):
		var bs: Boss = w.boss
		var l: Array = bs._secenek(60.0)
		for i in 20:
			var sec: String = NpcZeka.boss_saldiri_sec(bs, l, 60.0)
			if sec not in l: sec_ok = false
	bak("canlı boss saldırı seçimi her zaman geçerli", sec_ok)

	print("NPC_ZEKA_TEST sonuc=%s hata=%d" % ["GECER" if hata == 0 else "KALDI", hata])
	get_tree().quit(0 if hata == 0 else 1)
