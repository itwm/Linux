#!/bin/bash
# MWSEC 02: Zbędne usługi
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=02
source "$DIR/common.sh" || exit 1
units=(postfix.service bluetooth.service cups.path cups.socket cups.service cups-browsed.service rpcbind.socket rpcbind.service)
case "$MODE" in
--audit)
for u in "${units[@]}"; do systemctl show "$u" -p LoadState -p ActiveState -p UnitFileState; done
;;
--apply)
echo "Wybierz jednostkę jawnie: --apply NAZWA"; u=${2:-}; [[ " ${units[*]} " == *" $u "* && -n $u ]] || exit 2; systemctl disable --now "$u"
;;
--rollback)
echo "Brak automatycznego rollbacku; przywróć ręcznie stan początkowy"; exit 2
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
