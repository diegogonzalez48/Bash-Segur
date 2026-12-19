# L5 · Funcions i opcions

!!! abstract "En 1 minut"
    Un bon guió es comporta com qualsevol ordre de Linux: té `-h`, accepta opcions, comprova els arguments **abans de
    fer res** i acaba amb un codi correcte. Les funcions el parteixen en trossos que es poden llegir i provar.

## Demo

<div class="demo" data-demo="l05-opcions"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l05-opcions.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l05-opcions.txt"
        ```

## Funcions

```bash
espai_lliure() {                 # espai_lliure CARPETA → percentatge lliure
  local carpeta=$1 ocupat        # local: no surt de la funció
  ocupat=$(df --output=pcent -- "$carpeta" | tr -dc '0-9')
  echo $((100 - ocupat))         # la «resposta» va per la sortida
}

lliure=$(espai_lliure /var)
```

| Què | Com |
| --- | --- |
| Retornar un **valor** | `echo` a dins i `$(funció)` a fora |
| Retornar **èxit o error** | `return 0`, `return 1`, o el codi de l'última ordre |
| Variables | Sempre `local`; si no, es barregen amb les de la resta del guió |

!!! warning "`local x=$(ordre)` amaga l'error"
    El codi que queda és el de `local`, que sempre és 0. Declara primer i assigna després, com a l'exemple.

## Opcions amb `getopts`

A `getopts ':vl:h'`:

- cada lletra és una opció;
- els **dos punts darrere** d'una lletra (`l:`) diuen que necessita un valor, que queda a `$OPTARG`;
- els **dos punts del principi** fan que els errors els gestionis tu, amb els casos `:` i `*`.

Després del bucle, `shift $((OPTIND - 1))` treu les opcions, i `$1` ja és el primer argument de debò. `getopts`
també entén `--` com a final d'opcions. Només serveix per a opcions curtes; per a opcions llargues es fa un bucle amb
`case`, com el del [motor de les demos](annexos/demos.md).

## L'ordre correcte

```bash
principal() {
  llegeix_opcions "$@"     # 1. entendre què em demanen
  valida                   # 2. comprovar-ho tot, sense tocar res
  fes_la_feina             # 3. ara sí
}
principal "$@"
```

Posar-ho tot dins d'una funció que es crida a **l'última línia** té un avantatge de seguretat: si el fitxer arriba
tallat (una descàrrega a mitges), no s'executa res.

!!! danger "🔒 Seguretat: els arguments també són entrades"
    Una opció amb valor és un text que escriu un altre. A la demo, `-l` espera un número i algú hi posa una expressió
    amb codi amagat. La línia que el salva és aquesta, i ha d'anar **abans** de fer cap compte amb `$llindar`:

    ```bash
    [[ $llindar =~ ^[0-9]{1,3}$ ]] || { echo "Llindar no vàlid" >&2; exit 2; }
    ```

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `getopts` no veu les opcions | Van darrere dels arguments: `guio fitxer -v` | Opcions primer, o avisa-ho a l'ajuda |
| La segona crida a una funció amb `getopts` no fa res | `OPTIND` no s'ha reiniciat | `local OPTIND=1` dins de la funció |
| La funció canvia una variable de fora | Falta `local` | `local` a totes |

## Comprova què has après

??? question "Què vol dir cada `:` a `getopts ':o:f'`?"
    El primer activa la gestió pròpia d'errors. El segon diu que `-o` necessita un valor.

??? question "Com torna una funció un text? I un «sí o no»?"
    El text, per la sortida estàndard, i es recull amb `$(…)`. El «sí o no», amb el codi de sortida, i es mira amb `if`.

## Repte

Afegeix al guió de la demo l'opció `-q` (silenciós): no mostra res i només dona el codi de sortida.

??? success "Solució"
    Afegeix `q` a la cadena (`':vql:h'`), `q) silenci=1 ;;` al `case`, `silenci=0` al principi, i canvia el missatge
    final per `if ((!silenci)); then echo "$carpeta: $ocupat %"; fi`.
