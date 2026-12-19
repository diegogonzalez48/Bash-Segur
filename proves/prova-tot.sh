#!/bin/bash
# prova-tot.sh — proves dels exemples, sense cap dependència: passa igual a Ubuntu i a AlmaLinux.
# Ús: proves/prova-tot.sh   (com a usuari normal)
set -uo pipefail
export LC_ALL=C.UTF-8
EX=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../exemples" && pwd)
T=$(mktemp -d); trap 'rm -rf -- "$T"' EXIT
cd -- "$T" || exit 1
exec </dev/null                     # cap guió s'ha de quedar esperant el teclat
fetes=0 fallades=0

# prova DESCRIPCIÓ CODI_ESPERAT TEXT_ESPERAT ordre...
prova() {
  local descripcio=$1 codi=$2 text=$3 sortida rc=0; shift 3
  sortida=$("$@" 2>&1 </dev/null) || rc=$?
  fetes=$((fetes + 1))
  if ((rc == codi)) && grep -qF -- "$text" <<<"$sortida"; then
    printf 'ok    %s\n' "$descripcio"
  else
    fallades=$((fallades + 1))
    printf 'FALLA %s (codi %s, esperat %s; esperava «%s»)\n%s\n' "$descripcio" "$rc" "$codi" "$text" "$sortida" | sed '2,$s/^/      | /'
  fi
}
no_existeix() { [[ ! -e $1 ]]; }

echo '# Plantilla'
P=$EX/plantilla/plantilla.sh
printf 'a\nb\n' >'dues línies.txt'
prova 'compta línies'                0 '2 línies'         "$P" 'dues línies.txt'
prova 'fitxer que no existeix'       1 'no puc llegir'    "$P" /no/existeix
prova 'sense arguments'              2 'Ús:'              "$P"
prova 'opció desconeguda'            2 'desconeguda'      "$P" -x
prova 'registre sense línies falses' 1 'no puc llegir'    "$P" -v $'x\nERROR fals'

echo '# Lab 1 · auditor'
A=$EX/lab1-auditor/auditor.sh
mkdir -p bo/etc/ssh bo/usr/bin dolent/etc/{ssh,sudoers.d} dolent/usr/bin
printf 'root:x:0:0::/root:/bin/bash\n' >bo/etc/passwd; printf 'root:!:1::::::\n' >bo/etc/shadow; chmod 600 bo/etc/shadow
printf 'PermitRootLogin no\nPasswordAuthentication no\n' >bo/etc/ssh/sshd_config; : >bo/etc/sudoers
printf 'root:x:0:0::/root:/bin/bash\npirata:x:0:0::/:/bin/bash\n' >dolent/etc/passwd
printf 'root:!:1::::::\nconvidat::1::::::\n' >dolent/etc/shadow; chmod 644 dolent/etc/shadow
printf 'PermitRootLogin yes\n' >dolent/etc/ssh/sshd_config; : >dolent/etc/sudoers
printf 'pirata ALL=(ALL) NOPASSWD: ALL\n' >dolent/etc/sudoers.d/x
: >'dolent/etc/fitxer obert'; chmod 666 'dolent/etc/fitxer obert'
printf '#!/bin/bash\n' >dolent/usr/bin/suid.sh; chmod 4755 dolent/usr/bin/suid.sh
prova 'arrel correcta, zero avisos'  0 '0 errors, 0 avisos' "$A" -a bo
prova 'arrel dolenta: 5 errors'      1 '5 errors, 3 avisos' "$A" -a dolent
prova 'detecta el compte pirata'     1 'root pirata'        "$A" -a dolent
prova 'CSV'                          1 'MAL;Contrasenyes buides;convidat' "$A" -c -a dolent
prova 'arrel inexistent'             2 'No existeix'        "$A" -a /no/existeix

echo '# Lab 2 · detecció'
D=$EX/lab2-deteccio/detecta-ssh.sh
for s in ubuntu almalinux; do
  L=$EX/lab2-deteccio/exemple-$s.log
  prova "$s: força bruta"            1 '203.0.113.50                               14 fallades' "$D" "$L"
  prova "$s: entrada després"        1 'DESPRÉS ha entrat com a joan' "$D" "$L"
  prova "$s: tres adreces"           1 $'203.0.113.50\n198.51.100.23\n2001:db8::bad' "$D" -i "$L"
