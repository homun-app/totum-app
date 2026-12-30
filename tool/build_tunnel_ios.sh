#!/bin/sh
# Costruisce per iPhone e per il simulatore il componente del «Fuori casa»
# (AD-106) dal repo del daemon, e lo mette dove il Podfile lo trova. Il binario
# non sta in git: senza, l'app funziona soltanto in casa.
#
#   tool/build_tunnel_ios.sh <cartella di totum-daemon>
set -eu

daemon="${1:?serve la cartella di totum-daemon}"
here="$(cd "$(dirname "$0")/.." && pwd)"
out="${CARGO_TARGET_DIR:-$daemon/crates/totum-tunnel/target}"
name=TotumTunnel
minimum=15.0

export CARGO_TARGET_DIR="$out"
export IPHONEOS_DEPLOYMENT_TARGET="$minimum"
# Lo `strip` di Xcode 27.3 lascia un file che il suo stesso linker rifiuta: i
# simboli locali li toglie il linker mentre scrive.
export CARGO_PROFILE_RELEASE_STRIP=none

work="$out/ios-framework"
rm -rf "$work"

# Il framework per una piattaforma: $1 è il nome che le dà Apple, gli altri sono
# i processori, con il nome che dà loro Rust.
framework() {
  platform="$1"
  shift
  at="$work/$platform/$name.framework"
  mkdir -p "$at"
  for target; do
    (cd "$daemon/crates/totum-tunnel" &&
      cargo rustc --release --locked --lib --crate-type cdylib \
        --target "$target" -- \
        -C "link-arg=-Wl,-install_name,@rpath/$name.framework/$name,-S,-x")
    cp "$out/$target/release/libtotum_tunnel.dylib" "$work/$platform/$target"
  done
  (cd "$work/$platform" && lipo -create "$@" -output "$at/$name")
  cp "$here/ios/Runner/PrivacyInfo.xcprivacy" "$at/PrivacyInfo.xcprivacy"
  cat > "$at/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key><string>$name</string>
	<key>CFBundleIdentifier</key><string>app.homun.totum.tunnel</string>
	<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
	<key>CFBundleName</key><string>$name</string>
	<key>CFBundlePackageType</key><string>FMWK</string>
	<key>CFBundleShortVersionString</key><string>0.1.0</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>CFBundleSupportedPlatforms</key><array><string>$platform</string></array>
	<key>MinimumOSVersion</key><string>$minimum</string>
</dict>
</plist>
PLIST
}

framework iPhoneOS aarch64-apple-ios
# Xcode costruisce per il simulatore anche la parte dei Mac Intel.
framework iPhoneSimulator aarch64-apple-ios-sim x86_64-apple-ios

to="$here/ios/Tunnel/$name.xcframework"
rm -rf "$to"
xcodebuild -create-xcframework \
  -framework "$work/iPhoneOS/$name.framework" \
  -framework "$work/iPhoneSimulator/$name.framework" \
  -output "$to"

for binary in "$to"/*/"$name.framework/$name"; do
  # Senza queste funzioni l'app direbbe che il telefono non sa andare fuori casa.
  nm -gU "$binary" | grep -q _totum_tunnel_open || {
    echo "mancano le funzioni del componente: $binary" >&2
    exit 1
  }
done
echo "fatto: $to"
