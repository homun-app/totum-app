#!/bin/sh
# Costruisce il file per TestFlight e App Store (IPA) e controlla ciò che c'è
# dentro: esce soltanto se è completo. Non lo carica. Firma con l'account Apple
# aperto in Xcode, e la prima volta Xcode registra lì il nome interno dell'app:
# si lancia soltanto col sì del proprietario.
#
#   tool/build_ipa.sh <cartella dove metterlo>
#   FLUTTER  il programma di Flutter (con Xcode 27 la 3.38.9 va corretta)
set -eu

out="$(cd "${1:?serve la cartella dove mettere il file}" && pwd)"
cd "$(dirname "$0")/.."
fail() { echo "NON VALIDO: $1" >&2; exit 1; }

[ -z "$(git status --porcelain)" ] || fail "ci sono modifiche non salvate in un commit"
[ -d ios/Tunnel/TotumTunnel.xcframework ] || fail "manca il «Fuori casa»: tool/build_tunnel_ios.sh"
commit="$(git rev-parse --short=7 HEAD)"
now="$(date +%s)"
minutes=$((now / 60))
file="$out/totum-iphone-$(LC_ALL=it_IT.UTF-8 date -r "$now" +%d%b-%H%M)-$commit.ipa"
[ ! -e "$file" ] || fail "$file esiste già"

"${FLUTTER:-flutter}" build ipa --release --build-number="$minutes" \
  --export-options-plist=ios/ExportOptions.plist \
  --dart-define=TOTUM_BUILT_AT="$minutes" --dart-define=TOTUM_COMMIT="$commit"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
set -- build/ios/ipa/*.ipa
[ $# -eq 1 ] && [ -f "$1" ] || fail "non c'è un solo file IPA"
ipa="$1"
unzip -q "$ipa" -d "$work"
app="$work/Payload/Runner.app"
read_info() { plutil -extract "$1" raw -o - "$app/Info.plist"; }

[ "$(read_info CFBundleIdentifier)" = app.homun.totum ] || fail "il nome interno non è app.homun.totum"
[ "$(read_info CFBundleVersion)" = "$minutes" ] || fail "il numero di versione non è $minutes"
[ -f "$app/PrivacyInfo.xcprivacy" ] || fail "manca la dichiarazione sulla privacy"
nm -gU "$app/Frameworks/TotumTunnel.framework/TotumTunnel" | grep -q _totum_tunnel_open \
  || fail "il componente del «Fuori casa» non è quello giusto"
codesign --verify --deep --strict "$app" || fail "la firma non è valida"
codesign -dvv "$app" 2>&1 | grep -q '^Authority=Apple Distribution' \
  || fail "non è firmata per la distribuzione"
codesign -d --entitlements - --xml "$app" 2>/dev/null | plutil -extract aps-environment raw -o - - 2>/dev/null \
  | grep -qx production || fail "non può ricevere gli avvisi ad app chiusa"

cp -n "$ipa" "$file"
shasum -a 256 "$file"
