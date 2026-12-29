#!/bin/bash
# AC plugged -> performance, battery -> balanced. Acts only on plug/unplug
# transitions so a manual profile choice is respected until the next change.
last=""
while true; do
  ac=$(cat /sys/class/power_supply/AC*/online 2>/dev/null | head -1)
  if [ -n "$ac" ] && [ "$ac" != "$last" ]; then
    if [ "$ac" = "1" ]; then prof=performance; else prof=balanced; fi
    busctl set-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile s "$prof"
    last="$ac"
  fi
  sleep 15
done
