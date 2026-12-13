# language: python, file: emu_serpent.py, target: meta.exe Serpent (fn 0x23700 keysched + 0x22e40 block)
# x86-64 subset interpreter over disasm.py output; ground truth = the asm itself
import pickle, struct, sys, re
sys.stdout.reconfigure(encoding='utf-8', errors='replace')

IB = 0x140000000
M = pickle.load(open('meta_imports.pkl', 'rb'))
SECS = M['secs']
with open(r'C:\Program Files\Cisco Packet Tracer 9.0.0\bin\meta.exe', 'rb') as f:
    EXE = f.read()

STACK = 0x00007FFF00000000
HEAP = 0x0000000020000000

def parse_asm(path):
    prog = {}
    for line in open(path):
        m = re.match(r'^([0-9a-f]{5,})\s+([a-z][a-z0-9]*)\s*(.*)$', line)
        if not m: continue
        addr, op, rest = int(m.group(1), 16), m.group(2), m.group(3).strip()
        if op == 'int3': continue
        ops = split_ops(rest)
        prog[IB + addr] = (op, ops)
    return prog

def split_ops(s):
    if not s: return []
    out, depth, cur = [], 0, ''
    for ch in s:
        if ch == '[': depth += 1
        elif ch == ']': depth -= 1
        if ch == ',' and depth == 0:
            out.append(cur.strip()); cur = ''
        else:
            cur += ch
    out.append(cur.strip())
    return out

REGS64 = ['rax','rbx','rcx','rdx','rsi','rdi','rbp','rsp','r8','r9','r10','r11','r12','r13','r14','r15']
REG_ALIASES = {}
for r in REGS64:
    REG_ALIASES[r] = (r, 64)
    REG_ALIASES['r' + str(REGS64.index(r)) + 'd' if r.startswith('r') and r[1:].isdigit() else r.replace('r','e',1)] = (r, 32)
REG_ALIASES.update({
    'eax':('rax',32),'ebx':('rbx',32),'ecx':('rcx',32),'edx':('rdx',32),
    'esi':('rsi',32),'edi':('rdi',32),'ebp':('ebp',32),'esp':('rsp',32),
    'ax':('rax',16),'bx':('rbx',16),'cx':('rcx',16),'dx':('rdx',16),
    'si':('rsi',16),'di':('rdi',16),'bp':('rbp',16),'sp':('rsp',16),
    'al':('rax',8),'bl':('rbx',8),'cl':('rcx',8),'dl':('rdx',8),
    'ah':('rax',8),'bh':('rbx',8),'ch':('rcx',8),'dh':('rdx',8),
    'sil':('rsi',8),'dil':('rdi',8),'bpl':('rbp',8),'spl':('rsp',8),
})
for i in range(8, 16):
    REG_ALIASES[f'r{i}d'] = (f'r{i}', 32)
    REG_ALIASES[f'r{i}w'] = (f'r{i}', 16)
    REG_ALIASES[f'r{i}b'] = (f'r{i}', 8)
XMM = {f'xmm{i}': i for i in range(16)}

