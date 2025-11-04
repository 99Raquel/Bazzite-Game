#!/usr/bin/env bash
TS=$(date +"%F_%H-%M-%S")
mkdir -p /var/log/lab-health
C=/var/log/lab-health/top_${TS}.txt
{ echo "==== $(hostname) – ${TS} ===="; top -b -n 1; } > "$C" 2>&1
find /var/log/lab-health -type f -name 'top_*.txt' -mtime +7 -delete