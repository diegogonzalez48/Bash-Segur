#!/bin/bash -p
# auditor.sh — semàfor de seguretat bàsic per a Ubuntu 26.04 i AlmaLinux 10. NOMÉS LLEGEIX.
# Codis de sortida: 0 tot bé, 1 hi ha avisos o errors, 2 ús incorrecte.
set -uo pipefail                    # sense -e: una comprovació que falla no ha d'aturar les altres
umask 077
export PATH=/usr/sbin:/usr/bin LC_ALL=C.UTF-8

us() {
  cat <<EOF
Ús: ${0##*/} [-a ARREL] [-c]
  -a ARREL  audita un sistema de fitxers muntat en una altra carpeta (per defecte /)
  -c        sortida en CSV
Com a root es fan totes les comprovacions; com a usuari normal, algunes surten com a [ -- ].
EOF
}

ARREL='' CSV=0 AVISOS=0 ERRORS=0
while getopts ':a:ch' opcio; do
  case $opcio in
    a) ARREL=${OPTARG%/} ;;
    c) CSV=1 ;;
    h) us; exit 0 ;;
    *) us >&2; exit 2 ;;
  esac
done
[[ -d ${ARREL:-/} ]] || { echo "No existeix la carpeta $ARREL" >&2; exit 2; }
readonly ARREL CSV

# resultat OK|AVIS|MAL|-- comprovació detall
resultat() {
  case $1 in AVIS) AVISOS=$((AVISOS + 1)) ;; MAL) ERRORS=$((ERRORS + 1)) ;; esac
  if ((CSV)); then
    printf '%s;%s;%s\n' "$1" "$2" "${3//;/,}"
  else
    printf '[%4s] %-26s %s\n' "$1" "$2" "$3"
  fi
}

comprova_uid0() {
  local comptes
  comptes=$(awk -F: '$3 == 0 { printf "%s ", $1 }' "$ARREL/etc/passwd")
  if [[ $comptes == 'root ' ]]; then resultat OK 'Comptes amb UID 0' 'només root'
  else resultat MAL 'Comptes amb UID 0' "${comptes:-cap}"; fi
}

comprova_shadow() {
  local f=$ARREL/etc/shadow mode buides
  mode=$(stat -c %a -- "$f" 2>/dev/null) || { resultat -- 'Permisos de shadow' 'no el trobo'; return; }
  # L'última xifra són els permisos de «la resta»: ha de ser 0.
  if [[ $mode == *0 || $mode == 0 ]]; then resultat OK 'Permisos de shadow' "$mode"
  else resultat MAL 'Permisos de shadow' "$mode: tothom hi pot accedir"; fi
  if [[ ! -r $f ]]; then resultat -- 'Contrasenyes buides' 'cal root'; return; fi
  buides=$(awk -F: '$2 == "" { printf "%s ", $1 }' "$f")
  if [[ -z $buides ]]; then resultat OK 'Contrasenyes buides' 'cap'
  else resultat MAL 'Contrasenyes buides' "$buides"; fi
}

