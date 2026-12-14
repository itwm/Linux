#!/bin/bash
# MWSEC 06: System plików
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=06
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
findmnt -o TARGET,SOURCE,FSTYPE,OPTIONS; stat -c "%a %U:%G %n" /etc/passwd /etc/shadow /etc/group /etc/gshadow; find /etc -xdev -type f -perm -0002 -print
;;
--apply)
echo "Moduł tylko audytowy"; exit 2
;;
--rollback)
echo "Brak automatycznego rollbacku; przywróć ręcznie stan początkowy"; exit 2
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
