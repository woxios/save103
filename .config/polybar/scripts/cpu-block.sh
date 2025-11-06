#!/usr/bin/env bash

# --- Read CPU stats twice to calculate usage ---
read _ user nice system idle iowait irq softirq steal _ < /proc/stat
prev_total=$((user + nice + system + idle + iowait + irq + softirq))
prev_idle=$((idle + iowait))
sleep 0.5
read _ user nice system idle iowait irq softirq steal _ < /proc/stat
total=$((user + nice + system + idle + iowait + irq + softirq))
idle_all=$((idle + iowait))

total_diff=$((total - prev_total))
idle_diff=$((idle_all - prev_idle))

# Avoid division by zero
if (( total_diff == 0 )); then
    usage=0
else
    usage=$(( (100 * (total_diff - idle_diff)) / total_diff ))
fi

# --- Define colors and bar states ---
t4="#ff8d94"  # red
t3="#ff966c"  # orange
t2="#ffd8ab"  # yellow
t1="#c7fb6d"  # green
char=">"

# --- Choose visual indicator ---
if   (( usage >= 92 )); then tui="%{F$t4}CRIT%{F-}"
elif (( usage >= 85 )); then tui="%{F$t4}${char}${char}${char}${char}%{F-}"
elif (( usage >= 65 )); then tui="%{F$t3}${char}${char}${char}%{F-}·"
elif (( usage >= 56 )); then tui="%{F$t2}${char}${char}%{F-}··"
else                        tui="%{F$t1}${char}%{F-}···"
fi

# --- Output for Polybar ---
echo "Cpu:[$tui]"