done
prova 'no culpa la víctima'          0 '' bash -c '! "$1" -i "$2" | grep -F 192.168.150.21' _ "$D" "$EX/lab2-deteccio/exemple-ubuntu.log"
prova 'llindar alt: res'             0 'Cap adreça' "$D" -l 50 "$EX/lab2-deteccio/exemple-ubuntu.log"
prova 'llindar amb codi amagat'      2 'no vàlid'   "$D" -l 'x[$(touch PIRATA)]'
prova 'el codi no s'\''ha executat'  0 ''           no_existeix PIRATA

echo '# Lab 3 · còpia'
C=$EX/lab3-copia/copia-segura.sh
mkdir 'les dades'; echo 1 >'les dades/un fitxer'; echo 2 >"les dades/-rf"
prova 'fa la còpia'                  0 'feta: copia-'          "$C" 'les dades' copies
prova 'prova de restauració'         0 'restauració correcta'  "$C" -t copies
prova 'compta 2 fitxers'             0 ': 2 fitxers'           "$C" -t copies
prova 'permisos 600'                 0 '600'                   bash -c 'stat -c %a copies/copia-*.tar.gz'
for _ in 1 2 3; do sleep 1.1; "$C" -k 2 'les dades' copies >/dev/null; done
prova 'la rotació en deixa 2'        0 '2'                     bash -c 'ls copies/copia-*.tar.gz | wc -l'
prova 'sense restes'                 0 ''                      bash -c '! compgen -G "copies/.parcial*"'
prova 'destí dins de l'\''origen'    1 'dins de l'             "$C" 'les dades' 'les dades/copies'
prova 'bloqueig'                     3 'en marxa'              flock copies/.bloqueig "$C" 'les dades' copies
echo x >>"$(ls -- copies/copia-*.tar.gz | tail -n 1)"
prova 'detecta una còpia alterada'   1 'la suma no coincideix' "$C" -t copies

echo '# Lab 4 · porpra'
V=$EX/lab4-porpra/vulnerable.sh S=$EX/lab4-porpra/segur.sh
for g in "$V" "$S"; do prova "${g##*/}: ús normal" 0 'Tiquet t1 creat' "$g" nou t1 3 'no va la impressora'; rm -rf tiquets; done
"$V" nou t1 3 hola >/dev/null; "$V" cerca 'hola; touch PIRATA1;' >/dev/null 2>&1
"$V" nou t2 'x[$(touch PIRATA2)]' hola >/dev/null 2>&1
prova 'vulnerable.sh: eval explotable'       0 '' test -e PIRATA1
prova 'vulnerable.sh: aritmètica explotable' 0 '' test -e PIRATA2
rm -rf PIRATA1 PIRATA2 tiquets /tmp/tiquet.tmp; "$S" nou t1 3 hola >/dev/null
prova 'segur.sh: cerca'              0 't1.txt'     "$S" cerca hola
prova 'segur.sh: cerca hostil'       1 'Cap tiquet' "$S" cerca 'hola; touch PIRATA1;'
prova 'segur.sh: prioritat hostil'   1 'prioritat'  "$S" nou t2 'x[$(touch PIRATA2)]' hola
prova 'segur.sh: nom amb ../'        1 'Nom no'     "$S" nou ../../fora 3 hola
prova 'segur.sh: no sobreescriu'     1 'ja existeix' "$S" nou t1 3 hola
prova 'segur.sh: neteja'             0 'Net'        "$S" neteja 30
prova 'segur.sh: cap codi executat'  0 ''           bash -c '! compgen -G "PIRATA*"'

echo '# Demos'
prova 'totes les demos'              0 ' 0 amb errors' "$EX/demos/demo.sh" --prova totes
printf '\n%s proves, %s fallades\n' "$fetes" "$fallades"
((fallades == 0))
