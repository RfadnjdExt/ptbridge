import struct, sys, capstone, pickle
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
d = open(r'C:\Program Files\Cisco Packet Tracer 9.0.0\bin\meta.exe', 'rb').read()
m = pickle.load(open(r'C:\Users\User\Downloads\0c00f9529f2830fbde93bad13d33a6cf\ptbridge\meta_imports.pkl', 'rb'))
ib, th, secs, imports = m['ib'], m['thunk2slot'], m['secs'], m['imports']

def rva2off(rva):
    for n, (va, vsz, ra, rsz) in secs.items():
        if va <= rva < va + max(vsz, rsz):
            return ra + (rva - va)
    return None

def rstring(rva):
    fo = rva2off(rva)
    if fo is None:
        return None
    s = d[fo:fo + 120].split(b'\x00')[0]
    try:
        t = s.decode('ascii')
    except Exception:
        return None
    if len(t) > 1 and all(32 <= ord(c) < 127 for c in t):
        return t
    return None

md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_64)
if len(sys.argv) >= 4:
    start = int(sys.argv[1], 16)
    end = int(sys.argv[2], 16)
    outpath = sys.argv[3]
else:
    start, end, outpath = 0x2300, 0x3920, r'C:\Users\User\Downloads\0c00f9529f2830fbde93bad13d33a6cf\ptbridge\meta_main.asm'
fo = rva2off(start)
code = d[fo:fo + (end - start)]
out = open(outpath, 'w')
for insn in md.disasm(code, ib + start):
    va = insn.address - ib
    note = ''
    if insn.mnemonic == 'call':
        if '[rip' in insn.op_str:
            try:
                disp = int(insn.op_str.split('+')[-1].replace(']', '').strip(), 16)
                tgt = (va + insn.size) + disp
                if (ib + tgt) in imports:
                    note = ' ; import ' + str(imports[ib + tgt])
                else:
                    note = ' ; [iq ' + hex(tgt) + ']'
            except Exception:
                pass
        else:
            try:
                t = int(insn.operands[0].imm) - ib
                note = ' ; ' + (th[t][1] if t in th else 'sub_' + format(t, 'x'))
            except Exception:
                pass
    elif insn.mnemonic in ('lea', 'mov', 'cmp') and '[rip' in insn.op_str:
        try:
            disp = int(insn.op_str.split('+')[-1].replace(']', '').strip(), 16)
            tgt = (va + insn.size) + disp
            s = rstring(tgt)
            if s:
                note = ' ; "' + s[:90] + '"'
            elif (ib + tgt) in imports:
                note = ' ; import ' + str(imports[ib + tgt])
            else:
                note = ' ; ' + hex(tgt)
        except Exception:
            pass
    out.write('%05x  %-7s %s%s\n' % (va, insn.mnemonic, insn.op_str, note))
out.close()
print('written', outpath)


