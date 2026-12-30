#!/bin/sh
# Costruisce il componente per il «Fuori casa» (AD-106) dal repo del daemon e
# lo mette dove l'app Android lo trova. Il binario non sta in git: senza,
# le prove funzionano lo stesso, ma una versione da installare non si costruisce.
#
#   tool/build_tunnel.sh <cartella di totum-daemon>
set -eu

daemon="${1:?serve la cartella di totum-daemon}"
here="$(cd "$(dirname "$0")/.." && pwd)"
sdk="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
ndk="${ANDROID_NDK_HOME:-$sdk/ndk/28.2.13676358}"
bin="$(echo "$ndk"/toolchains/llvm/prebuilt/*/bin)"
target=aarch64-linux-android
out="${CARGO_TARGET_DIR:-$daemon/crates/totum-tunnel/target}"

export CARGO_TARGET_DIR="$out"
export CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER="$bin/${target}24-clang"
export CC_aarch64_linux_android="$bin/${target}24-clang"
export AR_aarch64_linux_android="$bin/llvm-ar"
cd "$daemon/crates/totum-tunnel"
cargo build --release --locked --lib --target "$target"

libs="$here/android/app/src/main/jniLibs/arm64-v8a"
mkdir -p "$libs"
cp "$out/$target/release/libtotum_tunnel.so" "$libs/libtotum_tunnel.so"
echo "fatto: $libs/libtotum_tunnel.so"
