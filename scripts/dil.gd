class_name Dil
extends RefCounted
## Oyun dili. Kaynak metin İngilizcedir; Türkçe seçiliyse karşılığı DilTr.M'den gelir. Ayar: Oyun.ayar.dil ("en" / "tr").

static var turkce := false

static func c(s: String) -> String: return DilTr.M.get(s, s) if turkce else s

## İlk harfi büyüt; Türkçede i -> İ.
static func bas(s: String) -> String: return ("İ" if turkce and s.begins_with("i") else s.substr(0, 1).to_upper()) + s.substr(1)
