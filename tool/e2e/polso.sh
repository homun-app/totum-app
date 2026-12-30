#!/bin/zsh
# Le risposte dell'orologio contro un motore già compilato, in una casa finta.
#   TOTUM_BIN  cartella con totum e totum-daemon
#   $1         un'altra prova con lo stesso agente, come silenzio_e2e_test.dart;
#              TOTUM_PRIMA=1 se quel motore è di prima della linea silenziosa
set -u
client=${0:A:h:h:h}; bin=${TOTUM_BIN:?cartella dei programmi}; realhome=$HOME
mkdir -p -m 700 $HOME/.totum-e2e
home=$(mktemp -d $HOME/.totum-e2e/p.XXXX); root="$home/Library/Application Support/Totum"
daemon=
trap '[ -n "$daemon" ] && { kill $daemon 2>/dev/null; wait $daemon 2>/dev/null; }; rm -rf $home' EXIT
export HOME=$home
start() {
  $bin/totum-daemon >> $home/daemon.out 2>&1 & daemon=$!
  for i in {1..50}; do [ -S "$root/admin.sock" ] && return 0; sleep 0.2; done
  echo "motore non pronto"; cat $home/daemon.out; exit 1
}
start; $bin/totum daemon stop >/dev/null; wait $daemon; daemon=
cp $client/tool/e2e/agente.py $home/agente.py; chmod 700 $home/agente.py
mkdir $home/negozio; echo prova > $home/negozio/note.txt
$bin/totum agents --enable-adapter $home/agente.py --confirm || exit 1
# L'agente finto si presenta come Claude Code, che il telefono conosce.
print -r -- '{"schemaVersion":2,"adapters":[{"name":"claude-code","program":"'$home/agente.py'","product":"claude-code","surface":"cli","arguments":[],"revision":1}]}' > "$root/adapters.json"
$bin/totum channel enable --confirm --port $(( 47000 + RANDOM % 2000 )) >/dev/null || exit 1
start; cd $client
HOME=$realhome TOTUM_E2E_ADMIN_SOCK="$root/admin.sock" TOTUM_AGENTE_LOG=$home/agente.log \
  flutter test --no-pub -r expanded tool/e2e/${1:-polso_e2e_test.dart}
rc=$?
[ $rc = 0 ] || { cat "$root/adapters.json"; HOME=$home $bin/totum log --limit 40; cat $home/agente.log 2>/dev/null; }
exit $rc
