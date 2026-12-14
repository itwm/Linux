#!/bin/bash
# MWSEC 04: Parametry jądra
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=04
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
sysctl kernel.randomize_va_space kernel.dmesg_restrict fs.protected_hardlinks fs.protected_symlinks
;;
--apply)
f=/etc/sysctl.d/90-mwsec.conf
writeconf "$f" <<EOF || exit 1
kernel.randomize_va_space = 2
kernel.dmesg_restrict = 1
fs.protected_hardlinks = 1
fs.protected_symlinks = 1
EOF
sysctl -p "$f"
;;
--rollback)
restore /etc/sysctl.d/90-mwsec.conf && echo "Restart wymagany do ponownego ustalenia wartości"
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
