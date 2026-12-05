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
| `effects/` | TIME STRETCH, REVERB, EQ, D-FILTER, effect pages; `filter/`: PROGRAM > SOUNDS 3 filter with Apply to pad, bank (A-D), all pads or all programs |
| `memory_save/` | MEMORY SAVE (resampling to a lower rate) |
| `rec_arm/` | REC ARM: one-loop live sampling from MAIN |
| `song/` | SONG mode, timeline, waveform drawing |
| `undo/` | Note UNDO on MAIN and STEP EDIT |
| `chop/` | CHOP: regions, BPM / musical division, lazy chop, manual cuts, transient detection; creates the slices and assigns them to pads |
| `groups/` | MUTE GROUPS: 16 groups per program, page with ALL / CLEAR / UNDO, voice cut on note on |
| `assign/` | ACTIONS > ASSIGN: hit a pad to give it the sound |
| `disk/` | DISK preview: listen to a .SND before loading it |
| `core/` | Module loader, resampling page, UI support |
| `docs/` | Build notes |
| `legacy/` | Earlier work: `poc/` (first waveform tests), `dev/` (DEV1-DEV72) and `wave/` (R01-R54), which led to the R55 base |

Components are written in C. Everything outside `legacy/` is C. The only assembly is the V53 bridge of the ported module (`core/ui_scope_v53.S`).

## C sources

```
cc -std=c99 -D_DEFAULT_SOURCE -O2 -c */*.c effects/*/*.c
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

T4Z3 runs the MAIN module (RKX) straight from EPROM. `tools/eprom.c` takes the T4Z2 release and writes `build/ANCYTA_T4Z3_LSE.bin` and `build/ANCYTA_T4Z3_MSO.bin`:

```
cc -O2 -o eprom tools/eprom.c
./eprom ANCYTA_T4Z2_LSE.bin ANCYTA_T4Z2_MSO.bin
```

| File | CRC32 |
| --- | --- |
| ANCYTA_T4Z3_LSE.bin | 034E1CF7 |
| ANCYTA_T4Z3_MSO.bin | 6CEB7671 |

See `docs/build.md` for details.

## Testing

### On the machine

Every release is programmed into a pair of 27C020 EPROMs and tested on an MPC 3000 with the sample memory fully expanded (32 MB). The hardware is the reference: a release ships only after it has run on the machine.

When a freeze in Edit Sound appeared only on the hardware, dedicated diagnostic builds (DEV68-DEV71) logged LCD ownership, input events and the stack to find it; DEV72 fixed it.

### Test emulator

Before a release goes to EPROM it runs on an in-house emulator of the MPC 3000: V53 CPU with the paged memory map, LCD controller, panel keys and pads, MIDI, interrupts, sample DMA and floppy. Tests are scripts that press keys and pads, play and record, and then check the LCD text, the sequence events and memory.

- more than 150 test scenarios, about 900 checks
- each bug fix comes with the scenario that reproduces it
- new builds are compared screen by screen with the previous release

### Build

The build is reproducible: the output is checked bit for bit (CRC32) against the release, and the bank at 0x74000-0x77FFF of the base image is verified unchanged.

### C on the V53

The first module compiled with gcc-ia16 (`core/ui_scope.c`) was run against T4Z2 in the emulator: LCD, variables and sequence identical at every step, Step Edit UNDO suite 19/19. Hardware test in progress.

## Milestones

| Date (2026) | |
| --- | --- |
| 6 Oct | First waveform drawn from sample memory on the MPC 3000 (proof of concept) |
| 7-27 Oct | Edit Sound editor, time stretch, BPM detection, chop (DEV1-DEV72) |
| 27 Oct - 2 Nov | New wave editor, manual chop, effects (R01-R54), then the R55 base |
| 7-9 Nov | REC ARM live sampling from MAIN, note UNDO |
| 12 Nov | SONG mode |
| 13-28 Nov | Effects module (4-band EQ, REVERB, TIME STRETCH), fades, ASSIGN, DISK preview |
| 29 Nov | Every open bug in the list closed |
| Dec | T4Z2 release; first module compiled from C for the V53; T4Z3: MAIN runs from EPROM |

## Version

T4Z3. See `CHANGELOG.md`.

Contact: 90systems.com
