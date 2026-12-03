#!/bin/bash

if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
    echo "Usage: $0 <logfile>" >&2
    exit 2
fi

logfile="$1"

requests=$(wc -l < "$logfile")
top_entry=$(awk '{print $2}' "$logfile" | sort | uniq -c | sort -rn | head -n 1)
top_count=$(echo "$top_entry" | awk '{print $1}')
top_ip=$(echo "$top_entry" | awk '{print $2}')
errors=$(awk '$5 >= 400 {count++} END {print count + 0}' "$logfile")

echo "Requests: $requests"
echo "Top IP: $top_ip ($top_count)"
echo "Errors: $errors"
