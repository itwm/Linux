#!/bin/bash
# MWSEC — wspólne funkcje dla RHEL 8/9/10
set -uo pipefail
export PATH=/usr/sbin:/usr/bin:/sbin:/bin LC_ALL=C
umask 077
[[ $EUID == 0 ]] || { echo 'Wymagany root'; exit 1; }
. /etc/os-release
[[ $ID == rhel ]] || { echo 'Wymagany RHEL'; exit 1; }
MODE=${1:---audit}
STATE=/var/lib/mwsec
mkdir -p "$STATE" || exit 1
run(){ printf '+ '; printf '%q ' "$@"; echo; "$@"; }
need(){ command -v "$1" >/dev/null || { echo "Brak: $1"; exit 1; }; }
backup(){ local f=$1 b="$STATE/$MODULE$(dirname "$1")"; mkdir -p "$b" || return; if [[ ! -e "$b/$(basename "$f").saved" && ! -e "$b/$(basename "$f").absent" ]]; then if [[ -e $f ]]; then cp -a -- "$f" "$b/$(basename "$f").saved"; else touch "$b/$(basename "$f").absent"; fi; fi; }
restore(){ local f=$1 b="$STATE/$MODULE$f"; if [[ -e $b.saved ]]; then cp -a -- "$b.saved" "$f"; elif [[ -e $b.absent ]]; then rm -f -- "$f"; else echo 'Brak kopii'; return 1; fi; }
writeconf(){ local f=$1; backup "$f" || return; local t; t=$(mktemp "$(dirname "$f")/.mwsec.XXXXXX") || return; cat > "$t" && chmod 644 "$t" && mv -T "$t" "$f" || { rm -f "$t"; return 1; }; restorecon "$f"; }
