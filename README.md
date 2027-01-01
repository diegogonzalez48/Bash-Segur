# Bash segur

**🌐 Web: <https://diegogonzalez48.github.io/Bash-Segur/>**

Curs de **Bash** amb demos i **seguretat des del primer guió**, sobre **Ubuntu 26.04 LTS** i **AlmaLinux 10**.
CFGS ASIX, perfil professional en ciberseguretat (material de suport per a 0374, 0378, C037, C038 i 0379).

| Part | Contingut |
| --- | --- |
| [L0–L5](docs/l00-que-es.md) | Primer guió, cometes, condicions, fitxers, funcions i opcions |
| [L6–L7](docs/l06-registres.md) | Registres i control d'errors |
| [L8–L12](docs/l08-injeccio.md) | Injecció, temporals i curses, secrets, privilegis, qualitat i confiança |
| [Labs 1–4](docs/labs/lab1-auditor.md) | Auditor, detecció de força bruta, còpia segura amb systemd, exercici porpra |
| [Annexos](docs/annexos/plantilla.md) | Plantilla, full de referència, problemes, demos a classe, ús als mòduls |

## Les demos

```bash
git clone https://github.com/diegogonzalez48/Bash-Segur.git
cd Bash-Segur/exemples/demos
./demo.sh --llista
./demo.sh l08                  # pas a pas, per projectar a classe
./demo.sh --prova totes        # comprova que tot surt com diuen els apunts
```

Les gravacions (`docs/demos/`) es fan amb `python3 exemples/demos/grava.py docs/demos` a cada sistema.

## Proves

```bash
proves/prova-tot.sh            # sense dependències, als dos sistemes
bats proves/                   # exemple amb Bats
```

**Provat el 19/12/2026** amb els sistemes base oficials d'Ubuntu 26.04.1 (Bash 5.3.9) i AlmaLinux 10.3 (Bash 5.2.26),
executats amb `chroot`: demos, laboratoris i proves. La unitat de systemd del lab 3 s'ha validat amb
`systemd-analyze verify`. **No provat encara:** el servei i el temporitzador engegats de debò, i l'auditor en un servidor
amb SSH, tallafocs i SELinux/AppArmor actius.

`exemples/lab4-porpra/vulnerable.sh` és **insegur a propòsit**: només per al laboratori.

## Web

Es genera amb [Zensical](https://zensical.org/) a partir de `mkdocs.yml` i es publica a GitHub Pages amb cada `push` a
`main`. La primera vegada: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install --require-hashes -r requirements.txt
zensical serve          # http://127.0.0.1:8000
```

## Manteniment

| Component | Versió fixada | Fi de suport |
| --- | --- | --- |
| Ubuntu (contingut) | 26.04 LTS | 2031 (estàndard) |
| AlmaLinux (contingut) | 10 | 2035 |
| asciinema-player | 3.19.0, a `docs/assets/asciinema/` (Apache 2.0) | — (actualització manual: Dependabot no el veu) |
| Zensical | 0.1.8 (beta, MIT) | — |
| Python (CI) | 3.14 | 31/10/2030 |
| Runner | `ubuntu-26.04` | 29/05/2031 |
| Actions | fixades per SHA | Node 24: 30/04/2028 |

- `exemples.yml`: demos i proves a `ubuntu:26.04` i `almalinux:10`, a cada canvi i l'1 de cada mes.
- `auditoria.yml`: `pip-audit`, ShellCheck i enllaços (lychee).
- Dependabot, cada dilluns. Cal activar les alertes i el *secret scanning* a *Settings → Advanced Security*.

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
