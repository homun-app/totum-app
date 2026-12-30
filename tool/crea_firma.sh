#!/bin/sh
# Crea la chiave che firma Totum, per il telefono e per l'orologio, e ne
# verifica la copia di sicurezza. Chi perde questa chiave non può più aggiornare
# le app già installate: finché la copia non è verificata, non si firma nulla.
# Interrotto a metà, si rilancia e riprende da dov'era.
#
#   tool/crea_firma.sh
set -eu

dir="$HOME/.totum-firma"
store="$dir/totum.p12"
new="$dir/nuova.p12"
# L'impronta è pubblica e sta nel progetto: compare soltanto a copia verificata.
print="$(cd "$(dirname "$0")/.." && pwd)/android/firma.sha256"
fail() { echo "$1" >&2; exit 1; }

# L'impronta del file $1, aperto con la password $2.
fingerprint() {
  TOTUM_FIRMA="$2" keytool -exportcert -keystore "$1" -storetype PKCS12 \
    -alias totum -storepass:env TOTUM_FIRMA 2>/dev/null \
    | openssl dgst -sha256 -r | cut -d' ' -f1
}
opens() {
  TOTUM_FIRMA="$2" keytool -list -keystore "$1" -storetype PKCS12 \
    -alias totum -storepass:env TOTUM_FIRMA >/dev/null 2>&1
}
# Una sola chiave, del tipo e della durata giusti.
sound() {
  about="$(TOTUM_FIRMA="$2" keytool -J-Duser.language=en -list -v -keystore "$1" \
    -storetype PKCS12 -storepass:env TOTUM_FIRMA 2>/dev/null)" || return 1
  echo "$about" | grep -q "contains 1 entry" \
    && echo "$about" | grep -q "Entry type: PrivateKeyEntry" \
    && echo "$about" | grep -q "4096-bit RSA key" \
    && echo "$about" | grep -q "until: .* 2059$"
}
# Sull'altro Mac o sull'iPhone non passa, e chi tiene la cronologia degli
# appunti sa che è una password.
copy_secret() {
  # shellcheck disable=SC2016
  osascript -l JavaScript -e '
    ObjC.import("AppKit");
    const text = $.NSString.alloc.initWithDataEncoding(
      $.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile, $.NSUTF8StringEncoding);
    const board = $.NSPasteboard.generalPasteboard;
    board.prepareForNewContentsWithOptions(1);
    board.setStringForType(text, $.NSPasteboardTypeString);
    for (const mark of ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType"])
      board.setStringForType($(""), mark);' >/dev/null
}
# Dallo standard input, così la password non compare fra i processi. Con nessun
# programma fidato (-T ""), il Mac chiede conferma a ogni lettura.
keep() {
  printf 'add-generic-password -s totum-firma -a totum -T "" -w %s\n' "$1" | security -i
}
stored() { security find-generic-password -s totum-firma -a totum -w; }
listed() { security find-generic-password -s totum-firma -a totum >/dev/null 2>&1; }
visible() { stty echo 2>/dev/null || :; }

umask 077
mkdir -p "$dir"
chmod 700 "$dir"
echo "Se il Mac chiede se «security» può leggere la password, scrivi quella del Mac"
echo "quando la vuole e premi «Consenti». Mai «Consenti sempre»."
echo

if [ -e "$store" ]; then
  [ ! -e "$print" ] || fail "La chiave esiste già e la sua copia è verificata: $store"
  echo "La chiave c'è già: manca la verifica della copia."
  password="$(stored)" || fail "Il Portachiavi non ha dato la password."
  opens "$store" "$password" || fail "La password del Portachiavi non apre $store"
elif [ -e "$new" ] && listed; then
  # Interrotto fra il Portachiavi e il nome definitivo.
  password="$(stored)" || fail "Il Portachiavi non ha dato la password."
  opens "$new" "$password" || fail "La password del Portachiavi non apre $new: fermati e chiedi."
  ln "$new" "$store" && rm "$new"
else
  ! listed || fail "Nel Portachiavi c'è già una password «totum-firma» senza la sua chiave: fermati e chiedi."
  rm -f "$new"
  added=
  undo() {
    rm -f "$new"
    [ -z "$added" ] || security delete-generic-password -s totum-firma -a totum >/dev/null 2>&1 || :
  }
  trap undo EXIT
  trap 'exit 1' INT TERM HUP
  password="$(openssl rand -hex 24)"
  TOTUM_FIRMA="$password" keytool -genkeypair -keystore "$new" -storetype PKCS12 \
    -alias totum -keyalg RSA -keysize 4096 -validity 12000 -dname "CN=Totum" \
    -storepass:env TOTUM_FIRMA -keypass:env TOTUM_FIRMA 2>/dev/null
  chmod 600 "$new"
  added=yes
  keep "$password"
  again="$(stored)" || fail "Il Portachiavi non ha dato la password: nessuna chiave creata."
  [ "$again" = "$password" ] || fail "Il Portachiavi non ha tenuto la password: nessuna chiave creata."
  sound "$new" "$again" || fail "La password non apre la chiave: nessuna chiave creata."
  # `ln` non sovrascrive mai.
  ln "$new" "$store"
  added=
  rm "$new"
  trap - EXIT INT TERM HUP
fi

sound "$store" "$password" || fail "La chiave non è come dovrebbe (una sola, RSA 4096, fino al 2059): fermati e chiedi."
expected="$(fingerprint "$store" "$password")"
[ "${#expected}" -eq 64 ] || fail "L'impronta della chiave non si legge."
echo "La chiave si apre, è una sola, RSA 4096, e vale fino al 2059."

trap 'visible; pbcopy </dev/null' EXIT
trap 'exit 1' INT TERM HUP
echo
echo "1. In 1Password crea un elemento «Firma di Totum» e allega questo file:"
echo "     $store"
echo "   (nel Finder: Vai → Vai alla cartella, e incolla il percorso)"
printf "   Fatto? Premi Invio e copio la password negli appunti. "
read -r _
printf %s "$password" | copy_secret
echo "2. Incollala nello stesso elemento, nel campo della password, e salva."
printf "   Fatto? Premi Invio e svuoto gli appunti. "
read -r _
pbcopy </dev/null
echo "3. Ora si prova la copia. Da 1Password scarica il file sulla Scrivania."
printf "   Trascinalo qui e premi Invio: "
# Senza -r: il Terminale mette una barra davanti agli spazi.
# shellcheck disable=SC2162
read copy
[ -f "$copy" ] || fail "Non trovo il file «$copy». Rilancia lo script: riprende da qui."
[ ! "$copy" -ef "$store" ] || fail "Questo è l'originale, non la copia scaricata. Rilancia lo script."
printf "   Copia la password da 1Password, incollala qui (non si vede) e premi Invio: "
stty -echo 2>/dev/null || :
read -r typed
visible
echo
opens "$copy" "$typed" || fail "La copia non si apre con quella password. Rilancia lo script."
[ "$(fingerprint "$copy" "$typed")" = "$expected" ] || fail "La copia è di un'altra chiave. Rilancia lo script."

echo "$expected" > "$print"
chmod 644 "$print"
echo
echo "Fatto: la copia è buona. Cancella il file scaricato sulla Scrivania."
echo "Impronta della chiave (non è segreta): $expected"
