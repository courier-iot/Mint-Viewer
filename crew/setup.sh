#!/bin/sh
# Puts Doctor Moon, the Core, the backup controller of the house and the shield into ~/doctor-moon and has
# Linux start them with the computer. If they are there already, it brings them up to date, and what they
# know stays. Lines that begin with "step" say how far it is, from 0 to 100.
crew=$(cd "$(dirname "$0")" && pwd)
to="$HOME/doctor-moon"
unit="$HOME/.config/systemd/user/doctor-moon.service"
all="core doctor_moon house_server shield"
say() { echo "step $1 $2"; }
fail() { echo "Problem: $1"; exit 1; }
put() { cp "$crew/$1" "$to/$1.part" && chmod +x "$to/$1.part" && mv "$to/$1.part" "$to/$1"; }

[ "$(id -u)" = 0 ] && fail "this is for you, not for the administrator"
command -v systemctl >/dev/null || fail "this Linux has no systemd, which has to start Doctor Moon"
mkdir -p "$to" "$(dirname "$unit")" || fail "I can't make the folder $to"

on=no
[ "$(systemctl --user is-active doctor-moon 2>/dev/null)" = active ] && on=yes
if [ "$on" = no ]; then
  say 10 "Putting the programs into $to"
  for one in $all; do
    put "$one" || fail "$one can't be written"
  done
  # Copies of an older kind would be put back.
  for one in $all; do
    rm -f "$to/new/$one"
  done
else
  for one in $all; do
    [ -e "$to/$one" ] || { say 5 "Adding $one"; put "$one"; }
  done
fi
# What the shield needs to find out what devices are.
for one in ears.py makers.txt; do
  cmp -s "$crew/$one" "$to/$one" || put "$one" || fail "$one can't be written"
done
[ -f "$to/wards.txt" ] || printf 'house_server house.txt\nshield shield.txt\n' > "$to/wards.txt"
grep -q '^shield' "$to/wards.txt" || printf '\nshield shield.txt\n' >> "$to/wards.txt"
if [ ! -f "$unit" ]; then
  say 30 "Telling Linux to start it with the computer"
  cat > "$unit" <<'UNIT'
[Unit]
Description=Doctor Moon
StartLimitIntervalSec=0

[Service]
WorkingDirectory=%h/doctor-moon
ExecStart=%h/doctor-moon/core
Restart=always
RestartSec=2

[Install]
WantedBy=default.target
UNIT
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
  for one in $all; do
    if ! cmp -s "$crew/$one" "$to/$one"; then
      say 20 "Handing over the new $one"
      cp "$crew/$one" "$to/new/$one.part" && chmod +x "$to/new/$one.part" && mv "$to/new/$one.part" "$to/new/$one"
    fi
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
    [ $((i % 5)) = 0 ] && say $((25 + i * 60 / 240)) "They are being tried, each for 30 seconds"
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
