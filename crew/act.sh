#!/bin/sh
# What the buttons of Mint Viewer do:
#   act.sh crash|freeze <program>     only programs in ~/doctor-moon, to see whether they get rescued
#   act.sh start|stop                 Doctor Moon and all that it looks after
#   act.sh know <kind> <number> <name>   something that the shield saw is fine
#   act.sh forget <kind> <number>    take something off that list; if it comes back, the shield warns again
#   act.sh watch <number>            tell when this device comes and goes, or no longer
#   act.sh learn                      the shield begins anew
moon="$HOME/doctor-moon"
cd "$moon" || exit 1
case "$1" in
  crash | freeze)
    sign=KILL
    [ "$1" = freeze ] && sign=STOP
    for id in $(pgrep -x -u "$(id -u)" "$(echo "$2" | cut -c1-15)"); do
      if [ "$(readlink "/proc/$id/exe" | sed 's/ (deleted)$//')" = "$moon/$2" ]; then
        kill "-$sign" "$id" && echo "$1 $2"
      fi
    done
    ;;
  start) systemctl --user start doctor-moon ;;
  stop) systemctl --user stop doctor-moon ;;
  know)
    KIND=$2 KEY=$3 NAME=$4 awk '
      $1 == ENVIRON["KIND"] && ($2 == "strange" || $2 == "known") && $3 == ENVIRON["KEY"] {
        $0 = $1 " known " $3 " " ENVIRON["NAME"]
      }
      { print }' shield.txt > shield.txt.new && mv shield.txt.new shield.txt
    ;;
  forget)
    KIND=$2 KEY=$3 awk '!($1 == ENVIRON["KIND"] && $3 == ENVIRON["KEY"])' shield.txt > shield.txt.new &&
      mv shield.txt.new shield.txt
    ;;
  watch)
    if grep -qxF "$2" watch.txt 2>/dev/null; then
      grep -vxF "$2" watch.txt > watch.txt.new
      mv watch.txt.new watch.txt
    else
      echo "$2" >> watch.txt
    fi
    ;;
  learn) echo "began 0" > shield.txt.new && mv shield.txt.new shield.txt ;;
  *) exit 2 ;;
esac
