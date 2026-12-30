#!/bin/sh
# Costruisce il file per Google Play (AAB) e controlla ciò che c'è dentro: esce
# soltanto se è completo. Per installare a mano serve `tool/build_apk.sh`.
#
#   tool/build_aab.sh <cartella dove metterlo>
set -eu

out="$(cd "${1:?serve la cartella dove mettere il file}" && pwd)"
cd "$(dirname "$0")/.."
fail() { echo "NON VALIDO: $1" >&2; exit 1; }

[ -s android/firma.sha256 ] || fail "manca la firma definitiva: tool/crea_firma.sh"
[ -z "$(git status --porcelain)" ] || fail "ci sono modifiche non salvate in un commit"
commit="$(git rev-parse --short=7 HEAD)"
now="$(date +%s)"
minutes=$((now / 60))
file="$out/totum-play-$(LC_ALL=it_IT.UTF-8 date -r "$now" +%d%b-%H%M)-$commit.aab"
[ ! -e "$file" ] || fail "$file esiste già"

flutter build appbundle --release --target-platform android-arm64 \
  --build-number="$minutes" \
  --dart-define=TOTUM_BUILT_AT="$minutes" --dart-define=TOTUM_COMMIT="$commit"
aab=build/app/outputs/bundle/release/app-release.aab

inside="$(unzip -l "$aab" | awk '{print $4}')"
for part in base/dex/classes.dex base/manifest/AndroidManifest.xml \
  base/lib/arm64-v8a/libapp.so base/lib/arm64-v8a/libflutter.so \
  base/lib/arm64-v8a/libdartjni.so base/lib/arm64-v8a/libtotum_tunnel.so; do
  echo "$inside" | grep -qx "$part" || fail "manca $part"
done
# Per gli altri processori mancano pezzi: Google Play non deve offrirla lì.
! echo "$inside" | grep '^base/lib/' | grep -qv '^base/lib/arm64-v8a/' \
  || fail "ci sono componenti per altri processori"
unzip -p "$aab" base/lib/arm64-v8a/libtotum_tunnel.so | LC_ALL=C grep -aq totum_tunnel_open \
  || fail "il componente del «Fuori casa» non è quello giusto"
unzip -p "$aab" base/manifest/AndroidManifest.xml | LC_ALL=C grep -aq "$minutes" \
  || fail "il numero di versione non è $minutes"
signer="$(keytool -J-Duser.language=en -printcert -jarfile "$aab" \
  | sed -n 's/^.*SHA256: //p' | head -1 | tr -d ': ' | tr 'A-F' 'a-f')"
[ "$signer" = "$(cat android/firma.sha256)" ] || fail "non è firmato con la chiave di Totum"

cp -n "$aab" "$file"
shasum -a 256 "$file"
