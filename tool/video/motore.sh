#!/bin/zsh
# Il computer dei video: il motore vero in una casa finta, con agenti e lavori
# inventati. Resta acceso finché non lo si ferma; la casa si cancella da sé.
#   TOTUM_BIN  cartella con totum e totum-daemon        $1  lingua: en o it
set -u
client=${0:A:h:h:h}; bin=${TOTUM_BIN:?cartella dei programmi}; lang=${1:?en o it}
mkdir -p -m 700 $HOME/.totum-e2e
home=$(mktemp -d $HOME/.totum-e2e/v.XXXX); root="$home/Library/Application Support/Totum"
daemon=
trap '[ -n "$daemon" ] && { kill $daemon 2>/dev/null; wait $daemon 2>/dev/null; }; rm -rf $home; exit' EXIT INT TERM
export HOME=$home
start() {
  $bin/totum-daemon >> $home/daemon.out 2>&1 & daemon=$!
  for i in {1..100}; do [ -S "$root/admin.sock" ] && return 0; sleep 0.2; done
  echo "motore non pronto"; cat $home/daemon.out; exit 1
}
start; $bin/totum daemon stop >/dev/null; wait $daemon; daemon=
cp $client/tool/video/agente.py $client/lib/l10n/app_$lang.arb $home/; chmod 700 $home/agente.py
print $lang > $home/lingua; : > $home/comandi
[ -n "${SENZA_DOMANDA:-}" ] && : > $home/senza-domanda
$bin/totum agents --enable-adapter $home/agente.py --confirm || exit 1
print -r -- '{"schemaVersion":2,"adapters":[
 {"name":"claude-code","program":"'$home/agente.py'","product":"claude-code","surface":"cli","arguments":["claude-code"],"revision":1},
 {"name":"codex","program":"'$home/agente.py'","product":"codex","surface":"app-server","arguments":["codex"],"revision":1}]}' > "$root/adapters.json"
$bin/totum channel enable --confirm --port ${PORTA:-47321} >/dev/null || exit 1
start
for name in bakery-website garden-notes recipe-app; do
  mkdir $home/$name; $bin/totum projects add $home/$name --label $name --confirm || exit 1
done
print "CASA $home"
wait $daemon; print "motore finito: $?"; tail -20 $home/daemon.out
