#!/bin/bash
# MWSEC 12: Raport
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=12
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
for n in 01 02 03 04 05 06 07 08 09 10 11; do echo "=== $n ==="; bash "$DIR/mwsec$n.sh" --audit || echo "Moduł $n: kod niezerowy"; done
;;
--apply)
echo "Moduł tylko audytowy"; exit 2
;;
--rollback)
echo "Brak automatycznego rollbacku; przywróć ręcznie stan początkowy"; exit 2
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
