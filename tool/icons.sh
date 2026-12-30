#!/usr/bin/env bash
#
# Le icone e le immagini d'avvio di Totum, generate dalle SVG in assets/brand/.
#
#     tool/icons.sh                rigenera tutto: le icone di iOS, Android, macOS,
#                                  web, Windows e Linux, le immagini d'avvio e i
#                                  file XML e JSON che ne dipendono (i Contents.json
#                                  di Xcode, i vettori e i colori di Android)
#     tool/icons.sh preview [dir]  l'anteprima per controllare a occhio, in dir
#                                  (predefinita: /Volumes/Esterno/dev-cache/icons-preview)
#
# Serve soltanto ciò che è già sul Mac: rsvg-convert (brew install librsvg) e
# magick (brew install imagemagick). Nessuna dipendenza nel pubspec.yaml.
#
# La fonte è una sola, assets/brand/totum-mascot.svg: la mascotte del mockup
# (totum-design, src/components/totum/brand.tsx), lo stesso disegno che l'app fa
# in lib/widgets/brand.dart. assets/brand/totum-icon.svg è l'icona — la mascotte
# lime sul fondo della banda scura del sito di Totum, a tutto campo — e le altre
# misure (le piastrelle arrotondate del desktop, le maschere di Android, le
# schermate d'avvio) sono composizioni che lo script scrive con la geometria
# letta da quel file, senza copiarla a mano. Le prove in
# test/platform/brand_icons_test.dart confrontano i colori con il tema
# (lib/theme/totum_theme.dart), la geometria con la SVG e i file con i cataloghi
# di Xcode.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ANDROID="$ROOT/android/app/src/main/res"
IOS="$ROOT/ios/Runner/Assets.xcassets"
IOS_ICON="$IOS/AppIcon.appiconset"
MACOS="$ROOT/macos/Runner/Assets.xcassets/AppIcon.appiconset"
WEB="$ROOT/web"
WINDOWS="$ROOT/windows/runner/resources"
LINUX="$ROOT/linux/runner/resources"
PREVIEW_DIR_DEFAULT=/Volumes/Esterno/dev-cache/icons-preview

MASCOT="$ROOT/assets/brand/totum-mascot.svg"
ICON="$ROOT/assets/brand/totum-icon.svg"

# I token del tema, da TotumColors in lib/theme/totum_theme.dart: cambiano
# insieme, la prova lo esige. Sono i colori del sito di Totum
# (homun.app/totum: family.css per il lime, global.css per i neutri).
PRIMARY='#C6F91F'        # primary (--lime): il corpo
PRIMARY_FG='#0B0F0E'     # primaryForeground (--lime-ink): gli occhi
BAND='#161616'           # totumBand (--term, la banda del sito): il fondo delle icone
BG_DARK='#0E1110'        # dark.background (--bg scuro): l'avvio scuro
BG_LIGHT='#F3F4F2'       # light.background (--bg): l'avvio chiaro

# Le misure. Il corpo della mascotte occupa 46 unità (da 9 a 55) del viewBox 64.
BODY_IN_ICON='0.638889'  # 46 su 72: il corpo dentro l'icona, iOS come Android
BODY_IN_COMPACT='0.76'   # le icone piccole del desktop e la favicon
SPLASH_BODY_DP=144       # il corpo nell'avvio di Android 12+ (dp, entro il cerchio di 192)
SPLASH_BOX_PT=200        # il lato dell'immagine d'avvio di iOS (pt): il corpo è 143,75

for tool in rsvg-convert magick; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        case "$tool" in
            rsvg-convert) echo "manca rsvg-convert: brew install librsvg" >&2 ;;
            magick) echo "manca magick: brew install imagemagick" >&2 ;;
        esac
        exit 1
    fi
done

TMP="$(mktemp -d "${TMPDIR:-/tmp}/totum-icons.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

# Il valore di un attributo dell'elemento con quell'id, nella mascotte.
attr() { # attr <id> <attributo>
    sed -nE "s/.*id=\"$1\".* $2=\"([^\"]+)\".*/\1/p" "$MASCOT"
}

