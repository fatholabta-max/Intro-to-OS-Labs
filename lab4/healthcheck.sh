#!/bin/bash

if [ "$#" -ne 1 ] || [ "$1" != "run" ]; then
    echo "Usage: $0 run" >&2
    exit 2
fi

echo "Hostname: $(hostname) | Date: $(date '+%Y-%m-%d %H:%M:%S')"

disk_pct=$(df -h / | awk 'NR==2 {gsub("%",""); print $5}')
echo "Disk used (/): ${disk_pct}%"

free -m | awk '/^Mem:/ {printf "Memory used: %s MB of %s MB\n", $3, $2}'

echo "Processes: $(ps -e --no-headers | wc -l)"

echo "Top 3 CPU processes:"
ps -eo pid,ppid,cmd,%cpu --sort=-%cpu | head -n 4

cron_status=$(systemctl is-active cron 2>/dev/null || echo "inactive")
echo "Service cron: $cron_status"

if [ "$disk_pct" -ge 90 ] 2>/dev/null; then
    echo "Warning: Disk usage on / is ${disk_pct}% (>= 90%)" >&2
    exit 1
fi

exit 0
