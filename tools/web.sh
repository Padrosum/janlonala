#!/usr/bin/env bash
# Godot Web dışa aktarımı veya mevcut sürümü yerelde oynatma.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ${1:-} == --play ]]; then
    test -s build/web/index.html || { echo "Önce tools/web.sh çalıştırın." >&2; exit 1; }
    cd build/web
    exec python3 - <<'PY'
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import webbrowser
SimpleHTTPRequestHandler.extensions_map[".wasm"] = "application/wasm"
with ThreadingHTTPServer(("127.0.0.1", 18187), SimpleHTTPRequestHandler) as server:
    url = "http://127.0.0.1:18187/"
    print(url, "  (Ctrl+C ile durdurun)", flush=True)
    webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
PY
fi
mkdir -p build
touch build/.gdignore
out=$(mktemp -d "$PWD/build/web-XXXXXXXX")
trap 'rm -rf -- "$out"' EXIT
godot --headless --import
godot --headless --export-release Web "$out/index.html"
for ext in html wasm js pck; do test -s "$out/index.$ext"; done
version=$(godot --version | cut -d. -f1-3 | sed 's/\.stable$//')
for name in LICENSE COPYRIGHT; do
    curl -fsSL --retry 2 "https://raw.githubusercontent.com/godotengine/godot/$version-stable/$name.txt" -o "$out/GODOT-$name.txt"
done
cp LICENSE assets/font/OFL-Jersey10.txt "$out/"
cp addons/virtual_joystick/LICENSE "$out/JOYSTICK-LICENSE.txt"
cp assets/simgeler/LICENSE.txt "$out/ICONS-LICENSE.txt"
mkdir -p build/web
cp "$out"/* build/web/
(cd "$out" && python3 -m zipfile -c ../Janlonala-web.zip ./* && python3 -m zipfile -t ../Janlonala-web.zip)
echo "build/Janlonala-web.zip hazır. Oynamak için tools/web.sh --play"
