# Mint Viewer (v1.7.0)

Your ESP32 boards, Doctor Moon and the shield of your home, in one window on Linux Mint. Made in
[Perigree](https://github.com/courier-iot/Perigree).

- **Boards**: finds every board on your Wi-Fi that runs a stress test, the camera test or another program that can be
  watched. It shows their numbers and what they say, and writes it all down, a file for each board. Boards that are
  gone for a minute can be taken off the list. Click a number for its chart over an hour, 6 hours or a day. With a
  camera board you also get its picture, and buttons for its light, size and more
- **System**: all of it as a solar system in three dimensions, as it is right now. Drag to turn it, click something to give it a
  name and a task, and drag it to its place
- **The Core**: runs everything, Doctor Moon, the backup controller of your house and the shield, side by side
- **Doctor Moon**: looks after the programs of your home and rescues one that crashes, hangs or gets damaged. You see
  what it does while it does it
- **Drones**: visit your boards over the Wi-Fi, keep sealed copies of their programs, and bring one back if a board lost it. The boards need
  programs made with Perigree v0.62.5 or later, with `wifi.updates` and the code STAR-2077 or MOON-4185, as in the examples. For other codes, write them into
  `~/doctor-moon/boards_code.txt`, one in each line
- **Recorder**: writes down what the boards say and how their numbers go, also while the window is closed. The window reads it when
  you open it
- **Shield**: learns for 24 hours what is normal in your network. Then it warns about new devices, a router that isn't
  yours and programs that suddenly let others connect. It only warns, it never blocks anything. It also finds out what
  your devices are, and shows who was there when over the last week
- **Traffic**: how much each device sends and gets, if your router runs OpenWrt. It is a part of the page of the shield, and says
  there how to connect the router. The key for that can only ask this one question. You can see it in `crew/traffic.sh`

## How the shield knows what a device is

1. It listens. Many devices call out their name and what they can do by themselves
2. Who stays quiet gets asked: for its name, and for the page about itself that TVs, speakers and printers have. The
   router is asked for the names that it knows
3. The first half of a device's number says who made it. That list is in the package

From this it makes a guess, and says why. Devices can say about themselves what they like, so a guess is no proof. A
name of yours always counts more. All of this stays in your home network.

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
| Logs and numbers of the boards | `~/doctor-moon/records` |
| The same from before v1.7.0, or while no Recorder runs, and the night pictures | `~/.local/share/mint-viewer` |
| Programs, logs, devices and what the shield knows | `~/doctor-moon` |
| The app itself | `/opt/mint-viewer` |

Removing the app doesn't touch the first three, and Doctor Moon stays on duty. To end that, click **Stop** on its page
before.

## Make it yourself

Put the files in a repo of your own. GitHub Actions checks them, makes the package and releases it as `vX.Y.Z`, the
version in `version.txt`. For update checks in your own copy, change `place_` in `app/updates.peri`.

On your computer: `bash linux/pack.sh <the perigree program> out`

The license is MIT. The heavy font has its own, in `pack/heavy-license.txt`, and so has the list of makers, in
`pack/makers-license.txt`.
