#!/bin/sh
# Linux runs this before each start of the Core, and after each end:
#   start.sh          is the Core's file as it has to be? If not, one of two spare copies takes its place
#   start.sh over     remembers why the Core ended, so that the log can say it
# Without the Core nothing else runs that could repair it. That is why this is so short: whatever goes wrong in here, the
# Core gets started anyway.
cd "$HOME/doctor-moon" || exit 0
note() { echo "$(date '+%F %T')  $1" >> moon.log; }
sum() { sha256sum "$1" 2>/dev/null | cut -d ' ' -f 1; }

if [ "$1" = over ]; then
  # If Doctor Moon ended it, he says so himself.
  [ -e moon/core.ended ] || case "$SERVICE_RESULT" in
    watchdog) echo "It gave Linux no sign of life for a minute, so Linux ended it and started all of us again" > spare/why ;;
    signal | core-dump) echo "It was ended by force ($EXIT_STATUS), so Linux started all of us again" > spare/why ;;
    exit-code) echo "It stopped with a problem ($EXIT_STATUS), so Linux started all of us again" > spare/why ;;
  esac
  exit 0
fi

right=$(cat spare/core.sum 2>/dev/null)
if [ -n "$right" ] && [ "$(sum core)" != "$right" ]; then
  fixed=no
  for one in spare/core.1 spare/core.2; do
    if [ "$(sum $one)" = "$right" ]; then
      cp $one core.part && chmod +x core.part && sync core.part && mv core.part core && fixed=yes
      break
    fi
  done
  if [ $fixed = yes ]; then
    echo "Its file was damaged or gone, so Linux put back a spare copy before the start" > spare/why
  else
    note "core is damaged, and so are both spare copies. Please click Update in Mint Viewer, or put it on duty again"
  fi
fi
if [ -s spare/why ]; then
  note "core is up again. $(cat spare/why)"
  rm -f spare/why
fi
exit 0
