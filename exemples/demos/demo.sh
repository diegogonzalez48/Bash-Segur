#!/bin/bash
# demo.sh — reprodueix les demos del curs: escriu cada ordre, l'executa i n'ensenya el resultat.
#
# Format dels fitxers .demo (una línia, un prefix):
#   # text      explicació que surt en pantalla
#   $ ordre     ordre que s'executa
#   > text      continuació de l'ordre anterior (línies múltiples)
#   ? text      el resultat ha de contenir aquest text (només es comprova amb --prova)
#   ?ubuntu: / ?almalinux: text     el mateix, només en aquell sistema
#
# AVÍS: les ordres s'executen amb «eval». Aquí és acceptable perquè els .demo són codi del
# repositori, no dades d'un usuari. La lliçó L8 explica per què gairebé mai no s'ha de fer.
set -uo pipefail
umask 022
export LC_ALL=C.UTF-8 PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin

AQUI=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
readonly AQUI
MODE=manual

us() {
  cat <<EOF
Ús: ./demo.sh [--auto | --prova] DEMO...
    ./demo.sh --llista
  (sense opcions)  pas a pas: prem Retorn per escriure i executar cada ordre
  --auto           va sola, amb pauses per llegir
  --prova          sense pauses; comprova els resultats esperats (codi 1 si en falla algun)
  DEMO             nom (l02-cometes), prefix (l02) o «totes»
EOF
}

if [[ -t 1 ]]; then
  BLAU=$'\e[36m' VERD=$'\e[1;32m' NEGRETA=$'\e[1m' FI=$'\e[0m'
else
  BLAU='' VERD='' NEGRETA='' FI=''
fi

# ID val «ubuntu» o «almalinux»
SISTEMA=$(. /etc/os-release && printf '%s' "$ID")
INDICADOR="${VERD}alumne@${SISTEMA}${FI}:${BLAU}~/lab${FI}\$ "

pausa()  { [[ $MODE != auto ]] || sleep "$1"; }
espera() { [[ $MODE != manual ]] || read -rs _ </dev/tty; }

tecleja() {
  local text=$1 i
  if [[ $MODE != auto ]]; then printf '%s\n' "$text"; return; fi
  for ((i = 0; i < ${#text}; i++)); do
    printf '%s' "${text:i:1}"
    sleep 0.028
  done
  sleep 0.35
  printf '\n'
}

# Executa l'ordre a la shell actual, perquè les variables i el «cd» es conservin entre passos.
executa() {
  local _ordre=$1
  if [[ $MODE == prova ]]; then
    eval "$_ordre" >"$SORTIDA" 2>&1 </dev/null
    cat -- "$SORTIDA"
  else
    eval "$_ordre" 2>&1 </dev/null
  fi
}

reprodueix() {
  local fitxer=$1 linia ordre='' errors=0 esperat
  local -a linies
  mapfile -t linies <"$fitxer"
  linies+=('')                       # una línia buida final tanca l'última ordre
  for linia in "${linies[@]}"; do
    if [[ -n $ordre && $linia == '> '* ]]; then ordre+=$'\n'${linia#> }; continue; fi
    if [[ -n $ordre && $linia == '>' ]]; then ordre+=$'\n'; continue; fi
    if [[ -n $ordre ]]; then
      printf '%s' "$INDICADOR"; espera; tecleja "${ordre//$'\n'/$'\n'> }"; espera
      executa "$ordre"; pausa 1.6; ordre=''
    fi
    case $linia in
      '# '*) printf '\n%s# %s%s\n' "$NEGRETA" "${linia#\# }" "$FI"; pausa 1.8 ;;
      '$ '*) ordre=${linia#\$ } ;;
      '?'*)
        [[ $MODE == prova ]] || continue
        case $linia in
          '? '*) esperat=${linia#\? } ;;
          "?$SISTEMA: "*) esperat=${linia#*: } ;;
          *) continue ;;
        esac
        if grep -qF -- "$esperat" "$SORTIDA"; then
          printf '   ✔ %s\n' "$esperat"
        else
          printf '   ✖ NO SURT: %s\n' "$esperat"; errors=1
        fi ;;
    esac
  done
  pausa 1.5
  return "$errors"
}

demos=()
while (($#)); do
  case $1 in
    --auto) MODE=auto ;;
    --prova) MODE=prova ;;
    --llista)
      for f in "$AQUI"/*.demo; do printf '%-22s %s\n' "$(basename "$f" .demo)" "$(sed -n '1s/^# //p' "$f")"; done
      exit 0 ;;
    -h | --help) us; exit 0 ;;
    -*) us >&2; exit 2 ;;
    totes) demos+=("$AQUI"/*.demo) ;;
    *)
      # Només noms simples: així «../../altre» no pot sortir de la carpeta de demos.
      [[ $1 =~ ^[a-z0-9-]+$ ]] || { echo "Nom de demo no vàlid: $1" >&2; exit 2; }
      trobades=("$AQUI/$1"*.demo)
      [[ -e ${trobades[0]} ]] || { echo "No trobo la demo: $1" >&2; exit 2; }
      demos+=("${trobades[@]}") ;;
  esac
  shift
done
((${#demos[@]})) || { us >&2; exit 2; }
if ((EUID == 0)); then echo "No executis les demos com a root: fes servir un usuari normal." >&2; exit 2; fi

ARREL=$(mktemp -d) || exit 1
SORTIDA=$ARREL/sortida
trap 'cd /; rm -rf -- "$ARREL"' EXIT

fallades=0
for demo in "${demos[@]}"; do
  # Cada demo té una carpeta neta i una subshell pròpia: el que fa una no afecta la següent.
  LAB=$ARREL/$(basename "$demo" .demo)
  mkdir -- "$LAB"
  [[ $MODE != prova ]] || printf '\n=== %s (%s)\n' "$(basename "$demo" .demo)" "$SISTEMA"
  (cd -- "$LAB" && HOME=$LAB && reprodueix "$demo") || fallades=$((fallades + 1))
done
[[ $MODE != prova ]] || printf '\n%s demos, %s amb errors\n' "${#demos[@]}" "$fallades"
((fallades == 0))
