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

## Programming

Program `ANCYTA_T4Z2_LSE.bin` into the even socket and `ANCYTA_T4Z2_MSO.bin` into the odd socket, and run VERIFY on the programmer.
