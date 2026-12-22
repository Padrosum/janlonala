#!/usr/bin/env bash
# Linux dışa aktarımını tek dosyalık AppImage yapar.  tools/appimage.sh <oyun ikilisi> <çıktı.AppImage> [lisans dosyaları...]
# Araçlar sabit sürüm ve sağlama ile iner. Çalışma zamanı durağan; oyuncunun libfuse2 kurması gerekmez.
set -euo pipefail
ikili=$(realpath "$1"); cikti=$(realpath -m "$2"); shift 2
kok=$(cd "$(dirname "$0")/.." && pwd)
is=$(mktemp -d); trap 'rm -rf "$is"' EXIT
al() { curl -fsSL --retry 3 -o "$is/$1" "$2"; echo "$3  $is/$1" | sha256sum -c --quiet; }
al arac https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
al calisma https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64 2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d
chmod +x "$is/arac"
d="$is/Janlonala.AppDir"
mkdir -p "$d/usr/bin" "$d/usr/share/doc/janlonala"
install -m755 "$ikili" "$d/usr/bin/Janlonala.x86_64"
for f in "$kok/LICENSE" "$kok/assets/font/OFL-Jersey10.txt" "$@"; do install -m644 "$f" "$d/usr/share/doc/janlonala/"; done
install -m644 "$kok/assets/simgeler/LICENSE.txt" "$d/usr/share/doc/janlonala/ICONS-LICENSE.txt"
install -m644 "$kok/addons/virtual_joystick/LICENSE" "$d/usr/share/doc/janlonala/TOUCH-STICK-LICENSE.txt"
cp "$kok/assets/simge.png" "$d/janlonala.png"
ln -s janlonala.png "$d/.DirIcon"
ln -s usr/bin/Janlonala.x86_64 "$d/AppRun"
cat > "$d/janlonala.desktop" <<'D'
[Desktop Entry]
Type=Application
Name=Janlonala
Comment=Top-down pixel art souls-like roguelike
Exec=Janlonala.x86_64
Icon=janlonala
Categories=Game;ActionGame;
Terminal=false
D
mkdir -p "$(dirname "$cikti")"
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$is/arac" --no-appstream --runtime-file "$is/calisma" "$d" "$cikti"
chmod +x "$cikti"
