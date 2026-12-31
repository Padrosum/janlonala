class_name NpcZeka
extends RefCounted
## Google Colab T4 (PyTorch) üzerinde 100 bot telemetrisiyle eğitilmiş NPC yapay zekâsı.
## Saf GDScript MLP ileri yayılımı: harici kütüphane gerekmez, Linux/Windows/Android/Web uyumludur.

const MODEL_YOL := "res://assets/ai/npc_model.json"

## Boss saldırı adı -> kategori (0: YAKIN, 1: ATILIM, 2: MENZILLI, 3: ALAN, 4: CAGIR, 5: OZEL)
const SALDIRI_KAT := {
	cekic = 0, supur = 0, pence = 0, kollar = 0, ciglik = 0, feryat = 0,
	surun = 1, hucum = 1, sicra = 1, isinlan = 1, kanat = 1,
	yelpaze = 2, gudum = 2, isin = 2, kaya = 2, tas = 2, alev = 2,
	elma = 3, run = 3, sarmal = 3, halka = 3, muhur = 3, yagmur = 3,
	cagir = 4,
}

## Düşman taktik eylemleri
enum Eylem { YAKLAS, KUSAT_SOL, KUSAT_SAG, MESAFE_AC, BASKI_SALDIR, KOORDINE_BEKLE }

static var _yuklendi := false
static var _hazir := false
static var _dusman_katman: Array = []
static var _boss_katman: Array = []
static var _dusman_sicak := 0.75
static var _boss_sicak := 0.65
static var _surum := 0

static func yukle() -> bool:
	if _yuklendi: return _hazir
	_yuklendi = true
	if not FileAccess.file_exists(MODEL_YOL): return false
	var metin := FileAccess.get_file_as_string(MODEL_YOL)
	var veri = JSON.parse_string(metin)
	if not (veri is Dictionary) or not veri.has("dusman") or not veri.has("boss"): return false
	_dusman_katman = _katmanlari_hazirla(veri.dusman.get("layers", []))
	_boss_katman = _katmanlari_hazirla(veri.boss.get("layers", []))
	_dusman_sicak = maxf(0.15, float(veri.dusman.get("temperature", 0.75)))
	_boss_sicak = maxf(0.15, float(veri.boss.get("temperature", 0.65)))
	_surum = int(veri.get("version", 1))
	_hazir = not _dusman_katman.is_empty() and not _boss_katman.is_empty()
	return _hazir

static func hazir_mi() -> bool:
	if not _yuklendi: yukle()
	return _hazir

static func _katmanlari_hazirla(ham: Array) -> Array:
	var cikti: Array = []
	for k in ham:
		if not (k is Dictionary): return []
		var w_rows: Array = []
		for satir in k.get("w", []):
			var pf := PackedFloat32Array()
			for v in satir: pf.append(float(v))
			w_rows.append(pf)
		var b_vec := PackedFloat32Array()
		for v in k.get("b", []): b_vec.append(float(v))
		if w_rows.size() != b_vec.size() or w_rows.is_empty(): return []
		cikti.append({w = w_rows, b = b_vec})
	return cikti

static func _ileri(girdi: PackedFloat32Array, katmanlar: Array) -> PackedFloat32Array:
	var x := girdi
	var son := katmanlar.size() - 1
	for ki in katmanlar.size():
		var kat: Dictionary = katmanlar[ki]
		var w_rows: Array = kat.w
		var b_vec: PackedFloat32Array = kat.b
		var n_out := b_vec.size()
		var y := PackedFloat32Array()
		y.resize(n_out)
		var aktivasyon := ki < son
		for i in n_out:
			var row: PackedFloat32Array = w_rows[i]
			var top := b_vec[i]
			var n_in := mini(row.size(), x.size())
			for j in n_in:
				top += row[j] * x[j]
			y[i] = tanh(top) if aktivasyon else top
		x = y
	return x

static func _softmax(logits: PackedFloat32Array, sicaklik: float) -> PackedFloat32Array:
	var n := logits.size()
	var out := PackedFloat32Array()
	out.resize(n)
	if n == 0: return out
	var en := -1e20
	for i in n:
		var v := logits[i] / sicaklik
		if is_nan(v) or is_inf(v): v = 0.0
		if v > en: en = v
	var top := 0.0
	for i in n:
		var v := logits[i] / sicaklik
		if is_nan(v) or is_inf(v): v = 0.0
		var e := exp(clampf(v - en, -30.0, 0.0))
		out[i] = e
		top += e
	if top <= 0.0:
		for i in n: out[i] = 1.0 / float(n)
	else:
		for i in n: out[i] /= top
	return out

static func dusman_olasilik(girdi: PackedFloat32Array) -> PackedFloat32Array:
	if not hazir_mi():
		return PackedFloat32Array([0.35, 0.15, 0.15, 0.15, 0.10, 0.10])
	return _softmax(_ileri(girdi, _dusman_katman), _dusman_sicak)

static func boss_olasilik(girdi: PackedFloat32Array) -> PackedFloat32Array:
	if not hazir_mi():
		return PackedFloat32Array([0.2, 0.2, 0.2, 0.2, 0.1, 0.1])
	return _softmax(_ileri(girdi, _boss_katman), _boss_sicak)

