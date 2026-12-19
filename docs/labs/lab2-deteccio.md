# Lab 2 · Detectar força bruta

| Camp | Valor |
| --- | --- |
| **Objectiu** | Analitzar registres d'SSH, trobar atacs i saber **si han entrat**, sense caure en la trampa de l'atacant |
| **Equips** | Qualsevol dels dos sistemes. Els registres d'exemple són al repositori |
| **Lliçons** | L4–L8 |
| **Durada** | 2 h |

## 1. Investiga a mà

```bash
cd Bash-Segur/exemples/lab2-deteccio
less exemple-ubuntu.log            # data en format ISO
less exemple-almalinux.log         # data en format tradicional
```

Amb el que has après a la [L6](../l06-registres.md), respon: quines adreces tenen més de 5 fallades? Alguna ha
aconseguit entrar? Amb quin usuari?

## 2. La trampa

Mira aquesta línia:

```text
Failed password for invalid user x from 192.168.150.21 port 1 ssh2 from 198.51.100.23 port 40111 ssh2
```

Qui ataca és `198.51.100.23`. Ha fet servir com a **nom d'usuari** el text `x from 192.168.150.21 port 1 ssh2`.
Prova el filtre senzill:

```bash
grep 'Failed password' exemple-ubuntu.log | grep -oE 'from [0-9.]+' | cut -d' ' -f2 | sort | uniq -c | sort -rn
```

Surt `192.168.150.21`, que és l'equip de l'Anna. Si bloquegessis automàticament, deixaries fora una companya. I,
a més, aquest filtre no veu les adreces IPv6.

## 3. El detector

```bash
./detecta-ssh.sh exemple-ubuntu.log
```

```text
SOSPITA  203.0.113.50                               14 fallades
SOSPITA  198.51.100.23                               6 fallades
CRÍTIC   2001:db8::bad                               6 fallades i DESPRÉS ha entrat com a joan
```

Al teu servidor:

```bash
sudo journalctl -t sshd-session -t sshd --since today | ./detecta-ssh.sh -l 3
```

```bash title="exemples/lab2-deteccio/detecta-ssh.sh"
--8<-- "exemples/lab2-deteccio/detecta-ssh.sh"
```

## 4. Prova-ho de debò (laboratori aïllat)

Des d'una altra VM **teva**, falla la contrasenya sis vegades i entra-hi després. Comprova que surt com a `CRÍTIC`.

!!! danger "🔒 Marc ètic"
    Només contra màquines teves, a la xarxa aïllada del laboratori i amb el compromís ètic signat.

## Preguntes

1. Quina part de l'expressió regular evita la trampa? Què passaria sense el `$` del final?
2. Per què el nom d'usuari es mostra amb `%q`?
3. El guió surt amb codi 1 quan troba alertes. Com ho aprofitaries en un temporitzador de systemd?
4. Per què en producció és millor `fail2ban` que aquest guió bloquejant adreces pel seu compte?

## Ampliació

- Afegeix una llista d'adreces de confiança que no s'alertin mai.
- Detecta l'atac lent: moltes adreces, una sola fallada cadascuna, contra el mateix usuari.
- Envia les alertes al registre amb `logger` i crea una regla a Wazuh o Zabbix.
