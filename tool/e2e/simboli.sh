#!/bin/zsh
# I simboli scelti sul telefono contro un motore già compilato, in una casa
# finta.
#   TOTUM_BIN    cartella con totum e totum-daemon
#   TOTUM_LOOKS  «no» se quel motore non li conosce ancora
set -u
client=${0:A:h:h:h}; bin=${TOTUM_BIN:?cartella dei programmi}; realhome=$HOME
mkdir -p -m 700 $HOME/.totum-e2e
home=$(mktemp -d $HOME/.totum-e2e/s.XXXX); root="$home/Library/Application Support/Totum"
daemon=
trap '[ -n "$daemon" ] && { kill $daemon 2>/dev/null; wait $daemon 2>/dev/null; }; rm -rf $home' EXIT
export HOME=$home
start() {
  $bin/totum-daemon >> $home/daemon.out 2>&1 & daemon=$!
  for i in {1..50}; do [ -S "$root/admin.sock" ] && return 0; sleep 0.2; done
  echo "motore non pronto"; cat $home/daemon.out; exit 1
}
start; $bin/totum daemon stop >/dev/null; wait $daemon; daemon=
$bin/totum channel enable --confirm --port $(( 47000 + RANDOM % 2000 )) >/dev/null || exit 1
start; cd $client
HOME=$realhome TOTUM_E2E_ADMIN_SOCK="$root/admin.sock" TOTUM_LOOKS_FILE="$root/agent-looks.json" \
  flutter test --no-pub -r expanded tool/e2e/simboli_e2e_test.dart
rc=$?
[ $rc = 0 ] || HOME=$home $bin/totum log --limit 40
exit $rc
