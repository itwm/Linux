#!/bin/bash
# MWSEC 07: Firewall
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
MODULE=07
source "$DIR/common.sh" || exit 1
case "$MODE" in
--audit)
need firewall-cmd; firewall-cmd --state; firewall-cmd --get-active-zones; firewall-cmd --list-all-zones
;;
--apply)
need firewall-cmd; zone=${2:-}; service=${3:-}; [[ -n $zone && -n $service ]] || { echo "--apply STREFA USŁUGA (usuwa usługę)"; exit 2; }; [[ $service != ssh ]] || exit 2; firewall-cmd --zone="$zone" --query-service="$service" && firewall-cmd --permanent --zone="$zone" --query-service="$service" && firewall-cmd --zone="$zone" --remove-service="$service" && { firewall-cmd --permanent --zone="$zone" --remove-service="$service" || { firewall-cmd --zone="$zone" --add-service="$service"; exit 1; }; }
;;
--rollback)
echo "Brak automatycznego rollbacku; przywróć ręcznie stan początkowy"; exit 2
;;
*) echo "Tryby: --audit, --apply, --rollback"; exit 2;;
esac
