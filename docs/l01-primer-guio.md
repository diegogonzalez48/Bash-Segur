# L1 · El primer guió

!!! abstract "En 1 minut"
    Un guió necessita tres coses: una primera línia que diu **qui l'ha de llegir** (`#!/bin/bash`), el **permís
    d'execució** (`chmod`) i que li diguis **on és** (`./guio.sh`). Aquesta tercera sembla una nosa i és una
    protecció.

## Demo

<div class="demo" data-demo="l01-primer-guio"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l01-primer-guio.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l01-primer-guio.txt"
        ```

## Les parts d'un guió

```bash
#!/bin/bash
# copia-web.sh — copia la web al servidor de proves     ← què fa
# Ús: copia-web.sh CARPETA                              ← com es crida
echo "Copiant $1…"
```

| Element | Què fa |
| --- | --- |
| `#!/bin/bash` (*shebang*) | Diu al nucli quin intèrpret ha d'obrir el fitxer. Ha de ser la primera línia, sense res al davant |
| `#` | Comentari. Explica el **perquè**; el què ja es veu al codi |
| `$1`, `$2`… | Arguments que es passen en cridar-lo. `$#` és quants n'hi ha, i `"$@"`, tots |

!!! tip "`#!/bin/bash` o `#!/usr/bin/env bash`?"
    `env` busca Bash al `PATH`: és còmode en equips on Bash no és a `/bin`. En un guió d'administració preferim la
    ruta fixa, perquè qui controla el `PATH` controlaria quin Bash s'executa ([L11](l11-privilegis.md)).

## Tres maneres d'executar-lo

| Ordre | Què passa |
| --- | --- |
| `./guio.sh` | Procés nou. Cal permís d'execució i es respecta el *shebang* |
| `bash guio.sh` | Procés nou. No cal el permís d'execució i **s'ignora** el *shebang* |
| `source guio.sh` o `. guio.sh` | **Dins de la teva shell**: les variables es queden, i un `exit` et tanca el terminal |

## Permisos

| Mode | Qui pot què | Quan |
| --- | --- | --- |
| `700` | Només tu | Guions personals |
| `750` | Tu tot; el teu grup llegeix i executa | Guions d'equip |
| `755` | Tothom llegeix i executa, només tu modifiques | Eines a `/usr/local/bin` |
| `777` | Tothom el pot **modificar** | Mai |

!!! danger "🔒 Seguretat: tres hàbits"
    1. **No posis mai `.` al `PATH`**. Com es veu a la demo, n'hi ha prou amb un fitxer anomenat `ls` en una
       carpeta compartida perquè executis el codi d'un altre.
    2. **Un guió que executa root només l'ha de poder modificar root**. Si un usuari el pot editar, ja és root.
       Comprova també la carpeta: qui hi pot escriure, pot canviar el fitxer per un altre.
    3. **Vigila l'historial**. El que escrius queda a `~/.bash_history`. Un espai al davant amaga l'ordre a Ubuntu
       (`HISTCONTROL=ignoreboth`), però **no a AlmaLinux 10**, que per defecte porta `ignoredups`:

        ```bash
        echo "$HISTCONTROL"
        echo 'HISTCONTROL=ignoreboth' >> ~/.bashrc     # ara sí, als dos sistemes
        ```

## Errors típics

| Missatge | Causa | Solució |
| --- | --- | --- |
| `Permission denied` | Falta el permís d'execució (o la partició està muntada amb `noexec`) | `chmod 750 guio.sh` |
| `command not found` | La carpeta no és al `PATH` | `./guio.sh` |
| `/bin/bash^M: bad interpreter` o `cannot execute: required file not found` | El fitxer ve de Windows, amb finals de línia CRLF | `sed -i 's/\r$//' guio.sh` |
| `syntax error: unexpected end of file` | Falta un `fi`, un `done` o unes cometes | `bash -n guio.sh` diu on |

## Comprova què has après

??? question "Per què `hola.sh` dona «command not found» si el fitxer és a la carpeta actual?"
    Perquè Bash només busca a les carpetes del `PATH`, i la carpeta actual no hi és (a propòsit).

??? question "Quina diferència hi ha entre `./guio.sh` i `source guio.sh`?"
    El primer crea un procés nou; el segon executa les ordres dins de la teva shell, i pot canviar-ne les
    variables, la carpeta o tancar-la.

??? question "Un guió de root és a `/opt/eines/` amb mode 755, però la carpeta té 777. Hi ha problema?"
    Sí: qualsevol usuari pot esborrar el fitxer i posar-ne un altre amb el mateix nom.

## Repte

Fes un guió `qui.sh` que mostri l'usuari, l'equip i la data, i instal·la'l perquè el pugui executar tothom des de
qualsevol carpeta, però només el pugui modificar root.

??? success "Solució"
    ```bash
    cat > qui.sh <<'FI'
    #!/bin/bash
    echo "$(whoami) a $(uname -n), $(date '+%F %T')"
    FI
    sudo install -o root -g root -m 755 qui.sh /usr/local/bin/qui.sh
    ```
    `install` copia i posa propietari i permisos d'una sola vegada.
