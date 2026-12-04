# ANCYTA 4.0

New OS for the Akai MPC 3000. It runs on the original hardware from two 2 Mbit EPROMs (even / odd) and adds sound editing, chop, effects, REC ARM live sampling, song mode, mute groups and many workflow changes to the base OS.

This repository holds the source of everything ANCYTA adds. The base OS image is not included: Because of the Copyrights.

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
| `core/` | Module loader, resampling page, UI support |
| `docs/` | Build notes |
| `legacy/` | Earlier work: `poc/` (first waveform tests), `dev/` (DEV1-DEV72) and `wave/` (R01-R54), which led to the R55 base |

Components are written in C (`c/` folders). The small parts that are only a few lines of V53 code stay in assembly (`asm/` folders in `assign/` and `disk/`) and are assembled with NASM.

## C sources

```
cc -std=c99 -D_DEFAULT_SOURCE -O2 -c effects/*/c/*.c \
   memory_save/c/*.c main/c/*.c other/c/*.c mixer/c/delay_tempo.c \
   edit_sound/c/*.c song/c/*.c undo/c/*.c rec_arm/c/*.c core/c/*.c
```

## Compiling the C for the V53

The C can be ported to the V53 with gcc-ia16 (8086/80186 target). A ROM built this way also needs the `os_*` bindings (far calls into the base OS) and short assembly stubs for the hooks; these are not part of this repository, and the result is a new build, not bit-identical to T4Z2.

## Building the ROM

The EPROM image is built from the full V53 assembly sources, the hook table and the build tool. They are kept in the history at commit `3e29c0c`:

```
git checkout 3e29c0c
cc -O2 -o build-rom tools/build.c
./build-rom R55_LSE.bin R55_MSO.bin
```

Requirements: a C compiler and NASM 2.15 or newer. The tool checks the CRC32 of the output against the release:

| File | CRC32 |
| --- | --- |
| ANCYTA_T4Z2_LSE.bin | 7F418369 |
| ANCYTA_T4Z2_MSO.bin | 2D077F6D |

See `docs/build.md` for details.

## Version

T4Z2. See `CHANGELOG.md`.

Contact: 90systems.com
