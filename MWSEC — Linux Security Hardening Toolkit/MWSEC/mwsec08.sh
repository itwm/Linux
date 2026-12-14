#!/bin/bash
# MWSEC 08: Auditd
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=08
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
need auditctl; auditctl -s; auditctl -l; systemctl is-enabled auditd
;;
--apply)
need augenrules; need auditctl
[[ $(auditctl -s | awk '$1=="enabled" {print $2}') != 2 ]] || { echo 'Reguły immutable'; exit 1; }
f=/etc/audit/rules.d/60-mwsec.rules
writeconf "$f" <<EOF || exit 1
-w /etc/passwd -p wa -k mwsec_identity
-w /etc/shadow -p wa -k mwsec_identity
-w /etc/group -p wa -k mwsec_identity
-w /etc/gshadow -p wa -k mwsec_identity
EOF
augenrules --load
;;
--rollback)
restore /etc/audit/rules.d/60-mwsec.rules && augenrules --load
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
