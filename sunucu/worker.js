// Cloudflare Workers uyarlaması: her oda kodu bir Durable Object, her IP'nin sayacı da.
import { Oda, kodUygun } from "./oda.js";

const IP_SINIR = 20;                   // dakikada bağlantı

export class DuelloOdasi {
  constructor() { this.oda = new Oda(); this.n = 0; this.bas = 0; }
  async fetch(istek) {
    if (istek.headers.get("Upgrade") !== "websocket") {          // IP sayacı; dışarıdan böyle istek buraya ulaşmaz
      if (Date.now() - this.bas > 60e3) { this.bas = Date.now(); this.n = 0; }
      return new Response(null, { status: ++this.n > IP_SINIR ? 429 : 204 });
    }
    const [istemci, ws] = Object.values(new WebSocketPair());
    ws.accept();
    const soket = { send: (m) => { try { ws.send(m); } catch {} }, close: (neden = "") => { try { ws.close(1000, neden); } catch {} } };
    ws.addEventListener("message", (e) => this.oda.mesaj(soket, e.data));
    ws.addEventListener("close", () => { soket.close(); this.oda.cik(soket); });
    ws.addEventListener("error", () => this.oda.cik(soket));
    this.oda.gir(new URL(istek.url).searchParams.get("rol"), soket);
    return new Response(null, { status: 101, webSocket: istemci });
  }
}

export default {
  async fetch(istek, env) {
    const kod = new URL(istek.url).pathname.slice(1);
    if (istek.headers.get("Upgrade") !== "websocket") return new Response("Janlonala duel relay\n");
    if (!kodUygun(kod)) return new Response("bad code", { status: 400 });
    // IP başına bağlantı sınırı: kota tüketmeyi ve kod denemeyi yavaşlatır. IPv6'da ev ağının tamamı tek sayılır.
    const ip = istek.headers.get("CF-Connecting-IP") ?? "";
    const sayac = "ip " + (ip.includes(":") ? ip.split(":").slice(0, 4).join(":") : ip);
    if ((await env.ODA.get(env.ODA.idFromName(sayac)).fetch("https://sayac/")).status === 429) return new Response("slow down", { status: 429 });
    return env.ODA.get(env.ODA.idFromName(kod)).fetch(istek);
  },
};
