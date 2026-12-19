# L12 · Qualitat i confiança

!!! abstract "En 1 minut"
    Abans de posar un guió en producció: **ShellCheck** (errors coneguts), **proves** (fa el que ha de fer?) i **una
    persona que el llegeixi** (el que cap eina no veu). I abans d'executar un guió d'un altre: comprovar **d'on ve** i
    que **ningú l'ha canviat**.

## Demo

<div class="demo" data-demo="l12-confianca"></div>

??? example "La demo en text"
    === "Ubuntu 26.04"

        ```text
        --8<-- "docs/demos/ubuntu/l12-confianca.txt"
        ```

    === "AlmaLinux 10"

        ```text
        --8<-- "docs/demos/almalinux/l12-confianca.txt"
        ```

## ShellCheck

```bash
shellcheck guio.sh
```

Troba cometes oblidades, `cd` sense comprovar, condicions que sempre són certes… Cada avís té un codi (`SC2086`) amb
una pàgina que l'explica. Si un avís no és un problema, es desactiva **amb el motiu**:

```bash
# shellcheck disable=SC2029  # volem que la variable s'expandeixi aquí, no al servidor
```

!!! warning "Sense avisos no vol dir segur"
    Hem passat ShellCheck 0.11 pel guió insegur del [lab 4](labs/lab4-porpra.md). Troba les cometes que falten i el
    `cd` sense comprovar. **No diu res** de l'`eval` amb dades de l'usuari, de la injecció aritmètica, de la clau
    escrita al codi ni del fitxer fix a `/tmp`. Aquests els ha de trobar una persona.

## Format: `shfmt`

```bash
shfmt -i 2 -ci -d guio.sh      # -d: mostra les diferències; -w: les aplica
```

Només és als paquets d'Ubuntu. Amb tot l'equip fent servir el mateix format, els canvis a Git són més fàcils de revisar.

## Proves amb Bats

```bash title="proves/copia.bats"
--8<-- "proves/copia.bats"
```

```text
$ bats proves/
ok 1 fa una còpia que es pot restaurar
ok 2 detecta una còpia alterada
ok 3 rebutja un nombre de còpies amb codi amagat
```

Fixa't que es prova **també l'atac**. Un error de seguretat arreglat sense prova torna a aparèixer.

## Executar guions d'altri

`curl https://…/instala.sh | bash` executa codi sense mirar-lo i, si la connexió es talla, **el que n'hagi arribat**.
La manera correcta:

```bash
curl --proto '=https' -fsSLo instala.sh https://exemple.cat/instala.sh
curl --proto '=https' -fsSLo SHA256SUMS https://exemple.cat/SHA256SUMS
sha256sum --ignore-missing -c SHA256SUMS && less instala.sh      # comprova i llegeix
bash instala.sh                                                   # com a usuari, si pot ser
```

| Comprovació | Què garanteix |
| --- | --- |
| HTTPS | Que parles amb aquell servidor |
| SHA-256 del mateix lloc | Que no s'ha corromput. **No** protegeix si han atacat el servidor |
| Signatura (GPG, Sigstore) amb la clau obtinguda per una altra via | Que ho ha publicat l'autor |
| Paquet del sistema (`apt`, `dnf`) | Signatura, actualitzacions i desinstal·lació. **La primera opció** |

!!! danger "🔒 Seguretat: els guions de CI també són producció"
    Un guió que s'executa a GitHub Actions té accés als secrets del repositori. No hi enganxis mai el títol d'una
    incidència o el nom d'una branca dins d'un `run:`; passa'ls per una variable d'entorn. És la mateixa injecció de la
    [L8](l08-injeccio.md).

## Llista de comprovació abans de publicar

- [ ] `#!/bin/bash` (amb `-p` si s'executa amb privilegis) i capçalera amb què fa i com es crida
- [ ] `set -Eeuo pipefail`, `umask 077` i `PATH` fix
- [ ] Totes les variables entre cometes i `--` abans dels noms de fitxer
- [ ] Cada entrada validada amb una llista d'acceptats, **abans** de qualsevol comparació numèrica
- [ ] Cap `eval`, cap nom fix a `/tmp`, cap secret al codi ni als arguments
- [ ] `trap … EXIT` que neteja, i codis de sortida documentats
- [ ] ShellCheck net i proves passades a Ubuntu i a AlmaLinux
- [ ] Una altra persona l'ha llegit

## Comprova què has après

??? question "El web que ofereix el guió també ofereix el SHA-256. De què et protegeix?"
    D'una descàrrega malmesa. Si algú controla el servidor, canvia els dos fitxers. Cal una signatura.

??? question "Per què val la pena posar el codi dins d'una funció que es crida a l'última línia?"
    Perquè si el fitxer arriba tallat, la crida no hi és i no s'executa res.

## Repte

Passa ShellCheck per un guió teu antic. Tria un avís, llegeix-ne la pàgina i explica'l a classe amb un exemple que
falli.
