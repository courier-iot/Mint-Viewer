# Changelog

## v1.7.0

### Added

- The Recorder, a program of its own that the Core runs. It writes down what the boards say and how their numbers go, also while this window
  is closed. When you open it, the logs and charts have no gap
- Boards that were heard in the last 24 hours show up with their logs even if they are away right now

### Removed

- Nothing

### Changed

- The window only writes logs and numbers itself while no Recorder runs. What it wrote before stays and is shown together with the rest
- Up to 12,000 lines of each board are there after a start, instead of 1,500
- The first update to this version stops all programs for a few seconds, because there is one more

The night pictures still need the window to be open.

## v1.6.1

### Added

- Nothing

### Removed

- Nothing

### Changed

- Looking at the night pictures no longer ends the viewer with "too many files are in use already". It unpacked both pictures again each time
  the page was drawn and never let go of them, which also took more and more memory
- If a night picture is missing or damaged, the page says so instead of ending the viewer

## v1.6.0

### Added

- Doctor Moon looks after the boards as well. His drones, a program of their own that the Core runs, visit each board every few minutes and
  look whether its program is whole. They keep a sealed copy of a program that has done well for 10 minutes, and bring it back over the Wi-Fi if it
  got damaged or if the board had to go back to an older one. This needs programs made with Perigree v0.62.5 or later
- On the page System the drones fly to the boards when they really visit them
- The button Refresh on the page System looks at everything again and takes away boards that are gone

### Removed

- Nothing

### Changed

- The first update to this version stops all programs for a few seconds, because there is one more

## v1.5.1

### Added

- The sun changes its color with the work of the computer, as real stars do with their heat: red, orange, gold, white, and blue when it
  is hottest

### Removed

- Nothing

### Changed

- Names on the page System make room for each other
- The name of the shield is always above its line
- A frozen sun has an amber ring, so that it doesn't look like a hot one

## v1.5.0

### Added

- How much each device sends and gets, on the page of the shield: next to each device, and on the new part Traffic, with the fastest first.
  The router says it, so this needs a router with OpenWrt. Mint Viewer makes a key for that which can do nothing but this one question
- The sun shows the computer that it runs on: its name, how busy the processor is, memory, temperature and room on the disk. The harder
  it works, the wilder the sun burns

### Removed

- Nothing

### Changed

- Nothing

## v1.4.2

### Added

- Clicking the shield on the page System also shows its numbers

### Removed

- The asteroid called Shield. It was the same shield a second time

### Changed

- If something else gets the task shield, it is a bubble of its own instead of a rock on top of the first one

## v1.4.1

### Added

- Doctor Moon's drones: they float around him, and fly to the programs when he really looks at them, every 30 seconds. Every 10
  minutes he also checks his sealed copies, and then they stay longer
- Rescues show what was done: a stream of pieces for a sealed copy, a light from the sun for a new start, a heartbeat for waking the
  Core, and a comet when Linux had to help
- "Show its last rescue" plays it again

### Removed

- Doctor Moon no longer flies to whom he rescues

### Changed

- Nothing

## v1.4.0

### Added

- The page System: everything as a solar system in three dimensions, live. The Core is the sun, Doctor Moon watches from the edge and flies
  to whom he rescues, the shield is around the middle, and programs, boards and devices go around
- What is new is an asteroid without a task. Click it to give it a task (sun, guardian, planet, satellite, station, asteroid, shield or
  hidden), another name, or something to go around, and drag it to its place. This only changes the map, and it stays
- There is room for a second sun

### Removed

- Nothing

### Changed

- Nothing

## v1.3.1

### Added

- Before each start of the Core, Linux checks its file. If it is damaged or gone, one of two spare copies takes its place
- Linux watches the Core. If it is silent for a minute, as when Doctor Moon and the Core freeze together, Linux starts all of them again
- The log says when and why Linux had to start the Core again, and it counts on its card, under "Rescued today"

### Removed

- Nothing

### Changed

- Nothing

## v1.3.0

### Added

- If Doctor Moon is away when a program crashes, the Core starts it again without him. He looks at it when he is back

### Removed

- Nothing

### Changed

- The Core runs everything now, side by side: Doctor Moon, the house backup and the shield. If Doctor Moon crashes, freezes or gets an
  update, the others go on. Before, he had started them, so they went down with him
- Doctor Moon is only the doctor: sealed copies, repairs, trying new versions, and waking the Core
- The first update to this version stops all of them for a few seconds. What they know stays
- An update while they are stopped works. Before, the old versions were put back

## v1.2.3

### Added

- Doctor Moon notices if the Core freezes. After 20 seconds without a sign of life it wakes the Core, and nothing has to start again.
  If that doesn't help, it ends the Core, and Linux starts all of them again

### Removed

- Nothing

### Changed

- Rescues of a frozen Core count on its card, under "Rescued today"

## v1.2.2

### Added

- Nothing

### Removed

- Nothing

### Changed

- Updating Doctor Moon and the programs that it looks after works even if all of them are new. Before, the new Doctor Moon could take
  another new program for a damaged one and put the old one back, with "they didn't take the new versions"
- If Doctor Moon goes down while it tries a new version, it tries it once more

## v1.2.1

### Added

- Camera test: a Lamp button. It needs the Camera test of Stellar Forge v0.29.3 on the board
- Night flash test: when the Camera test says that it is dark, Mint Viewer asks every two hours for two pictures, one without the
  lamp and one with it. "Night" shows them next to each other, with time and date, and "Flash test" makes two at once

### Removed

- Nothing

### Changed

- Nothing

## v1.2.0

After the update, click Update on the page of Doctor Moon, so that the new shield goes on duty.

### Added

- The shield finds out what your devices are: their name, maker and kind, and why it thinks so. It listens first, and
  only asks devices that stay quiet
- A timeline of who was in the network when, over 24 hours or 7 days
- Watch: a message when a device that you chose comes or goes
- Devices that are gone can be removed
- Charts: click a number of a board to see how it went, for one board or for all
- Buttons for camera boards: light, night, exposure, size, lamp, and saving the picture. They need the newest Camera or
  Camera test of Stellar Forge on the board
- The example Camera shows up among the boards

### Removed

- Nothing

### Changed

- The shield looks about once a minute, not every two, and warns with what the new device is
- The saved log of all boards also has their numbers, the devices, and the log of Doctor Moon
- A board with another code than ours is left alone for ten minutes, not asked every few seconds

## v1.1.1

### Added

- Nothing

### Removed

- Nothing

### Changed

- A board that gets another name keeps its connection. Before, the viewer went on asking for the old name, which broke
  the connection to the new one every few seconds: lines and pictures were missing, and it said that the program is old
- The old name says what the board is called now, and can be removed at once

## v1.1.0

### Added

- Boards that are gone can be taken off the list: one with its ×, or all with "Remove gone". Their logs stay on the
  disk, and a board that comes back shows up by itself

### Removed

- Nothing

### Changed

- Nothing

## v1.0.0

### Added

- One window for the boards, Doctor Moon and the shield
- Doctor Moon and the shield start, stop, update and learn anew with a click, with a loading bar and the raw output
- Names for the devices the shield knows
- A look for new versions every 12 hours, and whenever you want

### Removed

- Nothing

### Changed

- Board Viewer and Doctor Moon for PC were two separate programs before
