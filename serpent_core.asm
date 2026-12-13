22e40  mov     qword ptr [rsp + 8], rbx
22e45  mov     qword ptr [rsp + 0x10], rbp
22e4a  mov     qword ptr [rsp + 0x18], rsi
22e4f  mov     qword ptr [rsp + 0x20], rdi
22e54  push    r14
22e56  mov     r10d, dword ptr [rdx]
22e59  mov     rbp, r8
22e5c  mov     r11d, dword ptr [rdx + 0xc]
22e60  mov     r14, r9
22e63  mov     ebx, dword ptr [rdx + 8]
22e66  mov     eax, dword ptr [rdx + 4]
22e69  mov     rsi, qword ptr [rcx + 0x238]
22e70  xor     r10d, dword ptr [rsi]
22e73  xor     eax, dword ptr [rsi + 4]
22e76  xor     ebx, dword ptr [rsi + 8]
22e79  xor     r11d, dword ptr [rsi + 0xc]
22e7d  mov     edi, ebx
22e7f  xor     edi, eax
22e81  xor     r11d, r10d
22e84  mov     edx, r11d
22e87  mov     ecx, r11d
22e8a  or      edx, r10d
22e8d  and     ecx, eax
22e8f  xor     edx, edi
22e91  xor     ecx, r10d
22e94  xor     edi, r11d
22e97  xor     r11d, ebx
22e9a  or      ebx, ecx
22e9c  xor     ebx, edi
22e9e  not     edi
22ea0  or      edi, ecx
22ea2  ror     ebx, 0x1d
22ea5  mov     eax, edi
22ea7  xor     eax, r11d
22eaa  or      r11d, edx
22ead  xor     ecx, eax
22eaf  xor     edi, r11d
22eb2  xor     edi, ebx
22eb4  mov     eax, r11d
22eb7  xor     eax, ecx
22eb9  ror     eax, 0x13
22ebc  xor     edi, eax
22ebe  ror     edi, 0x1f
22ec1  mov     r10d, edi
22ec4  shl     r10d, 7
22ec8  lea     r8d, [rax*8]
22ed0  xor     r10d, ebx
22ed3  xor     r8d, ebx
22ed6  xor     r8d, edx
22ed9  mov     edx, edi
22edb  xor     edi, dword ptr [rsi + 0x14]
22ede  xor     edx, eax
22ee0  ror     r8d, 0x19
22ee4  xor     edx, r8d
22ee7  xor     r10d, r8d
22eea  xor     r8d, dword ptr [rsi + 0x1c]
22eee  ror     edx, 0x1b
22ef1  xor     edx, dword ptr [rsi + 0x10]
22ef4  ror     r10d, 0xa
22ef8  not     edx
22efa  xor     r10d, dword ptr [rsi + 0x18]
22efe  mov     ecx, edx
22f00  and     edx, edi
22f02  not     r10d
22f05  xor     r10d, edx
22f08  or      edx, r8d
22f0b  xor     edi, edx
22f0d  xor     r8d, r10d
22f10  xor     edx, ecx
22f12  or      ecx, edi
22f14  or      r10d, edx
22f17  xor     edi, r8d
22f1a  xor     edx, edi
22f1c  ror     r8d, 0x1d
22f20  and     r10d, ecx
22f23  and     edi, r10d
22f26  mov     eax, r10d
22f29  ror     r10d, 0x13
22f2d  xor     edi, edx
22f2f  and     eax, edx
22f31  mov     edx, r10d
22f34  xor     eax, ecx
22f36  lea     r9d, [r10*8]
22f3e  xor     r9d, edi
22f41  xor     r9d, r8d
22f44  ror     r9d, 0x19
22f48  xor     edx, eax
22f4a  xor     edx, r8d
22f4d  ror     edx, 0x1f
22f50  mov     r11d, edx
22f53  shl     r11d, 7
22f57  xor     r11d, r9d
22f5a  xor     r11d, r8d
22f5d  mov     r8d, r9d
22f60  xor     r9d, dword ptr [rsi + 0x2c]
22f64  xor     r8d, r10d
22f67  xor     r8d, edx
22f6a  ror     r11d, 0xa
22f6e  xor     edx, dword ptr [rsi + 0x24]
22f71  xor     r11d, dword ptr [rsi + 0x28]
22f75  ror     r8d, 0x1b
22f79  xor     r8d, dword ptr [rsi + 0x20]
22f7d  mov     ecx, r8d
22f80  and     ecx, r11d
22f83  xor     ecx, r9d
22f86  or      r9d, r8d
22f89  xor     r9d, edx
22f8c  mov     eax, ecx
22f8e  xor     eax, edx
22f90  mov     ebx, r9d
22f93  xor     r11d, eax
22f96  xor     r8d, r11d
22f99  ror     r11d, 0x13
22f9d  or      ebx, r8d
22fa0  xor     ebx, ecx
22fa2  and     ecx, r9d
22fa5  xor     r8d, ecx
22fa8  mov     eax, ebx
22faa  xor     eax, r8d
22fad  lea     r10d, [r11*8]
22fb5  xor     eax, r9d
22fb8  not     r8d
22fbb  ror     eax, 0x1d
22fbe  xor     r10d, r8d
22fc1  xor     ebx, eax
22fc3  xor     r10d, eax
22fc6  xor     ebx, r11d
22fc9  ror     r10d, 0x19
22fcd  ror     ebx, 0x1f
22fd0  mov     edx, ebx
22fd2  mov     ecx, ebx
22fd4  xor     ebx, dword ptr [rsi + 0x34]
22fd7  xor     edx, r10d
22fda  xor     edx, r11d
22fdd  shl     ecx, 7
22fe0  xor     ecx, r10d
22fe3  ror     edx, 0x1b
22fe6  xor     r10d, dword ptr [rsi + 0x3c]
22fea  xor     ecx, eax
22fec  xor     edx, dword ptr [rsi + 0x30]
22fef  mov     eax, edx
22ff1  ror     ecx, 0xa
22ff4  xor     ecx, dword ptr [rsi + 0x38]
22ff7  or      edx, r10d
22ffa  xor     r10d, ebx
22ffd  and     ebx, eax
22fff  xor     eax, ecx
23001  xor     ecx, r10d
23004  or      eax, ebx
23006  and     r10d, edx
23009  xor     r10d, eax
2300c  xor     edx, ebx
2300e  xor     ebx, r10d
23011  and     eax, edx
23013  or      ebx, edx
23015  xor     eax, ecx
23017  xor     ebx, ecx
23019  mov     r11d, ebx
2301c  or      r11d, r10d
2301f  xor     r11d, r10d
23022  ror     r10d, 0x1d
23026  xor     r11d, edx
23029  ror     r11d, 0x13
2302d  lea     r9d, [r11*8]
23035  xor     r9d, r10d
23038  xor     r9d, eax
2303b  ror     r9d, 0x19
2303f  mov     edx, r11d
23042  xor     r11d, r9d
23045  xor     edx, r10d
23048  xor     edx, ebx
2304a  ror     edx, 0x1f
2304d  xor     r11d, edx
23050  mov     r8d, edx
23053  shl     r8d, 7
23057  xor     r8d, r10d
2305a  ror     r11d, 0x1b
2305e  xor     r11d, dword ptr [rsi + 0x40]
23062  xor     r8d, r9d
23065  xor     r9d, dword ptr [rsi + 0x4c]
23069  ror     r8d, 0xa
2306d  mov     eax, r9d
23070  xor     r8d, dword ptr [rsi + 0x48]
23074  not     r9d
23077  xor     eax, dword ptr [rsi + 0x44]
2307a  xor     r8d, r9d
2307d  xor     edx, eax
2307f  xor     r9d, r11d
23082  mov     ecx, r9d
23085  and     ecx, edx
23087  xor     edx, r9d
2308a  xor     ecx, r8d
2308d  xor     r11d, edx
23090  and     r8d, edx
23093  mov     eax, ecx
23095  xor     r8d, r11d
23098  or      eax, edx
2309a  and     r11d, ecx
2309d  ror     ecx, 0x13
230a0  xor     eax, r11d
230a3  xor     r9d, r11d
230a6  or      r11d, r9d
230a9  xor     r11d, r8d
230ac  and     r8d, r9d
230af  lea     ebx, [rcx*8]
230b6  not     r11d
230b9  ror     r11d, 0x1d
230bd  xor     ebx, r11d
230c0  mov     edx, r11d
230c3  xor     edx, r8d
230c6  xor     ebx, r9d
230c9  xor     edx, ecx
230cb  ror     ebx, 0x19
230ce  xor     edx, eax
230d0  mov     eax, ebx
230d2  xor     eax, ecx
230d4  ror     edx, 0x1f
230d7  xor     eax, edx
230d9  mov     r8d, edx
230dc  xor     edx, dword ptr [rsi + 0x54]
230df  shl     r8d, 7
230e3  xor     r8d, r11d
230e6  ror     eax, 0x1b
230e9  xor     eax, dword ptr [rsi + 0x50]
230ec  xor     r8d, ebx
230ef  xor     ebx, dword ptr [rsi + 0x5c]
230f2  xor     eax, edx
230f4  xor     edx, ebx
230f6  ror     r8d, 0xa
230fa  xor     r8d, dword ptr [rsi + 0x58]
230fe  not     ebx
23100  xor     r8d, ebx
23103  mov     r9d, eax
23106  and     r9d, edx
23109  xor     r9d, r8d
2310c  or      r8d, edx
2310f  xor     edx, ebx
23111  mov     r10d, r8d
23114  and     ebx, r9d
23117  xor     r10d, edx
2311a  xor     ebx, eax
2311c  xor     r10d, r9d
2311f  xor     r8d, eax
23122  ror     r9d, 0x13
23126  mov     ecx, ebx
23128  not     r8d
2312b  and     ecx, eax
2312d  xor     ecx, r10d
23130  or      r10d, ebx
23133  ror     ecx, 0x1d
23136  xor     ebx, ecx
23138  lea     eax, [r9*8]
23140  xor     r10d, eax
23143  xor     ebx, r9d
23146  xor     r10d, r8d
23149  ror     ebx, 0x1f
2314c  xor     r10d, ecx
2314f  mov     edx, ebx
23151  ror     r10d, 0x19
23155  mov     r8d, r10d
23158  shl     edx, 7
2315b  xor     edx, r10d
2315e  xor     r8d, ebx
23161  xor     r10d, dword ptr [rsi + 0x6c]
23165  xor     edx, ecx
23167  xor     r8d, r9d
2316a  ror     edx, 0xa
2316d  xor     edx, dword ptr [rsi + 0x68]
23170  mov     ecx, r10d
23173  ror     r8d, 0x1b
23177  not     edx
23179  xor     r8d, dword ptr [rsi + 0x60]
2317d  and     r10d, r8d
23180  xor     r8d, ecx
23183  xor     r10d, edx
23186  mov     eax, r10d
23189  mov     r9d, r10d
2318c  xor     eax, dword ptr [rsi + 0x64]
2318f  xor     ebx, eax
23191  mov     eax, ecx
23193  or      eax, edx
23195  mov     edx, r10d
23198  xor     eax, r8d
2319b  not     r10d
2319e  xor     eax, ebx
231a0  or      r8d, ebx
231a3  xor     ecx, r8d
231a6  or      r9d, r8d
231a9  xor     r9d, eax
231ac  xor     edx, ecx
231ae  xor     edx, r9d
231b1  ror     r9d, 0x13
231b5  mov     ecx, edx
231b7  ror     edx, 0x1d
231ba  and     ecx, eax
231bc  mov     r8d, edx
231bf  xor     ecx, r10d
231c2  xor     r8d, ebx
231c5  xor     r8d, r9d
231c8  lea     eax, [r9*8]
231d0  xor     eax, edx
231d2  ror     r8d, 0x1f
231d6  xor     eax, ecx
231d8  mov     r10d, r8d
231db  shl     r10d, 7
231df  mov     ecx, r8d
231e2  xor     r8d, dword ptr [rsi + 0x74]
231e6  xor     r10d, edx
231e9  ror     eax, 0x19
231ec  xor     r10d, eax
231ef  xor     ecx, eax
231f1  xor     eax, dword ptr [rsi + 0x7c]
231f4  xor     ecx, r9d
231f7  ror     r10d, 0xa
231fb  xor     r10d, dword ptr [rsi + 0x78]
231ff  mov     r11d, r10d
23202  ror     ecx, 0x1b
23205  xor     ecx, dword ptr [rsi + 0x70]
23208  and     r11d, r8d
2320b  xor     r11d, eax
2320e  and     eax, r8d
23211  xor     r10d, r11d
23214  xor     r11d, r8d
23217  xor     r8d, ecx
2321a  mov     r9d, r10d
2321d  or      r9d, ecx
23220  xor     eax, r8d
23223  xor     r9d, r11d
23226  xor     r11d, eax
23229  and     eax, r9d
2322c  mov     edi, 3
23231  xor     eax, r10d
23234  xor     r10d, r11d
23237  not     r10d
2323a  and     r11d, r9d
2323d  xor     r11d, r10d
23240  and     r10d, r9d
23243  xor     r10d, r8d
23246  xor     r10d, eax
23249  nop     dword ptr [rax]
23250  ror     r11d, 0x13
23254  lea     rsi, [rsi + 0x80]
2325b  ror     eax, 0x1d
2325e  mov     edx, eax
23260  xor     edx, r10d
23263  xor     edx, r11d
23266  lea     r8d, [r11*8]
2326e  ror     edx, 0x1f
23271  xor     r8d, r9d
23274  xor     r8d, eax
23277  mov     r9d, edx
2327a  shl     r9d, 7
2327e  ror     r8d, 0x19
23282  xor     r9d, r8d
23285  xor     r9d, eax
23288  mov     eax, r8d
2328b  xor     r8d, dword ptr [rsi + 0xc]
2328f  xor     eax, edx
23291  xor     edx, dword ptr [rsi + 4]
23294  xor     eax, r11d
23297  ror     eax, 0x1b
2329a  xor     eax, dword ptr [rsi]
2329c  xor     r8d, eax
2329f  ror     r9d, 0xa
232a3  xor     r9d, dword ptr [rsi + 8]
232a7  mov     ecx, r8d
232aa  and     ecx, edx
232ac  mov     r11d, r9d
232af  xor     r11d, edx
232b2  xor     ecx, eax
232b4  mov     edx, r8d
232b7  or      edx, eax
232b9  xor     edx, r11d
232bc  xor     r11d, r8d
232bf  xor     r8d, r9d
232c2  or      r9d, ecx
232c5  xor     r9d, r11d
232c8  not     r11d
232cb  or      r11d, ecx
232ce  ror     r9d, 0x1d
232d2  mov     eax, r11d
232d5  xor     eax, r8d
232d8  or      r8d, edx
232db  xor     r11d, r8d
232de  xor     ecx, eax
232e0  xor     r11d, r9d
232e3  mov     eax, r8d
232e6  xor     eax, ecx
232e8  ror     eax, 0x13
232eb  xor     r11d, eax
232ee  ror     r11d, 0x1f
232f2  mov     r10d, r11d
232f5  shl     r10d, 7
232f9  lea     ebx, [rax*8]
23300  xor     r10d, r9d
23303  xor     ebx, r9d
23306  xor     ebx, edx
23308  mov     edx, r11d
2330b  xor     r11d, dword ptr [rsi + 0x14]
2330f  xor     edx, eax
23311  ror     ebx, 0x19
23314  xor     edx, ebx
23316  xor     r10d, ebx
23319  xor     ebx, dword ptr [rsi + 0x1c]
2331c  ror     edx, 0x1b
2331f  xor     edx, dword ptr [rsi + 0x10]
23322  ror     r10d, 0xa
23326  not     edx
23328  xor     r10d, dword ptr [rsi + 0x18]
2332c  mov     ecx, edx
2332e  and     edx, r11d
23331  not     r10d
23334  xor     r10d, edx
23337  or      edx, ebx
23339  xor     r11d, edx
2333c  xor     ebx, r10d
2333f  xor     edx, ecx
23341  or      ecx, r11d
23344  xor     r11d, ebx
23347  or      r10d, edx
2334a  and     r10d, ecx
2334d  xor     edx, r11d
23350  ror     ebx, 0x1d
23353  and     r11d, r10d
23356  mov     eax, r10d
23359  and     eax, edx
2335b  ror     r10d, 0x13
2335f  xor     eax, ecx
23361  xor     r11d, edx
23364  mov     edx, r10d
23367  xor     edx, eax
23369  xor     edx, ebx
2336b  lea     r9d, [r10*8]
23373  xor     r9d, r11d
23376  ror     edx, 0x1f
23379  xor     r9d, ebx
2337c  mov     r11d, edx
2337f  shl     r11d, 7
23383  ror     r9d, 0x19
23387  xor     r11d, r9d
2338a  mov     r8d, r9d
2338d  xor     r9d, dword ptr [rsi + 0x2c]
23391  xor     r8d, r10d
23394  xor     r8d, edx
23397  xor     r11d, ebx
2339a  xor     edx, dword ptr [rsi + 0x24]
2339d  ror     r8d, 0x1b
233a1  xor     r8d, dword ptr [rsi + 0x20]
233a5  ror     r11d, 0xa
233a9  mov     ecx, r8d
233ac  xor     r11d, dword ptr [rsi + 0x28]
233b0  and     ecx, r11d
233b3  xor     ecx, r9d
233b6  or      r9d, r8d
233b9  xor     r9d, edx
233bc  mov     eax, ecx
233be  xor     eax, edx
233c0  mov     ebx, r9d
233c3  xor     r11d, eax
233c6  xor     r8d, r11d
233c9  ror     r11d, 0x13
233cd  or      ebx, r8d
233d0  xor     ebx, ecx
233d2  and     ecx, r9d
233d5  xor     r8d, ecx
233d8  mov     eax, ebx
233da  xor     eax, r8d
233dd  lea     r10d, [r11*8]
233e5  xor     eax, r9d
233e8  not     r8d
233eb  ror     eax, 0x1d
233ee  xor     r10d, r8d
233f1  xor     r10d, eax
233f4  xor     ebx, eax
233f6  ror     r10d, 0x19
233fa  xor     ebx, r11d
233fd  ror     ebx, 0x1f
23400  mov     edx, ebx
23402  mov     ecx, ebx
23404  xor     ebx, dword ptr [rsi + 0x34]
23407  xor     edx, r10d
2340a  shl     ecx, 7
2340d  xor     edx, r11d
23410  xor     ecx, r10d
23413  ror     edx, 0x1b
23416  xor     r10d, dword ptr [rsi + 0x3c]
2341a  xor     ecx, eax
2341c  xor     edx, dword ptr [rsi + 0x30]
2341f  mov     eax, edx
23421  ror     ecx, 0xa
23424  xor     ecx, dword ptr [rsi + 0x38]
23427  or      edx, r10d
2342a  xor     r10d, ebx
2342d  and     ebx, eax
2342f  xor     eax, ecx
23431  xor     ecx, r10d
23434  or      eax, ebx
23436  and     r10d, edx
23439  xor     edx, ebx
2343b  xor     r10d, eax
2343e  and     eax, edx
23440  xor     eax, ecx
23442  xor     ebx, r10d
23445  or      ebx, edx
23447  xor     ebx, ecx
23449  mov     r11d, ebx
2344c  or      r11d, r10d
2344f  xor     r11d, r10d
23452  ror     r10d, 0x1d
23456  xor     r11d, edx
23459  ror     r11d, 0x13
2345d  mov     edx, r11d
23460  xor     edx, r10d
23463  xor     edx, ebx
23465  ror     edx, 0x1f
23468  lea     r9d, [r11*8]
23470  mov     r8d, edx
23473  xor     r9d, r10d
23476  xor     r9d, eax
23479  shl     r8d, 7
2347d  xor     r8d, r10d
23480  ror     r9d, 0x19
23484  xor     r8d, r9d
23487  xor     r11d, r9d
2348a  xor     r9d, dword ptr [rsi + 0x4c]
2348e  xor     r11d, edx
23491  ror     r8d, 0xa
23495  mov     eax, r9d
23498  xor     r8d, dword ptr [rsi + 0x48]
2349c  not     r9d
2349f  xor     eax, dword ptr [rsi + 0x44]
234a2  xor     r8d, r9d
234a5  xor     edx, eax
234a7  ror     r11d, 0x1b
234ab  xor     r11d, dword ptr [rsi + 0x40]
234af  xor     r9d, r11d
234b2  mov     ecx, r9d
234b5  and     ecx, edx
234b7  xor     edx, r9d
234ba  xor     ecx, r8d
234bd  xor     r11d, edx
234c0  and     r8d, edx
234c3  mov     eax, ecx
234c5  or      eax, edx
234c7  xor     r8d, r11d
234ca  and     r11d, ecx
234cd  ror     ecx, 0x13
234d0  xor     eax, r11d
234d3  xor     r9d, r11d
234d6  or      r11d, r9d
234d9  xor     r11d, r8d
234dc  and     r8d, r9d
234df  not     r11d
234e2  lea     ebx, [rcx*8]
234e9  ror     r11d, 0x1d
234ed  xor     ebx, r11d
234f0  mov     edx, r11d
234f3  xor     edx, r8d
234f6  xor     ebx, r9d
234f9  xor     edx, ecx
234fb  ror     ebx, 0x19
234fe  xor     edx, eax
23500  mov     eax, ebx
23502  ror     edx, 0x1f
23505  xor     eax, ecx
23507  xor     eax, edx
23509  mov     r8d, edx
2350c  xor     edx, dword ptr [rsi + 0x54]
2350f  shl     r8d, 7
23513  xor     r8d, r11d
23516  ror     eax, 0x1b
23519  xor     eax, dword ptr [rsi + 0x50]
2351c  xor     r8d, ebx
2351f  xor     ebx, dword ptr [rsi + 0x5c]
23522  xor     eax, edx
23524  ror     r8d, 0xa
23528  xor     edx, ebx
2352a  xor     r8d, dword ptr [rsi + 0x58]
2352e  not     ebx
23530  mov     r9d, eax
23533  xor     r8d, ebx
23536  and     r9d, edx
23539  xor     r9d, r8d
2353c  or      r8d, edx
2353f  xor     edx, ebx
23541  mov     r10d, r8d
23544  and     ebx, r9d
23547  xor     r8d, eax
2354a  xor     r10d, edx
2354d  xor     ebx, eax
2354f  xor     r10d, r9d
23552  not     r8d
23555  ror     r9d, 0x13
23559  mov     ecx, ebx
2355b  and     ecx, eax
2355d  xor     ecx, r10d
23560  or      r10d, ebx
23563  ror     ecx, 0x1d
23566  lea     eax, [r9*8]
2356e  xor     r10d, eax
23571  xor     ebx, ecx
23573  xor     r10d, r8d
23576  xor     ebx, r9d
23579  xor     r10d, ecx
2357c  ror     ebx, 0x1f
2357f  ror     r10d, 0x19
23583  mov     edx, ebx
23585  shl     edx, 7
23588  mov     r8d, r10d
2358b  xor     edx, r10d
2358e  xor     r8d, ebx
23591  xor     r10d, dword ptr [rsi + 0x6c]
23595  xor     edx, ecx
23597  xor     r8d, r9d
2359a  ror     edx, 0xa
2359d  xor     edx, dword ptr [rsi + 0x68]
235a0  mov     ecx, r10d
235a3  ror     r8d, 0x1b
235a7  not     edx
235a9  xor     r8d, dword ptr [rsi + 0x60]
235ad  and     r10d, r8d
235b0  xor     r8d, ecx
235b3  xor     r10d, edx
235b6  mov     eax, r10d
235b9  mov     r9d, r10d
235bc  xor     eax, dword ptr [rsi + 0x64]
235bf  xor     ebx, eax
235c1  mov     eax, ecx
235c3  or      eax, edx
235c5  mov     edx, r10d
235c8  xor     eax, r8d
235cb  not     r10d
235ce  or      r8d, ebx
235d1  xor     eax, ebx
235d3  xor     ecx, r8d
235d6  or      r9d, r8d
235d9  xor     edx, ecx
235db  xor     r9d, eax
235de  xor     edx, r9d
235e1  ror     r9d, 0x13
235e5  mov     ecx, edx
235e7  ror     edx, 0x1d
235ea  and     ecx, eax
235ec  mov     r8d, edx
235ef  xor     ecx, r10d
235f2  xor     r8d, ebx
235f5  xor     r8d, r9d
235f8  lea     eax, [r9*8]
23600  ror     r8d, 0x1f
23604  xor     eax, edx
23606  xor     eax, ecx
23608  mov     r11d, r8d
2360b  shl     r11d, 7
2360f  mov     ecx, r8d
23612  xor     r8d, dword ptr [rsi + 0x74]
23616  xor     r11d, edx
23619  ror     eax, 0x19
2361c  xor     ecx, eax
2361e  xor     r11d, eax
23621  xor     ecx, r9d
23624  ror     r11d, 0xa
23628  ror     ecx, 0x1b
2362b  xor     ecx, dword ptr [rsi + 0x70]
2362e  xor     r11d, dword ptr [rsi + 0x78]
23632  xor     eax, dword ptr [rsi + 0x7c]
23635  mov     r10d, r11d
23638  and     r11d, r8d
2363b  xor     r11d, eax
2363e  and     eax, r8d
23641  xor     r10d, r11d
23644  xor     r11d, r8d
23647  mov     r9d, r10d
2364a  xor     r8d, ecx
2364d  xor     eax, r8d
23650  or      r9d, ecx
23653  xor     r9d, r11d
23656  xor     r11d, eax
23659  and     eax, r9d
2365c  xor     eax, r10d
2365f  xor     r10d, r11d
23662  not     r10d
23665  and     r11d, r9d
23668  xor     r11d, r10d
2366b  and     r10d, r9d
2366e  xor     r10d, r8d
23671  xor     r10d, eax
23674  sub     rdi, 1
23678  jne     0x140023250
2367e  xor     r10d, dword ptr [rsi + 0x84]
23685  lea     rcx, [r14 + 8]
23689  xor     eax, dword ptr [rsi + 0x88]
2368f  xor     r9d, dword ptr [rsi + 0x8c]
23696  xor     r11d, dword ptr [rsi + 0x80]
2369d  test    rbp, rbp
236a0  je      0x1400236ce
236a2  xor     r11d, dword ptr [rbp]
236a6  lea     rdx, [rbp + 4]
236aa  mov     dword ptr [r14], r11d
236ad  test    rdx, rdx
236b0  je      0x1400236d1
236b2  xor     r10d, dword ptr [rdx]
236b5  mov     dword ptr [r14 + 4], r10d
236b9  add     rdx, 4
236bd  je      0x1400236d5
236bf  xor     eax, dword ptr [rdx]
236c1  mov     dword ptr [rcx], eax
236c3  add     rdx, 4
236c7  je      0x1400236d7
236c9  xor     r9d, dword ptr [rdx]
236cc  jmp     0x1400236d7
236ce  mov     dword ptr [r14], r11d
236d1  mov     dword ptr [r14 + 4], r10d
236d5  mov     dword ptr [rcx], eax
236d7  mov     rbx, qword ptr [rsp + 0x10]
236dc  mov     rbp, qword ptr [rsp + 0x18]
236e1  mov     rsi, qword ptr [rsp + 0x20]
236e6  mov     rdi, qword ptr [rsp + 0x28]
236eb  mov     dword ptr [rcx + 4], r9d
236ef  pop     r14
236f1  ret     