class CPU:
    def __init__(self, prog):
        self.prog = prog
        self.r = {r: 0 for r in REGS64}
        self.x = [0] * 16 * 16
        self.flags = {'CF':0,'ZF':0,'SF':0,'OF':0}
        self.heap_ptr = HEAP
        self.hooks = {}
        self.trace = []

    def alloc(self, n):
        a = self.heap_ptr
        self.heap_ptr += (n + 15) & ~15
        return a

    # ---- register access ----
    def get(self, name):
        base, w = REG_ALIASES[name]
        v = self.r[base]
        if w == 64: return v
        if w == 32: return v & 0xFFFFFFFF
        if w == 16: return v & 0xFFFF
        return v & 0xFF

    def set(self, name, val):
        base, w = REG_ALIASES[name]
        if w == 64:
            self.r[base] = val & 0xFFFFFFFFFFFFFFFF
        elif w == 32:
            self.r[base] = val & 0xFFFFFFFF
        else:
            mask = 0xFFFF if w == 16 else 0xFF
            hi = 0xFFFF if w == 16 else 0xFF
            # byte stores into ah/bh/ch/dh handled crudely (not needed here)
            self.r[base] = (self.r[base] & ~mask) | (val & mask)

    # ---- memory ----
    def rd(self, addr, n):
        if IB <= addr < IB + 0x100000:
            off = addr - IB
            for _, (va, vsz, ra, rsz) in SECS.items():
                if IB + va <= addr < IB + va + vsz:
                    fo = ra + (addr - IB - va)
                    return EXE[fo:fo + n]
            raise RuntimeError(f'rd unmapped image {hex(addr)}')
        out = bytearray(n)
        m = _heap
        for i in range(n):
            out[i] = m.get(addr + i, 0)
        return bytes(out)

    def wr(self, addr, data):
        m = _heap
        for i, b in enumerate(data):
            m[addr + i] = b

    def rd32(self, addr): return struct.unpack('<I', self.rd(addr, 4))[0]
    def rd64(self, addr): return struct.unpack('<Q', self.rd(addr, 8))[0]
    def wr32(self, addr, v): self.wr(addr, struct.pack('<I', v & 0xFFFFFFFF))
    def wr64(self, addr, v): self.wr(addr, struct.pack('<Q', v & 0xFFFFFFFFFFFFFFFF))

    # ---- operand parse ----
    def ea(self, expr, ip_next):
        expr = expr.strip()
        if expr == 'rip':
            return ip_next, None
        if expr.startswith('rip'):
            m = re.match(r'rip\s*([+-])\s*(0x[0-9a-f]+|\d+)$', expr)
            d = int(m.group(2), 0)
            return (ip_next + d) if m.group(1) == '+' else (ip_next - d), None
        toks = re.findall(r'[a-z]+\d*|\d+', expr)
        base = None; idx = None; scale = 1; disp = 0
        sign = 1
        i = 0
        s = expr.replace('-', '+-')
        for part in [p for p in s.split('+') if p.strip()]:
            p = part.strip()
            neg = p.startswith('-')
            p = p.lstrip('-')
            if '*' in p:
                a, b = p.split('*')
                idx = REG_ALIASES[a.strip()][0]
                scale = int(b, 0)
            elif p in REG_ALIASES:
                base = REG_ALIASES[p][0]
            else:
                disp += (-1 if neg else 1) * int(p, 0)
        addr = 0
        if base: addr += self.r[base]
        if idx: addr += self.r[idx] * scale
        addr += disp
        return addr & 0xFFFFFFFFFFFFFFFF, None

    def read_operand(self, op, ip_next):
        op = op.strip()
        if op.startswith('[') or ' ptr ' in op:
            m = re.search(r'\[([^\]]+)\]', op)
            addr, _ = self.ea(m.group(1), ip_next)
            size = 8
            if 'xmmword ptr' in op: size = 16
            elif 'qword ptr' in op: size = 8
            elif 'dword ptr' in op: size = 4
            elif 'word ptr' in op: size = 2
            elif 'byte ptr' in op: size = 1
            if 'xmmword' in op:
                return ('xmm_mem', addr)
            if size == 1: return self.rd(addr, 1)[0]
            if size == 2: return struct.unpack('<H', self.rd(addr, 2))[0]
            if size == 4: return self.rd32(addr)
            return self.rd64(addr)
        if op in XMM: return ('xmm', XMM[op])
        if op in REG_ALIASES: return self.get(op)
        return int(op, 0)

    def write_operand(self, op, val, ip_next, full_val=None):
        op = op.strip()
        if op.startswith('[') or ' ptr ' in op:
            m = re.search(r'\[([^\]]+)\]', op)
            addr, _ = self.ea(m.group(1), ip_next)
            if 'xmmword ptr' in op:
                self.wr(addr, full_val)
                return
            if 'qword ptr' in op: self.wr64(addr, val)
            elif 'dword ptr' in op: self.wr32(addr, val)
            elif 'word ptr' in op: self.wr(addr, struct.pack('<H', val & 0xFFFF))
            else: self.wr(addr, bytes([val & 0xFF]))
            return
        if op in XMM:
            xi = XMM[op]
            self.x[xi * 16:(xi + 1) * 16] = full_val
            return
        self.set(op, val)

    def setflags_logic(self, v, w):
        if w == 32: v &= 0xFFFFFFFF
        elif w == 16: v &= 0xFFFF
        elif w == 8: v &= 0xFF
        self.flags['ZF'] = 1 if v == 0 else 0
        self.flags['SF'] = 1 if v & (1 << (w - 1)) else 0
        self.flags['CF'] = 0
        self.flags['OF'] = 0

    def setflags_sub(self, a, b, w):
        mask = (1 << w) - 1
        a &= mask; b &= mask
        res = (a - b) & mask
        self.flags['CF'] = 1 if a < b else 0
        self.flags['ZF'] = 1 if res == 0 else 0
        self.flags['SF'] = 1 if res & (1 << (w - 1)) else 0
        sign_a = (a >> (w - 1)) & 1
        sign_b = (b >> (w - 1)) & 1
        sign_r = (res >> (w - 1)) & 1
        self.flags['OF'] = 1 if sign_a != sign_b and sign_r != sign_a else 0
        return res

    RET_SENTINEL = 0x00000000DEAD0000

    def run(self, ip, args=None, max_steps=5_000_000):
        if args:
            for name, v in args.items():
                self.set(name, v)
        keys = sorted(self.prog.keys())
        succ = {}
        for i in range(len(keys) - 1):
            succ[keys[i]] = keys[i + 1]
        succ[keys[-1]] = keys[-1] + 1
        self.push64(self.RET_SENTINEL)
        steps = 0
        while True:
            steps += 1
            if steps > max_steps: raise RuntimeError('step limit')
            if ip == self.RET_SENTINEL:
                return steps
            if ip not in self.prog:
                raise RuntimeError(f'exec at unmapped {hex(ip)}')
            op, ops = self.prog[ip]
            ip_next = succ[ip]
            self.trace.append(ip)
            r = self.exec_one(op, ops, ip, ip_next)
            if r == 'ret':
                ip = self.pop64()
                continue
            if isinstance(r, int):
                ip = r
                continue
            ip = ip_next

    def pop64(self):
        v = self.rd64(self.r['rsp'])
        self.r['rsp'] = (self.r['rsp'] + 8) & 0xFFFFFFFFFFFFFFFF
        return v

    def push64(self, v):
        self.r['rsp'] = (self.r['rsp'] - 8) & 0xFFFFFFFFFFFFFFFF
        self.wr64(self.r['rsp'], v)

    def exec_one(self, op, ops, ip, ip_next):
        f = self.flags
        if op == 'nop': return None
        if op == 'movabs':
            self.write_operand(ops[0], int(ops[1], 0), ip_next); return None
        if op == 'mov':
            val = self.read_operand(ops[1], ip_next)
            full = None
            if isinstance(val, tuple) and val[0] == 'xmm_mem':
                full = self.rd(val[1], 16)
                self.write_operand(ops[0], None, ip_next, full_val=full)
                return None
            if isinstance(val, tuple) and val[0] == 'xmm':
                full = bytes(self.x[val[1] * 16:(val[1] + 1) * 16])
                self.write_operand(ops[0], None, ip_next, full_val=full)
                return None
            if isinstance(val, tuple): raise RuntimeError('mov tuple?')
            self.write_operand(ops[0], val, ip_next)
            return None
        if op == 'lea':
            m = re.search(r'\[([^\]]+)\]', ops[1])
            addr, _ = self.ea(m.group(1), ip_next)
            self.write_operand(ops[0], addr, ip_next)
            return None
        if op in ('xor', 'and', 'or'):
            a = self.read_operand(ops[0], ip_next)
            b = self.read_operand(ops[1], ip_next)
            if op == 'xor': res = a ^ b
            elif op == 'and': res = a & b
            else: res = a | b
            w = 64
            if ops[0] in REG_ALIASES: w = REG_ALIASES[ops[0]][1]
            if w == 32: res &= 0xFFFFFFFF
            self.write_operand(ops[0], res, ip_next)
            if ops[0] in REG_ALIASES and not (ops[0].startswith('r') and '[' in ops[1]):
                self.setflags_logic(res, w)
            elif '[' in ops[0]:
                pass
            return None
        if op == 'not':
            a = self.read_operand(ops[0], ip_next)
            w = REG_ALIASES[ops[0]][1] if ops[0] in REG_ALIASES else 64
            res = (~a) & ((1 << w) - 1)
            self.write_operand(ops[0], res, ip_next)
            return None
        if op == 'ror':
            a = self.read_operand(ops[0], ip_next)
            n = int(ops[1], 0)
            w = REG_ALIASES[ops[0]][1]
            res = ((a >> n) | (a << (w - n))) & ((1 << w) - 1)
            self.write_operand(ops[0], res, ip_next)
            return None
        if op == 'shl':
            a = self.read_operand(ops[0], ip_next)
            n = int(ops[1], 0)
            w = REG_ALIASES[ops[0]][1]
            res = (a << n) & ((1 << w) - 1)
            self.write_operand(ops[0], res, ip_next)
            return None
        if op == 'shr':
            a = self.read_operand(ops[0], ip_next)
            n = int(ops[1], 0)
            w = REG_ALIASES[ops[0]][1]
            res = (a & ((1 << w) - 1)) >> n
            self.write_operand(ops[0], res, ip_next)
            return None
        if op == 'add':
            a = self.read_operand(ops[0], ip_next)
            b = self.read_operand(ops[1], ip_next)
            w = REG_ALIASES.get(ops[0], (None, 64))[1]
            res = (a + b) & ((1 << w) - 1)
            self.write_operand(ops[0], res, ip_next)
            return None
        if op == 'sub':
            a = self.read_operand(ops[0], ip_next)
            b = self.read_operand(ops[1], ip_next)
            w = REG_ALIASES.get(ops[0], (None, 64))[1]
            res = self.setflags_sub(a, b, w)
            self.write_operand(ops[0], res, ip_next)
            return None
        if op == 'inc':
            a = self.read_operand(ops[0], ip_next)
            w = REG_ALIASES[ops[0]][1]
            res = (a + 1) & ((1 << w) - 1)
            self.write_operand(ops[0], res, ip_next)
            f['ZF'] = 1 if res == 0 else 0
            return None
        if op == 'cmp':
            a = self.read_operand(ops[0], ip_next)
            b = self.read_operand(ops[1], ip_next)
            w = REG_ALIASES.get(ops[0], (None, 64))[1]
            if ops[0].startswith('r') and REG_ALIASES[ops[0]][1] == 64 and not ops[0][1:].isdigit() and ops[0] in ('rax','rbx','rcx','rdx','rsi','rdi','rbp','rsp'):
                w = 64
            self.setflags_sub(a, b, w)
            return None
        if op == 'test':
            a = self.read_operand(ops[0], ip_next)
            b = self.read_operand(ops[1], ip_next)
            res = a & b
            w = REG_ALIASES.get(ops[0], (None, 64))[1]
            self.setflags_logic(res, w if w != 32 or True else 64)
            return None
        if op == 'cmovb':
            addr, _ = self.ea(re.search(r'\[([^\]]+)\]', ops[1]).group(1), ip_next) if '[' in ops[1] else (None, None)
            val = self.read_operand(ops[1], ip_next)
            if f['CF']:
                self.write_operand(ops[0], val, ip_next)
            return None
        if op in ('je', 'jne', 'jb', 'jbe', 'ja', 'jae', 'jmp'):
            tgt = int(ops[0], 16) if not ops[0].startswith('0x') else int(ops[0], 16)
            take = {'je': f['ZF'], 'jne': not f['ZF'], 'jb': f['CF'], 'jbe': f['CF'] or f['ZF'],
                    'ja': not f['CF'] and not f['ZF'], 'jae': not f['CF'], 'jmp': True}[op]
            if isinstance(take, int): take = bool(take)
            if op != 'jmp' and not take: return None
            if ops[0].startswith('0x') or True:
                return tgt if tgt >= IB else IB + tgt
        if op == 'call':
            if '[' in ops[0]:
                m = re.search(r'\[([^\]]+)\]', ops[0])
                addr, _ = self.ea(m.group(1), ip_next)
                tgt = self.rd64(addr)
            elif ops[0] in REG_ALIASES:
                tgt = self.read_operand(ops[0], ip_next)
            else:
                tgt = int(ops[0], 16)
            if tgt in self.hooks:
                self.hooks[tgt](self)
                return None
            if tgt < IB:
                raise RuntimeError(f'call through low addr {hex(tgt)} @ {hex(ip)}')
            self.push64(ip_next)
            return tgt
        if op == 'push':
            v = self.read_operand(ops[0], ip_next)
            if ops[0] in REG_ALIASES and REG_ALIASES[ops[0]][1] < 64:
                pass
            self.push64(v)
            return None
        if op == 'pop':
            v = self.pop64()
            self.write_operand(ops[0], v, ip_next)
            return None
        if op == 'ret':
            return 'ret'
        if op == 'bts':
            a = self.read_operand(ops[0], ip_next)
            n = self.read_operand(ops[1], ip_next)
            w = REG_ALIASES[ops[0]][1]
            f['CF'] = (a >> n) & 1
            res = a | (1 << n)
            self.write_operand(ops[0], res & ((1 << w) - 1), ip_next)
            return None
        if op == 'xorps':
            xi = XMM[ops[0]]
            if ops[0] == ops[1]:
                self.x[xi * 16:(xi + 1) * 16] = bytes(16)
            return None
        if op == 'movups':
            m = re.search(r'\[([^\]]+)\]', ops[1])
            if m:
                addr, _ = self.ea(m.group(1), ip_next)
                self.wr(addr, bytes(self.x[XMM[ops[1]] * 16:XMM[ops[1]] * 16 + 16]))
                return None
            m = re.search(r'\[([^\]]+)\]', ops[0])
            if m:
                addr, _ = self.ea(m.group(1), ip_next)
                self.x[XMM[ops[0]] * 16:XMM[ops[0]] * 16 + 16] = self.rd(addr, 16)
                return None
            raise RuntimeError('movups reg,reg')
        raise RuntimeError(f'unhandled op {op} {ops} @ {hex(ip)}')


