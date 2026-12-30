#!/bin/sh
# Costruisce l'apk da installare e controlla ciò che c'è dentro: il file esce
# soltanto se è completo.
#
#   tool/build_apk.sh <cartella dove metterlo>
set -eu

out="$(cd "${1:?serve la cartella dove mettere il file}" && pwd)"
cd "$(dirname "$0")/.."
sdk="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
tools="$(ls -d "$sdk"/build-tools/* | sort -V | tail -1)"
fail() { echo "NON VALIDO: $1" >&2; exit 1; }

[ -s android/firma.sha256 ] || fail "manca la firma definitiva: tool/crea_firma.sh"
[ -z "$(git status --porcelain)" ] || fail "ci sono modifiche non salvate in un commit"
commit="$(git rev-parse --short=7 HEAD)"
now="$(date +%s)"
minutes=$((now / 60))
file="$out/totum-$(LC_ALL=it_IT.UTF-8 date -r "$now" +%d%b-%H%M)-$commit.apk"
[ ! -e "$file" ] || fail "$file esiste già"

flutter build apk --release --target-platform android-arm64 \
  --build-number="$minutes" \
  --dart-define=TOTUM_BUILT_AT="$minutes" --dart-define=TOTUM_COMMIT="$commit"
apk=build/app/outputs/flutter-apk/app-release.apk

inside="$(unzip -l "$apk" | awk '{print $4}')"
for part in classes.dex AndroidManifest.xml \
  lib/arm64-v8a/libapp.so lib/arm64-v8a/libflutter.so \
  lib/arm64-v8a/libdartjni.so lib/arm64-v8a/libtotum_tunnel.so; do
  echo "$inside" | grep -qx "$part" || fail "manca $part"
done
unzip -p "$apk" lib/arm64-v8a/libtotum_tunnel.so | LC_ALL=C grep -aq totum_tunnel_open \
  || fail "il componente del «Fuori casa» non è quello giusto"
"$tools/aapt2" dump badging "$apk" | grep -q "versionCode='$minutes'" \
  || fail "il numero di versione non è $minutes"
signer="$("$tools/apksigner" verify --print-certs "$apk")" || fail "la firma non torna"
echo "$signer" | grep -q "certificate SHA-256 digest: $(cat android/firma.sha256)\$" \
  || fail "non è firmato con la chiave di Totum"

cp -n "$apk" "$file"
shasum -a 256 "$file"
