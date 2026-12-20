### THIS REPO IS STILL BEING UPDATED. 


# ANCYTA 4.0

New OS for the Akai MPC 3000. It runs on the original hardware from two 2 Mbit EPROMs (even / odd) and adds sound editing, chop, effects, REC ARM live sampling, song mode, mute groups and many workflow changes to the base OS.




## Compiling the C for the V53

The C is compiled for the V53 with gcc-ia16 (target `ia16-elf`, `-march=v30`). Each ported module has a short bridge file (`*_v53.S`) with its entry points and the calls into the base OS, and a linker script that places it at its address.

Ported so far: `core/ui_scope.c` (UNDO notice, live take registration).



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
