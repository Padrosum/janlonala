class_name Ag
extends Node
## Düello bağlantısı: oda koduyla aracı sunucuya bağlanır (sunucu/). İletiler JSON dizisidir, ilk öğe türü.

signal acildi                      # oda kuruldu, rakip bekleniyor
signal eslesti
signal geldi(m: Array)
signal koptu(neden: String)        # yok, dolu, gitti, sure, sunucu

const SUNUCU := "wss://janlonala-duello.padrosozel.workers.dev"      # boşsa ekranda adres sorulur; --sunucu=ws://... bunu ezer
const HARF := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const SUS := 8000                  # ms: bu kadar ses çıkmazsa bağlantı ölmüştür

var kurucu := false
var kod := ""
var harita := -1                 # >= 0: arena baştan belli (YzRakip)
var bagli := false                 # rakiple eşleşti
var _s: WebSocketPeer
var _son := 0
var _nabiz := 0

func _init() -> void: process_mode = Node.PROCESS_MODE_ALWAYS

static func yeni_kod() -> String:
	var b := Crypto.new().generate_random_bytes(5)
	var k := ""
	for i in 5: k += HARF[b[i] % HARF.length()]
	return k

static func kod_duzelt(k: String) -> String:
	var s := ""
	for c in k.to_upper(): if c in HARF: s += c
	return s.left(5)

static func adres() -> String:
	var a: String = Oyun.arg.get("sunucu", SUNUCU if SUNUCU != "" else Oyun.ayar.sunucu)
	a = a.strip_edges().trim_suffix("/")
	if a != "" and not a.contains("://"): a = "ws://" + a
	return a

func baglan(kur: bool, kod_: String) -> void:
	kurucu = kur
	kod = kod_
	_s = WebSocketPeer.new()
	_son = Time.get_ticks_msec()
	if _s.connect_to_url("%s/%s?rol=%s" % [adres(), kod, "kur" if kur else "katil"]) != OK: _bitir.call_deferred("sunucu")

func yolla(m: Array) -> void:
	if _s and _s.get_ready_state() == WebSocketPeer.STATE_OPEN: _s.send_text(JSON.stringify(m))

func kapat() -> void:
	if _s: _s.close()
	if _s: _s.poll()
	_s = null
	bagli = false

func _bitir(neden: String) -> void:
	if _s == null: return
	kapat()
	koptu.emit(neden)

func _process(_d: float) -> void:
	if _s == null: return
	_s.poll()
	var simdi := Time.get_ticks_msec()
	while _s and _s.get_available_packet_count() > 0:
		var y := _s.get_packet().get_string_from_utf8()
		_son = simdi
		match y:
			"!bekle":
				_s.set_no_delay(true)
				acildi.emit()
			"!basla":
				_s.set_no_delay(true)
				bagli = true
				eslesti.emit()
			_:
				var m = JSON.parse_string(y)
				if bagli and m is Array and not m.is_empty() and m[0] is String and m[0] != ".": geldi.emit(m)
	if _s == null: return
	if _s.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		var neden := _s.get_close_reason()
		_bitir(neden if neden in ["yok", "dolu", "gitti", "sure"] else "gitti" if bagli else "sunucu")
	elif simdi - _son > SUS and (bagli or _s.get_ready_state() == WebSocketPeer.STATE_CONNECTING): _bitir("gitti" if bagli else "sunucu")
	elif bagli and simdi - _nabiz > 1500:
		_nabiz = simdi
		yolla(["."])

func _notification(ne: int) -> void: if ne == NOTIFICATION_PREDELETE and _s: _s.close()      # ağaçta yer değiştirirken kapanmasın
