#!/bin/sh
# Asks the router how much each device sends and gets. Only the router knows that: this computer sees nothing but its own
# traffic. It works with routers that run OpenWrt.
#   traffic.sh key      makes a key for this, if there is none yet, and says what has to be put into the router
#   traffic.sh watch    asks every 5 seconds, over one connection
#   traffic.sh forget   throws the key away
#
# The key can do nothing but this one question, whatever anyone does with it: what the router runs for it stands in front of
# it, in the router. It can't change settings, open a terminal or see what somebody does.
moon="${XDG_DATA_HOME:-$HOME/.local/share}/mint-viewer"
key="$moon/router_key"
router=$(ip route 2>/dev/null | sed -n 's/^default via \([0-9.]*\).*/\1/p' | head -n 1)
[ -n "$MINT_ROUTER" ] && router=$MINT_ROUTER

# What the router does, for half an hour, and then we ask again. No " and no \ in here, or it can't read it.
ask='n=0;while [ $n -lt 360 ];do echo @;for i in $(iw dev|grep Interface|sed s/.*face.//);do iw dev $i station dump;done;set -- $(ip route|grep ^default|head -n 1);echo route $*;cat /proc/net/dev;[ $((n%6)) = 0 ]&&[ -x /usr/sbin/nlbw ]&&nlbw -c csv -g mac -n -q -s,;echo .||exit;n=$((n+1));sleep 5;done 2>/dev/null'

case "$1" in
  key)
    if [ ! -f "$key" ]; then
      command -v ssh-keygen >/dev/null || { echo "Problem: ssh is missing here. In a terminal: sudo apt install openssh-client"; exit 1; }
      mkdir -p "$moon"
      ssh-keygen -q -t ed25519 -N "" -C mint-viewer -f "$key" || exit 1
    fi
    echo "router $router"
    echo "key no-port-forwarding,no-pty,command=\"$ask\" $(cat "$key.pub")"
    ;;
  watch)
    [ -f "$key" ] || exit 1
    [ -n "$router" ] || { echo "Problem: no network"; exit 1; }
    # The router's own key is kept the first time, so that nobody can pretend to be it later.
    exec ssh -T -i "$key" -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=6 -o ServerAliveInterval=10 -o ServerAliveCountMax=3 \
      -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile="$moon/router_known" -p "${MINT_PORT:-22}" "root@$router" 2>&1
    ;;
  forget) rm -f "$key" "$key.pub" "$moon/router_known" ;;
  *) exit 2 ;;
esac