BODY_PATH="$(attr body d)"
BODY_FILL="$(attr body fill)"
EYE_FILL="$(attr eye-left fill)"
EYE_X1="$(attr eye-left x)"
EYE_X2="$(attr eye-right x)"
EYE_Y="$(attr eye-left y)"
EYE_W="$(attr eye-left width)"
EYE_H="$(attr eye-left height)"
EYE_R="$(attr eye-left rx)"

# I colori della SVG sono i token del tema: se qualcuno cambia gli uni e non
# gli altri, lo script si ferma (la prova li confronta con il tema).
if [[ "$BODY_FILL" != "$PRIMARY" || "$EYE_FILL" != "$PRIMARY_FG" ]]; then
    echo "i colori di $MASCOT ($BODY_FILL, $EYE_FILL) non sono i token di tool/icons.sh ($PRIMARY, $PRIMARY_FG)" >&2
    exit 1
fi

# La mascotte, con la sua trasformazione. Le SVG composte non possono citarla
# con <use> da fuori cartella (librsvg carica un riferimento esterno solo dalla
# cartella dell'SVG, o da sotto), quindi la geometria letta dal file vi entra
# così: la sorgente resta quella.
mascot() { # mascot <trasformazione>
    echo "  <g transform=\"$1\">"
    echo "    <path fill=\"$BODY_FILL\" d=\"$BODY_PATH\"/>"
    echo "    <rect fill=\"$EYE_FILL\" x=\"$EYE_X1\" y=\"$EYE_Y\" width=\"$EYE_W\" height=\"$EYE_H\" rx=\"$EYE_R\"/>"
    echo "    <rect fill=\"$EYE_FILL\" x=\"$EYE_X2\" y=\"$EYE_Y\" width=\"$EYE_W\" height=\"$EYE_H\" rx=\"$EYE_R\"/>"
    echo "  </g>"
}

# L'occhio come path (Android non ha <rect>): una pastiglia verticale, due
# semicerchi uniti da due lati.
pill() { # pill <x>
    awk -v x="$1" -v y="$EYE_Y" -v w="$EYE_W" -v h="$EYE_H" -v r="$EYE_R" \
        'BEGIN { printf "M%g,%ga%g,%g 0 0 1 %g,0v%ga%g,%g 0 0 1 -%g,0z", x, y + r, r, r, w, h - 2 * r, r, r, w }'
}
EYE_PATH_1="$(pill "$EYE_X1")"
EYE_PATH_2="$(pill "$EYE_X2")"

