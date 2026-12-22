#!/usr/bin/env bash
# Kalıcı anahtarla imzalı APK.  tools/android.sh <çıktı.apk>
# Anahtar: JANLONALA_KEYSTORE (yol) + JANLONALA_KEYSTORE_PAROLA; yoksa ~/.android/janlonala-release.{jks,parola}
# Kişisel Godot ayarlarına dokunmaz, geçici ayar klasörü kullanır.
set -euo pipefail
PARMAK=a2e7ee7b1529d8d94522ce249a0112f23e3d57f9338fc8137a434e066f4d2996     # imza değişirse güncelleme eski kurulumun üstüne kurulmaz
kok=$(cd "$(dirname "$0")/.." && pwd)
cikti=$(realpath -m "$1"); mkdir -p "$(dirname "$cikti")"
sdk=${ANDROID_HOME:-$HOME/Android/Sdk}
java=${JAVA_HOME:-$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")}
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=${JANLONALA_KEYSTORE:-$HOME/.android/janlonala-release.jks}
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=janlonala
GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=${JANLONALA_KEYSTORE_PAROLA:-$(cat "$HOME/.android/janlonala-release.parola")}
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
cd "$kok"
v=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot); IFS=. read -r a b c <<< "$v"
grep -q "^version/code=$((a * 10000 + b * 100 + c))$" export_presets.cfg || { echo "HATA: export_presets.cfg version/code, $v için $((a * 10000 + b * 100 + c)) olmalı"; exit 1; }
is=$(mktemp -d); trap 'rm -rf "$is"' EXIT
mkdir -p "$is/godot"
keytool -genkeypair -keystore "$is/debug.keystore" -storetype PKCS12 -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 30 -dname "CN=Debug" -storepass android 2>/dev/null
cat > "$is/godot/editor_settings-4.7.tres" <<T
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$sdk"
export/android/java_sdk_path = "$java"
export/android/debug_keystore = "$is/debug.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
T
rm -f "$cikti"
XDG_CONFIG_HOME="$is" godot --headless --export-release Android "$cikti"
test -s "$cikti"
rm -f "$cikti.idsig"
arac=$(ls -d "$sdk"/build-tools/* | sort -V | tail -1)
"$arac/apksigner" verify --print-certs "$cikti" | grep -q "SHA-256 digest: $PARMAK" || { echo "HATA: APK beklenen anahtarla imzalı değil"; exit 1; }
"$arac/zipalign" -c -P 16 4 "$cikti"
echo "tamam: $cikti ($v)"