_heap = {}


def hook_memcpy(c):
    dst, src, n = c.r['rcx'], c.r['rdx'], c.r['r8']
    c.wr(dst, c.rd(src, n))

def hook_memset(c):
    dst, val, n = c.r['rcx'], c.r['rdx'] & 0xFF, c.r['r8']
    c.wr(dst, bytes([val]) * n)

def hook_ret(c): pass

def hook_abort(c):
    raise RuntimeError('abort path hit')


PROG = {}
PROG.update(parse_asm('fn_23700.asm'))
PROG.update(parse_asm('serpent_core.asm'))


def serpent_setkey(cpu, key: bytes, rounds=32):
    out = cpu.alloc(0x220)
    kbuf = cpu.alloc(len(key))
    cpu.wr(kbuf, key)
    cpu.r.update({'rsp': STACK + 0x4000})
    cpu.hooks[0x140025f89] = hook_memcpy
    cpu.hooks[0x140025f8f] = hook_memset
    cpu.hooks[0x1400246f0] = hook_ret
    cpu.hooks[0x140025f7d] = hook_abort
    cpu.hooks[0x140004a30] = hook_abort
    cpu.hooks[0x140005b80] = hook_abort
    cpu.run(IB + 0x23700, args={'rcx': out, 'edx': rounds, 'r8': kbuf, 'r9': len(key)})
    return out


