#!/bin/bash
# MWSEC 01: Audyt systemu
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=01
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
hostnamectl; uname -r; getenforce; systemctl --failed; ss -lntup; rpm -q openssh-server firewalld audit aide; dnf -q check-update; r=$?; [[ $r == 0 || $r == 100 ]]
;;
--apply)
echo "Moduł tylko audytowy"; exit 2
;;
--rollback)
echo "Brak automatycznego rollbacku; przywróć ręcznie stan początkowy"; exit 2
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
