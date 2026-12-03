#!/bin/bash

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <ip_address>" >&2
    exit 2
fi

ip="$1"
suspects_file="${SUSPECTS_FILE:-$HOME/lab4/suspects.txt}"

if [ -f "$suspects_file" ] && awk '{print $1}' "$suspects_file" | grep -qx "$ip"; then
    echo "$ip is a suspect: BLOCK"
    exit 0
else
    echo "$ip is not a suspect"
    exit 1
fi
