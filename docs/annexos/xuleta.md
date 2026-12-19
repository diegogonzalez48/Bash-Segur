# B · Full de referència

## Variables i textos

| Expressió | Resultat |
| --- | --- |
| `"$v"`, `"${v}_x"` | Valor |
| `${v:-d}` / `${v:=d}` / `${v:?error}` | Per defecte / assigna / atura si és buida |
| `${#v}` | Llargada |
| `${v#p}` `${v##p}` / `${v%p}` `${v%%p}` | Treu el patró del principi / del final (curt, llarg) |
| `${v/a/b}` / `${v//a/b}` | Substitueix el primer / tots |
| `${v:2:3}` | 3 caràcters des de la posició 2 |
| `${v^^}` / `${v,,}` | Majúscules / minúscules |
| `${v@Q}` | Amb cometes, a punt per a una shell |

## Arguments

| Expressió | Què és |
| --- | --- |
| `$0`, `$1`…, `$#` | Guió, arguments, quants |
| `"$@"` | Tots, sencers |
| `$?`, `$$`, `$!` | Últim codi, PID propi, PID de l'última ordre en segon pla |

## Arrays

```bash
a=(x y z); a+=(w); echo "${a[0]} ${#a[@]} ${a[-1]}"
mapfile -t linies < fitxer
declare -A m=([clau]=valor); for k in "${!m[@]}"; do echo "$k=${m[$k]}"; done
```

## Condicions

```bash
[[ -f f ]]  [[ -d d ]]  [[ -r f ]]  [[ -L f ]]  [[ -z $v ]]  [[ -n $v ]]
[[ $a == "$b" ]]  [[ $a == *.log ]]  [[ $a =~ ^[0-9]+$ ]]
((n > 5 && n < 10))            # només amb n validada
```

## Redireccions

| Escrius | Fa |
| --- | --- |
| `> f` `>> f` `2> f` `&> f` | Sortida, afegir, errors, tot |
| `2>&1` `>&2` | Errors a la sortida, missatge als errors |
| `<<'FI' … FI` | Text de diverses línies, **sense** substituir variables |
| `< <(ordre)` | Entrada des d'una ordre, sense subshell |

## Segur o insegur

| ❌ | ✅ |
| --- | --- |
| `rm -rf $D/*` | `rm -rf -- "${D:?}"/*` |
| `for f in $(ls)` | `for f in ./*` |
| `[ $x = y ]` | `[[ $x == y ]]` |
| `[[ $x -gt 5 ]]` amb `x` de fora | `[[ $x =~ ^[0-9]{1,9}$ ]] && ((10#$x > 5))` |
| `eval "$ordre"` | `"${ordre[@]}"` |
| `/tmp/fitxer.$$` | `$(mktemp)` |
| `eina --clau="$c"` | Fitxer 600 o entrada estàndard |
| `cd d; rm *` | `cd d || exit 1` |
| `((n++))` amb `set -e` | `n=$((n + 1))` |
| `curl … | bash` | Baixar, verificar, llegir, executar |

## Ubuntu 26.04 i AlmaLinux 10

| Tasca | Ubuntu | AlmaLinux |
| --- | --- | --- |
| Instal·lar | `apt install` | `dnf install` |
| Pedaços de seguretat pendents | `apt list --upgradable` | `dnf updateinfo list --security` |
| Servei SSH | `ssh` | `sshd` |
| Registre d'accés | `/var/log/auth.log` | `/var/log/secure` |
| Tallafocs | `ufw` | `firewall-cmd` |
| Control d'accés obligatori | AppArmor (`aa-status`) | SELinux (`getenforce`) |
| Grup d'administració | `sudo` | `wheel` |
