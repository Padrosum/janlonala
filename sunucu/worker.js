// Cloudflare Workers uyarlaması: her oda kodu bir Durable Object.
import { Oda, kodUygun } from "./oda.js";

export class DuelloOdasi {
  constructor() { this.oda = new Oda(); }
  async fetch(istek) {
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
    return env.ODA.get(env.ODA.idFromName(kod)).fetch(istek);
  },
};
