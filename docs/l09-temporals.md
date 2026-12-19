# L9 · Temporals, permisos i curses

!!! abstract "En 1 minut"
    `/tmp` és una carpeta on **tothom pot escriure**. Si el teu guió hi fa servir un nom fix, un altre usuari pot
    posar-hi abans un enllaç i fer que **tu** sobreescriguis un fitxer teu. La solució és `mktemp`. I si el guió es pot
    executar dues vegades alhora, `flock`.

## Demo

<div class="demo" data-demo="l09-temporals"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l09-temporals.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l09-temporals.txt"
        ```

## `mktemp`: sempre

```bash
umask 077
TEMPORAL=$(mktemp -d)                        # carpeta 700 amb nom aleatori
trap 'rm -rf -- "$TEMPORAL"' EXIT
sort dades.txt >"$TEMPORAL/ordenat"
```

Amb una carpeta temporal pròpia, a dins ja pots fer servir noms normals: ningú més no hi pot entrar.

## Què fa el nucli per tu (i què no)

Els dos sistemes activen `fs.protected_symlinks`: en carpetes com `/tmp` (amb el bit *sticky*), el nucli **no segueix
enllaços** creats per un altre usuari. Comprova-ho:

```bash
sysctl fs.protected_symlinks fs.protected_hardlinks fs.protected_regular
```

És una segona barrera. No protegeix carpetes compartides sense *sticky*, com la de la demo, ni evita que un altre
usuari creï el fitxer abans que tu i en llegeixi el contingut.

## Permisos amb què neixen els fitxers

| `umask` | Fitxers | Carpetes | Quan |
| --- | --- | --- | --- |
| `022` | 644 | 755 | Contingut públic |
| `027` | 640 | 750 | Compartit amb el grup |
| `077` | 600 | 700 | Guions d'administració, còpies, secrets |

Posar `umask 077` al principi és millor que fer `chmod 600` després: entre la creació i el `chmod` hi ha un instant
en què el fitxer és llegible.

## Curses: comprovar i després fer (TOCTOU)

```bash
# MALAMENT: entre la comprovació i l'escriptura, algú pot crear el fitxer o un enllaç
[[ -e $f ]] || echo "$dades" >"$f"

# BÉ: la comprovació i la creació són una sola operació
(set -C; echo "$dades" >"$f") 2>/dev/null || echo "Ja existia" >&2
```

| Necessitat | Operació atòmica |
| --- | --- |
| Crear només si no existeix | `set -C` i `>`, o `mkdir` (falla si ja hi és) |
| Substituir un fitxer sense que ningú el vegi a mitges | Escriure en un temporal **a la mateixa carpeta** i `mv` |
| Un sol procés alhora | `flock` |

```bash
exec 9>/run/lock/copia.lock
flock -n 9 || { echo "Ja n'hi ha una en marxa" >&2; exit 3; }
```

El bloqueig desapareix sol quan el procés acaba, encara que sigui amb `kill -9`. Un fitxer `.pid` fet a mà, no.

!!! danger "🔒 Seguretat: per què importa tant amb root"
    Si el guió l'executa root, l'enllaç pot apuntar a `/etc/shadow` o a `/etc/cron.d/x`. Un informe temporal es
    converteix en una **escalada de privilegis**. L'amenaça no és teòrica: Ubuntu 26.04 encara porta `cp`, `mv` i `rm`
    de GNU perquè les versions noves en Rust tenien problemes d'aquest tipus per resoldre.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `cannot overwrite existing file` | `set -C` actiu | Si el vols substituir de debò, `>|` |
| `mv` no és atòmic | Origen i destí en particions diferents | `mktemp` a la carpeta de destí |
| `/tmp` ple de restes | Falta el `trap … EXIT` | [L7](l07-errors.md) |

## Comprova què has après

??? question "Per què `/tmp/informe.$$` no és segur?"
    `$$` és el PID, que és visible i previsible. Un atacant pot crear enllaços per a tots els PID possibles.

??? question "Què garanteix escriure en un temporal i després fer `mv` dins de la mateixa partició?"
    Que qui llegeixi el fitxer veurà la versió vella sencera o la nova sencera, mai una de tallada.

## Repte

Un guió afegeix línies a `/srv/llista.txt` i de vegades s'executa dues vegades alhora i les barreja. Arregla-ho.

??? success "Solució"
    ```bash
    {
      flock 9
      printf '%s\n' "$linia" >&9
    } 9>>/srv/llista.txt
    ```
    `flock` sense `-n` espera el torn.
