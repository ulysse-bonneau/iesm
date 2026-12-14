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

## Galaxy inventory editing is experimental

Galaxy guards its counter+inventory region with a custom Level-5 checksum (a
`FE FF`-tagged u16 pair at `0x8F6A`/`0x9F16`, plus related fields). IESM can't
reproduce it — every standard CRC16/CRC32/sum/Fletcher/word-hash was ruled out
against real samples, and the game's executable contains no CRC table, so it's a
bespoke bitwise routine. **Inventory edits may make the game reject a Galaxy
save.** The reference desktop editor has the identical limitation (its issue #14).

The safest way to duplicate items is **AR cheat codes** via Checkpoint or Luma's Rosalina cheat
menu (e.g. "All items ×99"). Cheats patch live RAM and the *game* writes the save,
so the checksum is always valid.

Since v0.16.0 IESM edits items again, following the game's own index scheme:
quantities change in place, a new item goes after the last entry of its group,
and only a group's newest item can be removed, once nothing equips or uses it. On
Galaxy these edits are **experimental**: the commit screen warns that the game may
reject the save if its checksum covers the inventory. The automatic backup taken
before every commit is the way back (Backups, newest, Restore). Everything else
IESM writes (secret link, players, teams, save info, records, banks) lives outside
this region.

Recovery: if a save shows "corrupted", restore the **newest** backup first — the
save carries an anti-rollback counter and older backups can be rejected.

## Repo layout

- `3ds/` — the homebrew app (C, libctru).
- `pctool/iesave.py` — PC reference codec + CLI (`info` / `set-link` / `selftest`).
- `tests/parity.sh` — proves the C codec is byte-identical to the Python reference.
- `tools/` — asset and database generators (icon/banner/QR, players/items/moves/etc.).

For personal use on legitimately-owned games and saves only.
