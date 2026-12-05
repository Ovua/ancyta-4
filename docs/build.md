# Build

The build uses the assembly sources and `tools/build.c` from commit `3e29c0c` (`git checkout 3e29c0c`).

## Input

Two 256 KB files, the even (LSE) and odd (MSO) EPROM images of the R55 base. The script merges them byte by byte (even, odd) into one 512 KB image.

SHA-256 of the expected inputs:

```
f51fa3e445c8d90d38cd61abf4c5c6ba665d9423f0f7c7d88bde02c417f14364  R55_LSE.bin
faf0f950702d29b6cd016c922bbfc0614a50db41a706594d94bc8209c56f2224  R55_MSO.bin
```

## Steps

1. Merge the two images; write `os/base.bin` (merged image) and `os/font.bin` (the 5x7 font of the OS, 672 bytes at 0x7FC2E). Two modules include data from these files.
2. Assemble each module with `nasm -f bin`. Every `asm/` folder is on the include path.
3. Copy each module to its offset in the merged image (table `MODULES` in `tools/build.c`).
4. Apply `patches/T4Z2.txt`: one line per hook, `OFFSET HEXBYTES`.
5. Split into even / odd and check the CRC32.

## Defines

| Define | Value | Used by |
| --- | --- | --- |
| KSEG | 0x6C00 | fx, fxp, kp, asg, dska, dskb |
| FXDPREV | 0x3EC7 | kp, dskb |
| SONG_LEN, FX_LEN, X_LEN, KP_LEN | module sizes | loader |

## RAM map at run time

The loader copies the modules from EPROM to RAM at power on.

| RAM | Size | Module |
| --- | --- | --- |
| 06DF:0000 | 4083 | UNDO |
| 07DF:0000 | 7988 | RS (MEMORY SAVE at 07DF:0B80) |
| 09DF:0000 | 0x3FF7 | SONG |
| 11DF:0000 | 0x3FF8 | FX |
| 15DF:0000 | 0x3C00 | RKX (MAIN, settings, mixer) |
| 6C00:0000 | 0x400 | FXP |
| 6C00:0600 | 0x0E0E | KP |

## T4Z3: MAIN in EPROM

`tools/eprom.c` builds T4Z3 from the T4Z2 release.

Page table at run time (0x7ACB4): entry 6 (logical 0x18000) maps EPROM 0x08000, the MAIN module; entry 7 (logical 0x1C000) maps EPROM 0x10000, the access routines. The code runs at 1800:0000.

The variables keep their offsets in RAM at 15DF:0000-15DF:220F; the loader copies only this part (`X_LEN` 0x2210). Each access of the module to its own data goes through a short routine at 1800:4000 or above that sets DS to 15DF. One line per access in `main/eprom_sites.txt` (`OFFSET LENGTH KIND`):

| Kind | Access |
| --- | --- |
| A | fixed address |
| B | indexed address: RAM below 0x2210, EPROM above |
| C, D | PUSH / POP of a variable |
| F1-F4 | far pointers to variables passed to the base OS |

`core/eprom_layout.txt` holds the other changes (`OFFSET HEXBYTES`): far calls to the module at 1800, the TIME STRETCH onset buffer at 1C40:3C00 (linear 0x20000), the window table read from 1800:3800, sequence memory from 2040:0000, the RAM test lower limit, the page table entries.

| RAM | Size | Content |
| --- | --- | --- |
| 15DF:0000 | 0x2210 | MAIN variables |
| 2000:0000 | 0x400 | TIME STRETCH onsets |
| 2040:0000 | | sequence memory |

## Programming

Program `ANCYTA_T4Z2_LSE.bin` into the even socket and `ANCYTA_T4Z2_MSO.bin` into the odd socket, and run VERIFY on the programmer.
