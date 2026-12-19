# A · Plantilla segura

Copia-la per començar qualsevol guió. Porta les defenses del curs: aturada en cas d'error, `PATH` fix, permisos
restrictius, fitxers temporals amb neteja, opcions i codis de sortida.

```bash title="exemples/plantilla/plantilla.sh"
--8<-- "exemples/plantilla/plantilla.sh"
```

| Línia | Lliçó |
| --- | --- |
| `#!/bin/bash -p` i `PATH` | [L11](../l11-privilegis.md) |
| `set -Eeuo pipefail`, `trap` | [L7](../l07-errors.md) |
| `umask 077`, `mktemp -d` | [L9](../l09-temporals.md) |
| `getopts`, codis de sortida | [L5](../l05-opcions.md) |
| `%q` al registre | [L6](../l06-registres.md) |
