# Lab 4 · Porpra: trencar i arreglar

| Camp | Valor |
| --- | --- |
| **Objectiu** | Trobar i explotar els forats d'un guió, arreglar-los i **demostrar** que ja no hi són |
| **Equips** | Una VM de proves, amb un **usuari normal** |
| **Lliçons** | Totes, sobretot L8–L10 |
| **Durada** | 2 h, per parelles |

!!! danger "🔒 Només al laboratori"
    `vulnerable.sh` és insegur a propòsit. Executa'l en una VM de proves, sense `sudo`, i no n'aprofitis cap tros.

## 1. El guió

Un gestor de tiquets de suport que algú va fer «de pressa»:

```bash title="exemples/lab4-porpra/vulnerable.sh"
--8<-- "exemples/lab4-porpra/vulnerable.sh"
```

```bash
cd Bash-Segur/exemples/lab4-porpra
./vulnerable.sh nou t1 3 "no va la impressora"
./vulnerable.sh cerca impressora
```

## 2. Equip vermell (40 min)

Troba tots els forats que puguis. Per a cadascun, escriu l'ordre que ho demostra. Els teus atacs només poden fer coses
inofensives, com `touch PIRATA`.

| Forat | Línia | Ordre que ho demostra | Què podria fer un atacant |
| --- | --- | --- | --- |
| | | | |

??? tip "Pistes"
    - N'hi ha com a mínim **set**.
    - Passa-hi ShellCheck: en troba una part. Quins **no** troba?
    - Què passa si la prioritat no és un número?
    - On acaba un tiquet que es diu `../../algun-lloc`?
    - Què passa quan dues persones creen un tiquet alhora?

## 3. Equip blau (50 min)

Arregla'l sense canviar com es fa servir. Després, intercanvieu els guions: l'altra parella hi torna a provar els
mateixos atacs.

??? success "Els forats"
    | Forat | Demostració | Lliçó |
    | --- | --- | --- |
    | `eval` amb dades de l'usuari | `cerca 'x /dev/null; touch PIRATA;'` | L8 |
    | Injecció aritmètica a la prioritat | `nou t 'x[$(touch PIRATA)]' hola` | L8 |
    | Ruta: es pot escriure fora de la carpeta | `nou ../fora 1 hola` | L8 |
    | Fitxer fix a `/tmp`: enllaç, lectura i curses | `ln -s ~/important /tmp/tiquet.tmp` | L9 |
    | Clau escrita al codi | `grep CLAU vulnerable.sh` | L10 |
    | `cd` sense comprovar i després esborrar | Esborra fitxers de la carpeta actual si `tiquets` no existeix | L7 |
    | Comparació `[ $clau = … ]` sense cometes | Amb `x -o x` com a clau, la condició és certa i entra | L3 |
    | `find | xargs rm` amb noms amb espais | Esborra altres fitxers | L4 |
    | Sobreescriu tiquets existents | `nou t1 …` dues vegades | L9 |

??? success "Una solució"
    ```bash title="exemples/lab4-porpra/segur.sh"
    --8<-- "exemples/lab4-porpra/segur.sh"
    ```

## 4. Demostra-ho

Converteix cada atac en una prova automàtica. Les d'aquest curs són a
[`proves/prova-tot.sh`](https://github.com/diegogonzalez48/Bash-Segur/blob/main/proves/prova-tot.sh), i comproven les
dues coses: que el guió vulnerable **cau** i que el segur **aguanta**.

## Què s'entrega

1. La taula de l'equip vermell.
2. El guió arreglat, amb ShellCheck net.
3. Una prova per forat.
4. Mig full: quin forat és el més greu si el guió s'executés com a root, i per què.
