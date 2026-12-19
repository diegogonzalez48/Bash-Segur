# L3 · Condicions i codis de sortida

!!! abstract "En 1 minut"
    Cada ordre, en acabar, deixa un **codi de sortida** a `$?`: **0 vol dir que ha anat bé** i qualsevol altre
    número, que no. Les condicions de Bash miren aquest codi. I quan hagis de decidir si algú pot fer una cosa,
    **denega per defecte**.

## Demo

<div class="demo" data-demo="l03-condicions"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l03-condicions.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l03-condicions.txt"
        ```

## `if`, `&&` i `||`

```bash
if grep -q '^anna:' /etc/passwd; then
  echo "L'Anna té compte"
else
  echo "No en té"
fi

mkdir -p /srv/dades || exit 1                  # si falla, surt
systemctl is-active --quiet cups && echo "CUPS en marxa"
```

!!! warning "`a && b || c` no és un if"
    Si `a` va bé però `b` falla, també s'executa `c`. Per a decisions de veritat, fes servir `if`.

## Comparar

| Què compares | Amb `[[ ]]` | Amb `(( ))` |
| --- | --- | --- |
| Textos iguals / diferents | `[[ $a == "$b" ]]`, `!=` | |
| Text amb patró | `[[ $f == *.log ]]` | |
| Expressió regular | `[[ $ip =~ ^[0-9.]+$ ]]` | |
| Buit / no buit | `[[ -z $a ]]`, `[[ -n $a ]]` | |
| Números | `[[ $n -gt 5 ]]` | `((n > 5))` |
| Fitxer / carpeta / existeix | `[[ -f $x ]]`, `-d`, `-e` | |
| Es pot llegir / escriure / executar | `-r`, `-w`, `-x` | |
| És un enllaç simbòlic | `-L` | |

A la dreta de `==`, les cometes decideixen: `"$b"` és text literal i `$b` és un patró.

## `case`: diverses opcions

```bash
case $1 in
  engega | inicia) systemctl start web ;;
  atura)           systemctl stop web ;;
  *)               echo "Ús: $0 engega|atura" >&2; exit 2 ;;
esac
```

## Els codis que has de fer servir

| Codi | Significat habitual |
| --- | --- |
| 0 | Correcte |
| 1 | Error general |
| 2 | Mal ús: falten arguments o són incorrectes |
| 126 / 127 | No es pot executar / no s'ha trobat |
| 128 + n | Mort pel senyal *n* (130 = Ctrl+C, 137 = SIGKILL) |

Els missatges d'error van a la **sortida d'error**, amb `>&2`. Així no es barregen amb les dades quan algú posa el teu
guió en una canonada.

!!! danger "🔒 Seguretat: denegar per defecte"
    ```bash
    # MALAMENT: qualsevol cosa imprevista, entra
    if [[ $rol == convidat ]]; then exit 1; fi

    # BÉ: només entra qui és a la llista
    case $rol in admin | tecnic) ;; *) echo "Accés denegat" >&2; exit 1 ;; esac
    ```
    I compte amb els números: `[[ $x -gt 5 ]]` amb un `$x` que ve de fora **pot executar codi**. Ho veuràs a la
    [L8](l08-injeccio.md).

## Errors típics

| Missatge | Causa | Solució |
| --- | --- | --- |
| `unary operator expected` | `[ $x = y ]` amb `x` buida | `[[ $x == y ]]` |
| `[[10: command not found` | Falten espais | `[[ 10 -gt 5 ]]` |
| Sempre surt cert | `[[ $a=b ]]` sense espais: és un sol text no buit | `[[ $a == b ]]` |
| `$?` sempre és 0 | L'has mirat després d'un `echo` | Desa'l de seguida: `rc=$?` |

## Comprova què has après

??? question "Què val `$?` després de `grep hola fitxer` si no hi ha cap coincidència?"
    1. I si el fitxer no existeix, 2. `grep` distingeix «no ho he trobat» d'«error».

??? question "Per què `[ $ROL = admin ]` peta amb `ROL` buida i `[[ $ROL == admin ]]` no?"
    `[` és una ordre i rep `= admin`, sense el primer operand. `[[` és sintaxi de Bash i no parteix les variables.

??? question "Què fa `[[ 10 > 9 ]]`?"
    Compara **textos**, i dona fals, perquè «1» va abans que «9». Per a números, `((10 > 9))`.

## Repte

Guió `servei.sh NOM` que digui si un servei de systemd està actiu. Codis: 0 actiu, 1 inactiu, 2 mal ús.

??? success "Solució"
    ```bash
    #!/bin/bash
    (($# == 1)) || { echo "Ús: ${0##*/} SERVEI" >&2; exit 2; }
    if systemctl is-active --quiet -- "$1"; then
      echo "$1 està actiu"
    else
      echo "$1 no està actiu"; exit 1
    fi
    ```
