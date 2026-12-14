#!/bin/bash
# MWSEC 03: SSH
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=03
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
need sshd; sshd -T | grep -E "^(permitrootlogin|maxauthtries|x11forwarding|passwordauthentication) "
;;
--apply)
need sshd; f=/etc/ssh/sshd_config.d/00-mwsec.conf
[[ -d /etc/ssh/sshd_config.d ]] && grep -Eq '^[[:space:]]*Include[[:space:]]+/etc/ssh/sshd_config.d/' /etc/ssh/sshd_config || { echo 'Brak obsługi drop-in'; exit 1; }
writeconf "$f" <<EOF || exit 1
PermitRootLogin no
MaxAuthTries 4
X11Forwarding no
EOF
sshd -t && sshd -T | grep -qx 'permitrootlogin no' && systemctl reload sshd || { restore "$f"; sshd -t && systemctl reload sshd; exit 1; }
;;
--rollback)
restore /etc/ssh/sshd_config.d/00-mwsec.conf && sshd -t && systemctl reload sshd
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
