#!/bin/bash -p
# copia-segura.sh — còpia comprimida, verificada i amb rotació d'una carpeta.
# Codis de sortida: 0 correcte, 1 error, 2 ús incorrecte, 3 ja n'hi ha una en marxa.
set -Eeuo pipefail
shopt -s inherit_errexit nullglob
umask 077                           # les còpies contenen dades: només el propietari les llegeix
export PATH=/usr/sbin:/usr/bin LC_ALL=C.UTF-8

readonly NOM=${0##*/}
us() {
  cat <<EOF
Ús: $NOM [-k COPIES] ORIGEN DESTI     fa una còpia i conserva les últimes COPIES (7)
    $NOM -t DESTI                     prova de restauració de l'última còpia
EOF
}
info() { printf '%s: %s\n' "$NOM" "$*"; }
mor()  { printf '%s: ERROR: %s\n' "$NOM" "$1" >&2; exit "${2:-1}"; }

TEMPORAL='' PARCIAL=''
neteja() {
  if [[ -n $PARCIAL ]]; then rm -f -- "$PARCIAL"; fi
  if [[ -n $TEMPORAL ]]; then rm -rf -- "$TEMPORAL"; fi
}
trap neteja EXIT
trap 'printf "%s: ha fallat la línia %s\n" "$NOM" "$LINENO" >&2' ERR

conserva=7 prova=0
while getopts ':k:th' opcio; do
  case $opcio in
    k) conserva=$OPTARG ;;
    t) prova=1 ;;
    h) us; exit 0 ;;
    *) us >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[[ $conserva =~ ^[1-9][0-9]{0,2}$ ]] || mor "el nombre de còpies ha de ser entre 1 i 999" 2

if ((prova)); then
  (($# == 1)) || { us >&2; exit 2; }
  desti=$(realpath -e -- "$1")
  copies=("$desti"/copia-*.tar.gz)   # el nom porta la data: l'ordre alfabètic és el cronològic
  ((${#copies[@]})) || mor "no hi ha cap còpia a $desti"
  ultima=${copies[-1]}
  (cd -- "$desti" && sha256sum --quiet -c -- "${ultima##*/}.sha256") || mor "la suma no coincideix: $ultima"
  TEMPORAL=$(mktemp -d)
  tar -xzf "$ultima" -C "$TEMPORAL" --no-same-owner
  info "restauració correcta de ${ultima##*/}: $(find "$TEMPORAL" -type f -printf x | wc -c) fitxers"
  exit 0
fi

(($# == 2)) || { us >&2; exit 2; }
origen=$(realpath -e -- "$1") || mor "no existeix l'origen"
[[ -d $origen && $origen != / ]] || mor "l'origen ha de ser una carpeta (i no /)"
mkdir -p -- "$2"
desti=$(realpath -e -- "$2")
[[ $desti/ != "$origen"/* ]] || mor "el destí no pot ser dins de l'origen"

# Un sol procés alhora: el bloqueig es deixa anar sol quan el guió acaba, encara que peti.
exec 9>"$desti/.bloqueig"
flock -n 9 || mor "ja hi ha una còpia en marxa" 3

fitxer=copia-$(date +%Y%m%dT%H%M%S).tar.gz
[[ ! -e $desti/$fitxer ]] || mor "ja existeix $fitxer"
PARCIAL=$(mktemp -- "$desti/.parcial.XXXXXXXX")
tar -czf "$PARCIAL" -C "${origen%/*}/" -- "${origen##*/}"
tar -tzf "$PARCIAL" >/dev/null                    # es pot llegir fins al final?

# Primer es fa tot amb un nom provisional i al final es canvia el nom: mai no hi ha mitja còpia.
mv -- "$PARCIAL" "$desti/$fitxer"; PARCIAL=''
(cd -- "$desti" && sha256sum -- "$fitxer" >"$fitxer.sha256")
info "feta: $fitxer ($(stat -c %s -- "$desti/$fitxer") octets)"

copies=("$desti"/copia-*.tar.gz)
while ((${#copies[@]} > conserva)); do
  rm -f -- "${copies[0]}" "${copies[0]}.sha256"
  info "esborrada per rotació: ${copies[0]##*/}"
  copies=("${copies[@]:1}")
done
