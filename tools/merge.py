import sys

def merge(lse, mso):
    a = open(lse, 'rb').read()
    b = open(mso, 'rb').read()
    if len(a) != len(b):
        sys.exit('EPROM images differ in size')
    out = bytearray(len(a) * 2)
    out[0::2] = a
    out[1::2] = b
    return out

if __name__ == '__main__':
    if len(sys.argv) != 4:
        sys.exit('usage: merge.py LSE.bin MSO.bin base.bin')
    m = merge(sys.argv[1], sys.argv[2])
    open(sys.argv[3], 'wb').write(m)
    open(sys.argv[3].rsplit('/', 1)[0] + '/font.bin' if '/' in sys.argv[3] else 'font.bin', 'wb').write(m[0x7FC2E:0x7FC2E + 672])
