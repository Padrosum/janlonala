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
Sekiz bölge, bölge başına iki kat, toplam 16 kat. Tek sayılı katlarda merdiveni bir **bekçi** tutar, çift sayılı katlarda **boss** vardır. Sıra mitin zaman akışını izler:

| Kat | Bölge | Yaratıkları | Boss |
|---|---|---|---|
| 1-2 | Yasak Bahçe | yılan, etçil çiçek | Fısıltı |
| 3-4 | İlk Tarla | korkuluk, karga, akrep | Kayin |
| 5-6 | Av Ormanı | kurt, patlayan mantar, okçu | Ormanın Canavarı |
| 7-8 | Kan Kuleleri | melez, iskeletler, hayalet | İlk Nephilim |
| 9-10 | Kan Deresi | sürünen ceset, melez, hayalet | Ceset Kulesi |
| 11-12 | Bozan Söz | büyü çırağı, gölge, rahip | Azazel |
| 13-14 | Baal'in Ocağı | kurbancı, kor, dev, rahip | Baal |
| 15-16 | Janlonala | düşmüş melek, gölge, rahip, dev | Lucifer |

- Bir kata ilk inişte mitin o yere düşen parçası okunur ve Kitap'taki bölümü açılır.
- Ulaştığın en derin kat kaydedilir; eşikteki kapı o kata kadar istediğin yere indirir.
- Kat bitince ruhlarınla eşiğe dönüp ilk ilkelerinle kaldığın yerden sürdürebilirsin.
- Lucifer'dan sonra **Yeni Oyun+** açılır: eşyan ve gelişimin kalır, düşmanlar güçlenir, bölgeler ve bosslar her inişte rastgele sırayla gelir, kat kaydı baştan başlar.

## Kod haritası
- `scripts/oyun.gd`: kayıt yuvaları, köken, ilk ilkeler, kuşanma ve bütün statların toplandığı `hesapla()`
- `scripts/esya.gd`: silahlar (`SILAH`), tılsımlar (`TILSIM`), birleşim tarifleri (`TARIF`), rastgele özler. Denge ayarının çoğu burada.
- `scripts/agac.gd`: Yasak Ağaç gelişimi · `scripts/gorunus.gd`: karakter renkleri ve başlıkları
- Ekranlar (`ekran.gd` tabanlı): `ana_menu`, `yaratici`, `onsoz`, `envanter`, `ors`, `agac_ekrani`, `kitap`, `lore`, `kat_sec`, `ayarlar`; ortak parçalar `kit.gd`
- `scripts/zindan.gd`: prosedürel üretici · `scripts/dunya.gd`: katı kurar, yol bulma, efektler
- `scripts/oyuncu.gd`, `dusman.gd` (`TUR` tablosu; bölgelere dağılımı `zindan.gd` `HAVUZ`), `boss.gd` (saldırılar `_s_*`), ortak taban `canli.gd`
- `scripts/arayuz.gd`: göstergeler ve paneller · `scripts/ana.gd`: ekran akışı
- `tools/sprite_uret.py`, `tools/ses_uret.py`: sanat ve ses (Pillow, numpy, ffmpeg)

## Testler
```
godot --headless -s tests/test_zindan.gd                              # 600 zindan
godot --headless --fixed-fps 60 -- --bot --olumsuz --tekkat --kat=1   # kendi oynayan bot
godot --headless -- --akis                                            # kayıt geçişi, çanta, örs, tılsımlar, ağaç, ölüm, bosslar, zafer
godot --headless --fixed-fps 60 -- --bosslar     # 16 kat, 8 boss, bütün saldırılar, zafer, Yeni Oyun+
godot --headless --fixed-fps 60 -- --dusmanlar   # 19 düşmanın her biri saldırabiliyor mu
godot --headless -- --donus   # menü Geri düğmeleri, zindandan dönüş, kaldığın yerden devam
```
Testler ayrı geçici kayıt kullanır; gerçek kayda dokunmaz.

## Sürüm çıkarmak
`project.godot` içindeki `config/version` ile `SURUMLER.md` başlığını güncelle, sonra aynı numarayla etiketle:
```
git tag v0.4.0 && git push origin v0.4.0
```
GitHub Actions testleri koşar, Linux ve Windows paketlerini çıkarır, sürümü yayımlar. Testler geçmezse sürüm çıkmaz.

## Lisans
Copyright (C) 2026 Adrian Padros

GPL-3.0-or-later: bu programı GNU Genel Kamu Lisansı'nın 3. sürümü ya da (isteğinize göre) sonraki bir sürümü altında dağıtabilir ve değiştirebilirsiniz. Hiçbir garanti verilmez. Tam metin: [LICENSE](LICENSE).

Jersey 10 yazı tipi bunun dışındadır ve SIL Open Font License ile gelir: [OFL-Jersey10.txt](assets/font/OFL-Jersey10.txt).
