// Düello odası: iki oyuncuyu eşleştirir, birinin yazdığını öbürüne aynen geçirir. Oyunun kurallarını bilmez.
// Sunucunun kendi sözleri "!" ile başlar: !bekle !basla. Kapatma nedeni kapanış çerçevesindedir: yok, dolu, gitti, sure
// (ayrı ileti olsaydı hemen ardından gelen kapanış yüzünden okunmadan kaybolabilirdi).
export const EN_BOY = 1024;            // bir iletinin en çok karakteri
export const HIZ = 600;                // 10 saniyede en çok ileti (oyun ~300 yollar; takılan bağlantı açılınca birikenler topluca gelir)
export const BEKLE = 5 * 60e3;          // rakip gelmezse oda kapanır
export const MAC = 60 * 60e3;           // unutulan maç da sunucuyu açık tutmasın
export const kodUygun = (k) => /^[A-HJ-NP-Z2-9]{5}$/.test(k);

export class Oda {
  constructor() { this.uye = [null, null]; this.sayac = new Map(); }

  // soket: { send(metin), close(neden) }
  gir(rol, soket) {
    const yer = rol === "kur" ? 0 : 1;
    const neden = rol === "kur" ? (this.uye[0] && "dolu") : !this.uye[0] ? "yok" : this.uye[1] && "dolu";
    if (neden) { soket.close(neden); return false; }
    this.uye[yer] = soket;
    clearTimeout(this.sure);
    this.sure = setTimeout(() => this.dagit("sure"), yer ? MAC : BEKLE);
    if (yer === 0) soket.send("!bekle");
    else for (const u of this.uye) u.send("!basla");
    return true;
  }

  mesaj(soket, veri, simdi = Date.now()) {
    const yer = this.uye.indexOf(soket);
    if (yer < 0) return;
    let s = this.sayac.get(soket);
    if (!s || simdi - s.bas >= 10000) this.sayac.set(soket, (s = { bas: simdi, n: 0 }));
    if (typeof veri !== "string" || veri.length > EN_BOY || veri[0] === "!" || ++s.n > HIZ) { soket.close(); this.cik(soket); return; }
    this.uye[1 - yer]?.send(veri);
  }

  // Biri çıkınca oda dağılır; kod yeniden kullanılabilir.
  cik(soket) {
    const yer = this.uye.indexOf(soket);
    if (yer < 0) return;
    this.uye[yer] = null;
    this.dagit("gitti");
  }

  dagit(neden) {
    const kalan = this.uye;
    this.uye = [null, null];
    this.sayac.clear();
    clearTimeout(this.sure);
    for (const u of kalan) u?.close(neden);
  }
}
