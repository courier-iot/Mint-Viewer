# Changelog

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
