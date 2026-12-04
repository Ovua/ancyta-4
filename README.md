# ANCYTA 4.0

Firmware extension for the Akai MPC 3000. It runs on the original V53 hardware from two 2 Mbit EPROMs (even / odd) and adds sound editing, chop, effects, REC ARM live sampling, song mode, mute groups and many workflow changes to the base OS.

This repository holds the source of everything ANCYTA adds. The base OS image is not included: the build starts from your own R55 EPROM images.

## Layout

| Folder | Content |
| --- | --- |
| `main/` | MAIN page: shortcuts on F1-F4, CLEAN screen, Ancyta settings page, soft key bars |
| `other/` | Settings storage (OTHER > Ancyta) |
| `mixer/` | Delay tempo sync and delay presets |
| `edit_sound/` | Waveform editor, zoom, fades, BPM / TAP, help menu |
| `effects/` | TIME STRETCH, REVERB, EQ, D-FILTER, LPF / HPF, effect pages |
| `memory_save/` | MEMORY SAVE (resampling to a lower rate) |
| `rec_arm/` | REC ARM: one-loop live sampling from MAIN |
| `song/` | SONG mode, timeline, waveform drawing |
| `undo/` | Note UNDO on MAIN and STEP EDIT |
| `assign/` | ACTIONS > ASSIGN |
| `disk/` | DISK preview, SCSI/USB/CF texts |
| `names/` | Naming of new sounds (`_CHP1`, `_TS1`, ...) |
| `core/` | Module loader and RAM-resident support code |
| `patches/` | Hooks into the base OS (offset + bytes) |
| `tools/` | Build script |
| `docs/` | Build notes |
| `legacy/` | Earlier work: `poc/` (first waveform tests), `dev/` (DEV1-DEV72) and `wave/` (R01-R54), which led to the R55 base |

Each component has an `asm/` folder with the V53 code that runs on the machine. The DSP algorithms and the settings logic also have a portable C implementation in `c/`. The C follows the same algorithms and fixed-point steps and is meant for testing on a PC and for porting.

## Build

Requirements: Python 3, NASM 2.15 or newer.

```
python3 tools/build.py R55_LSE.bin R55_MSO.bin
```

The script assembles every module, places it in the image, applies the hooks in `patches/T4Z2.txt` and writes `build/ANCYTA_T4Z2_LSE.bin` and `build/ANCYTA_T4Z2_MSO.bin`. It checks the CRC32 of both halves against the release:

| File | CRC32 |
| --- | --- |
| ANCYTA_T4Z2_LSE.bin | 7F418369 |
| ANCYTA_T4Z2_MSO.bin | 2D077F6D |

The bank at 0x74000-0x77FFF of the merged image is never modified; the build stops if it changes.

See `docs/build.md` for details.

## C reference code

```
cc -std=c99 -D_DEFAULT_SOURCE -O2 -c effects/time_stretch/c/time_stretch.c effects/reverb/c/reverb.c \
   effects/eq/c/eq.c memory_save/c/memory_save.c main/c/shortcuts.c other/c/settings.c \
   mixer/c/delay_tempo.c names/c/names.c
```

## Version

T4Z2. See `CHANGELOG.md`.

Contact: 90systems.com
