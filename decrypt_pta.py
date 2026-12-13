# language: python, file: decrypt_pta.py, target: meta.exe metafile chain (reverse-XOR -> Serpent-EAX -> xorpass -> qCompress)
# decrypts *.pta produced by meta.exe; validates via zlib oracle (level-independent)
import struct, sys, zlib
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
from emu_serpent import CPU, PROG, serpent_setkey, serpent_block

KEY = bytes([0xAB]) * 16
NONCE = bytes([0xCD]) * 16

_cpu = CPU(PROG)
_subkeys = serpent_setkey(_cpu, KEY)
_cache = {}

def CIPH(block: bytes) -> bytes:
    if block in _cache:
        return _cache[block]
    out = serpent_block(_cpu, _subkeys, block)
    if len(_cache) < 4096:
        _cache[block] = out
    return out

# ---- CMAC (RFC 4493) over emulated Serpent ----
def dbl(b: bytes) -> bytes:
    v = int.from_bytes(b, 'big')
    carry = v >> 127
    v = (v << 1) & ((1 << 128) - 1)
    if carry:
        v ^= 0x87
    return v.to_bytes(16, 'big')

K1 = dbl(CIPH(bytes(16)))
K2 = dbl(K1)

def cmac(msg: bytes) -> bytes:
    n, rem = divmod(len(msg), 16)
    if len(msg) > 0 and rem == 0:
        body = msg[:-16]
        last = bytes(a ^ b for a, b in zip(msg[-16:], K1))
    else:
        body = msg[:n * 16]
        tail = msg[n * 16:] + b'\x80' + bytes(15 - rem)
        last = bytes(a ^ b for a, b in zip(tail, K2))
    x = bytes(16)
    for i in range(0, len(body), 16):
        blk = bytes(a ^ b for a, b in zip(x, body[i:i + 16]))
        x = CIPH(blk)
    return CIPH(bytes(a ^ b for a, b in zip(x, last)))

# ---- EAX (Crypto++ eax.cpp semantics, empty header) ----
def eax_decrypt(ct: bytes, tag: bytes):
    H = cmac(bytes(16) + NONCE)
    H1 = cmac(bytes(15) + b'\x01')
    T = cmac(bytes(15) + b'\x02' + ct)
    expect = bytes(a ^ b ^ c for a, b, c in zip(T, H, H1))
    # counter = H as big-endian 128-bit, +j
    ctr = int.from_bytes(H, 'big')
    ks = bytearray()
    nb = (len(ct) + 15) // 16
    for j in range(nb):
        ks += CIPH(((ctr + j) & ((1 << 128) - 1)).to_bytes(16, 'big'))
    pt = bytes(a ^ b for a, b in zip(ct, ks[:len(ct)]))
    return pt, (expect == tag)

# ---- reverse-XOR (sub_53f0 final loop) ----
def unrevert(d: bytes) -> bytes:
    n = len(d)
    out = bytearray(n)
    for i in range(n):
        out[i] = d[n - 1 - i] ^ ((n * (1 - i)) & 0xff)
    return bytes(out)

def xorpass(c: bytes) -> bytes:
    n = len(c)
    return bytes(b ^ (((n - i) if (i & 1) else (n + i)) & 0xff) for i, b in enumerate(c))

def qdecompress(y: bytes) -> bytes:
    assert len(y) >= 4, 'too short'
    hdr = struct.unpack('>I', y[:4])[0]
    data = zlib.decompress(y[4:])
    if hdr != len(data):
        raise ValueError(f'qCompress hdr(uncompressed) {hdr} != {len(data)}')
    return data

def decrypt_pta(data: bytes) -> tuple:
    eax_out = unrevert(data)
    diag = {}
    for taglen in (16,):
        ct, tag = eax_out[:-taglen], eax_out[-taglen:]
        try:
            pt, tagok = eax_decrypt(ct, tag)
        except Exception as e:
            diag[f'tag{taglen}'] = f'eax err {e}'
            continue
        diag[f'tag{taglen}'] = f'tag_ok={tagok}'
        if not tagok:
            continue
        try:
            z = xorpass(pt)
            x1 = qdecompress(z)
            x = xorpass(x1)
            xml = qdecompress(x)
            return xml, diag
        except Exception as e:
            diag[f'tag{taglen}'] += f' chain err: {e!r}'
    return None, diag

def main():
    path = sys.argv[1] if len(sys.argv) > 1 else r'target\release\ptmcp2.pta'
    data = open(path, 'rb').read()
    print(f'{path}: {len(data)} bytes')
    xml, diag = decrypt_pta(data)
    for k, v in diag.items():
        print(' ', k, v)
    if xml is None:
        print('FAILED')
        return 1
    print(f'XML {len(xml)} bytes')
    head = xml[:120]
    print('head:', head)
    if b'<PT_APP_META>' in xml and b'<?xml' in xml:
        print('ORACLE PASS')
        out = path + '.dec'
        try:
            open(out, 'wb').write(xml)
        except PermissionError:
            import os
            out = os.path.join(os.getcwd(), os.path.basename(path) + '.dec')
            open(out, 'wb').write(xml)
        print('written', out)
        return 0
    print('unexpected content')
    return 2

if __name__ == '__main__':
    sys.exit(main())
