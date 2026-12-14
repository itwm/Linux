#!/bin/bash
# MWSEC 11: Moduły jądra
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=11
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
for m in firewire_core firewire_ohci firewire_sbp2 firewire_net; do modprobe -n -v "$m"; [[ ! -d /sys/module/$m ]] || echo "Załadowany: $m"; done
;;
--apply)
f=/etc/modprobe.d/90-mwsec.conf
{ for m in firewire_core firewire_ohci firewire_sbp2 firewire_net; do printf 'blacklist %s\ninstall %s /bin/false\n' "$m" "$m"; done; } | writeconf "$f" || exit 1
echo 'Sprawdź initramfs i zaplanuj restart; nie usuwam aktywnych modułów.' 
;;
--rollback)
restore /etc/modprobe.d/90-mwsec.conf
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
