# Mint Viewer (v1.1.1)

Your ESP32 boards, Doctor Moon and the shield of your home, in one window on Linux Mint. Made in
[Perigree](https://github.com/courier-iot/Perigree).

- **Boards**: finds every board on your Wi-Fi that runs a stress test, the camera test or another program that can be
  watched. It shows their numbers and what they say, and writes it all down, a file for each board. Boards that are
  gone for a minute can be taken off the list
- **Doctor Moon**: looks after the programs of your home and rescues one that crashes, hangs or gets damaged. You see
  what it does while it does it
- **Shield**: learns for 24 hours what is normal in your network. Then it warns about new devices, a router that isn't
  yours and programs that suddenly let others connect. It only warns, it never blocks anything

## Install

1. Download `mint-viewer-vX.Y.Z.deb` from the [releases](../../releases/latest).
2. Double-click it and choose Install.
3. Mint Viewer is in the menu.

Doctor Moon and the shield start when you click **Put it on duty** on their page. From then on they work without the
window, also after a restart. They live in `~/doctor-moon`. If you have an older Doctor Moon there, Mint Viewer takes
it over, with all it knows.

If boards don't show up, the firewall may be in the way: `sudo ufw allow 47474:47475/udp` and
`sudo ufw allow 47474:47475/tcp`.

## New versions

Mint Viewer asks GitHub every 12 hours if there is a new version, and whenever you click **Check for updates**. It
only downloads one when you click it, and the system asks for your password before it installs it. Nothing else goes to
the internet.

## Where things are

| What | Where |
| --- | --- |
| Logs of the boards | `~/.local/share/mint-viewer/log <board>.txt` |
| Programs, logs and what the shield knows | `~/doctor-moon` |
| The app itself | `/opt/mint-viewer` |

Removing the app doesn't touch the first two, and Doctor Moon stays on duty. To end that, click **Stop** on its page
before.

## Make it yourself

Put the files in a repo of your own. GitHub Actions checks them, makes the package and releases it as `vX.Y.Z`, the
version in `version.txt`. For update checks in your own copy, change `place_` in `app/updates.peri`.

On your computer: `bash linux/pack.sh <the perigree program> out`

The license is MIT. The heavy font has its own, in `pack/heavy-license.txt`.