def serpent_block(cpu, subkeys, block: bytes, xorblock=None):
    obj = cpu.alloc(0x300)
    cpu.wr64(obj + 0x238, subkeys)
    inp = cpu.alloc(16)
    out = cpu.alloc(16)
    cpu.wr(inp, block)
    x = 0
    if xorblock is not None:
        x = cpu.alloc(16)
        cpu.wr(x, xorblock)
    cpu.r['rsp'] = STACK + 0x2000
    cpu.run(IB + 0x22e40, args={'rcx': obj, 'rdx': inp, 'r8': x, 'r9': out})
    return cpu.rd(out, 16)


def main():
    cpu = CPU(PROG)
    key = bytes([0xAB]) * 16
    subkeys = serpent_setkey(cpu, key)
    print('subkeys[0..3]:', cpu.rd(subkeys, 16).hex())
    print('subkeys[32]:', cpu.rd(subkeys + 0x80, 16).hex())
    pt = bytes(16)
    ct = serpent_block(cpu, subkeys, pt)
    print('E_AB(00*16):', ct.hex())
    back = serpent_block(cpu, subkeys, ct)
    print('decrypt back:', back.hex())
    # count actual instructions executed
    print('keysched steps traced:', len(cpu.trace))


if __name__ == '__main__':
    main()
