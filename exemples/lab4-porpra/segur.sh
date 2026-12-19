#!/bin/bash -p
# segur.sh — solució del laboratori 4: el mateix gestor de tiquets, sense els forats.
# Ús: segur.sh nou NOM PRIORITAT TEXT | cerca TEXT | neteja DIES
set -Eeuo pipefail
shopt -s inherit_errexit nullglob
umask 077
export PATH=/usr/sbin:/usr/bin LC_ALL=C.UTF-8

readonly CARPETA=${CARPETA:-./tiquets}
us()  { echo "Ús: ${0##*/} nou NOM PRIORITAT TEXT | cerca TEXT | neteja DIES" >&2; exit 2; }
mor() { printf '%s\n' "$1" >&2; exit 1; }

nou() {
  (($# == 3)) || us
  local nom=$1 prioritat=$2 text=$3 tmp
  # Llista d'acceptats: sense «/» ni «..» no es pot sortir de la carpeta; sense «-» inicial no és una opció.
  [[ $nom =~ ^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$ ]] || mor "Nom no vàlid (lletres, xifres, _ i -)"
  [[ $prioritat =~ ^[1-5]$ ]] || mor "La prioritat va d'1 a 5"
  mkdir -p -- "$CARPETA"
  tmp=$(mktemp -- "$CARPETA/.nou.XXXXXXXX")
  printf 'prioritat=%s text=%q\n' "$prioritat" "$text" >"$tmp"
  # ln falla si el destí ja existeix: crea el tiquet sense sobreescriure'n cap ni deixar-lo a mitges.
  if ! ln -T -- "$tmp" "$CARPETA/$nom.txt" 2>/dev/null; then rm -f -- "$tmp"; mor "El tiquet $nom ja existeix"; fi
  rm -f -- "$tmp"
  echo "Tiquet $nom creat"
}

cerca() {
  (($# == 1)) || us
  local -a fitxers=("$CARPETA"/*.txt)
  ((${#fitxers[@]})) || mor "No hi ha tiquets"
  # -F: text literal, no una expressió; -e: encara que comenci per «-» és el patró.
  grep -lF -e "$1" -- "${fitxers[@]}" || mor "Cap tiquet conté aquest text"
}

neteja() {
  (($# == 1)) || us
  [[ $1 =~ ^[0-9]{1,4}$ ]] || mor "Els dies han de ser un nombre"
  # Sense clau dins del guió: qui pot esborrar ho decideixen els permisos de la carpeta (i sudo).
  [[ -d $CARPETA && -w $CARPETA ]] || mor "No tens permís per netejar $CARPETA"
  find "$CARPETA" -maxdepth 1 -type f -name '*.txt' -mtime "+$1" -print -delete
  echo "Net"
}

accio=${1:-}
if (($#)); then shift; fi
case $accio in
  nou | cerca | neteja) "$accio" "$@" ;;
  *) us ;;
esac
