#!/usr/bin/env bash

# Get memory info (kB)
mem_total=$(grep -i '^MemTotal:' /proc/meminfo | awk '{print $2}')
mem_avail=$(grep -i '^MemAvailable:' /proc/meminfo | awk '{print $2}')

used=$((mem_total - mem_avail))
percent=$((100 * used / mem_total))
blocks=$(( (percent + 24) / 25 ))

# Cap the blocks between 0–4
((blocks < 0)) && blocks=0
((blocks > 4)) && blocks=4

# Choose color based on blocks
case $blocks in
  1) color="#c7fb6d" ;; # green
  2) color="#ffd8ab" ;; # yellow
  3) color="#ff966c" ;; # orange
  4) color="#ff8d94" ;; # red
  *) color="#c7fb6d" ;; # default (green)
esac

# Build bar
bar="["
for ((i=1; i<=4; i++)); do
    if (( i <= blocks )); then
        bar+="%{F$color}󰁹%{F-}"
    else
        bar+="·"
    fi
done
bar+="]"

# Output with color formatting for Polybar
echo "$bar"

