#!/usr/bin/env bash

# --- Read memory info once (values in KiB) ---
while read -r key value _; do
    case "$key" in
        MemTotal:) mem_total=$value ;;
        MemAvailable:) mem_avail=$value ;;
    esac
done < /proc/meminfo

# Use MemAvailable if possible, fallback to MemFree
if [[ -z $mem_avail ]]; then
    mem_avail=$(grep '^MemFree:' /proc/meminfo | awk '{print $2}')
fi

# --- Calculate usage percentage ---
mem_used=$((mem_total - mem_avail))
percentage=$((100 * mem_used / mem_total))

# --- Colors ---
t4="#ff8d94"  # red
t3="#ff966c"  # orange
t2="#ffd8ab"  # yellow
t1="#c7fb6d"  # green
char=">"

# --- Choose bar indicator ---
if   (( percentage >= 98 )); then tui="%{F$t4}CRIT%{F-}"
elif (( percentage >= 90 )); then tui="%{F$t4}${char}${char}${char}${char}%{F-}"
elif (( percentage >= 85 )); then tui="%{F$t3}${char}${char}${char}%{F-}·"
elif (( percentage >= 75 )); then tui="%{F$t2}${char}${char}%{F-}··"
else                             tui="%{F$t1}${char}%{F-}···"
fi

# --- Output for Polybar ---
echo "Mem:[$tui]"

