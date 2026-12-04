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

Components are written in C. The small parts that are only a few lines of V53 code stay in assembly (`assign/`, `disk/`) and are assembled with NASM.

## C sources

```
cc -std=c99 -D_DEFAULT_SOURCE -O2 -c effects/*/*.c \
   memory_save/*.c main/*.c other/*.c mixer/delay_tempo.c \
   edit_sound/*.c song/*.c undo/*.c rec_arm/*.c core/*.c
```

## Compiling the C for the V53

The C is compiled for the V53 with gcc-ia16 (target `ia16-elf`, `-march=v30`). Each ported module has a short bridge file (`*_v53.S`) with its entry points and the calls into the base OS, and a linker script that places it at its address.

Ported so far: `core/ui_scope.c` (UNDO notice, live take registration).

```
make -C core
cc -O2 -o v53 tools/v53.c
./v53 ANCYTA_T4Z2_LSE.bin ANCYTA_T4Z2_MSO.bin
```

`tools/v53.c` takes the T4Z2 release, puts the compiled modules in place and writes `build/ANCYTA_V53_LSE.bin` and `build/ANCYTA_V53_MSO.bin`. The other C files are not ported yet and still build only on a PC.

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
