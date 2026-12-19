#!/bin/bash -p
# detecta-ssh.sh — detecta força bruta i accessos sospitosos als registres d'SSH.
# Codis de sortida: 0 res sospitós, 1 hi ha alertes, 2 ús incorrecte o fitxer no llegible.
set -Eeuo pipefail
export PATH=/usr/sbin:/usr/bin LC_ALL=C.UTF-8

us() {
  cat <<EOF
Ús: ${0##*/} [-l LLINDAR] [-i] [FITXER]
  -l LLINDAR  fallades a partir de les quals una adreça és sospitosa (per defecte 5)
  -i          només la llista d'adreces, una per línia (per passar-la a una altra eina)
  FITXER      registre per analitzar; sense fitxer, llegeix l'entrada estàndard
Exemples:
  sudo ${0##*/} /var/log/auth.log                     # Ubuntu 26.04 (si hi ha rsyslog)
  sudo ${0##*/} /var/log/secure                       # AlmaLinux 10
  journalctl -t sshd-session -t sshd --since today | ${0##*/}
EOF
}

llindar=5 nomes_ip=0
while getopts ':l:ih' opcio; do
  case $opcio in
    l) llindar=$OPTARG ;;
    i) nomes_ip=1 ;;
    h) us; exit 0 ;;
    *) us >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[[ $llindar =~ ^[1-9][0-9]{0,5}$ ]] || { echo "Llindar no vàlid" >&2; exit 2; }
(($# <= 1)) || { us >&2; exit 2; }
if (($# == 1)); then
  [[ -f $1 && -r $1 ]] || { echo "No puc llegir $1" >&2; exit 2; }
  exec <"$1"
fi

# El nom d'usuari l'escriu l'atacant i pot contenir « from 10.0.0.1 port 1 ssh2» per culpar un altre.
# Per això l'expressió ancora el principi (procés sshd) i el final (port i protocol) de la línia:
# el «.*» agafa tant com pot i l'adreça bona sempre és l'última.
readonly PATRO='^[^][]* sshd(-[a-z]+)?\[[0-9]+\]: (Failed|Accepted) [a-z/-]+ for (invalid user )?(.*) from ([0-9a-fA-F.:]+) port [0-9]+ ssh2(: .*)?$'

declare -A fallades=() entrades=()
while IFS= read -r linia; do
  [[ $linia =~ $PATRO ]] || continue
  tipus=${BASH_REMATCH[2]} usuari=${BASH_REMATCH[4]} ip=${BASH_REMATCH[5]}
  if [[ $tipus == Failed ]]; then
    fallades[$ip]=$((${fallades[$ip]:-0} + 1))
  elif ((${fallades[$ip]:-0} >= llindar)); then
    entrades[$ip]=$usuari            # ha entrat DESPRÉS de moltes fallades: el pitjor cas
  fi
done

sospitoses=()
for ip in "${!fallades[@]}"; do
  if ((fallades[$ip] >= llindar)); then sospitoses+=("${fallades[$ip]} $ip"); fi
done
((${#sospitoses[@]})) || { ((nomes_ip)) || echo "Cap adreça amb $llindar fallades o més."; exit 0; }

while read -r n ip; do
  if ((nomes_ip)); then
    printf '%s\n' "$ip"
  elif [[ -n ${entrades[$ip]:-} ]]; then
    printf 'CRÍTIC   %-39s %5s fallades i DESPRÉS ha entrat com a %q\n' "$ip" "$n" "${entrades[$ip]}"
  else
    printf 'SOSPITA  %-39s %5s fallades\n' "$ip" "$n"
  fi
done < <(printf '%s\n' "${sospitoses[@]}" | sort -k1,1nr -k2)
exit 1
