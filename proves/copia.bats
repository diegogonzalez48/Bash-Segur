#!/usr/bin/env bats
# copia.bats — les mateixes idees que prova-tot.sh, amb Bats (lliçó L12).  Ús: bats proves/

setup() {
  GUIO=$BATS_TEST_DIRNAME/../exemples/lab3-copia/copia-segura.sh
  mkdir "$BATS_TEST_TMPDIR/dades"
  echo "contingut" >"$BATS_TEST_TMPDIR/dades/un fitxer"
  cd "$BATS_TEST_TMPDIR"
}

@test "fa una còpia que es pot restaurar" {
  "$GUIO" dades copies
  run "$GUIO" -t copies
  [ "$status" -eq 0 ]
  [[ $output == *"restauració correcta"* ]]
}

@test "detecta una còpia alterada" {
  "$GUIO" dades copies
  echo x >>copies/copia-*.tar.gz
  run "$GUIO" -t copies
  [ "$status" -eq 1 ]
}

@test "rebutja un nombre de còpies amb codi amagat" {
  run "$GUIO" -k 'x[$(touch PIRATA)]' dades copies
  [ "$status" -eq 2 ]
  [ ! -e PIRATA ]
}
