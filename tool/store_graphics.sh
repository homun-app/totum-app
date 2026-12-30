#!/usr/bin/env bash
# Icona, copertina e schermate della scheda di Google Play.
#
#   tool/store_graphics.sh <cartella dove metterle>
set -euo pipefail

mkdir -p "${1:?serve la cartella dove metterle}"
out="$(cd "$1" && pwd)"
cd "$(dirname "$0")/.."
work="$(mktemp -d)"

rsvg-convert -w 512 -h 512 assets/brand/totum-icon.svg -o "$out/icona-512.png"

# I caratteri dell'app, senza installarli sul computer.
cat > "$work/fonts.conf" <<XML
<fontconfig><dir>$PWD/assets/google_fonts</dir><cachedir>$work/cache</cachedir></fontconfig>
XML
mascot="$(sed -n '/<g id="mascot">/,/<\/g>/p' assets/brand/totum-mascot.svg)"
cover() { # lingua, prima riga, seconda riga
  cat > "$work/$1.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="500" viewBox="0 0 1024 500">
  <rect width="1024" height="500" fill="#161616"/>
  <g transform="translate(84 118) scale(4.125)">$mascot</g>
  <g font-family="Geist" fill="#F3F4F2">
    <text x="400" y="222" font-weight="700" font-size="92" letter-spacing="-3">totum</text>
    <text x="404" y="290" font-size="35" font-weight="500">$2</text>
    <text x="404" y="338" font-size="35" font-weight="500">$3</text>
  </g>
</svg>
SVG
  PANGOCAIRO_BACKEND=fc FONTCONFIG_FILE="$work/fonts.conf" rsvg-convert "$work/$1.svg" -o "$work/$1.png"
  # Google Play vuole la copertina senza trasparenza.
  magick "$work/$1.png" -background '#161616' -alpha remove -alpha off "PNG24:$out/copertina-$1.png"
}
cover it "I tuoi agenti AI al lavoro," "da seguire dal telefono"
cover en "Your AI agents at work," "followed from your phone"

STORE_OUT="$work" flutter test --no-pub tool/store_screens.dart

# Una schermata per Google Play, 1080 × 1920: in alto una frase su due righe,
# sotto l'app. Le frasi restano sotto il 20% dell'immagine, come chiede Google.
screen() { # nome, fondo, inchiostro, riga, riga, una vista o due
  local views="" y=372
  if [ $# -eq 6 ]; then
    views="$(view "$6" 165 $y 750 1491)"
  else
    views="$(view "$6" 207 $y 666 736)$(view "$7" 207 $((y + 756)) 666 736)"
  fi
  cat > "$work/$1.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1080" height="1920" viewBox="0 0 1080 1920">
  <rect width="1080" height="1920" fill="$2"/>
  <g font-family="Geist" font-weight="700" font-size="80" letter-spacing="-2.5" fill="$3" text-anchor="middle">
    <text x="540" y="158">$4</text>
    <text x="540" y="256">$5</text>
  </g>
  $views
</svg>
SVG
  PANGOCAIRO_BACKEND=fc FONTCONFIG_FILE="$work/fonts.conf" rsvg-convert "$work/$1.svg" -o "$work/$1.png"
  magick "$work/$1.png" -alpha off "PNG24:$out/$1.png"
}
view() { # file, x, y, larghezza, altezza
  cat <<SVG
<clipPath id="c$3"><rect x="$2" y="$3" width="$4" height="$5" rx="48"/></clipPath>
<image clip-path="url(#c$3)" x="$2" y="$3" width="$4" height="$5" preserveAspectRatio="xMidYMid slice" xlink:href="$1.png"/>
<rect x="$2" y="$3" width="$4" height="$5" rx="48" fill="none" stroke="#000" stroke-opacity=".25" stroke-width="3"/>
SVG
}
lime='#C6F91F' ink='#0B0F0E' band='#161616' light='#F3F4F2' grey='#DDE3DC'

screen it-1 $band $light "I tuoi agenti AI," "a colpo d’occhio" it-elenco
screen it-2 $lime $ink "Pieghevole chiuso?" "È un display" it-chiuso-4 it-chiuso-1
screen it-3 $grey $ink "Un permesso?" "Decidi dal telefono" it-permesso
screen it-4 $lime $ink "Piegato a metà: leggi" "sopra, rispondi sotto" it-piegato
screen it-5 $band $light "Una domanda?" "Basta un tocco" it-domanda
screen it-6 $lime $ink "Affida un lavoro," "scrivendo o a voce" it-affida
screen it-7 $grey $ink "Pieghevole in carica?" "Resta acceso" it-chiuso-3 it-chiuso-2
screen it-8 $lime $ink "Leggi com’è finita," "e continua da lì" it-risultato

screen en-1 $band $light "Your AI agents," "at a glance" en-elenco
screen en-2 $lime $ink "Foldable closed?" "It’s a display" en-chiuso-4 en-chiuso-1
screen en-3 $grey $ink "Permission needed?" "Decide on your phone" en-permesso
screen en-4 $lime $ink "Half folded: read" "above, answer below" en-piegato
screen en-5 $band $light "A question?" "Answer with a tap" en-domanda
screen en-6 $lime $ink "Hand over a job," "typing or talking" en-affida
screen en-7 $grey $ink "Foldable charging?" "It stays on" en-chiuso-3 en-chiuso-2
screen en-8 $lime $ink "See how it went," "then carry on" en-risultato
magick identify "$out"/*.png
