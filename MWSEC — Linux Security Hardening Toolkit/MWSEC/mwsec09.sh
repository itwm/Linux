#!/bin/bash
# MWSEC 09: SUID i SGID
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=09
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
find / -xdev -type f \( -perm -4000 -o -perm -2000 \) -printf "%m %u:%g %p\n"
;;
--apply)
echo "Moduł tylko audytowy"; exit 2
;;
--rollback)
echo "Brak automatycznego rollbacku; przywróć ręcznie stan początkowy"; exit 2
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
