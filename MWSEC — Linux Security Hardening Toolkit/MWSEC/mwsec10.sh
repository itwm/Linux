#!/bin/bash
# MWSEC 10: Integralność AIDE
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=10
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
need aide; aide --check
;;
--apply)
echo "Moduł tylko audytowy"; exit 2
;;
--rollback)
echo "Brak automatycznego rollbacku; przywróć ręcznie stan początkowy"; exit 2
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
