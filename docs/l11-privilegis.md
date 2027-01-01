# L11 · Privilegis i entorn

!!! abstract "En 1 minut"
    Quan un guió s'executa com a root, tot el que hereta de qui l'ha cridat és sospitós: el `PATH`, les variables i
    fins i tot les **funcions**. Fixa el `PATH`, fes servir `#!/bin/bash -p` i dona amb `sudo` permís per a **una ordre
    concreta**, no per a tot.

## Demo

<div class="demo" data-demo="l11-privilegis"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l11-privilegis.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l11-privilegis.txt"
        ```

## El començament d'un guió de root

```bash
#!/bin/bash -p
set -Eeuo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin
((EUID == 0)) || { echo "Cal executar-lo amb sudo" >&2; exit 1; }
```

| Porta | Qui la tanca |
| --- | --- |
| `PATH` manipulat | `export PATH=…` dins del guió, o `secure_path` de `sudo` |
| Funcions exportades (`export -f`) | `bash -p` |
| `BASH_ENV` | `bash -p` |
| `LD_PRELOAD` i altres | `sudo`, que neteja l'entorn |

`sudo` ja esborra gairebé tot l'entorn (`env_reset`) i posa un `PATH` fix. Però el mateix guió pot acabar cridat des de
`cron`, un servei o un altre programa: posa les defenses **dins del guió**.

## `sudo` amb el mínim permís

[![L'operador només pot executar un guió de root, sense arguments i amb l'entorn net](assets/images/sudo-minim.svg){ width="800" loading=lazy }](assets/images/sudo-minim.svg)

```bash
sudo visudo -f /etc/sudoers.d/copia
```
```text
# L'usuari «operador» només pot llançar aquesta còpia, sense arguments propis
operador ALL=(root) NOPASSWD: /usr/local/sbin/copia-etc.sh ""
```

- Les cometes buides `""` del final volen dir **sense arguments**. Si no hi són, n'admet qualsevol.
- No donis mai `sudo` sobre un editor, `less`, `find`, `tar`, `awk` o un intèrpret: tots poden obrir una shell.
- El guió i **totes** les carpetes fins a ell han de ser de root i no modificables per ningú més.

```bash
namei -l /usr/local/sbin/copia-etc.sh     # propietari i permisos de cada tram de la ruta
sudo -l -U operador                       # què pot fer
```

!!! info "Ubuntu 26.04 porta `sudo-rs`"
    És una reescriptura en Rust amb les mateixes ordres bàsiques i el mateix `/etc/sudoers`, però sense algunes
    opcions poc habituals. AlmaLinux 10 continua amb el `sudo` clàssic. Escriu regles senzilles i comprova-les amb
    `visudo -c` als dos sistemes. Compara també el `secure_path` de cada `/etc/sudoers`: si no inclou
    `/usr/local/sbin`, caldrà escriure la ruta sencera.

## SUID en guions: no

Linux **ignora** el bit SUID dels fitxers amb *shebang*, perquè és impossible fer-ho segur. Si en trobes un, algú ho ha
intentat. Les alternatives són `sudo` amb una regla concreta o un servei de systemd.

## Baixar privilegis

Si només una part necessita root, la resta que vagi amb un usuari sense permisos:

```bash
runuser -u nobody -- /usr/local/bin/processa.sh <"$entrada"
```

I per a tasques programades, deixa que systemd tanqui el guió en una capsa: `ProtectSystem=strict`, `PrivateTmp=yes`,
`NoNewPrivileges=yes`. Ho faràs al [lab 3](labs/lab3-copia.md).

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| Funciona a mà i no a `cron` | `cron` té un `PATH` curt i un altre directori | Fixa `PATH` i fes servir rutes absolutes |
| `sudo echo x > /etc/f` dona `Permission denied` | La redirecció la fa la teva shell, sense root | `echo x | sudo tee /etc/f >/dev/null` |
| `sudo: command not found` amb una eina de `/usr/local/sbin` | No és al `secure_path` | Ruta sencera |

## Comprova què has après

??? question "Fixar el `PATH` dins del guió, és suficient?"
    No. Una funció exportada amb el nom d'una ordre passa per davant del `PATH`, i `BASH_ENV` s'executa abans de la
    primera línia. `bash -p` tanca aquestes dues portes.

??? question "Per què és perillós donar `sudo` sobre `find`?"
    Perquè `find` pot executar ordres (`-exec`): és el mateix que donar una shell de root.

## Repte

Un company proposa `operador ALL=(root) NOPASSWD: /opt/eines/*.sh`. Digues dos problemes.

??? success "Solució"
    1. Si algú pot escriure a `/opt/eines`, hi posa un guió nou i és root.
    2. Admet qualsevol argument, i qualsevol guió que s'hi afegeixi en el futur, encara que no fos pensat per a això.

    Millor una línia per guió, amb la ruta sencera i els arguments tancats.
