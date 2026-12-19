# D · Les demos a classe

Les demos del web són **execucions reals**, no muntatges: les grava el motor del repositori i el text de sota és la
mateixa sessió.

## Executar-les en directe

```bash
cd Bash-Segur/exemples/demos
./demo.sh --llista
./demo.sh l08            # pas a pas: Retorn escriu l'ordre, Retorn l'executa
./demo.sh --auto l08     # va sola, amb pauses
```

El mode pas a pas va bé per projectar: pots aturar-te abans de cada ordre i preguntar «què creieu que sortirà?».
Cada demo treballa en una carpeta temporal que s'esborra en acabar, i el motor es nega a funcionar com a root.

## Com s'escriu una demo

```text
# Text que s'explica en pantalla
$ ordre que s'executa
> continuació de l'ordre
? text que ha de sortir
?ubuntu: text que només ha de sortir a Ubuntu
?almalinux: text que només ha de sortir a AlmaLinux
```

Les línies `?` no es veuen: serveixen per **comprovar** que la demo continua sent certa.

```bash
./demo.sh --prova totes
```

El workflow `exemples.yml` ho executa a Ubuntu 26.04 i a AlmaLinux 10 a cada canvi i l'1 de cada mes. Si una
actualització canvia un resultat, avisa.

## Tornar a gravar

A cada sistema, amb un usuari normal:

```bash
python3 exemples/demos/grava.py docs/demos            # totes
python3 exemples/demos/grava.py docs/demos l08-injeccio
```

!!! info "Com es van gravar"
    El 19/12/2026, amb els sistemes base oficials d'Ubuntu 26.04.1 i AlmaLinux 10.3 executats amb `chroot` sobre un
    mateix nucli. Bash i les ordres són els de cada sistema. Els missatges d'error que comencen per `demo.sh: line …`
    en una sessió normal començarien per `bash:`.

## El motor

```bash title="exemples/demos/demo.sh"
--8<-- "exemples/demos/demo.sh"
```
