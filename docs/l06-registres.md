# L6 · Textos i registres

!!! abstract "En 1 minut"
    Els registres són text. Amb quatre filtres units per canonades (`grep`, `cut` o `awk`, `sort` i `uniq -c`) pots
    respondre en segons les preguntes d'un incident: **qui**, **des d'on**, **quantes vegades** i **si ha entrat**.

## Demo

<div class="demo" data-demo="l06-registres"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l06-registres.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l06-registres.txt"
        ```

## Canonades i redireccions

| Símbol | Efecte |
| --- | --- |
| `a | b` | La sortida d'`a` és l'entrada de `b` |
| `> f`, `>> f` | Sortida a un fitxer: el substitueix, hi afegeix |
| `2> f`, `2>&1` | Errors a un fitxer, errors al mateix lloc que la sortida |
| `< f`, `<<< "text"` | Entrada des d'un fitxer, des d'un text |
| `<(ordre)` | El resultat d'una ordre com si fos un fitxer: `diff <(ls a) <(ls b)` |

## La caixa d'eines

| Eina | Per a què | Exemple |
| --- | --- | --- |
| `grep` | Triar línies | `grep -E 'error|fail' f` · `-F` text literal · `-v` inverteix · `-c` compta |
| `cut` | Triar columnes amb separador fix | `cut -d: -f1,3 /etc/passwd` |
| `awk` | Columnes, condicions i sumes | `awk -F: '$3 >= 1000 {print $1}' /etc/passwd` |
| `sed` | Substituir | `sed 's/vell/nou/g' f` · `-i` modifica el fitxer |
| `sort` / `uniq -c` | Ordenar / comptar repetits | `sort | uniq -c | sort -rn` |
| `tr` | Canviar o esborrar caràcters | `tr -d '\r'` |
| `jq` | JSON | `journalctl -o json -n 5 | jq -r .MESSAGE` |

La recepta del **rànquing** serveix per a tot: `… | sort | uniq -c | sort -rn | head`.

## Els registres als dos sistemes

=== "Ubuntu 26.04"

    ```bash
    sudo journalctl -u ssh --since today
    sudo tail -f /var/log/auth.log          # si rsyslog està instal·lat
    ```

=== "AlmaLinux 10"

    ```bash
    sudo journalctl -u sshd --since today
    sudo tail -f /var/log/secure
    ```

Als dos, des d'OpenSSH 9.8 els intents d'accés els registra el procés **`sshd-session`** i no `sshd`. Els filtres
antics que busquen `sshd[` ja no troben res:

```bash
sudo journalctl -t sshd-session --since '1 hour ago' | grep 'Failed password'
```

!!! danger "🔒 Seguretat: el registre l'escriu, en part, l'atacant"
    El nom d'usuari que surt a `Failed password for invalid user …` l'ha triat qui ataca. Algú pot intentar entrar amb
    l'usuari `x from 192.168.150.21 port 1 ssh2` perquè el teu filtre culpi **un altre equip**, i si el bloqueges
    automàticament, fas l'atac tu. Al [lab 2](labs/lab2-deteccio.md) escriuràs un detector que no cau a la trampa.

    I en mostrar un registre, vigila els codis d'escapament: `less` (sense `-r`) els ensenya en comptes
    d'executar-los; `cat`, no.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `uniq -c` repeteix línies | Només compta les que van **seguides** | `sort` abans |
| `sort` posa 10 abans que 9 | Ordena com a text | `sort -n` |
| `sed -i 's/a/b/' f > f` deixa el fitxer buit | `>` el buida abans de començar | Només `-i`, sense redirigir |
| `Binary file matches` | El registre té octets estranys | `grep -a` |

## Comprova què has après

??? question "Per què cal `sort` abans d'`uniq -c`?"
    Perquè `uniq` només compara cada línia amb l'anterior.

??? question "Una adreça té 200 fallades. Quina és la pregunta següent?"
    Si després hi ha un `Accepted` des de la mateixa adreça: la diferència entre un intent i un incident.

## Repte

Mostra els usuaris normals (UID entre 1000 i 59999) que poden iniciar sessió, amb el seu intèrpret.

??? success "Solució"
    ```bash
    awk -F: '$3 >= 1000 && $3 < 60000 && $7 !~ /(nologin|false)$/ {print $1, $7}' /etc/passwd
    ```
