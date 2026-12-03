#!/bin/bash

if [ "$#" -eq 0 ]; then
    echo "Usage: $0 folder..." >&2
    exit 1
fi

mkdir -p "$HOME/backups"
count=0

for dir in "$@"; do
    if [ -d "$dir" ]; then
        base_name=$(basename "$dir")
        if tar -czf "$HOME/backups/${base_name}.tar.gz" "$dir" 2>/dev/null; then
            count=$((count + 1))
        fi
    else
        echo "Warning: '$dir' is not a directory" >&2
    fi
done

echo "$count folder(s) archived"

if [ "$count" -gt 0 ]; then
    exit 0
else
    exit 1
fi
