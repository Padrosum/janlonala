// Aynı odalar kendi makinende: node sunucu/yerel.js   (PORT=8787, GECIKME=ms: tek yön yapay gecikme)
// Bağımlılıksız, yalnız gereken kadar WebSocket (RFC 6455): kısa metin, ping, kapanış.
import http from "node:http";
import { createHash } from "node:crypto";
import { Oda, kodUygun, EN_BOY } from "./oda.js";

const PORT = Number(process.env.PORT ?? 8787), GECIKME = Number(process.env.GECIKME ?? 0);
const odalar = new Map();

function cerceve(tur, veri) {
  const b = Buffer.from(veri);
  const bas = b.length < 126 ? Buffer.from([0x80 | tur, b.length]) : Buffer.from([0x80 | tur, 126, b.length >> 8, b.length & 255]);
  return Buffer.concat([bas, b]);
}

const sunucu = http.createServer((_, y) => y.end("Janlonala duel relay\n"));
sunucu.on("upgrade", (istek, tel) => {
  const url = new URL(istek.url, "http://x"), kod = url.pathname.slice(1), anahtar = istek.headers["sec-websocket-key"];
  tel.on("error", () => {});
  if (!kodUygun(kod) || !anahtar) return tel.end("HTTP/1.1 400 Bad Request\r\n\r\n");
  const onay = createHash("sha1").update(anahtar + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").digest("base64");
  tel.write(`HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ${onay}\r\n\r\n`);
  tel.setNoDelay(true);
  const yaz = (b) => { if (tel.writable) tel.write(b); };
  const soket = {
    send: (m) => GECIKME ? setTimeout(() => yaz(cerceve(1, m)), GECIKME) : yaz(cerceve(1, m)),
    close: (neden = "") => setTimeout(() => { if (tel.writable) tel.end(cerceve(8, [3, 232, ...Buffer.from(neden)])); }, GECIKME),
  };
  if (!odalar.has(kod)) odalar.set(kod, new Oda());
  const oda = odalar.get(kod);
  const ayril = () => { oda.cik(soket); if (!oda.uye[0] && odalar.get(kod) === oda) odalar.delete(kod); };
  tel.on("close", ayril);
  let b = Buffer.alloc(0);
  tel.on("data", (d) => {
    b = Buffer.concat([b, d]);
    while (b.length >= 6) {
      let n = b[1] & 127, i = 2;
      if (n === 126) { if (b.length < 8) return; n = b.readUInt16BE(2); i = 4; }
      if (!(b[0] & 0x80) || !(b[1] & 0x80) || n > EN_BOY * 4) return tel.destroy();       // parçalı, maskesiz ya da büyük
      if (b.length < i + 4 + n) return;
      const maske = b.subarray(i, i + 4), veri = Buffer.from(b.subarray(i + 4, i + 4 + n)).map((x, k) => x ^ maske[k & 3]), tur = b[0] & 15;
      b = b.subarray(i + 4 + n);
      if (tur === 1) oda.mesaj(soket, veri.toString());
      else if (tur === 9) yaz(cerceve(10, veri));
      else if (tur === 8) { tel.end(cerceve(8, [3, 232])); return ayril(); }
    }
  });
  if (!oda.gir(url.searchParams.get("rol"), soket) && !oda.uye[0]) odalar.delete(kod);
});
sunucu.listen(PORT, () => console.log(`düello sunucusu: ws://localhost:${PORT}`));
