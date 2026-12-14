#!/bin/bash
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
for f in "$DIR"/mwsec[0-9][0-9].sh; do head -n 2 "$f" | tail -n 1; done
read -r -p 'Numer modułu (01–12): ' n
[[ $n =~ ^(0[1-9]|1[0-2])$ ]] || exit 2
exec bash "$DIR/mwsec$n.sh" --audit
