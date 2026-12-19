# Bash segur

Aprèn **Bash** de zero fins a escriure guions d'administració que es poden posar en producció, amb la
**seguretat des del primer guió**. Tot s'ha executat de debò als dos sistemes LTS del laboratori:
**Ubuntu 26.04 LTS** i **AlmaLinux 10**. CFGS ASIX, perfil professional en ciberseguretat. Curs 2026-27.

!!! abstract "En 1 minut"
    Un guió de Bash és una llista d'ordres que el sistema executa per tu, sovint com a **root** i de matinada,
    quan ningú no mira. Si està mal escrit, un espai de més esborra una carpeta, i un text amb mala intenció
    es converteix en una ordre. Aquí veuràs com passa, en directe, i com s'evita.

## Així comença: un bug de debò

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

## Com funciona cada lliçó

| Bloc | Per a què serveix |
| --- | --- |
| **En 1 minut** | La idea principal |
| **Demo** ▶ | Les ordres gravades, amb pestanya per a cada sistema. Es pot aturar i copiar el text |
| **🔒 Seguretat** | El que un atacant aprofitaria i com evitar-ho |
| **Errors típics** | Els problemes que es troba tothom |
| **Comprova què has après** | Preguntes curtes amb la resposta amagada |
| **Repte** | Un exercici amb solució |

Les demos també les pots executar al teu equip, pas a pas ([annex D](annexos/demos.md)):

```bash
git clone https://github.com/diegogonzalez48/Bash-Segur.git
cd Bash-Segur/exemples/demos
./demo.sh l02
```

## Ruta d'aprenentatge

| Bloc | Lliçó | Aprendràs a… | Temps |
| --- | --- | --- | --- |
| 1 · Primeres passes | [L0 · Què és Bash?](l00-que-es.md) | Saber què canvia entre Ubuntu i AlmaLinux | 30 min |
| | [L1 · El primer guió](l01-primer-guio.md) | Escriure, donar permís i executar un guió | 45 min |
| | [L2 · Variables i cometes](l02-cometes.md) | Evitar el bug número 1 de Bash | 60 min |
| | [L3 · Condicions i codis](l03-condicions.md) | Prendre decisions i denegar per defecte | 60 min |
| | [L4 · Bucles, fitxers i arrays](l04-fitxers.md) | Recórrer fitxers amb qualsevol nom | 60 min |
| | [L5 · Funcions i opcions](l05-opcions.md) | Fer guions que es comporten com ordres | 60 min |
| 2 · Guions que aguanten | [L6 · Textos i registres](l06-registres.md) | Investigar un registre amb canonades | 60 min |
| | [L7 · Errors](l07-errors.md) | Aturar-se a temps i netejar sempre | 60 min |
| 3 · Ciberseguretat | [L8 · Injecció](l08-injeccio.md) | Impedir que una dada es torni codi | 90 min |
| | [L9 · Temporals i curses](l09-temporals.md) | Fitxers que ningú no et pot segrestar | 60 min |
| | [L10 · Secrets](l10-secrets.md) | Fer servir contrasenyes sense escampar-les | 60 min |
| | [L11 · Privilegis](l11-privilegis.md) | Escriure guions que s'executen amb `sudo` | 60 min |
| | [L12 · Qualitat i confiança](l12-confianca.md) | Analitzar, provar i verificar | 60 min |
| 4 · Laboratoris | [Labs 1 a 4](labs/lab1-auditor.md) | Auditor, detecció, còpies i exercici porpra | 8 h |

En total, unes **20 hores**. Per a un curs curt: L1, L2, L3, L7, L8 i el [lab 4](labs/lab4-porpra.md).

## Què necessites

- Una màquina virtual (o contenidor de sistema) amb Ubuntu 26.04 LTS i una amb AlmaLinux 10. Si no en tens,
  fes-les amb [Vagrant segur](https://diegogonzalez48.github.io/Vagrant-Segur/) o
  [Incus segur](https://diegogonzalez48.github.io/Incus-Segur/).
- Un **usuari normal**. Només els laboratoris 1 i 3 fan servir `sudo`.
- Ganes de trencar coses **al teu laboratori**, mai en sistemes d'altri.

## Versions de referència (desembre de 2026)

| Component | Ubuntu 26.04.1 LTS | AlmaLinux 10.3 |
| --- | --- | --- |
| Bash | 5.3.9 | 5.2.26 |
| `/bin/sh` | dash | bash |
| Ordres bàsiques | uutils (Rust) 0.10; `cp`, `mv` i `rm` de GNU | GNU coreutils 9.5 |
| `sudo` | sudo-rs 0.2.13 | sudo clàssic |
| `awk` | mawk | gawk |
| ShellCheck | 0.11 (universe) | 0.10 (EPEL) |
| Bats | 1.13 (universe) | 1.11 (EPEL) |

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència
    [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). El reproductor de les demos és
    [asciinema-player](https://github.com/asciinema/asciinema-player) (Apache 2.0).