## Sıradan düşman için anlık taktik karar üretir: {eylem, olasilik, baski}
static func dusman_karar(d: Dusman, uzak: float, uzaktan: bool, yoldas: int, saldiran: int) -> Dictionary:
	var o: Oyuncu = d.dunya.oyuncu
	var g := PackedFloat32Array([
		clampf(uzak / 160.0, 0.0, 1.5),
		clampf(d.can / maxf(1.0, d.can_en), 0.0, 1.0),
		clampf(Oyun.can / maxf(1.0, Oyun.can_max()), 0.0, 1.0),
		clampf(o.dayan / maxf(1.0, Oyun.dayan_max()), 0.0, 1.0),
		1.0 if o.durum == Oyuncu.D.SALDIRI else 0.0,
		1.0 if o.durum == Oyuncu.D.YUVARLAN else 0.0,
		1.0 if o.durum == Oyuncu.D.IC else 0.0,
		1.0 if o.durum == Oyuncu.D.SERSEM else 0.0,
		clampf(float(yoldas) / 5.0, 0.0, 1.0),
		clampf(float(saldiran) / 4.0, 0.0, 1.0),
		1.0 if uzaktan else 0.0,
		clampf(Oyun.derinlik() / 3.3, 0.0, 1.0),
	])
	var p := dusman_olasilik(g)
	var en_i := 0
	var en_p := p[0]
	for i in range(1, p.size()):
		if p[i] > en_p:
			en_p = p[i]
			en_i = i
	return {eylem = en_i, olasilik = p, baski = p[Eylem.BASKI_SALDIR]}

## Boss için izinli saldırı listesinden (`l`) eğitilmiş ağ olasılıklarıyla taktik seçim yapar.
static func boss_saldiri_sec(bs: Boss, l: Array, uzak: float) -> String:
	if l.is_empty(): return ""
	if l.size() == 1 or not hazir_mi(): return l.pick_random()
	var o: Oyuncu = bs.dunya.oyuncu
	var yard := 0
	for d in bs.get_tree().get_nodes_in_group("dusman"):
		if d is Dusman and not d.oldu: yard += 1
	var g := PackedFloat32Array([
		clampf(uzak / 180.0, 0.0, 1.5),
		clampf(bs.can / maxf(1.0, bs.can_en), 0.0, 1.0),
		1.0 if bs.evre == 2 else 0.0,
		1.0 if bs.son_nefes else 0.0,
		clampf(Oyun.can / maxf(1.0, Oyun.can_max()), 0.0, 1.0),
		clampf(o.dayan / maxf(1.0, Oyun.dayan_max()), 0.0, 1.0),
		1.0 if o.durum == Oyuncu.D.SALDIRI else 0.0,
		1.0 if o.durum == Oyuncu.D.YUVARLAN else 0.0,
		1.0 if o.durum == Oyuncu.D.IC else 0.0,
		clampf(float(yard) / 4.0, 0.0, 1.0),
		clampf(float(Oyun.boss_yeri()) / 7.0, 0.0, 1.0),
		0.0,
	])
	var p := boss_olasilik(g)
	var agirliklar: Array[float] = []
	var toplam := 0.0
	for ad in l:
		var kat: int = 5 if (bs.ozel != null and bs.ozel.hamle.has(ad)) else int(SALDIRI_KAT.get(ad, 2))
		var w := maxf(0.03, p[clampi(kat, 0, p.size() - 1)])
		agirliklar.append(w)
		toplam += w
	var r := randf() * toplam
	var birik := 0.0
	for i in l.size():
		birik += agirliklar[i]
		if r <= birik:
			return l[i]
	return l[-1]

## Boss boşta yürürken akıllı yaklaşma / kanat konumlanma / iyileşme baskısı üretir.
static func boss_hareket(bs: Boss, fark: Vector2, uzak: float) -> Dictionary:
	var o: Oyuncu = bs.dunya.oyuncu
	var hiz_carpan := 1.0
	var bekle_carpan := 1.0
	var yon := fark.normalized() if uzak > 34.0 else Vector2.ZERO
	if not hazir_mi() or not is_instance_valid(o):
		return {yon = yon, hiz = hiz_carpan, bekle = bekle_carpan}
	# Oyuncu testi içerken veya dayanıklılığı tükenmişken boss baskıyı hafifçe artırır
	if o.durum == Oyuncu.D.IC:
		hiz_carpan = 1.18
		bekle_carpan = 1.45
	elif o.dayan < Oyun.dayan_max() * 0.25 and uzak < 90.0:
		hiz_carpan = 1.10
		bekle_carpan = 1.22
	# Yakın mesafede oyuncu saldırırken hafif yan kayma (doğrudan gövdeye yapışmak yerine)
	if uzak > 26.0 and uzak < 56.0 and o.durum == Oyuncu.D.SALDIRI and bs.b.hiz >= 35:
		var yan := fark.orthogonal().normalized() * (1.0 if int(bs.get_instance_id()) % 2 == 0 else -1.0)
		yon = (yon * 0.55 + yan * 0.45).normalized()
	return {yon = yon, hiz = hiz_carpan, bekle = bekle_carpan}
