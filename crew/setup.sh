#!/bin/sh
# Puts Doctor Moon, the Core, the backup controller of the house, the shield, the drones and the recorder into ~/doctor-moon and has
# Linux start them with the computer. If they are there already, it brings them up to date, and what they
# know stays. Lines that begin with "step" say how far it is, from 0 to 100.
crew=$(cd "$(dirname "$0")" && pwd)
to="$HOME/doctor-moon"
unit="$HOME/.config/systemd/user/doctor-moon.service"
all="core doctor_moon house_server shield drones recorder"
say() { echo "step $1 $2"; }
fail() { echo "Problem: $1"; exit 1; }
put() { cp "$crew/$1" "$to/$1.part" && chmod +x "$to/$1.part" && mv "$to/$1.part" "$to/$1"; }

[ "$(id -u)" = 0 ] && fail "this is for you, not for the administrator"
command -v systemctl >/dev/null || fail "this Linux has no systemd, which has to start Doctor Moon"
mkdir -p "$to" "$(dirname "$unit")" || fail "I can't make the folder $to"

on=no
# The Core reads only once which programs there are. When that changes, or who starts them (before v1.3.0 it was Doctor Moon),
# all of them change at once instead of one after the other. v1.6.0 brought the drones, v1.7.0 the recorder.
if [ -e "$to/core" ] && [ "$(cat "$to/layout" 2>/dev/null)" != 4 ]; then
  say 5 "There are more programs than before. Stopping for a moment to add them"
  systemctl --user stop doctor-moon 2>/dev/null
fi
[ "$(systemctl --user is-active doctor-moon 2>/dev/null)" = active ] && on=yes
if [ "$on" = no ]; then
  say 10 "Putting the programs into $to"
  for one in $all; do
    put "$one" || fail "$one can't be written"
  done
  # The sealed copies are of the ones before and would be put back. Doctor Moon and the Core make new ones when they start.
  # What the programs remember stays, and so do its copies.
  for one in $all; do
    rm -f "$to/new/$one" "$to/moon/$one.1" "$to/moon/$one.2" "$to/moon/$one.new" "$to/core_keeps/$one.1" "$to/core_keeps/$one.2" "$to/core_keeps/$one.new"
  done
  rm -rf "$to/spare"
  rm -f "$to/moon/list.1" "$to/moon/list.2" "$to/core_keeps/list.1" "$to/core_keeps/list.2"
  echo 4 > "$to/layout"
else
  for one in $all; do
    [ -e "$to/$one" ] || { say 5 "Adding $one"; put "$one"; }
  done
fi
# What the shield needs to find out what devices are, and what Linux runs before the Core.
for one in ears.py makers.txt start.sh; do
  cmp -s "$crew/$one" "$to/$one" || put "$one" || fail "$one can't be written"
done
[ -f "$to/wards.txt" ] || printf 'house_server house.txt\nshield shield.txt\ndrones boards.txt\nrecorder\n' > "$to/wards.txt"
grep -q '^shield' "$to/wards.txt" || printf '\nshield shield.txt\n' >> "$to/wards.txt"
grep -q '^drones' "$to/wards.txt" || printf '\ndrones boards.txt\n' >> "$to/wards.txt"
grep -q '^recorder' "$to/wards.txt" || printf '\nrecorder\n' >> "$to/wards.txt"
cat > "$unit.part" <<'UNIT'
[Unit]
Description=Doctor Moon
StartLimitIntervalSec=0

[Service]
WorkingDirectory=%h/doctor-moon
ExecStartPre=-/bin/sh %h/doctor-moon/start.sh
ExecStart=%h/doctor-moon/core
ExecStopPost=-/bin/sh %h/doctor-moon/start.sh over
NotifyAccess=all
WatchdogSignal=SIGKILL
Restart=always
RestartSec=2

[Install]
WantedBy=default.target
UNIT
if cmp -s "$unit.part" "$unit"; then
  rm "$unit.part"
else
  say 12 "Telling Linux how to start it with the computer"
  mv "$unit.part" "$unit"
  systemctl --user daemon-reload
fi

differ() {
  n=0
  for one in $all; do
    cmp -s "$crew/$one" "$to/$one" || n=$((n + 1))
  done
  echo $n
}
if [ "$on" = yes ] && [ "$(differ)" != 0 ]; then
  # They run, so they get tried first: Doctor Moon tries the others, and the Core tries Doctor Moon.
  mkdir -p "$to/new"
  hand() {
    say $2 "Handing over the new $1"
    cp "$crew/$1" "$to/new/$1.part" && chmod +x "$to/new/$1.part" && mv "$to/new/$1.part" "$to/new/$1"
  }
  # A new Doctor Moon goes first and alone. If it started while the one before still tried another program, it
  # would take that for damage and put the old one back.
  if ! cmp -s "$crew/doctor_moon" "$to/doctor_moon"; then
    hand doctor_moon 15
    i=0
    calm=0
    while [ $calm -lt 35 ]; do
      if cmp -s "$crew/doctor_moon" "$to/doctor_moon" && [ ! -e "$to/new/doctor_moon" ]; then
        calm=$((calm + 1))
      else
        calm=0
      fi
      i=$((i + 1))
      [ $i -gt 150 ] && fail "the Core didn't take the new Doctor Moon. The log says why"
      [ $((i % 5)) = 0 ] && say 18 "The new Doctor Moon is being tried for 30 seconds"
      sleep 1
    done
  fi
  for one in $all; do
    cmp -s "$crew/$one" "$to/$one" || hand "$one" 25
  done
  i=0
  calm=0
  while [ $calm -lt 35 ]; do
    if [ "$(differ)" = 0 ] && [ -z "$(ls "$to/new" 2>/dev/null)" ]; then
      calm=$((calm + 1))
    else
      calm=0
    fi
    i=$((i + 1))
    [ $i -gt 240 ] && fail "they didn't take the new versions. The log says why"
    [ $((i % 5)) = 0 ] && say $((30 + i * 55 / 240)) "They are being tried, each for 30 seconds"
    sleep 1
  done
fi
say 90 "Starting"
systemctl --user enable doctor-moon 2>/dev/null
systemctl --user restart doctor-moon || fail "Linux can't start it"
loginctl enable-linger 2>/dev/null || echo "It only runs while you are signed in. To change that: sudo loginctl enable-linger $USER"
sleep 5
[ "$(systemctl --user is-active doctor-moon)" = active ] || fail "it didn't stay up"
say 100 "On duty"
