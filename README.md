# IESM — Inazuma Eleven Save Manager

3DS homebrew that edits Inazuma Eleven GO-series saves (GO / Chrono Stones / Galaxy,
EU & JP) directly on console — no PC, no second console, no second copy.

Save format research lives in [NOTES.md](NOTES.md). Format and offsets are ported from
[Tiniifan/InazumaElevenSaveEditor](https://github.com/Tiniifan/InazumaElevenSaveEditor).

## Install on 3DS

Each [release](https://github.com/ulysse-bonneau/iesm/releases) has a QR code —
scan it with FBI (Remote Install → Scan QR Code), or enter the URL manually:

```
https://github.com/ulysse-bonneau/iesm/releases/latest/download/iesm.cia
```

A `.3dsx` for Homebrew Launcher is on the release page too. Once installed, use
**Check for updates** in the app to pull new versions.

## Features

- Auto-detects every GO-series save on the console (game card or installed title).
- **Secret link** level 0–3 (Galaxy/CS) or link unlock (GO), with the game's own guards.
- **SD-Link unlock**: data download + QR + GO/Chrono Stones link rewards.
- **Players**: level, GP/TP, freedom, invested stats (with the real seesaw rules on
  GO/CS), moves, avatars/totems, equipment, flags; recruit / replace / dismiss (last recruited, unequipped player only);
  a per-player **bank** on SD.
- **Teams**: coach/formation/kit/emblem, roster, kit numbers, position swap; a **team
  bank** on SD that restores across saves by stable IDs.
- **Save info**: name, team name, play time, prestige/friendship, coins.
- **Play records**: unlock all or toggle individually (Galaxy/CS).
- **Backups**: auto-backup before every write, plus manual create/rename/delete/restore,
  sorted per game under `sd:/IESM/<game>/`. Advanced submenu has debug diff/checksum tools.
- Two-screen UI; a running log on the bottom screen and in `sd:/IESM/log.txt`.

## Galaxy saves and the secure value

Galaxy has no inventory checksum. On save the game stores the file's 8-byte
trailer (CRC-32 + seed) as the 3DS secure value, and on load (digital copies)
it rejects a save whose trailer differs. Since v0.16.1 IESM keeps the trailer
unchanged on every Galaxy commit and adjusts bytes the game never reads so the
CRC still matches it, then deletes the stored secure value (the game sets a new
one on its next save). Inventory edits are supported again: quantities change
in place, a new item goes after the last entry of its group, and only a group's
newest item can be removed, once nothing equips or uses it. The automatic backup
taken before every commit is still the way back (Backups, newest, Restore).

Restore and import also delete the secure value, so an older backup is accepted.
Details in [NOTES.md](NOTES.md).

## Repo layout

- `3ds/` — the homebrew app (C, libctru).
- `pctool/iesave.py` — PC reference codec + CLI (`info` / `set-link` / `selftest`).
- `tests/parity.sh` — proves the C codec is byte-identical to the Python reference.
- `tools/` — asset and database generators (icon/banner/QR, players/items/moves/etc.).

For personal use on legitimately-owned games and saves only.
