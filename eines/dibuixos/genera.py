"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def cometes():
    d = Dibuix("cometes", 400, "Un fitxer o dos? Depèn de les cometes",
        "Amb la variable f igual a informe final.txt, rm $f sense cometes rep dos arguments, informe i final.txt. Amb cometes dobles rep un de sol, informe final.txt.")
    d.caixa(28, 62, 300, 36, GRIS_C, SUAU, 7); d.text(178, 86, 'f="informe final.txt"', 15, pes=700, mono=True)
    for y, o, c, args, r in ((114, "rm $f", "v", ("informe", "final.txt"), "Dos arguments: no és el que volies"), (216, 'rm "$f"', "t", ("informe final.txt",), "Un argument: el fitxer que volies")):
        col = C[c][0]; d.zona(28, y, 744, 88, "", c); d.text(46, y + 50, o, 20, col, "start", 700, True); d.linia([(170, y + 44), (240, y + 44)], col, 3, fletxa=True); x = 250
        for a in args: w = len(a) * 9.4 + 28; d.caixa(x, y + 24, w, 40, FONS, col, 6, 2); d.text(x + w / 2, y + 49, a, 15, pes=700, mono=True); x += w + 14
        (d.creu if c == "v" else d.be)(494, y + 44); d.text(514, y + 49, r, 13, col, "start", 700)
    d.nota(318, "Sense cometes, Bash parteix pels espais i, a més, expandeix els comodins: un «*» es torna tots els fitxers.", "Posa -- davant: un fitxer que es digui «-rf» no s'ha de llegir com una opció. rm -- \"$f\"")
    return d


def privilegis():
    d = Dibuix("sudo-minim", 410, "Una porta petita i ben feta",
        "L'operador pot executar amb sudo un sol guió de còpia, sense arguments propis. El guió és de root i ningú més no el pot canviar, neteja l'entorn i baixa privilegis quan pot.")
    d.persona(80, 150, BLAU); d.text(80, 190, "operador", 15, pes=700, mono=True); d.linia([(112, 150), (196, 150)], BLAU, 3, fletxa=True); d.text(154, 138, "sudo", 14, BLAU, pes=700, mono=True)
    d.caixa(200, 82, 300, 138, TEAL_C, TEAL, 10, 2); d.text(350, 108, "/usr/local/sbin/copia.sh", 14, TEAL, pes=700, mono=True)
    for i, t in enumerate(("propietari root, ningú més hi escriu", "PATH fix i entorn net", "sense arguments de fora")): d.be(222, 134 + i * 30); d.text(244, 139 + i * 30, t, 13.5, anc="start")
    d.linia([(504, 150), (584, 150)], TEAL, 3, fletxa=True); d.disc(646, 146, 110, 64, "t"); d.text(646, 200, "la còpia", 14, pes=700)
    for x, t, s in ((28, "sudo ALL", "ho pot fer tot"), (280, "sudo vim, less, find", "des d'allà s'obre un shell"), (532, "guió on ell pot escriure", "hi posa el que vol")): d.caixa(x, 236, 240, 60, VERMELL_C, VERMELL, 8, 1.7); d.creu(x + 22, 266); d.text(x + 44, 261, t, 14, VERMELL, "start", 700); d.text(x + 44, 281, s, 13, anc="start")
    d.nota(312, "La pregunta no és «què farà?», sinó «què podria fer amb aquesta ordre una persona amb mala idea?».", "El SUID en guions no funciona a Linux, i està bé que sigui així.", "Comprova-ho: sudo -l -U operador")
    return d


desa(cometes, privilegis)
