# C · Resolució de problemes

| Problema | Causa probable | Què fer |
| --- | --- | --- |
| El guió va bé a AlmaLinux i peta a Ubuntu amb `not found` o `Bad substitution` | S'executa amb `sh`, que a Ubuntu és dash | `#!/bin/bash`, i cridar-lo amb `./guio.sh` o `bash guio.sh` |
| `bad substitution` a AlmaLinux i no a Ubuntu | Sintaxi de Bash 5.3, com `${ ordre; }` | `$(ordre)` |
| Un filtre que compara missatges d'error deixa de funcionar a Ubuntu | Les ordres d'uutils els redacten diferent | Mirar el codi de sortida |
| `cannot execute: required file not found` | Finals de línia de Windows al *shebang* | `sed -i 's/\r$//' guio.sh` |
| `set -e` atura el guió sense cap missatge | `grep` sense coincidències o `((n++))` amb `n=0` | `trap 'echo "línia $LINENO" >&2' ERR` |
| A `cron` no troba les ordres | `PATH` curt | Fixar `PATH` al guió |
| A AlmaLinux, el servei dona `Permission denied` amb permisos correctes | Etiqueta SELinux: el guió ve de `/home` o `/tmp` | `sudo restorecon -v /usr/local/sbin/guio.sh` i `sudo ausearch -m avc -ts recent` |
| El servei del lab 3 falla amb `226/NAMESPACE` | No existeix la carpeta de `ReadWritePaths` | `sudo install -d -m 700 /var/backups/etc` |
| Bats o ShellCheck no es troben a AlmaLinux | Són a EPEL | `sudo dnf install epel-release` |
| La demo diu «No executis les demos com a root» | És una protecció | Fes servir un usuari normal |
