# Changelog

## T4Z3 - 2026-12-05
- The MAIN module (MAIN page, Ancyta settings, mixer and soft key bars) runs straight from EPROM and is no longer copied to RAM at power on. Only its variables (8.5 KB) stay in RAM.
- Free sequence memory: 25 KB less than T4Z2 (the two 16 KB pages of the module are now EPROM).

## T4Z2 - 2026-12-04
- DISK: copy, format and unit texts read SCSI/USB/CF (USB and CF through a SCSI emulator adapter). Same lengths, fields unchanged.

## T4Z - 2026-12-04
- TIME STRETCH, REVERB, EQ: MAIN, DISK and the other mode keys leave the page like BACK (audio stopped, unsaved result freed) and go to that mode.

## T4Y - 2026-12-04
- REVERB and EQ reserve the work memory like the other effects. With very large sequences in memory the page shows NOT ENOUGH MEMORY instead of calculating.

## T4W - 2026-12-04
- TIME STRETCH: PROCESS reserves and releases the work memory. Fixes other sounds being overwritten after PROCESS (fragmented wave after TAP TEMPO).
- Short results: the silence tail is written only to the new sound.

## T4V - 2026-12-03
- Power-on line and System Error screen texts.

## T4U - 2026-12-03
- RESAMPLING: NOT ENOUGH MEMORY when the result does not fit (was NOT PROCESSED).

## T4T - 2026-11-30
- MEMORY SAVE: a sound is converted to 3/4, 2/3 or 1/2 of its rate to take less sample memory, with tune compensation.

## T4S - 2026-11-30
- REC ARM armed during PLAY: the input voices are protected before the sequencer restarts. Fixes a sequence sound looping on its own.

## T4R - 2026-11-29
- SONG: the RAM of the key functions and effect previews moved out of the SONG data area. Fixes crashes on SONG PLAY and random freezes.
- RESAMPLING page drawn at once after loading.

## T4P, T4Q - 2026-11-29
- Sound list ordered by creation.
- RESAMPLING does not recalculate every waveform on entry.

## T4M - T4O - 2026-11-28
- Names of new sounds: code in capitals, number without zeros, at most 16 letters.
- REC ARM line shows the armed pad and state.

## T4A - T4L - 2026-11-27 / 2026-11-28
- Edit Sound: ASSIGN replaces TRIM; HIT A PAD TO ASSIGN.
- Edit Sound HELP menu: FADE IN / FADE OUT typed in ms; view follows START / END.
- DISK: preview with ENTER and F4 Play, also with Select disk.
- MAIN shortcuts: TK ON/OFF, SOLO, TRACK-, TRACK+ available on any F key.
- ASSIGN: takes the sound itself, not its list position; the pad's old voice stops.
- REVERB and EQ: pads play the preview.
- CHOP names: first 9 letters + _CHP<n>.

## T3Z - 2026-11-27
- Edit Sound FADE IN / FADE OUT, TIME STRETCH PLAY/STOP before and after PROCESS.

## T3U - T3Y - 2026-11-19 / 2026-11-26
- REC ARM rewritten on the RKX module; live sampling setting.

## T3N - T3T - 2026-11-14
- RKX module: MAIN shortcuts, CLEAN screen, Ancyta settings page.
- Soft key labels centred on the buttons.
- REVERB and EQ: PROCESS / KEEP / RENAME like the other effects.
- STEP EDIT: CLEAN Now line, UNDO with HELP.
- Mixer ALL key, delay tempo sync and presets.

## T0 - T3M - 2026-11-12 / 2026-11-14
- SONG mode: timeline, groups, build into SEQ 98.
- Waveform drawing, zoom, BPM / TAP TEMPO.
- Effects module: TIME STRETCH, REVERB, EQ, LPF / HPF, D-FILTER.

## NS7 - NS30 - 2026-11-07 / 2026-11-09
- Note UNDO on MAIN, LED feedback.
- First REC ARM.

## R01 - R55 - 2026-10-27 / 2026-11-06
- Wave editor line (legacy/wave): Edit Sound waveform and cache, BPM detection, CHOP (manual, transient), GROUPS, RENAME copy / paste, TIME STRETCH, SUB GATE, SATURATOR, SYMPHONIC, KEEP. R55 is the base of ANCYTA 4.0.

## DEV1 - DEV72 - 2026-10-07 / 2026-10-27
- First development line (legacy/dev): Edit Sound editor, groups, effects, chop, time stretch (hybrid, FAST, QUICK), BPM, grid, diagnostics on the machine.

## Waveform POC 0.1 - 1.2 - 2026-10-06
- First tests (legacy/poc): drawing the waveform of a sound on the LCD, reading sample memory by DMA.

First test on the machine 2026-10-26.
