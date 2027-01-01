# L2 · Variables i cometes

!!! abstract "En 1 minut"
    Quan Bash troba `$VAR` **sense cometes**, fa dues coses que no esperes: **parteix** el valor pels espais i
    **expandeix** els comodins. Posa sempre les variables entre cometes dobles: `"$VAR"`. És la regla que més
    errors i més forats evita.

## Demo

<div class="demo" data-demo="l02-cometes"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l02-cometes.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l02-cometes.txt"
        ```

## Crear i fer servir variables

[![Sense cometes, informe final.txt són dos arguments; amb cometes, un](assets/images/cometes.svg){ width="800" loading=lazy }](assets/images/cometes.svg)

```bash
nom="Anna Puig"              # sense espais al voltant de l'=
echo "Hola, $nom"
echo "Fitxer: ${nom}_2026"   # les claus marquen on acaba el nom de la variable
avui=$(date +%F)             # el resultat d'una ordre
total=$((3 * 7))             # aritmètica amb enters
readonly CARPETA=/srv/dades  # no es podrà canviar
export LC_ALL=C.UTF-8        # també la veuran els programes que executis
```

## Quines cometes?

| Escrius | Què en fa Bash | Quan |
| --- | --- | --- |
| `"$nom"` | Substitueix la variable i **no** parteix res | Gairebé sempre |
| `'$nom'` | Res: el text tal com és | Textos fixos, expressions d'`awk` i `sed` |
| `$nom` | Substitueix, parteix pels espais i expandeix `*` i `?` | Gairebé mai |
| `$'a\nb'` | Interpreta `\n`, `\t`… | Caràcters especials |

## Valors per defecte i obligatoris

| Expressió | Si `VAR` és buida o no existeix |
| --- | --- |
| `${VAR:-valor}` | Dona `valor` |
| `${VAR:=valor}` | Dona `valor` i, a més, l'assigna |
| `${VAR:?missatge}` | **Atura el guió** amb el missatge |

I per treure trossos d'un text sense cridar cap programa:

```bash
ruta=/srv/web/index.html
echo "${ruta##*/}"      # index.html    treu tot fins a l'última /
echo "${ruta%/*}"       # /srv/web      treu des de l'última /
echo "${ruta%.html}"    # /srv/web/index
echo "${#ruta}"         # 19            llargada
echo "${ruta//web/app}" # /srv/app/index.html
```

!!! danger "🔒 Seguretat: la variable buida"
    `rm -rf $CARPETA/*` amb `CARPETA` buida és `rm -rf /*`. Ha passat en programes molt coneguts. Dues defenses, i
    fes-les servir totes dues:

    ```bash
    set -u                                        # error si una variable no existeix (L7)
    rm -rf -- "${CARPETA:?no pot ser buida}"/*    # error si existeix però és buida
    ```

    El `--` diu «aquí s'acaben les opcions»: així un fitxer que es digui `-rf` és només un fitxer.

## Errors típics

| Missatge o símptoma | Causa | Solució |
| --- | --- | --- |
| `nom: command not found` | Espais: `nom = "Anna"` | `nom="Anna"` |
| El text surt amb noms de fitxers pel mig | `echo $MISSATGE` amb un `*` a dins | `echo "$MISSATGE"` |
| `too many arguments` | `[ -f $F ]` amb espais al nom | `[[ -f $F ]]` |
| No substitueix la variable | Cometes simples | Cometes dobles |

## Comprova què has après

??? question "Si `F` val «informe final.pdf», quants arguments rep `rm` amb `rm $F`?"
    Dos: `informe` i `final.pdf`. Amb `rm -- "$F"` en rep un.

??? question "Quina diferència hi ha entre `${X:-/tmp}` i `${X:?falta X}`?"
    El primer continua amb `/tmp`; el segon atura el guió. Per esborrar o sobreescriure, sempre el segon.

??? question "Cal posar cometes a `x=$y`?"
    No, en una assignació simple Bash no parteix el valor. Però posar-les no fa mal i t'estalvia pensar-hi.

## Repte

Donada `f="/home/anna/Les meves notes.txt"`, mostra només `Les meves notes` sense fer servir cap programa extern.

??? success "Solució"
    ```bash
    nom=${f##*/}          # Les meves notes.txt
    echo "${nom%.*}"      # Les meves notes
    ```
