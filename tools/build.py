import os
import subprocess
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIRS = ['main', 'effects', 'edit_sound', 'song', 'undo', 'rec_arm', 'assign', 'memory_save', 'disk', 'core']
KSEG = ['-DKSEG=0x6C00']
FXD = ['-DFXDPREV=0x3EC7']
LOADER = ['-DSONG_LEN=0x3FF7', '-DFX_LEN=0x3FF8', '-DX_LEN=0x3C00', '-DKP_LEN=0x0E0E']

MODULES = [
    ('rkx', 'main', [], 0x8000),
    ('song', 'song', [], 0x4000),
    ('fx', 'effects', KSEG, 0xC000),
    ('fxp', 'effects', KSEG, 0xBC00),
    ('kp', 'edit_sound', KSEG + FXD, 0x2B000),
    ('help', 'edit_sound', [], 0x7FAE),
    ('msv', 'memory_save', [], 0x29B80),
    ('lpf', 'effects', [], 0x2FEA4),
    ('dska', 'disk', KSEG, 0x9F3A),
    ('dskb', 'disk', KSEG + FXD, 0xA238),
    ('rarm', 'rec_arm', [], 0xA088),
    ('live', 'rec_arm', [], 0xA1D0),
    ('asg', 'assign', KSEG, 0xA242),
    ('led46', 'undo', [], 0x7ABC0),
    ('loader', 'core', LOADER, 0x3B675),
    ('rkx_ext1', 'main', [], 0x96F4),
    ('rkx_ext2', 'main', [], 0x9D4C),
    ('rkx_ext3', 'main', [], 0xA300),
    ('rkx_ext4', 'main', [], 0xAF80),
    ('undo_module', 'undo', [], 0x28000),
    ('rs_module', 'core', [], 0x29000),
    ('rs_ext1', 'core', [], 0x2AB00),
    ('rs_ext2', 'core', [], 0x2AD20),
    ('rec_arm_core', 'rec_arm', [], 0x2E990),
]

EXPECT = {'LSE': 0x7F418369, 'MSO': 0x2D077F6D}
PROTECTED = (0x74000, 0x78000)


def merge(lse, mso):
    a = open(lse, 'rb').read()
    b = open(mso, 'rb').read()
    m = bytearray(len(a) * 2)
    m[0::2] = a
    m[1::2] = b
    return m


def assemble(name, folder, defs, out):
    inc = []
    for d in DIRS:
        inc += ['-I', os.path.join(ROOT, d, 'asm') + os.sep]
    inc += ['-I', ROOT + os.sep]
    dst = os.path.join(out, name + '.bin')
    src = os.path.join(ROOT, folder, 'asm', name + '.asm')
    subprocess.run(['nasm', '-f', 'bin', *inc, *defs, '-o', dst, src], check=True, cwd=ROOT)
    return open(dst, 'rb').read()


def patches(path):
    for line in open(path):
        line = line.strip()
        if line:
            off, data = line.split()
            yield int(off, 16), bytes.fromhex(data)


def main():
    if len(sys.argv) < 3:
        sys.exit('usage: build.py R55_LSE.bin R55_MSO.bin [outdir]')
    out = sys.argv[3] if len(sys.argv) > 3 else os.path.join(ROOT, 'build')
    os.makedirs(out, exist_ok=True)
    m = merge(sys.argv[1], sys.argv[2])
    if len(m) != 0x80000:
        sys.exit('R55 images must be 256 KB each')
    osdir = os.path.join(ROOT, 'os')
    os.makedirs(osdir, exist_ok=True)
    open(os.path.join(osdir, 'base.bin'), 'wb').write(m)
    open(os.path.join(osdir, 'font.bin'), 'wb').write(m[0x7FC2E:0x7FC2E + 672])
    keep = bytes(m[PROTECTED[0]:PROTECTED[1]])
    for name, folder, defs, off in MODULES:
        b = assemble(name, folder, defs, out)
        m[off:off + len(b)] = b
    for off, data in patches(os.path.join(ROOT, 'patches', 'T4Z2.txt')):
        m[off:off + len(data)] = data
    if bytes(m[PROTECTED[0]:PROTECTED[1]]) != keep:
        sys.exit('protected bank changed')
    ok = True
    for tag, half in (('LSE', m[0::2]), ('MSO', m[1::2])):
        crc = zlib.crc32(half) & 0xFFFFFFFF
        open(os.path.join(out, 'ANCYTA_T4Z2_%s.bin' % tag), 'wb').write(half)
        good = crc == EXPECT[tag]
        ok &= good
        print('ANCYTA_T4Z2_%s.bin CRC32 %08X %s' % (tag, crc, 'OK' if good else 'MISMATCH'))
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()
