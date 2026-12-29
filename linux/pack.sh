#!/bin/bash
# Builds all programs and makes the package for Linux Mint, Ubuntu and Debian:
#   linux/pack.sh <perigree> <where to>
set -e
perigree=$(realpath "$1"); to=$(realpath -m "$2"); cd "$(dirname "$0")/.."
version=$(tr -d '[:space:]' < version.txt)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
root="$work/mint-viewer"; opt="$root/opt/mint-viewer"
mkdir -p "$opt/crew" "$root/DEBIAN" "$root/usr/share/applications" "$root/usr/share/icons/hicolor/512x512/apps" \
  "$root/usr/share/doc/mint-viewer" "$root/usr/bin" "$to"
cp version.txt pack/version.txt
"$perigree" build --for linux app/main.peri --with pack --name "Mint Viewer" -o "$opt/viewer"
for one in core doctor_moon house_server shield drones recorder; do
  "$perigree" build --for linux "crew/$one.peri" -o "$opt/crew/$one"
done
cp crew/*.sh crew/ears.py crew/makers.txt "$opt/crew/"; cp linux/mint-viewer "$opt/"
cp linux/mint-viewer.desktop "$root/usr/share/applications/"
cp icon.png "$root/usr/share/icons/hicolor/512x512/apps/mint-viewer.png"
{ cat LICENSE; echo; echo "The letters of its titles:"; echo; cat pack/heavy-license.txt; echo; echo "The list of who made which device, from oui-data by silverwind, made of the public list of the IEEE:"; echo; cat pack/makers-license.txt; } > "$root/usr/share/doc/mint-viewer/copyright"
ln -s /opt/mint-viewer/mint-viewer "$root/usr/bin/mint-viewer"
cat > "$root/DEBIAN/control" <<CONTROL
Package: mint-viewer
Version: $version
Section: utils
Priority: optional
Architecture: amd64
Depends: curl, iproute2, openssh-client, procps, sed, gawk | mawk, python3
Recommends: libnotify-bin, xdg-utils
Installed-Size: $(du -sk "$root" | cut -f1)
Maintainer: courier-iot <courier-iot@users.noreply.github.com>
Homepage: https://github.com/courier-iot/Mint-Viewer
Description: Boards, Doctor Moon and the shield in one window
 Shows what boards made with Perigree say over the network, keeps programs
 alive with Doctor Moon, and warns about strange things in the home network.
CONTROL
find "$root" -type d -exec chmod 755 {} +
find "$root" -type f -exec chmod 644 {} +
chmod 755 "$opt/viewer" "$opt/mint-viewer" "$opt"/crew/*
chmod 644 "$opt/crew/makers.txt"
dpkg-deb --build --root-owner-group "$root" "$to/mint-viewer-v$version.deb"
