// node --test sunucu/oda.test.js
import { test, mock } from "node:test";
import assert from "node:assert";
import { Oda, kodUygun, HIZ, EN_BOY, BEKLE, MAC } from "./oda.js";
mock.timers.enable({ apis: ["setTimeout"] });          // oda süreleri testi bekletmesin
const s = () => ({ al: [], kapali: false, send(m) { this.al.push(m); }, close(neden) { this.kapali = true; this.neden ??= neden; } });

test("eşleşir ve yalnız öbürüne geçirir", () => {
  const o = new Oda(), a = s(), b = s(), c = s();
  assert(o.gir("kur", a) && o.gir("katil", b));
  assert(!o.gir("katil", c) && c.neden === "dolu" && c.kapali);
  o.mesaj(a, "x"); o.mesaj(c, "sahte");
  assert.deepEqual([a.al, b.al], [["!bekle", "!basla"], ["!basla", "x"]]);
});
test("olmayan oda, aynı kodla ikinci kurucu", () => {
  const o = new Oda(), a = s(), b = s();
  assert(!o.gir("katil", a) && a.neden === "yok");
  o.gir("kur", s());
  assert(!o.gir("kur", b) && b.neden === "dolu");
});
test("biri çıkınca öbürü duyar, oda boşalır", () => {
  const o = new Oda(), a = s(), b = s();
  o.gir("kur", a); o.gir("katil", b); o.cik(a);
  assert(b.neden === "gitti" && b.kapali && !o.uye[0] && !o.uye[1]);
});
test("büyük, sahte ve aşırı sık ileti bağlantıyı keser", () => {
  for (const kotu of ["x".repeat(EN_BOY + 1), "!basla", new ArrayBuffer(4)]) {
    const o = new Oda(), a = s(), b = s();
    o.gir("kur", a); o.gir("katil", b); o.mesaj(a, kotu);
    assert(a.kapali && b.neden === "gitti");
  }
  const o = new Oda(), a = s(), b = s();
  o.gir("kur", a); o.gir("katil", b);
  for (let i = 0; i < HIZ; i++) o.mesaj(a, "x", 5);
  assert(!a.kapali); o.mesaj(a, "x", 5); assert(a.kapali);
});
test("kod biçimi", () => assert(kodUygun("K7XQ2") && !kodUygun("k7xq2") && !kodUygun("K7XQ0") && !kodUygun("../..")));
test("boş oda ve unutulan maç kapanır", () => {
  const o = new Oda(), a = s(), b = s(), c = s();
  o.gir("kur", a); mock.timers.tick(BEKLE - 1); assert(!a.kapali);
  mock.timers.tick(1); assert(a.neden === "sure" && !o.uye[0]);
  o.gir("kur", b); o.gir("katil", c); mock.timers.tick(BEKLE); assert(!b.kapali);
  mock.timers.tick(MAC); assert(b.neden === "sure" && c.neden === "sure");
});
