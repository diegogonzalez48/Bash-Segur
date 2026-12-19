# L10 · Secrets

!!! abstract "En 1 minut"
    Una contrasenya s'escapa per cinc llocs: **els arguments** (els veu tothom amb `ps`), **l'historial**, **el codi
    font**, **els registres** i **l'entorn**. El lloc bo és un fitxer amb permisos 600, fora del repositori, o un
    gestor de credencials com el de systemd.

## Demo

<div class="demo" data-demo="l10-secrets"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l10-secrets.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l10-secrets.txt"
        ```

## On no ha d'anar mai

| Lloc | Qui la veu |
| --- | --- |
| `eina --password=…` | Qualsevol usuari de l'equip, amb `ps aux` |
| `CLAU="…"` dins del guió | Qui pugui llegir el guió, i tot l'historial de Git |
| `export CLAU=…` | Tots els processos fills, i els bolcats d'errors |
| `echo "$CLAU"`, `set -x` | Qui llegeixi el registre |
| `history` | Qui entri al teu compte |

## On sí

=== "Demanar-la"

    ```bash
    read -rsp 'Contrasenya: ' clau; echo
    ```
    `-s` no la mostra i `-r` respecta les barres invertides.

=== "Fitxer 600"

    ```bash
    sudo install -m 600 /dev/null /etc/copia/clau    # neix buit i amb els permisos bons
    sudoedit /etc/copia/clau
    ```
    ```bash
    clau=$(</etc/copia/clau)
    ```

=== "Credencials de systemd"

    Per a guions que s'executen com a servei. El fitxer queda **xifrat** amb una clau d'aquest equip (i amb el TPM, si
    n'hi ha):

    ```bash
    sudo systemd-creds encrypt --name=clau - /etc/credstore.encrypted/clau
    ```
    ```ini
    [Service]
    LoadCredentialEncrypted=clau
    ExecStart=/usr/local/sbin/copia.sh
    ```
    ```bash
    clau=$(<"$CREDENTIALS_DIRECTORY/clau")     # només existeix mentre el servei funciona
    ```

## Passar-la a una altra ordre

La majoria d'eines tenen una manera de llegir el secret d'un fitxer o de l'entrada:

```bash
curl --config /etc/copia/curl.conf https://api.empresa.lab/   # user = "copia:…" dins del fitxer 600
openssl enc -aes-256-cbc -pbkdf2 -pass file:/etc/copia/clau -in a -out b
printf '%s' "$clau" | cryptsetup open --key-file - /dev/sdb1 dades
```

`printf` i `echo` són ordres **internes** de Bash: no creen cap procés, i el secret no surt a `ps`.

!!! danger "🔒 Seguretat: si una clau ha arribat a Git, està cremada"
    Esborrar-la en un *commit* nou no serveix: queda a l'historial, i hi ha robots que la troben en minuts. L'ordre
    correcte és: **1)** canviar la clau al servei, **2)** treure-la del codi, **3)** mirar si algú l'ha fet servir.
    Activa el *secret scanning* del repositori i afegeix els fitxers de claus al `.gitignore`.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| La clau no funciona i sembla correcta | El fitxer té un salt de línia al final | `$(<fitxer)` el treu; amb `--key-file`, crea'l amb `printf '%s'` |
| La contrasenya surt al registre de CI | `set -x` o `bash -x` | `set +x` al voltant del tros |
| `Permission denied` al servei | El servei no s'executa com a root | `LoadCredential=` en comptes d'un fitxer 600 |

## Comprova què has après

??? question "Per què una variable d'entorn és millor que un argument, però no és l'ideal?"
    `/proc/PID/environ` només el llegeixen el mateix usuari i root, però l'hereten tots els processos fills.

??? question "Què hi ha de dolent a crear el fitxer de la clau amb `echo` i fer després `chmod 600`?"
    Durant un instant el fitxer és llegible per a tothom. Cal `umask 077` abans.

## Repte

Fes un guió que generi una contrasenya de 20 caràcters, la desi en un fitxer 600 que no existia i no la mostri.

??? success "Solució"
    ```bash
    #!/bin/bash
    set -euo pipefail
    umask 077
    set -C                                   # falla si el fitxer ja existeix
    head -c 256 /dev/urandom | base64 -w0 | tr -dc 'A-Za-z0-9' | cut -c1-20 >"${1:?Cal un fitxer}"
    echo "Desada a $1"
    ```
    `$RANDOM` no serveix per a contrasenyes: és previsible.
