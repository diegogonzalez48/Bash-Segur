#!/bin/bash -p
# plantilla.sh — punt de partida per a guions segurs (Bash 5.2+, Ubuntu 26.04 i AlmaLinux 10)
# Compta les línies d'un fitxer. Canvia la funció «principal» per la teva feina.
set -Eeuo pipefail                  # atura't si falla una ordre, una variable o una canonada
shopt -s inherit_errexit            # «set -e» també dins de $(...)
umask 077                           # els fitxers nous, només per al propietari
export PATH=/usr/sbin:/usr/bin      # no confiïs en el PATH heretat
export LC_ALL=C.UTF-8               # missatges i ordenació iguals a tot arreu

readonly NOM=${0##*/}
verbos=0

us() {
  cat <<EOF
Ús: $NOM [-v] [-h] FITXER
  -v   mostra el que fa
  -h   mostra aquesta ajuda
Codis de sortida: 0 correcte, 1 error d'execució, 2 ús incorrecte
EOF
}

# %q escriu els caràcters estranys de manera visible: evita línies falses al registre.
info()  { if ((verbos)); then printf '%s [INFO] %q\n' "$(date +%FT%T%z)" "$*" >&2; fi; }
error() { printf '%s: %s\n' "$NOM" "$*" >&2; }
mor()   { error "$1"; exit "${2:-1}"; }

TEMPORAL=''
neteja() { if [[ -n $TEMPORAL ]]; then rm -rf -- "$TEMPORAL"; fi; }
trap neteja EXIT
trap 'error "ha fallat la línia $LINENO: $BASH_COMMAND"' ERR

principal() {
  local opcio fitxer linies
  while getopts ':vh' opcio; do
    case $opcio in
      v) verbos=1 ;;
      h) us; exit 0 ;;
      *) us >&2; mor "opció desconeguda: -$OPTARG" 2 ;;
    esac
  done
  shift $((OPTIND - 1))
  (($# == 1)) || { us >&2; exit 2; }

  fitxer=$1
  [[ -f $fitxer && -r $fitxer ]] || mor "no puc llegir el fitxer: $fitxer"

  TEMPORAL=$(mktemp -d)
  info "treballo a $TEMPORAL"
  wc -l <"$fitxer" >"$TEMPORAL/linies"
  linies=$(<"$TEMPORAL/linies")
  printf '%s línies\n' "$linies"
}

principal "$@"