# Scrive in $TMP/compose.svg una SVG che mette la mascotte in una piastrella.
#   compose <lato> <piastrella> <corpo> <forma> <ombra>
# lato: il canvas, in px; piastrella e corpo: frazioni (il lato della piastrella
# del canvas, il corpo della piastrella); forma: round o squircle; ombra: 0 o 1
# (la squircle del desktop con la sua ombra).
compose() { # compose <lato> <piastrella> <corpo> <forma> <ombra>
    local side="$1" tile="$2" body="$3" shape="$4" shadow="$5" bg="${6:-$BAND}"
    local tileSvg transform
    {
        awk -v side="$side" -v tile="$tile" -v body="$body" -v shape="$shape" '
            function squircle(cx, cy, a,    i, n, t, c, s, x, y, path) {
                n = 240; path = ""
                for (i = 0; i <= n; i++) {
                    t = 2 * atan2(0, -1) * i / n
                    c = cos(t); s = sin(t)
                    x = cx + a * (c < 0 ? -1 : 1) * exp(log((c < 0 ? -c : c) + 1e-9) * 0.4)
                    y = cy + a * (s < 0 ? -1 : 1) * exp(log((s < 0 ? -s : s) + 1e-9) * 0.4)
                    path = path (i ? "L" : "M") sprintf("%.2f %.2f", x, y)
                }
                return path "Z"
            }
            BEGIN {
                tilePx = side * tile; inset = (side - tilePx) / 2
                scale = tilePx * body / 46; box = 64 * scale
                tx = inset + (tilePx - box) / 2
                if (shape == "round")
                    tileSvg = sprintf("<rect x=\"%.2f\" y=\"%.2f\" width=\"%.2f\" height=\"%.2f\" rx=\"%.2f\"/>", inset, inset, tilePx, tilePx, tilePx * 0.225)
                else
                    tileSvg = sprintf("<path d=\"%s\"/>", squircle(inset + tilePx / 2, inset + tilePx / 2, tilePx / 2))
                print tileSvg
                print sprintf("translate(%.4f %.4f) scale(%.5f)", tx, tx, scale)
            }'
    } | {
        read -r tileSvg
        read -r transform
        {
            cat <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="$side" height="$side" viewBox="0 0 $side $side">
EOF
            if [[ "$shadow" == 1 ]]; then
                echo '  <defs><filter id="shadow" x="-10%" y="-10%" width="120%" height="130%"><feDropShadow dx="0" dy="10" stdDeviation="10" flood-color="#000000" flood-opacity="0.3"/></filter></defs>'
            fi
            echo "  <g$([[ "$shadow" == 1 ]] && echo ' filter="url(#shadow)"') fill=\"$bg\">$tileSvg</g>"
            mascot "$transform"
            echo '</svg>'
        } > "$TMP/compose.svg"
    }
    echo "$TMP/compose.svg"
}

# L'icona adattiva di Android, con la sua maschera: il livello è 108, l'area
# visibile 72 al centro (un cerchio da 72, o la squircle di Android).
adaptive() { # adaptive <circle|squircle> <out.svg>
    local mask="$1" out="$2" maskSvg
    if [[ "$mask" == circle ]]; then
        maskSvg='<circle cx="54" cy="54" r="36" fill="#ffffff"/>'
    else
        maskSvg='<path d="M54,18C27.36,18 18,27.36 18,54C18,80.64 27.36,90 54,90C80.64,90 90,80.64 90,54C90,27.36 80.64,18 54,18Z" fill="#ffffff"/>'
    fi
    {
        cat <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">
  <defs><mask id="m">$maskSvg</mask></defs>
  <g mask="url(#m)">
    <rect width="108" height="108" fill="$BAND"/>
EOF
        mascot 'translate(22 22)'
        echo '  </g>'
        echo '</svg>'
    } > "$out"
}

# L'icona a tema di Android 13+: il livello monocromatico (la silhouette con gli
# occhi come buchi) tinto dal sistema sul cerchio dello sfondo.
monochrome() { # monochrome <out.svg>
    cat > "$1" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="108" height="108">
  <defs><mask id="m"><circle cx="54" cy="54" r="36" fill="#ffffff"/></mask></defs>
  <g mask="url(#m)">
    <rect width="108" height="108" fill="#E9E7DF"/>
    <path transform="translate(22 22)" fill="#47473F" fill-rule="evenodd" d="$BODY_PATH $EYE_PATH_1 $EYE_PATH_2"/>
  </g>
</svg>
EOF
}

# Un'immagine incorporata in una SVG: questa versione di librsvg non carica
# <image> da una cartella diversa da quella dell'SVG, quindi il PNG viaggia
# dentro il file.
data_uri() { # data_uri <png>
    echo "data:image/png;base64,$(base64 < "$1" | tr -d '\n')"
}

# Una schermata d'avvio com'è sul telefono (393 × 852 pt): lo sfondo del tema e
# al centro l'immagine d'avvio di iOS, quella vera del catalogo (la @2x).
splash() { # splash <fondo> <out.svg>
    local bg="$1" out="$2" box="$SPLASH_BOX_PT"
    local launch="$IOS/LaunchImage.imageset/LaunchImage@2x.png"
    local at=$(( (393 - box) / 2 )) top=$(( (852 - box) / 2 ))
    cat > "$out" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="393" height="852" viewBox="0 0 393 852">
  <rect width="393" height="852" fill="$bg"/>
  <image href="$(data_uri "$launch")" x="$at" y="$top" width="$box" height="$box"/>
</svg>
EOF
}

# Renderizza una SVG quadrata. Con «opaque» il PNG non ha canale alfa: è ciò
# che l'App Store chiede per l'icona da 1024, e le icone a tutto campo non ne
# hanno bisogno.
render() { # render <svg> <px> <out.png> [opaque]
    local svg="$1" px="$2" out="$3"
    if [[ "${4:-}" == opaque ]]; then
        rsvg-convert -w "$px" -h "$px" -b "$BAND" "$svg" -o "$out"
    else
        rsvg-convert -w "$px" -h "$px" "$svg" -o "$out"
    fi
}

# La variante «tinted» di iOS 18: la stessa icona in scala di grigi, il sistema
# la tinge con il colore scelto dalla persona seguendo la luminanza.
gray() { # gray <in.png> <out.png>
    magick "$1" -colorspace Gray -define png:color-type=2 -strip "$2"
}

ios() {
    echo 'iOS'
    # L'icona a dimensione singola (Xcode 14+): una da 1024 per ciascuna delle
    # tre apparenze di iOS 18, e Xcode ne ricava ogni misura al momento della
    # compilazione. È anche l'unico formato in cui le varianti scura e tinted
    # esistono davvero: nel formato multi-dimensione del modello actool le
    # ignora in silenzio (lo si vede con `xcrun assetutil --info`).
    local file
    render "$ICON" 1024 "$IOS_ICON/AppIcon.png" opaque
    cp "$IOS_ICON/AppIcon.png" "$IOS_ICON/AppIcon-dark.png"
    gray "$IOS_ICON/AppIcon.png" "$IOS_ICON/AppIcon-tinted.png"
    ios_contents > "$IOS_ICON/Contents.json"
    # I file del modello, con le misure che ora ricava Xcode: se restassero,
    # actool li segnalerebbe come figli non assegnati.
    for file in "$IOS_ICON"/*.png; do
        file="$(basename "$file")"
        case "$file" in
            AppIcon.png | AppIcon-dark.png | AppIcon-tinted.png) ;;
            *) rm "$IOS_ICON/$file" ;;
        esac
    done

    # L'immagine d'avvio: la mascotte da sola, su sfondo trasparente.
    local launch="$IOS/LaunchImage.imageset"
    render "$MASCOT" "$SPLASH_BOX_PT" "$launch/LaunchImage.png"
    render "$MASCOT" "$((SPLASH_BOX_PT * 2))" "$launch/LaunchImage@2x.png"
    render "$MASCOT" "$((SPLASH_BOX_PT * 3))" "$launch/LaunchImage@3x.png"

    # Il colore dello sfondo d'avvio, chiaro e scuro: lo storyboard lo nomina.
    local colors="$IOS/TotumBackground.colorset"
    mkdir -p "$colors"
    sed -e "s/@LR@/${BG_LIGHT:1:2}/" -e "s/@LG@/${BG_LIGHT:3:2}/" -e "s/@LB@/${BG_LIGHT:5:2}/" \
        -e "s/@DR@/${BG_DARK:1:2}/" -e "s/@DG@/${BG_DARK:3:2}/" -e "s/@DB@/${BG_DARK:5:2}/" > "$colors/Contents.json" <<'EOF'
{
  "colors" : [
    {
      "color" : {
        "color-space" : "srgb",
        "components" : {
          "alpha" : "1.000",
          "blue" : "0x@LB@",
          "green" : "0x@LG@",
          "red" : "0x@LR@"
        }
      },
      "idiom" : "universal"
    },
    {
      "appearances" : [
        {
          "appearance" : "luminosity",
          "value" : "dark"
        }
      ],
      "color" : {
        "color-space" : "srgb",
        "components" : {
          "alpha" : "1.000",
          "blue" : "0x@DB@",
          "green" : "0x@DG@",
          "red" : "0x@DR@"
        }
      },
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF
}

# Il catalogo dell'icona di iOS, a dimensione singola: la 1024 e le sue due
# varianti di iOS 18 (scura, tinted). Le misure minori le ricava Xcode.
ios_contents() {
    local body='' appearance
    for appearance in any dark tinted; do
        body+="$(ios_entry "$appearance")"$'\n'
    done
    body="${body%$'\n'}"
    body="${body%,}"
    cat <<EOF
{
  "images" : [
$body
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF
}

ios_entry() { # ios_entry <apparenza>
    local appearance="$1" file='AppIcon.png' appearances=''
    case "$appearance" in
        dark)
            file='AppIcon-dark.png'
            appearances=$'\n      "appearances" : [\n        {\n          "appearance" : "luminosity",\n          "value" : "dark"\n        }\n      ],' ;;
        tinted)
            file='AppIcon-tinted.png'
            appearances=$'\n      "appearances" : [\n        {\n          "appearance" : "luminosity",\n          "value" : "tinted"\n        }\n      ],' ;;
    esac
    cat <<EOF
    {$appearances
      "filename" : "$file",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
EOF
}

android() {
    echo 'Android'
    local entry density px
    # Le icone di Android 7 e precedenti, senza maschera: la piastrella arrotondata
    # (l'angolo del favicon del mockup) con la mascotte nelle stesse proporzioni.
    for entry in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
        density="${entry%%:*}"; px="${entry##*:}"
        render "$(compose "$px" 1 "$BODY_IN_ICON" round 0)" "$px" "$ANDROID/mipmap-$density/ic_launcher.png"
    done

    # I vettori, dalla geometria della SVG. In tutti il livello è 108 dp e la
    # mascotte occupa il 64-unità al centro (translate 22): il corpo sta in 46
    # dei 72 dp visibili, come nell'icona di iOS.
    local argb="#FF${PRIMARY#\#}" argb_fg="#FF${PRIMARY_FG#\#}"
    cat > "$ANDROID/drawable/ic_launcher_foreground.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<!-- Il primo piano dell'icona adattiva: la mascotte al centro dell'area visibile
     (72 dp su 108), il corpo a 46 di quei 72 come nell'icona di iOS. Generato
     da tool/icons.sh da assets/brand/totum-mascot.svg: non modificare. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <group
        android:translateX="22"
        android:translateY="22">
        <path
            android:fillColor="$argb"
            android:pathData="$BODY_PATH" />
        <path
            android:fillColor="$argb_fg"
            android:pathData="$EYE_PATH_1" />
        <path
            android:fillColor="$argb_fg"
            android:pathData="$EYE_PATH_2" />
    </group>
</vector>
EOF
    cat > "$ANDROID/drawable/ic_launcher_monochrome.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<!-- L'icona a tema di Android 13+: una sola silhouette, con gli occhi come
     buchi (evenOdd); il sistema la tinge con il colore dello sfondo. Generato
     da tool/icons.sh da assets/brand/totum-mascot.svg: non modificare. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <group
        android:translateX="22"
        android:translateY="22">
        <path
            android:fillColor="#FFFFFFFF"
            android:fillType="evenOdd"
            android:pathData="$BODY_PATH $EYE_PATH_1 $EYE_PATH_2" />
    </group>
</vector>
EOF
    # L'icona della schermata d'avvio di Android 12+: 288 dp, con il corpo entro
    # il cerchio di 192 che il sistema mostra (tutto il resto viene mascherato).
    local k t
    k="$(awk -v body="$SPLASH_BODY_DP" 'BEGIN { printf "%.4f", body / 46 }')"
    t="$(awk -v k="$k" 'BEGIN { printf "%.4f", (288 - 64 * k) / 2 }')"
    cat > "$ANDROID/drawable/ic_splash.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<!-- L'icona della schermata d'avvio (Android 12+, values-v31/styles.xml; prima,
     drawable/launch_background.xml): la mascotte da sola, 288 dp con il corpo
     entro il cerchio di 192. Generato da tool/icons.sh da
     assets/brand/totum-mascot.svg: non modificare. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="288dp"
    android:height="288dp"
    android:viewportWidth="288"
    android:viewportHeight="288">
    <group
        android:translateX="$t"
        android:translateY="$t"
        android:scaleX="$k"
        android:scaleY="$k">
        <path
            android:fillColor="$argb"
            android:pathData="$BODY_PATH" />
        <path
            android:fillColor="$argb_fg"
            android:pathData="$EYE_PATH_1" />
        <path
            android:fillColor="$argb_fg"
            android:pathData="$EYE_PATH_2" />
    </group>
</vector>
EOF

    # I colori: lo sfondo d'avvio segue il tema del telefono, il fondo dell'icona
    # no (è la stessa nel chiaro e nello scuro).
    mkdir -p "$ANDROID/values-night"
    sed -e "s/@LIGHT@/$BG_LIGHT/" -e "s/@BAND@/$BAND/" > "$ANDROID/values/colors.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<!-- I colori del marchio fuori da Flutter. Gli stessi token di
     lib/theme/totum_theme.dart (TotumColors): la prova
     test/platform/brand_icons_test.dart li confronta. Generati da tool/icons.sh. -->
<resources>
    <!-- Il `background` del tema chiaro: la schermata d'avvio e la finestra. -->
    <color name="totum_splash_background">@LIGHT@</color>
    <!-- La banda scura del sito (`totumBand`): il fondo dell'icona adattiva,
         uguale col tema chiaro e con quello scuro. -->
    <color name="ic_launcher_background">@BAND@</color>
</resources>
EOF
    sed -e "s/@DARK@/$BG_DARK/" > "$ANDROID/values-night/colors.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Il `background` del tema scuro: la schermata d'avvio e la finestra. -->
    <color name="totum_splash_background">@DARK@</color>
</resources>
EOF
}

macos() {
    echo 'macOS'
    # La griglia di Apple: la piastrella squircle occupa l'80% del canvas, con
    # l'ombra; a 16 e 32 pixel l'icona si avvicina al bordo e l'ombra sparisce,
    # altrimenti la mascotte non si legge.
    local size
    for size in 64 128 256 512 1024; do
        render "$(compose 1024 0.805 "$BODY_IN_ICON" squircle 1)" "$size" "$MACOS/app_icon_$size.png"
    done
    for size in 16 32; do
        render "$(compose 1024 0.92 "$BODY_IN_COMPACT" squircle 0)" "$size" "$MACOS/app_icon_$size.png"
    done
}

web() {
    echo 'web'
    local icons="$WEB/icons"
    # A tutto campo, come l'icona di iOS: vale sia per l'icona normale sia per
    # quella mascherabile (la mascotte sta nel cerchio di sicurezza dell'80%).
    render "$ICON" 192 "$icons/Icon-192.png" opaque
    render "$ICON" 512 "$icons/Icon-512.png" opaque
    cp "$icons/Icon-192.png" "$icons/Icon-maskable-192.png"
    cp "$icons/Icon-512.png" "$icons/Icon-maskable-512.png"
    render "$ICON" 180 "$icons/Icon-180.png" opaque
    render "$(compose 32 0.96 "$BODY_IN_COMPACT" round 0)" 32 "$WEB/favicon.png"
}

windows() {
    echo 'Windows'
    local size
    # Senza ombra: Windows 11 la disegna da sé attorno alle icone, e nei
    # fotogrammi BMP dell'.ico l'alfa dell'ombra risulta dura. A 16, 24, 32 e
    # 48 pixel l'icona riempie il canvas; da 64 in su lascia il margine.
    for size in 16 24 32 48; do
        render "$(compose 256 0.96 "$BODY_IN_COMPACT" squircle 0)" "$size" "$TMP/win-$size.png"
    done
    for size in 64 256; do
        render "$(compose 1024 0.88 "$BODY_IN_ICON" squircle 0)" "$size" "$TMP/win-$size.png"
    done
    magick "$TMP/win-16.png" "$TMP/win-24.png" "$TMP/win-32.png" "$TMP/win-48.png" \
        "$TMP/win-64.png" "$TMP/win-256.png" "$WINDOWS/app_icon.ico"
}

linux() {
    echo 'Linux'
    # L'icona della finestra (linux/runner/my_application.cc): la leggono la barra
    # del titolo e il dock, a 32–64 pixel, dove il margine e l'ombra sprecano spazio.
    mkdir -p "$LINUX"
    render "$(compose 256 0.92 "$BODY_IN_COMPACT" squircle 0)" 256 "$LINUX/app_icon.png"
}


preview() { # preview [dir]
    local dir="${1:-$PREVIEW_DIR_DEFAULT}"
    mkdir -p "$dir"
    local svg
    echo "anteprima in $dir"
    cp "$IOS_ICON/AppIcon.png" "$dir/ios-1024.png"
    cp "$IOS_ICON/AppIcon-dark.png" "$dir/ios-1024-dark.png"
    cp "$IOS_ICON/AppIcon-tinted.png" "$dir/ios-1024-tinted.png"
    svg="$(compose 1024 1 "$BODY_IN_ICON" squircle 0)"; render "$svg" 512 "$dir/ios-squircle.png"
    adaptive circle "$TMP/circle.svg"; render "$TMP/circle.svg" 512 "$dir/android-circle.png"
    adaptive squircle "$TMP/squircle.svg"; render "$TMP/squircle.svg" 512 "$dir/android-squircle.png"
    monochrome "$TMP/mono.svg"; render "$TMP/mono.svg" 512 "$dir/android-monochrome.png"
    splash "$BG_LIGHT" "$TMP/splash-light.svg"; rsvg-convert "$TMP/splash-light.svg" -o "$dir/splash-light.png"
    splash "$BG_DARK" "$TMP/splash-dark.svg"; rsvg-convert "$TMP/splash-dark.svg" -o "$dir/splash-dark.png"
    cp "$MACOS/app_icon_512.png" "$dir/macos-512.png"
    cp "$WEB/icons/Icon-512.png" "$dir/web-512.png"
    cp "$WEB/favicon.png" "$dir/favicon-32.png"
    cp "$LINUX/app_icon.png" "$dir/linux-256.png"
    cp "$ANDROID/mipmap-xxxhdpi/ic_launcher.png" "$dir/android-legacy-192.png"
    # Il fotogramma da 256 dell'.ico: l'ultimo (il primo è quello da 16).
    magick "$WINDOWS/app_icon.ico[-1]" -strip "$dir/windows-256.png"
    # Le misure piccole di iOS le ricava Xcode dalla 1024: qui dalla stessa SVG,
    # per giudicare a occhio se la mascotte si legge.
    local size
    for size in 180 120 87 60 40 29 20; do
        render "$ICON" "$size" "$dir/ios-$size.png" opaque
    done
    for size in 40 29 20; do
        magick "$dir/ios-$size.png" -filter point -resize 400% -strip "$dir/ios-$size-x4.png"
    done
    magick "$dir/favicon-32.png" -filter point -resize 400% -strip "$dir/favicon-32-x4.png"
    sheet "$dir" > "$TMP/sheet.svg"
    rsvg-convert "$TMP/sheet.svg" -o "$dir/icons-preview.png"
}

# Un'<image> con il PNG incorporato.
img() { # img <png> <x> <y> <larghezza> <altezza>
    echo "    <image href=\"$(data_uri "$1")\" x=\"$2\" y=\"$3\" width=\"$4\" height=\"$5\"/>"
}

# Il foglio dell'anteprima: le icone grandi, le misure piccole al vero pixel e
# ingrandite, le due schermate d'avvio e le altre piattaforme.
sheet() { # sheet <cartella>
    local d="$1"
    local -a small=(180 120 87 60 40 29 20)
    local size x=48 right=840 pos strip='' labels='' zoomed='' row1='' row3
    for size in "${small[@]}"; do
        pos=$((690 - size))
        strip+="$(img "$d/ios-$size.png" "$x" "$pos" "$size" "$size")"$'\n'
        labels+="      <text x=\"$((x + size / 2))\" y=\"714\">$size</text>"$'\n'
        x=$((x + size + 24))
    done
    for size in 40 29 20; do
        zoomed+="$(img "$d/ios-$size-x4.png" "$right" "$((690 - size * 4))" "$((size * 4))" "$((size * 4))")"$'\n'
        right=$((right + size * 4 + 24))
    done
    row1+="$(img "$d/ios-1024.png" 48 96 256 256)"$'\n'
    row1+="$(img "$d/ios-squircle.png" 344 96 256 256)"$'\n'
    row1+="$(img "$d/android-circle.png" 640 96 256 256)"$'\n'
    row1+="$(img "$d/android-squircle.png" 936 96 256 256)"$'\n'
    row1+="$(img "$d/android-monochrome.png" 1232 96 256 256)"$'\n'
    # Le schermate d'avvio sono 393 × 852: nel foglio a 0,6.
    row3+="$(img "$d/splash-light.png" 48 770 236 511)"$'\n'
    row3+="$(img "$d/splash-dark.png" 300 770 236 511)"$'\n'
    row3+="$(img "$d/macos-512.png" 600 770 256 256)"$'\n'
    row3+="$(img "$d/windows-256.png" 880 770 256 256)"$'\n'
    row3+="$(img "$d/web-512.png" 1160 770 256 256)"$'\n'
    row3+="$(img "$d/linux-256.png" 600 1098 128 128)"$'\n'
    row3+="$(img "$d/android-legacy-192.png" 760 1098 128 128)"$'\n'
    row3+="$(img "$d/favicon-32-x4.png" 920 1098 128 128)"$'\n'
    cat <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="1360" viewBox="0 0 1600 1360" font-family="Helvetica, Arial, sans-serif">
  <rect width="1600" height="1360" fill="#F0F0F0"/>
  <g fill="#161616">
    <text x="48" y="56" font-size="26" font-weight="bold">Totum — le icone e l'avvio, da tool/icons.sh</text>
$row1    <g font-size="17" text-anchor="middle">
      <text x="176" y="382">iOS · 1024, a tutto campo</text>
      <text x="472" y="382">iOS · con la maschera</text>
      <text x="768" y="382">Android · maschera tonda</text>
      <text x="1064" y="382">Android · maschera squircle</text>
      <text x="1360" y="382">Android 13+ · icona a tema</text>
    </g>
    <g font-size="14" text-anchor="middle" fill="#5C5C5C">
      <text x="176" y="404">(scura e tinted: ios-1024-dark.png, ios-1024-tinted.png)</text>
      <text x="768" y="404">108 dp, visibili 72: il corpo a 46</text>
      <text x="1360" y="404">silhouette con gli occhi come buchi, tinta dal sistema</text>
    </g>

    <text x="48" y="470" font-size="17">Le misure di iOS al vero pixel (60, 40, 29, 20 pt):</text>
    <text x="840" y="470" font-size="17">ingrandite ×4:</text>
$strip    <g font-size="14" text-anchor="middle" fill="#5C5C5C">
$labels    </g>
$zoomed    <g font-size="14" text-anchor="middle" fill="#64635E">
      <text x="920" y="714">40 px ×4</text>
      <text x="1096" y="714">29 px ×4</text>
      <text x="1216" y="714">20 px ×4</text>
    </g>

$row3    <g font-size="17" text-anchor="middle">
      <text x="166" y="1320">Avvio · chiaro (iOS e Android)</text>
      <text x="418" y="1320">Avvio · scuro</text>
      <text x="728" y="1050">macOS · 512</text>
      <text x="1008" y="1050">Windows · 256</text>
      <text x="1288" y="1050">web · 512</text>
      <text x="664" y="1250">Linux · 256</text>
      <text x="824" y="1250">Android 7 e prima · 192</text>
      <text x="984" y="1250">favicon · 32, ×4</text>
    </g>
  </g>
</svg>
EOF
}

case "${1:-}" in
    '') ios; android; macos; web; windows; linux ;;
    preview) shift; preview "${1:-}" ;;
    *) echo "uso: tool/icons.sh [preview [dir]]" >&2; exit 2 ;;
esac
