#!/bin/sh
# Looks at how Doctor Moon and the programs that it looks after are, and says it line by line. Mint Viewer
# asks every 3 seconds. This changes nothing.
moon="$HOME/doctor-moon"
crew=$(cd "$(dirname "$0")" && pwd)
if [ ! -e "$moon/core" ]; then
  echo "state none"
  echo end
  exit 0
fi
cd "$moon" || exit 1
if [ "$(systemctl --user is-active doctor-moon 2>/dev/null)" = active ]; then
  echo "state on"
else
  echo "state off"
fi
# How this computer is: its name, how busy the processor was so far and how long in all, memory, warmth, and room on the disk.
warm=
for one in /sys/class/hwmon/hwmon*; do
  case "$(cat "$one/name" 2>/dev/null)" in
    coretemp | k10temp | zenpower) warm=$(cat "$one/temp1_input" 2>/dev/null) ;;
  esac
done
[ -n "$warm" ] || for one in /sys/class/thermal/thermal_zone*; do
  [ "$(cat "$one/type" 2>/dev/null)" = x86_pkg_temp ] && warm=$(cat "$one/temp" 2>/dev/null)
done
echo "pc $(uname -n) $(awk '/^cpu /{for(i=2;i<=9;i++)all+=$i;print all-$5-$6,all}' /proc/stat) $(awk '/^MemTotal/{a=$2}/^MemAvailable/{b=$2}END{print a,b}' /proc/meminfo) ${warm:-0} $(df -Pk "$HOME" | awk 'NR==2{print $4}')"
today=$(date +%F)
for name in core doctor_moon $(sed -n 's/^\([A-Za-z0-9_-][A-Za-z0-9_-]*\).*/\1/p' wards.txt); do
  told="gone 0"
  for id in $(pgrep -x -u "$(id -u)" "$(echo "$name" | cut -c1-15)"); do
    if [ "$(readlink "/proc/$id/exe" | sed 's/ (deleted)$//')" = "$moon/$name" ]; then
      set -- $(ps -o stat=,etimes= -p "$id")
      case "$1" in
        T*) told="frozen $2" ;;
        ?*) told="up $2" ;;
      esac
    fi
  done
  falls=$(cat moon.log core_keeps.log drones.log 2>/dev/null | grep -c "^$today .*  $name is up again")
  fresh=same
  if [ -e "$crew/$name" ] && ! cmp -s "$crew/$name" "$name"; then
    fresh=older
  fi
  echo "ward $name $told $falls $fresh"
done
[ -f moon/checked ] && echo "checked $(cat moon/checked)"
for name in ears.py makers.txt start.sh; do
  [ -e "$name" ] && [ -e "$crew/$name" ] && ! cmp -s "$crew/$name" "$name" && echo "missing $name"
done
for name in doctor_moon house_server shield drones recorder ears.py makers.txt start.sh; do
  [ -e "$name" ] || echo "missing $name"
done
[ -f shield.txt ] && sed 's/^/know /' shield.txt
[ -f devices.txt ] && sed 's/^/dev /' devices.txt
[ -f visits.txt ] && tail -n 3000 visits.txt | sed 's/^/visit /'
[ -f boards.txt ] && sed 's/^/drone /' boards.txt
[ -f watch.txt ] && sed 's/^/watch /' watch.txt
[ -f shield.log ] && tail -n 200 shield.log | sed 's/^/seen /'
for log in moon.log core_keeps.log drones.log recorder.log; do
  [ -f "$log" ] && tail -n 150 "$log"
done | sort -s -k1,2 | tail -n 200 | sed 's/^/log /'
echo end
