# JANLONALA · Yokluğa İniş

Üstten bakışlı, piksel sanat souls-like + roguelike. Dünyası Padros'un
[Yeni Yaratılış](https://github.com/Padrosum/Padrosum/blob/main/Yeni%20Yarat%C4%B1l%C4%B1%C5%9F.md) mitine dayanır (metin `lore/` içinde, oyunda Kitap ekranında).
Godot 4.7, GDScript. Bütün görsel, ses ve müzik Python betikleriyle üretilir; tek dış dosya Jersey 10 yazı tipidir (OFL).

**Oyna:** [Releases](https://github.com/Padrosum/janlonala/releases) sayfasındaki paket ya da `godot --path .` · **Düzenle:** Godot'da `project.godot`

Paket çıkarmak için: `mkdir -p build/linux && godot --headless --export-release Linux build/linux/Janlonala.x86_64`

| | Klavye + fare | Kumanda |
|---|---|---|
| Yürü / nişan | WASD / fare | sol / sağ çubuk |
| Hafif / ağır saldırı | sol / sağ tık (J / K) | X / RB |
| Yuvarlan | Boşluk | B |
| Testi iç | Q | LB |
| Etkin tılsım / silah değiştir | F / X | Y / R3 |
| Çanta | Tab | Back |
| Etkileş / duraklat | E / Esc | A / Start |

## İniş
Sekiz kat, sekiz boss; sıra mitin zaman akışını izler:
Fısıltı (Yasak Bahçe) → Kayin (İlk Tarla) → Ormanın Canavarı (Av Ormanı) → İlk Nephilim (Kan Kuleleri) → Ceset Kulesi (Kan Deresi) → Azazel (Bozan Söz) → Baal (Baal'in Ocağı) → Lucifer (Janlonala).

Boss devrilince ruhlarınla eşiğe dönüp sonra kaldığın kattan sürdürebilirsin. Lucifer'dan sonra **Yeni Oyun+** açılır: eşyan ve gelişimin kalır, düşmanlar güçlenir, bosslar her yeni inişte rastgele sırayla gelir.

## Kod haritası
- `scripts/oyun.gd`: kayıt yuvaları, köken, ilk ilkeler, kuşanma ve bütün statların toplandığı `hesapla()`
- `scripts/esya.gd`: silahlar (`SILAH`), tılsımlar (`TILSIM`), birleşim tarifleri (`TARIF`), rastgele özler. Denge ayarının çoğu burada.
- `scripts/agac.gd`: Yasak Ağaç gelişimi · `scripts/gorunus.gd`: karakter renkleri ve başlıkları
- Ekranlar (`ekran.gd` tabanlı): `ana_menu`, `yaratici`, `onsoz`, `envanter`, `ors`, `agac_ekrani`, `kitap`, `ayarlar`; ortak parçalar `kit.gd`
- `scripts/zindan.gd`: prosedürel üretici · `scripts/dunya.gd`: katı kurar, yol bulma, efektler
- `scripts/oyuncu.gd`, `dusman.gd` (`TUR` tablosu), `boss.gd` (saldırılar `_s_*`), ortak taban `canli.gd`
- `scripts/arayuz.gd`: göstergeler ve paneller · `scripts/ana.gd`: ekran akışı
- `tools/sprite_uret.py`, `tools/ses_uret.py`: sanat ve ses (Pillow, numpy, ffmpeg)

## Testler
```
godot --headless -s tests/test_zindan.gd                              # 600 zindan
godot --headless --fixed-fps 60 -- --bot --olumsuz --tekkat --kat=1   # kendi oynayan bot
godot --headless -- --akis                                            # kayıt geçişi, çanta, örs, tılsımlar, ağaç, ölüm, bosslar, zafer
godot --headless --fixed-fps 60 -- --bosslar   # 8 boss, bütün saldırılar, zafer, Yeni Oyun+
godot --headless -- --donus   # menü Geri düğmeleri, zindandan dönüş, kaldığın yerden devam
```
Testler ayrı geçici kayıt kullanır; gerçek kayda dokunmaz.

## Sürüm çıkarmak
`project.godot` içindeki `config/version` ile `SURUMLER.md` başlığını güncelle, sonra aynı numarayla etiketle:
```
git tag v0.3.0 && git push origin v0.3.0
```
GitHub Actions testleri koşar, Linux ve Windows paketlerini çıkarır, sürümü yayımlar. Testler geçmezse sürüm çıkmaz.

## Lisans
Copyright (C) 2026 Adrian Padros

GPL-3.0-or-later: bu programı GNU Genel Kamu Lisansı'nın 3. sürümü ya da (isteğinize göre) sonraki bir sürümü altında dağıtabilir ve değiştirebilirsiniz. Hiçbir garanti verilmez. Tam metin: [LICENSE](LICENSE).

Jersey 10 yazı tipi bunun dışındadır ve SIL Open Font License ile gelir: [OFL-Jersey10.txt](assets/font/OFL-Jersey10.txt).
