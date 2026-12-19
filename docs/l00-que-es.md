# L0 · Què és Bash?

!!! abstract "En 1 minut"
    **Bash** és el programa que llegeix el que escrius al terminal i ho executa: un **intèrpret d'ordres** o
    *shell*. El mateix programa sap llegir les ordres d'un fitxer: això és un **guió** (*script*). Ubuntu 26.04 i
    AlmaLinux 10 porten Bash, però **no són iguals per dins**, i un bon guió ha de funcionar als dos.

## Demo

<div class="demo" data-demo="l00-dos-sistemes"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l00-dos-sistemes.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l00-dos-sistemes.txt"
        ```

## Bash, sh, dash… qui és qui

| Nom | Què és | On el trobes |
| --- | --- | --- |
| **bash** | L'intèrpret d'aquest curs, amb arrays, `[[ ]]` i expressions regulars | Als dos sistemes, a `/bin/bash` |
| **sh** | El nom de l'intèrpret POSIX, més senzill | Ubuntu: un enllaç a `dash`. AlmaLinux: un enllaç a `bash` |
| **dash** | Intèrpret petit i ràpid, sense les extensions de Bash | Ubuntu |

Per això, un guió que comença amb `#!/bin/sh` i fa servir `[[ ]]` **va bé a AlmaLinux i peta a Ubuntu**. Regla del
curs: si és Bash, digues-ho a la primera línia amb `#!/bin/bash`.

## Què canvia entre els dos sistemes

| Tema | Ubuntu 26.04 | AlmaLinux 10 | Què fer |
| --- | --- | --- | --- |
| Versió de Bash | 5.3 | 5.2 | No facis servir novetats de la 5.3, com `${ ordre; }` |
| `ls`, `cat`, `sort`… | Escrits en Rust (uutils) | GNU | Fes servir opcions habituals i no comparis el **text dels errors** |
| `awk` | `mawk` | `gawk` | Evita les funcions que només té `gawk` (`gensub`, `asort`) |
| Servei SSH | `ssh` | `sshd` | `systemctl list-units 'ssh*'` per saber-ho |
| Registre d'accessos | `/var/log/auth.log` | `/var/log/secure` | `journalctl` funciona igual als dos |
| Paquets | `apt` | `dnf` | Detecta-ho amb `/etc/os-release` |

```bash title="Saber on ets"
. /etc/os-release            # defineix ID, VERSION_ID, PRETTY_NAME…
case $ID in
  ubuntu)    echo "Faré servir apt" ;;
  almalinux) echo "Faré servir dnf" ;;
  *)         echo "Sistema no previst: $ID" >&2; exit 1 ;;
esac
```

!!! danger "🔒 Seguretat: per què comença aquí"
    Un guió d'administració s'executa amb molts permisos i sense ningú al davant. Els errors de portabilitat també
    són de seguretat: si la comprovació que havia d'aturar el guió falla perquè l'ordre no existeix, potser
    **continua igualment**.

## Prepara l'entorn

=== "Ubuntu 26.04"

    ```bash
    sudo apt update && sudo apt install -y shellcheck shfmt bats git
    ```

=== "AlmaLinux 10"

    ```bash
    sudo dnf install -y epel-release && sudo dnf install -y ShellCheck bats git
    ```

    `shfmt` no és a EPEL 10: per donar format als guions, fes-ho des d'Ubuntu.

## Quan NO fer servir Bash

Bash és perfecte per **enllaçar ordres** del sistema. Passa't a Python o PowerShell si el guió té més d'unes 200
línies, si ha de tractar JSON o XML complicats, o si necessita càlculs amb decimals.

## Comprova què has après

??? question "Per què un guió amb `#!/bin/sh` pot anar bé a AlmaLinux i malament a Ubuntu?"
    Perquè a AlmaLinux `sh` és Bash, i a Ubuntu és dash, que no té `[[ ]]`, arrays ni altres extensions.

??? question "Quina versió de Bash has de prendre com a mínim si el guió ha d'anar als dos?"
    La d'AlmaLinux 10, la 5.2. Escrivint per a la 5.2, també funcionarà a la 5.3.

??? question "Per què no s'ha de comprovar el text d'un missatge d'error?"
    Perquè canvia amb la implementació (GNU o uutils) i amb l'idioma. S'ha de mirar el **codi de sortida** ([L3](l03-condicions.md)).

## Repte

Escriu una sola ordre que digui `Rust` o `GNU` segons qui hagi escrit l'`ls` del sistema.

??? success "Solució"
    ```bash
    if ls --version | grep -q uutils; then echo Rust; else echo GNU; fi
    ```
