#!/bin/bash
# MWSEC 05: Polityka haseł
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=05
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
authselect current; authselect check; grep -Ev "^[[:space:]]*(#|$)" /etc/security/pwquality.conf; grep -E "^PASS_" /etc/login.defs
;;
--apply)
f=/etc/security/pwquality.conf.d/90-mwsec.conf
[[ -d $(dirname "$f") ]] || exit 1
writeconf "$f" <<EOF
minlen = 14
minclass = 3
EOF
;;
--rollback)
restore /etc/security/pwquality.conf.d/90-mwsec.conf
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
