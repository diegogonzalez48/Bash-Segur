# L7 · Errors que no s'amaguen

!!! abstract "En 1 minut"
    Per defecte, si una ordre falla, Bash **continua amb la següent**. Amb `set -Eeuo pipefail` s'atura, i amb `trap`
    neteja abans de sortir. Són dues línies, i separen un guió de prova d'un de producció.

## Demo

<div class="demo" data-demo="l07-errors"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l07-errors.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l07-errors.txt"
        ```

## Les opcions, una per una

```bash
set -Eeuo pipefail
shopt -s inherit_errexit
```

| Opció | Efecte |
| --- | --- |
| `-e` | Surt si una ordre falla |
| `-u` | Error si una variable no existeix |
| `-o pipefail` | Una canonada falla si en falla **qualsevol** part |
| `-E` | El `trap … ERR` també funciona dins de les funcions |
| `inherit_errexit` | `-e` també dins de `$(…)` |

## On `set -e` no et protegeix

`set -e` és una xarxa, no un substitut de pensar. **No s'activa** en aquests casos:

| Codi | Per què continua |
| --- | --- |
| `if ordre; then` | L'error és la resposta a la pregunta |
| `ordre || true`, `ordre && altra` | Ja has dit què fer amb l'error |
| `local x=$(ordre)` | Compta el codi de `local` |
| `funcio || echo error` | Tot el que hi ha **dins** de la funció queda sense `-e` |

I a l'inrevés, **s'activa quan no toca** amb `((n++))` si `n` val 0: el resultat és 0, que per a `(( ))` és «fals».
Escriu `n=$((n + 1))`.

## `trap`: netejar sempre

```bash
TEMPORAL=''
neteja() { if [[ -n $TEMPORAL ]]; then rm -rf -- "$TEMPORAL"; fi; }
trap neteja EXIT                                                    # acabi com acabi
trap 'echo "Error a la línia $LINENO: $BASH_COMMAND" >&2' ERR       # on ha petat
TEMPORAL=$(mktemp -d)
```

`EXIT` s'executa si el guió acaba bé, si falla i amb Ctrl+C. L'únic que no es pot capturar és `kill -9`.

## Deixar rastre

```bash
logger -t copia -p user.err "No queda espai a /var/backups"    # va al journal
journalctl -t copia --since today
```

Si el guió s'executa com a servei de systemd, n'hi ha prou amb escriure a la sortida: el journal ho recull tot.

!!! danger "🔒 Seguretat: fallar tancat"
    Pensa què passa si la comprovació **no es pot fer**. Si un guió de verificació no pot llegir la llista d'usuaris
    bloquejats, ha de **denegar**, no deixar passar.

    ```bash
    # MALAMENT: si el fitxer no existeix, grep falla i tothom entra
    grep -qxF -- "$usuari" bloquejats.txt || entra

    # BÉ: primer, saber que puc comprovar-ho
    [[ -r bloquejats.txt ]] || { echo "No puc comprovar els bloquejos" >&2; exit 1; }
    if grep -qxF -- "$usuari" bloquejats.txt; then exit 1; fi
    ```

## Depurar

| Eina | Què fa |
| --- | --- |
| `bash -n guio.sh` | Només revisa la sintaxi |
| `bash -x guio.sh` | Ensenya cada ordre abans d'executar-la (**també les contrasenyes**, [L10](l10-secrets.md)) |
| `PS4='+${LINENO}: '` | Amb `-x`, afegeix el número de línia |
| `set -x` … `set +x` | Només un tros |

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| El guió surt sense dir res | `set -e` i una ordre que falla en silenci, sovint `grep` sense coincidències | `trap … ERR`, i `grep … || true` si és normal |
| `unbound variable` | `set -u` i un argument que no s'ha passat | `${1:-}` |
| La neteja esborra el que no toca | El `trap` fa servir una variable buida | `[[ -n $TEMPORAL ]]` abans |

## Comprova què has après

??? question "Per què `cat fitxer | sort` pot donar codi 0 encara que el fitxer no existeixi?"
    Perquè el codi d'una canonada és el de l'última ordre. `pipefail` ho canvia.

??? question "Què imprimeix `set -e; f() { false; echo hola; }; f || echo error`?"
    `hola`. En cridar `f` amb `||`, `set -e` queda desactivat a dins.

## Repte

Fes un guió que baixi el nombre de línies de tres fitxers a un informe temporal, i que no deixi cap fitxer si falla a
mig fer.

??? success "Solució"
    ```bash
    #!/bin/bash
    set -Eeuo pipefail
    tmp=$(mktemp); trap 'rm -f -- "$tmp"' EXIT
    for f in "$@"; do printf '%s %q\n' "$(wc -l <"$f")" "$f" >>"$tmp"; done
    install -m 640 -- "$tmp" informe.txt     # només si tot ha anat bé
    ```
