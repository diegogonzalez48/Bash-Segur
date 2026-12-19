# L8 · Injecció i entrades hostils

!!! abstract "En 1 minut"
    Hi ha **injecció** quan un text que ve de fora (un argument, un formulari, un nom de fitxer, una línia de registre)
    acaba **executant-se com a codi**. A Bash n'hi ha prou amb un `eval`, amb una variable sense cometes o, i això
    sorprèn tothom, amb una simple comparació de números. La defensa és sempre la mateixa: **validar abans** i **no
    barrejar mai dades i codi**.

## Demo

<div class="demo" data-demo="l08-injeccio"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l08-injeccio.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l08-injeccio.txt"
        ```

## Les cinc portes d'entrada

| # | Porta | Exemple vulnerable | Alternativa |
| --- | --- | --- | --- |
| 1 | Tornar a interpretar un text | `eval "$ordre"`, `bash -c "ls $x"` | Arrays: `"${ordre[@]}"`; arguments: `bash -c 'ls -- "$1"' _ "$x"` |
| 2 | Aritmètica | `(( x > 5 ))`, `[[ $x -gt 5 ]]`, `${a[$x]}` | Validar que és un número **abans** |
| 3 | Opcions disfressades | `rm $f` amb un fitxer `-rf` | `rm -- "$f"`, `./*` |
| 4 | Un altre intèrpret | `ssh srv "cat $f"`, `awk "/$x/"`, `sed "s/a/$x/"`, SQL | `awk -v x="$x"`, `${f@Q}` amb SSH, consultes amb paràmetres |
| 5 | Rutes | `cat "dades/$nom"` amb `../../etc/passwd` | Llista d'acceptats, o `realpath` i comprovar on cau |

## La porta 2, a poc a poc

```bash
x='a[$(id)]'
[[ $x -gt 5 ]]        # executa id!
```

`-gt` avalua els dos costats com a **expressions aritmètiques**. Una expressió pot contenir un element d'un array,
`a[…]`, i Bash calcula l'índex… executant el `$(id)`. Les cometes **no ho eviten**, i passa igual a Bash 5.2 i 5.3.
També afecta `$(( ))`, `let`, `declare -i`, `printf -v` i `test -v`.

[ShellCheck](l12-confianca.md) **no avisa** d'aquest problema. L'has de trobar tu.

## Validar: dir què s'accepta

```bash
es_enter()  { [[ $1 =~ ^[0-9]{1,9}$ ]]; }
es_nom()    { [[ $1 =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; }      # usuari de Linux
es_equip()  { [[ $1 =~ ^[A-Za-z0-9]([A-Za-z0-9.-]{0,252}[A-Za-z0-9])?$ ]]; }

es_enter "$1" || { echo "Cal un número" >&2; exit 2; }
dies=$((10#$1))                                             # 10#: «08» no és octal
```

| Bona pràctica | Per què |
| --- | --- |
| **Llista d'acceptats**, no de prohibits | Sempre hi ha un caràcter en què no has pensat |
| Ancorar amb `^` i `$` | Sense, `x[$(id)]5` conté un número i passa |
| Limitar la llargada | Un número de 30 xifres desborda i surt negatiu |
| Rebutjar, no «netejar» | Treure caràcters pot crear un altre text perillós |
| `LC_ALL=C.UTF-8` | Els rangs com `[a-z]` es comporten igual a tot arreu |

## Rutes que no s'escapen

```bash
base=$(realpath -e -- /srv/dades)
ruta=$(realpath -e -- "$base/$1") || exit 1
[[ $ruta == "$base"/* ]] || { echo "Fora de la carpeta" >&2; exit 1; }
```

!!! danger "🔒 Seguretat: un cas real"
    El 2014, **Shellshock** (CVE-2014-6271) permetia executar ordres a servidors web posant codi en una capçalera
    HTTP: Bash interpretava variables d'entorn com a funcions. Està arreglat, però la lliçó continua: **l'entorn també
    és una entrada** ([L11](l11-privilegis.md)).

## Errors típics

| Excusa | Realitat |
| --- | --- |
| «Ja he posat cometes» | No protegeixen dins d'`eval`, de l'aritmètica ni d'una ordre remota |
| «Només l'executo jo» | Fins que algú el crida des d'una web, un `cron` o un formulari |
| «Trec els `;`» | Queden `|`, `&`, `$( )`, `` ` ``, el salt de línia… |

## Comprova què has après

??? question "Busques amb `grep` un text que ve de fora, amb cometes i `--`. Per què encara pot donar sorpreses?"
    Perquè `grep` el llegeix com una expressió regular: un `.` coincideix amb qualsevol caràcter. Per a text literal, `grep -F -e "$x"`.

??? question "Quina línia arregla `[[ $1 -ge 18 ]]`?"
    Una validació abans: `[[ $1 =~ ^[0-9]{1,3}$ ]] || exit 2`.

??? question "Com passes una variable a `awk` de manera segura?"
    Amb `ENVIRON` o `awk -v x="$x" '$1 == x'`, i el programa entre cometes simples. Mai enganxada dins del programa.
    (`-v` interpreta les barres invertides; `ENVIRON`, no.)

## Repte

Aquest guió rep un nom d'usuari i un nombre de dies. Troba-hi tres forats i reescriu-lo.

```bash
#!/bin/bash
if [[ $2 -gt 365 ]]; then echo "Massa"; exit; fi
eval "find /home/$1 -mtime -$2 -type f"
```

??? success "Solució"
    Forats: aritmètica amb `$2`, `eval` amb tots dos, i ruta amb `../` a `$1`.

    ```bash
    #!/bin/bash
    set -euo pipefail
    [[ ${1:-} =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || { echo "Usuari no vàlid" >&2; exit 2; }
    [[ ${2:-} =~ ^[0-9]{1,3}$ ]] || { echo "Dies no vàlids" >&2; exit 2; }
    ((10#$2 <= 365)) || { echo "Massa dies" >&2; exit 2; }
    find "/home/$1" -mtime "-$2" -type f
    ```
