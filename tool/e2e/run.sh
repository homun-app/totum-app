#!/bin/zsh
# Prova end-to-end: client Dart vero contro un daemon vero, isolato.
# Non tocca il daemon installato né la sua radice: HOME temporanea, porta del
# canale libera, socket amministrativo nella radice temporanea.
#
#   TOTUM_DAEMON_SRC  checkout del daemon da compilare (sola lettura)
#   CARGO_TARGET_DIR  dove compilare (consigliato un disco esterno)
set -u
here=${0:A:h}; client=${here:h:h}
src=${TOTUM_DAEMON_SRC:-$HOME/Projects/Homun/totum-daemon-e2e}
work=${TOTUM_E2E_WORK:-/Volumes/Esterno/dev-cache/e2e}
mkdir -p $work
( cd $src && cargo build -q -p totum-daemon -p totum-cli ) || { echo "build del daemon fallita"; exit 1; }
bin=${CARGO_TARGET_DIR:-$src/target}/debug
# La radice deve stare su un disco con permessi stretti (il daemon rifiuta
# directory scrivibili da altri) e con un percorso corto per il socket Unix.
mkdir -p -m 700 ${TOTUM_E2E_HOMES:-$HOME/.totum-e2e}
realhome=$HOME
home=$(mktemp -d ${TOTUM_E2E_HOMES:-$HOME/.totum-e2e}/h.XXXX)
root="$home/Library/Application Support/Totum"
port=$(( 47000 + RANDOM % 2000 ))
export HOME=$home
daemon=
trap '[ -n "$daemon" ] && { kill $daemon 2>/dev/null; wait $daemon 2>/dev/null; }; rm -rf $home' EXIT
start() {
  $bin/totum-daemon >> $work/daemon.out 2>&1 &
  daemon=$!
  for i in {1..50}; do [ -S "$root/admin.sock" ] && return 0; sleep 0.2; done
  echo "daemon non pronto"; cat $work/daemon.out; exit 1
}
: > $work/daemon.out
# Il primo avvio crea identità e stato; il canale si accende a daemon fermo.
start
$bin/totum daemon stop >/dev/null; wait $daemon; daemon=
$bin/totum channel enable --confirm --port $port >/dev/null || { echo "canale non acceso"; exit 1; }
start
cd $client
HOME=$realhome TOTUM_E2E_ADMIN_SOCK="$root/admin.sock" flutter test --no-pub -r expanded tool/e2e/pairing_e2e_test.dart
rc=$?
HOME=$home $bin/totum log --limit 200 > $work/daemon-log.txt 2>&1
echo "log del daemon isolato: $work/daemon-log.txt"
exit $rc