comprova_escriptura() {
  local -a trobats
  # -perm -0002: escriptura per a tothom. El separador nul suporta qualsevol nom.
  mapfile -d '' -t trobats < <(
    find "$ARREL"/etc "$ARREL"/usr/bin "$ARREL"/usr/sbin "$ARREL"/usr/local/bin "$ARREL"/usr/local/sbin \
      -xdev -type f -perm -0002 -print0 2>/dev/null)
  if ((${#trobats[@]} == 0)); then resultat OK 'Escriptura per a tothom' 'cap fitxer a /etc ni als binaris'
  else resultat MAL 'Escriptura per a tothom' "${#trobats[@]} fitxers, p. ex. $(printf %q "${trobats[0]}")"; fi
}

comprova_suid_guions() {
  local f n=0
  while IFS= read -r -d '' f; do
    if [[ $(head -c 2 -- "$f" 2>/dev/null | tr -d '\0') == '#!' ]]; then n=$((n + 1)); fi
  done < <(find "$ARREL/usr" "$ARREL/opt" -xdev -type f -perm /6000 -print0 2>/dev/null)
  if ((n == 0)); then resultat OK 'Guions amb SUID/SGID' 'cap'
  else resultat AVIS 'Guions amb SUID/SGID' "$n: el nucli no en fa cas, però delaten un error"; fi
}

comprova_sudoers() {
  local linies
  if [[ ! -r $ARREL/etc/sudoers ]]; then resultat -- 'sudo sense contrasenya' 'cal root'; return; fi
  linies=$(grep -rhE '^[^#]*NOPASSWD:[[:space:]]*ALL' "$ARREL/etc/sudoers" "$ARREL/etc/sudoers.d" 2>/dev/null | wc -l)
  if ((linies == 0)); then resultat OK 'sudo sense contrasenya' 'cap regla NOPASSWD: ALL'
  else resultat AVIS 'sudo sense contrasenya' "$linies regles NOPASSWD: ALL"; fi
}

comprova_ssh() {
  local conf valor
  if [[ -z $ARREL && $EUID -eq 0 ]] && command -v sshd >/dev/null; then
    conf=$(sshd -T 2>/dev/null)      # configuració efectiva, amb tots els fitxers aplicats
  elif [[ -r $ARREL/etc/ssh/sshd_config ]]; then
    # sshd es queda amb el PRIMER valor que troba, i sshd_config.d s'inclou al principi.
    conf=$(cat "$ARREL"/etc/ssh/sshd_config.d/*.conf "$ARREL/etc/ssh/sshd_config" 2>/dev/null | tr '[:upper:]' '[:lower:]')
  else
    resultat -- 'SSH' 'sshd no instal·lat o cal root'; return
  fi
  valor=$(awk '$1 == "permitrootlogin" { print $2; exit }' <<<"$conf")
  case ${valor:-prohibit-password} in
    no) resultat OK 'SSH: accés de root' no ;;
    yes) resultat MAL 'SSH: accés de root' 'yes: root pot entrar amb contrasenya' ;;
    *) resultat AVIS 'SSH: accés de root' "${valor:-prohibit-password (per defecte)}" ;;
  esac
  valor=$(awk '$1 == "passwordauthentication" { print $2; exit }' <<<"$conf")
  if [[ $valor == no ]]; then resultat OK 'SSH: contrasenyes' 'no, només claus'
  else resultat AVIS 'SSH: contrasenyes' "${valor:-yes (per defecte)}"; fi
}

comprova_mac() {
  local mode
  [[ -z $ARREL ]] || { resultat -- 'SELinux / AppArmor' 'només al sistema en marxa'; return; }
  if [[ -r /sys/fs/selinux/enforce ]]; then
    mode=$(</sys/fs/selinux/enforce)
    if [[ $mode == 1 ]]; then resultat OK 'SELinux' enforcing; else resultat MAL 'SELinux' permissive; fi
  elif [[ $(cat /sys/module/apparmor/parameters/enabled 2>/dev/null) == Y ]]; then
    resultat OK 'AppArmor' activat
  else
    resultat MAL 'SELinux / AppArmor' 'cap dels dos està actiu'
  fi
}

comprova_tallafocs() {
  [[ -z $ARREL ]] || { resultat -- 'Tallafocs' 'només al sistema en marxa'; return; }
  if ! command -v systemctl >/dev/null || [[ ! -d /run/systemd/system ]]; then
    resultat -- 'Tallafocs' 'sense systemd en marxa (contenidor?)'
  elif systemctl is-active --quiet firewalld; then resultat OK 'Tallafocs' 'firewalld actiu'
  elif systemctl is-active --quiet nftables; then resultat OK 'Tallafocs' 'nftables actiu'
  # ufw surt «active» a systemd encara que estigui desactivat: cal mirar la seva configuració.
  elif grep -qs '^ENABLED=yes' /etc/ufw/ufw.conf; then resultat OK 'Tallafocs' 'ufw activat'
  else resultat MAL 'Tallafocs' 'cap actiu'; fi
}

if ((CSV)); then echo 'estat;comprovacio;detall'; else
  echo "Auditoria de ${ARREL:-/} · $(. "${ARREL}/etc/os-release" 2>/dev/null && echo "$PRETTY_NAME") · $(date +%F)"
fi
comprova_uid0
comprova_shadow
comprova_escriptura
comprova_suid_guions
comprova_sudoers
comprova_ssh
comprova_mac
comprova_tallafocs
((CSV)) || echo "Resum: $ERRORS errors, $AVISOS avisos"
((ERRORS + AVISOS == 0))
