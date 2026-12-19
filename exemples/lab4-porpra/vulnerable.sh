#!/bin/bash
# vulnerable.sh — GUIÓ INSEGUR A PROPÒSIT (laboratori 4). No el facis servir enlloc més.
# Gestiona tiquets de suport: ./vulnerable.sh nou NOM PRIORITAT TEXT | cerca PATRÓ | neteja DIES

CARPETA=${CARPETA:-./tiquets}
ADMIN_CLAU="Hivern2026"

case $1 in
  nou)
    mkdir -p $CARPETA
    if [[ $3 -gt 5 ]]; then echo "Prioritat màxima: 5"; exit 1; fi
    echo "prioritat=$3 text=$4" > /tmp/tiquet.tmp
    cp /tmp/tiquet.tmp $CARPETA/$2.txt
    echo "Tiquet $2 creat"
    ;;
  cerca)
    eval "grep -l $2 $CARPETA/*"
    ;;
  neteja)
    read -p "Clau: " clau
    if [ $clau = $ADMIN_CLAU ]; then
      cd $CARPETA
      find . -mtime +$2 | xargs rm -f
      echo "Net"
    fi
    ;;
esac
