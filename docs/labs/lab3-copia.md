# Lab 3 · Còpia de seguretat segura

| Camp | Valor |
| --- | --- |
| **Objectiu** | Una còpia automàtica, verificada i **provada**, executada per systemd amb el mínim de permisos |
| **Equips** | Una VM Ubuntu 26.04 o AlmaLinux 10, amb `sudo` |
| **Lliçons** | L5, L7, L9–L11 |
| **Durada** | 2 h |

## 1. Prova'l com a usuari

```bash
cd Bash-Segur/exemples/lab3-copia
mkdir -p ~/prova/dades && echo hola > ~/prova/dades/"un fitxer.txt"
./copia-segura.sh -k 3 ~/prova/dades ~/prova/copies
./copia-segura.sh -t ~/prova/copies          # restaura de debò en una carpeta temporal
ls -la ~/prova/copies
```

Ara altera la còpia i torna a fer la prova: ha de fallar.

```bash
echo x >> ~/prova/copies/copia-*.tar.gz
./copia-segura.sh -t ~/prova/copies; echo "codi: $?"
```

## 2. El guió

```bash title="exemples/lab3-copia/copia-segura.sh"
--8<-- "exemples/lab3-copia/copia-segura.sh"
```

Busca-hi: el bloqueig, el fitxer provisional, el canvi de nom atòmic i què passa si falla a mitges.

## 3. Instal·la'l com a servei

```bash
sudo install -m 755 copia-segura.sh /usr/local/sbin/
sudo install -d -m 700 /var/backups/etc       # ha d'existir abans d'engegar el servei
sudo install -m 644 copia-segura.service copia-segura.timer /etc/systemd/system/
sudo systemd-analyze verify /etc/systemd/system/copia-segura.service
sudo systemctl daemon-reload
sudo systemctl start copia-segura.service     # una prova ara mateix
journalctl -u copia-segura.service -n 20
sudo systemctl enable --now copia-segura.timer
systemctl list-timers copia-segura.timer
```

```ini title="exemples/lab3-copia/copia-segura.service"
--8<-- "exemples/lab3-copia/copia-segura.service"
```

```ini title="exemples/lab3-copia/copia-segura.timer"
--8<-- "exemples/lab3-copia/copia-segura.timer"
```

Encara que el guió tingués un error, el servei només pot escriure a `/var/backups/etc`. Mira la nota que li posa
systemd, i compara-la amb la d'un altre servei:

```bash
systemd-analyze security copia-segura.service
```

## 4. Restaura

Una còpia que no s'ha restaurat mai no és una còpia:

```bash
sudo copia-segura.sh -t /var/backups/etc
```

!!! warning "Això no és un 3-2-1"
    La còpia és al mateix disc. Falta portar-la a un altre equip i tenir-ne una fora de l'abast d'un atacant. Connecta-ho
    amb l'activitat de còpies de 0378.

## Preguntes

1. Per què el SHA-256 desat al costat de la còpia **no** protegeix d'un atacant que és root?
2. Què veuries a la carpeta si l'equip s'apagués a mitja còpia?
3. Per què el servei necessita `CAP_DAC_READ_SEARCH`? Què passa si la treus?
4. Què fa `Persistent=true`?

## Ampliació

- Envia la còpia a un altre servidor amb `rsync` i una clau SSH que només permeti aquesta ordre.
- Xifra-la amb `age` o GnuPG i guarda la clau privada fora del servidor.
- Afegeix `OnFailure=` al servei perquè t'avisi.
