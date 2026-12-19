# Lab 1 · Auditor de sistemes

| Camp | Valor |
| --- | --- |
| **Objectiu** | Escriure un guió que **només llegeix** i diu, amb un semàfor, si un servidor té errors bàsics de seguretat |
| **Equips** | Una VM Ubuntu 26.04 i una AlmaLinux 10 |
| **Lliçons** | L2–L6 |
| **Durada** | 2 h |

## 1. Dissenya abans d'escriure

Omple la taula **abans** de mirar la solució:

| Comprovació | D'on surt la dada | Verd si… |
| --- | --- | --- |
| Comptes amb UID 0 | `/etc/passwd` | Només root |
| Permisos de `/etc/shadow` | `stat` | La resta d'usuaris no hi tenen accés |
| Comptes sense contrasenya | `/etc/shadow` | Cap |
| Fitxers que tothom pot modificar | `find -perm -0002` | Cap a `/etc` ni als binaris |
| Guions amb SUID | `find -perm /6000` | Cap |
| `sudo` sense contrasenya per a tot | `/etc/sudoers`, `/etc/sudoers.d/` | Cap regla |
| SSH | `sshd -T` | Root no entra amb contrasenya |
| SELinux o AppArmor, i tallafocs | `/sys`, `systemctl` | Actius |

## 2. Executa'l als dos sistemes

```bash
git clone https://github.com/diegogonzalez48/Bash-Segur.git
cd Bash-Segur/exemples/lab1-auditor
./auditor.sh                 # com a usuari: algunes comprovacions surten com a [ -- ]
sudo ./auditor.sh            # completa
sudo ./auditor.sh -c > "auditoria-$(uname -n).csv"
```

Així surt a la imatge base d'Ubuntu 26.04, executada com a root en un entorn sense systemd:

```text
Auditoria de / · Ubuntu 26.04.1 LTS · 2026-12-19
[  OK] Comptes amb UID 0          només root
[  OK] Permisos de shadow         640
[  OK] Contrasenyes buides        cap
[  OK] Escriptura per a tothom    cap fitxer a /etc ni als binaris
[  OK] Guions amb SUID/SGID       cap
[  OK] sudo sense contrasenya     cap regla NOPASSWD: ALL
[  --] SSH                        sshd no instal·lat o cal root
[ MAL] SELinux / AppArmor         cap dels dos està actiu
[  --] Tallafocs                  sense systemd en marxa (contenidor?)
Resum: 1 errors, 0 avisos
```

## 3. Fes-lo fallar

En una VM de proves **amb instantània feta**, crea tres problemes i comprova que els detecta:

```bash
sudo touch /etc/prova.conf && sudo chmod 666 /etc/prova.conf
echo 'alumne ALL=(ALL) NOPASSWD: ALL' | sudo tee /etc/sudoers.d/prova
sudo useradd -o -u 0 -M pirata
sudo ./auditor.sh
```

Desfés-ho: torna a la instantània.

## 4. El guió

```bash title="exemples/lab1-auditor/auditor.sh"
--8<-- "exemples/lab1-auditor/auditor.sh"
```

## Preguntes

1. Per què aquest guió **no** porta `set -e`?
2. Per què `sshd -T` és millor que llegir `/etc/ssh/sshd_config`?
3. Què aporta l'opció `-a`? Pensa en un disc d'un equip compromès muntat a `/mnt`.
4. Per què `[ -- ]` és un resultat diferent de `[ OK ]`?

## Ampliació

- Afegeix una comprovació: paquets de seguretat pendents, amb `apt` i amb `dnf`.
- Executa'l als servidors del laboratori per SSH i ajunta els CSV en un de sol amb el nom de l'equip.
- Compara els resultats amb els de Lynis. Què detecta Lynis que tu no?
