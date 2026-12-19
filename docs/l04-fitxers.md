# L4 · Bucles, fitxers i arrays

!!! abstract "En 1 minut"
    Un nom de fitxer de Linux pot tenir espais, accents i fins i tot **salts de línia**. Per això no es recorren
    mai amb `$(ls)`: es fa amb un comodí (`./*.txt`) o amb `find … -print0`. Per desar llistes, **arrays**.

## Demo

<div class="demo" data-demo="l04-fitxers"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l04-fitxers.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l04-fitxers.txt"
        ```

## Els bucles

```bash
for servidor in alma01 ubu01 dc01; do ping -c1 -W1 "$servidor"; done   # una llista
for ((i = 1; i <= 5; i++)); do echo "Intent $i"; done                   # comptar
while read -r linia; do echo "$linia"; done < fitxer.txt                # línies d'un fitxer
until ping -c1 -W1 ubu01 >/dev/null; do sleep 2; done                   # fins que funcioni
```

`break` surt del bucle i `continue` passa a la volta següent.

## Recórrer fitxers

=== "Una carpeta"

    ```bash
    shopt -s nullglob                 # si no n'hi ha cap, zero voltes
    for f in ./*.log; do
      gzip -- "$f"
    done
    ```

=== "Carpetes i subcarpetes"

    ```bash
    while IFS= read -r -d '' f; do
      printf '%q\n' "$f"
    done < <(find /srv -type f -name '*.log' -print0)
    ```

=== "Una ordre per a tots"

    ```bash
    find /srv -type f -name '*.log' -mtime +30 -exec gzip -- {} +
    ```

| Part | Per què hi és |
| --- | --- |
| `IFS=` | No treu els espais del principi i del final |
| `-r` | La barra invertida és un caràcter normal |
| `-d ''` i `-print0` | Separa pel caràcter nul, l'únic que un nom no pot tenir |
| `< <(…)` | El bucle no queda dins d'una canonada, i les variables que hi canvies es conserven |

## Arrays

```bash
servidors=(alma01 ubu01 dc01)
servidors+=(fw01)                         # afegir
echo "${servidors[0]}"                    # el primer
echo "${#servidors[@]}"                   # quants
for s in "${servidors[@]}"; do …; done    # tots, sencers

declare -A port=([ssh]=22 [web]=443)      # associatiu: clau i valor
for servei in "${!port[@]}"; do echo "$servei: ${port[$servei]}"; done
```

!!! tip "Arrays per construir ordres"
    Si una ordre té opcions que depenen del cas, posa-les en un array i no en un text:

    ```bash
    opcions=(-a --delete)
    if ((prova)); then opcions+=(--dry-run); fi
    rsync "${opcions[@]}" -- "$origen/" "$desti/"
    ```

!!! danger "🔒 Seguretat: els noms els tria un altre"
    En una carpeta on escriuen usuaris, els noms dels fitxers són **dades hostils**:

    - Comença els comodins per `./`: `./*` converteix un fitxer `-rf` en `./-rf`, que ja no és una opció.
    - Posa `--` abans dels noms: `rm -- "$f"`.
    - Mostra'ls amb `printf '%q\n'`: un nom amb codis d'escapament pot amagar text al teu terminal.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| El bucle fa una volta amb `*.log` literal | No hi ha cap fitxer que coincideixi | `shopt -s nullglob` |
| El comptador val 0 en sortir del bucle | `ordre | while …` s'executa en una subshell | `while …; done < <(ordre)` |
| Es perd l'última línia | El fitxer no acaba amb salt de línia | `while read -r l || [[ -n $l ]]` |
| Un `ssh` dins del bucle només fa la primera volta | `ssh` es menja l'entrada del bucle | `ssh -n …` |

## Comprova què has après

??? question "Per què `for f in $(ls)` és incorrecte encara que avui funcioni?"
    Perquè parteix els noms pels espais i expandeix comodins. Funcionarà fins que algú creï un fitxer amb un espai.

??? question "Entre cometes dobles, quina diferència hi ha entre `${a[@]}` i `${a[*]}`?"
    `@` dona cada element per separat; `*` els enganxa tots en un sol text.

## Repte

Compta quants fitxers de més d'1 MB hi ha a `/var/log` i quin és el més gran, amb noms de qualsevol mena.

??? success "Solució"
    ```bash
    max=0 nom='' n=0
    while IFS= read -r -d '' f; do
      mida=$(stat -c %s -- "$f")
      n=$((n + 1))
      if ((mida > max)); then max=$mida nom=$f; fi
    done < <(find /var/log -type f -size +1M -print0 2>/dev/null)
    printf '%s fitxers; el més gran: %q (%s octets)\n' "$n" "$nom" "$max"
    ```
    `-size +1M` arrodoneix cap amunt: vol dir «més d'1 MiB».
