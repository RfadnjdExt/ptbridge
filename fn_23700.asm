23700  push    rbp
23702  push    rbx
23703  push    rsi
23704  push    rdi
23705  push    r14
23707  lea     rbp, [rsp - 0x37]
2370c  sub     rsp, 0xd0
23713  mov     rax, qword ptr [rip + 0x44526] ; 0x67c40
2371a  xor     rax, rsp
2371d  mov     qword ptr [rbp + 0x27], rax
23721  mov     rsi, r9
23724  mov     rax, r8
23727  mov     r14d, edx
2372a  mov     rdi, rcx
2372d  movabs  rcx, 0x3fffffffffffffff
23737  mov     qword ptr [rbp - 0x51], rcx
2373b  mov     ebx, 8
23740  mov     qword ptr [rbp - 0x49], rbx
23744  mov     byte ptr [rbp - 0x58], 1
23748  lea     rcx, [rbp - 0x79]
2374c  mov     qword ptr [rbp - 0x41], rcx
23750  test    r9, r9
23753  je      0x1400237a7
23755  test    rax, rax
23758  je      0x140023771
2375a  cmp     r9, 0x20
2375e  ja      0x140023771
23760  mov     r8, r9
23763  mov     rdx, rax
23766  lea     rcx, [rbp - 0x79]
2376a  call    0x140025f89
2376f  jmp     0x1400237a7
23771  xorps   xmm0, xmm0
23774  movups  xmmword ptr [rbp - 0x79], xmm0
23778  movups  xmmword ptr [rbp - 0x69], xmm0
2377c  test    rax, rax
2377f  jne     0x14002378f
23781  call    qword ptr [rip + 0x4dd9] ; import ('api-ms-win-crt-runtime-l1-1-0.dll', '_errno')
23787  mov     dword ptr [rax], 0x16
2378d  jmp     0x1400237a1
2378f  cmp     rsi, 0x20
23793  jbe     0x1400237a7
23795  call    qword ptr [rip + 0x4dc5] ; import ('api-ms-win-crt-runtime-l1-1-0.dll', '_errno')
2379b  mov     dword ptr [rax], 0x22
237a1  call    qword ptr [rip + 0x4db1] ; import ('api-ms-win-crt-runtime-l1-1-0.dll', '_invalid_parameter_noinfo')
237a7  mov     r8d, 0x20
237ad  sub     r8, rsi
237b0  lea     rcx, [rbp - 0x79]
237b4  add     rcx, rsi
237b7  xor     edx, edx
237b9  call    0x140025f8f
237be  cmp     rsi, -4
237c2  ja      0x140023cb6
237c8  cmp     rsi, 0x20
237cc  jae     0x1400237ea
237ce  mov     rcx, rsi
237d1  shr     rcx, 2
237d5  mov     rax, qword ptr [rbp - 0x41]
237d9  lea     rdx, [rax + rcx*4]
237dd  and     esi, 3
237e0  shl     esi, 3
237e3  mov     eax, dword ptr [rdx]
237e5  bts     eax, esi
237e8  mov     dword ptr [rdx], eax
237ea  mov     rax, qword ptr [rbp - 0x41]
237ee  mov     edx, dword ptr [rax + 0x14]
237f1  xor     edx, dword ptr [rax + 0xc]
237f4  xor     edx, dword ptr [rax + 0x1c]
237f7  xor     edx, dword ptr [rax]
237f9  xor     edx, 0x9e3779b9
237ff  ror     edx, 0x15
23802  mov     dword ptr [rax], edx
23804  mov     dword ptr [rdi], edx
23806  mov     rax, qword ptr [rbp - 0x41]
2380a  mov     ecx, dword ptr [rax + 0x18]
2380d  xor     ecx, dword ptr [rax + 0x10]
23810  xor     ecx, edx
23812  xor     ecx, dword ptr [rax + 4]
23815  xor     ecx, 0x9e3779b8
2381b  ror     ecx, 0x15
2381e  mov     dword ptr [rax + 4], ecx
23821  mov     dword ptr [rdi + 4], ecx
23824  mov     rax, qword ptr [rbp - 0x41]
23828  mov     r8d, dword ptr [rax + 0x1c]
2382c  xor     r8d, dword ptr [rax + 0x14]
23830  xor     r8d, ecx
23833  xor     r8d, dword ptr [rax + 8]
23837  xor     r8d, 0x9e3779bb
2383e  ror     r8d, 0x15
23842  mov     dword ptr [rax + 8], r8d
23846  mov     dword ptr [rdi + 8], r8d
2384a  mov     rax, qword ptr [rbp - 0x41]
2384e  xor     r8d, dword ptr [rax + 0x18]
23852  xor     r8d, dword ptr [rax + 0xc]
23856  xor     r8d, dword ptr [rax]
23859  xor     r8d, 0x9e3779ba
23860  ror     r8d, 0x15
23864  mov     dword ptr [rax + 0xc], r8d
23868  lea     r9, [rdi + 0xc]
2386c  mov     dword ptr [r9], r8d
2386f  mov     rax, qword ptr [rbp - 0x41]
23873  mov     edx, dword ptr [rax + 0x1c]
23876  xor     edx, dword ptr [rax + 4]
23879  xor     edx, r8d
2387c  xor     edx, dword ptr [rax + 0x10]
2387f  xor     edx, 0x9e3779bd
23885  ror     edx, 0x15
23888  mov     dword ptr [rax + 0x10], edx
2388b  mov     dword ptr [rdi + 0x10], edx
2388e  mov     rax, qword ptr [rbp - 0x41]
23892  xor     edx, dword ptr [rax + 8]
23895  xor     edx, dword ptr [rax + 0x14]
23898  xor     edx, dword ptr [rax]
2389a  xor     edx, 0x9e3779bc
238a0  ror     edx, 0x15
238a3  mov     dword ptr [rax + 0x14], edx
238a6  mov     dword ptr [rdi + 0x14], edx
238a9  mov     rcx, qword ptr [rbp - 0x41]
238ad  mov     eax, dword ptr [rcx + 0xc]
238b0  xor     eax, dword ptr [rcx + 4]
238b3  xor     eax, edx
238b5  xor     eax, dword ptr [rcx + 0x18]
238b8  xor     eax, 0x9e3779bf
238bd  ror     eax, 0x15
238c0  mov     dword ptr [rcx + 0x18], eax
238c3  mov     dword ptr [rdi + 0x18], eax
238c6  mov     rdx, qword ptr [rbp - 0x41]
238ca  mov     ecx, dword ptr [rdx + 0x1c]
238cd  xor     ecx, dword ptr [rdx + 8]
238d0  xor     eax, dword ptr [rdx + 0x10]
238d3  xor     eax, ecx
238d5  xor     eax, 0x9e3779be
238da  ror     eax, 0x15
238dd  mov     dword ptr [rdx + 0x1c], eax
238e0  mov     dword ptr [rdi + 0x1c], eax
238e3  lea     r8d, [r14*4 + 4]
238eb  cmp     r8d, 8
238ef  jbe     0x140023928
238f1  lea     rdx, [rdi + 0x20]
238f5  nop     word ptr [rax + rax]
23900  mov     ecx, dword ptr [r9 - 0xc]
23904  xor     ecx, dword ptr [r9 + 8]
23908  xor     ecx, dword ptr [r9]
2390b  xor     ecx, ebx
2390d  xor     eax, ecx
2390f  xor     eax, 0x9e3779b9
23914  ror     eax, 0x15
23917  mov     dword ptr [rdx], eax
23919  inc     ebx
2391b  lea     r9, [r9 + 4]
2391f  lea     rdx, [rdx + 4]
23923  cmp     ebx, r8d
23926  jb      0x140023900
23928  sub     rdi, 0x50
2392c  shr     r14d, 3
23930  test    r14d, r14d
23933  je      0x140023c09
23939  mov     esi, r14d
2393c  nop     dword ptr [rax]
23940  mov     rbx, rdi
23943  mov     r10d, dword ptr [rdi + 0x50]
23947  mov     eax, dword ptr [rdi + 0x54]
2394a  mov     r9d, dword ptr [rdi + 0x58]
2394e  mov     edx, dword ptr [rdi + 0x5c]
23951  mov     r8d, r10d
23954  or      r10d, edx
23957  xor     edx, eax
23959  and     eax, r8d
2395c  xor     r8d, r9d
2395f  xor     r9d, edx
23962  or      r8d, eax
23965  and     edx, r10d
23968  xor     edx, r8d
2396b  xor     r10d, eax
2396e  mov     ecx, edx
23970  xor     ecx, eax
23972  or      ecx, r10d
23975  xor     ecx, r9d
23978  mov     eax, edx
2397a  or      eax, ecx
2397c  xor     eax, edx
2397e  xor     eax, r10d
23981  mov     dword ptr [rdi + 0x50], eax
23984  mov     dword ptr [rdi + 0x54], ecx
23987  mov     dword ptr [rdi + 0x58], edx
2398a  and     r8d, r10d
2398d  xor     r8d, r9d
23990  mov     dword ptr [rdi + 0x5c], r8d
23994  mov     r11d, dword ptr [rdi + 0x60]
23998  mov     r10d, dword ptr [rdi + 0x68]
2399c  mov     r9d, r11d
2399f  and     r9d, r10d
239a2  xor     r9d, dword ptr [rdi + 0x6c]
239a6  mov     eax, r9d
239a9  xor     eax, dword ptr [rdi + 0x64]
239ac  xor     r10d, eax
239af  mov     r8d, r11d
239b2  or      r8d, dword ptr [rdi + 0x6c]
239b6  xor     r8d, dword ptr [rdi + 0x64]
239ba  xor     r11d, r10d
239bd  mov     ecx, r11d
239c0  or      ecx, r8d
239c3  xor     ecx, r9d
239c6  and     r9d, r8d
239c9  xor     r11d, r9d
239cc  mov     dword ptr [rdi + 0x60], r10d
239d0  mov     dword ptr [rdi + 0x64], ecx
239d3  mov     eax, r11d
239d6  xor     eax, r8d
239d9  xor     eax, ecx
239db  mov     dword ptr [rdi + 0x68], eax
239de  not     r11d
239e1  mov     dword ptr [rdi + 0x6c], r11d
239e5  mov     r10d, dword ptr [rdi + 0x74]
239e9  mov     r8d, dword ptr [rdi + 0x7c]
239ed  mov     r9d, dword ptr [rdi + 0x70]
239f1  not     r9d
239f4  mov     ecx, r9d
239f7  and     r9d, r10d
239fa  mov     edx, dword ptr [rdi + 0x78]
239fd  not     edx
239ff  xor     edx, r9d
23a02  or      r9d, r8d
23a05  xor     r8d, edx
23a08  xor     r10d, r9d
23a0b  xor     r9d, ecx
23a0e  or      ecx, r10d
23a11  xor     r10d, r8d
23a14  or      edx, r9d
23a17  and     edx, ecx
23a19  xor     r9d, r10d
23a1c  mov     dword ptr [rdi + 0x70], edx
23a1f  mov     eax, edx
23a21  and     eax, r9d
23a24  xor     eax, ecx
23a26  mov     dword ptr [rdi + 0x74], eax
23a29  mov     dword ptr [rdi + 0x78], r8d
23a2d  and     edx, r10d
23a30  xor     edx, r9d
23a33  mov     dword ptr [rdi + 0x7c], edx
23a36  sub     rdi, -0x80
23a3a  mov     ecx, dword ptr [rdi]
23a3c  mov     eax, dword ptr [rbx + 0x84]
23a42  mov     r11d, dword ptr [rbx + 0x88]
23a49  mov     r10d, ecx
23a4c  xor     r10d, dword ptr [rbx + 0x8c]
23a53  mov     r9d, r11d
23a56  xor     r9d, eax
23a59  mov     edx, r10d
23a5c  and     edx, eax
23a5e  xor     edx, ecx
23a60  mov     r8d, r10d
23a63  or      r8d, ecx
23a66  xor     r8d, r9d
23a69  xor     r9d, r10d
23a6c  xor     r10d, r11d
23a6f  or      r11d, edx
23a72  xor     r11d, r9d
23a75  not     r9d
23a78  or      r9d, edx
23a7b  mov     ecx, r10d
23a7e  xor     ecx, edx
23a80  xor     ecx, r9d
23a83  or      r10d, r8d
23a86  mov     eax, r10d
23a89  xor     eax, ecx
23a8b  mov     dword ptr [rdi], eax
23a8d  xor     r10d, r9d
23a90  mov     dword ptr [rbx + 0x84], r10d
23a97  mov     dword ptr [rbx + 0x88], r11d
23a9e  mov     dword ptr [rbx + 0x8c], r8d
23aa5  mov     r9d, dword ptr [rdi + 0x14]
23aa9  mov     ecx, dword ptr [rdi + 0x18]
23aac  mov     r10d, dword ptr [rdi + 0x1c]
23ab0  mov     edx, r9d
23ab3  and     edx, ecx
23ab5  xor     edx, r10d
23ab8  and     r10d, r9d
23abb  xor     ecx, edx
23abd  xor     edx, r9d
23ac0  xor     r9d, dword ptr [rdi + 0x10]
23ac4  mov     r8d, ecx
23ac7  or      r8d, dword ptr [rdi + 0x10]
23acb  xor     r8d, edx
23ace  xor     r10d, r9d
23ad1  xor     edx, r10d
23ad4  and     r10d, r8d
23ad7  xor     r10d, ecx
23ada  mov     eax, edx
23adc  xor     eax, ecx
23ade  not     eax
23ae0  and     edx, r8d
23ae3  xor     edx, eax
23ae5  mov     dword ptr [rdi + 0x10], edx
23ae8  and     eax, r8d
23aeb  xor     eax, r9d
23aee  xor     eax, r10d
23af1  mov     dword ptr [rdi + 0x14], eax
23af4  mov     dword ptr [rdi + 0x18], r10d
23af8  mov     dword ptr [rdi + 0x1c], r8d
23afc  mov     r8d, dword ptr [rdi + 0x20]
23b00  mov     r10d, dword ptr [rdi + 0x2c]
23b04  mov     eax, dword ptr [rdi + 0x28]
23b07  not     eax
23b09  mov     r9d, r10d
23b0c  and     r10d, r8d
23b0f  xor     r8d, r9d
23b12  xor     r10d, eax
23b15  mov     ecx, r10d
23b18  xor     ecx, dword ptr [rdi + 0x24]
23b1b  mov     edx, r9d
23b1e  or      edx, eax
23b20  xor     edx, r8d
23b23  or      r8d, ecx
23b26  xor     edx, ecx
23b28  xor     r9d, r8d
23b2b  mov     eax, r10d
23b2e  or      eax, r8d
23b31  xor     eax, edx
23b33  xor     r9d, r10d
23b36  xor     r9d, eax
23b39  mov     dword ptr [rdi + 0x20], eax
23b3c  mov     dword ptr [rdi + 0x24], ecx
23b3f  mov     dword ptr [rdi + 0x28], r9d
23b43  and     r9d, edx
23b46  not     r10d
23b49  xor     r9d, r10d
23b4c  mov     dword ptr [rdi + 0x2c], r9d
23b50  mov     r8d, dword ptr [rdi + 0x34]
23b54  mov     r9d, dword ptr [rdi + 0x3c]
23b58  mov     ecx, r8d
23b5b  xor     ecx, dword ptr [rdi + 0x30]
23b5e  xor     r8d, r9d
23b61  not     r9d
23b64  mov     edx, r9d
23b67  xor     edx, dword ptr [rdi + 0x38]
23b6a  mov     eax, ecx
23b6c  and     eax, r8d
23b6f  xor     eax, edx
23b71  or      edx, r8d
23b74  xor     r8d, r9d
23b77  and     r9d, eax
23b7a  xor     r9d, ecx
23b7d  xor     r8d, edx
23b80  xor     r8d, eax
23b83  xor     edx, ecx
23b85  mov     dword ptr [rdi + 0x30], eax
23b88  mov     dword ptr [rdi + 0x34], r9d
23b8c  mov     eax, r9d
23b8f  and     eax, ecx
23b91  xor     eax, r8d
23b94  mov     dword ptr [rdi + 0x38], eax
23b97  or      r9d, r8d
23b9a  not     edx
23b9c  xor     r9d, edx
23b9f  mov     dword ptr [rdi + 0x3c], r9d
23ba3  mov     r9d, dword ptr [rdi + 0x40]
23ba7  mov     r10d, dword ptr [rdi + 0x4c]
23bab  mov     edx, r10d
23bae  xor     edx, dword ptr [rdi + 0x44]
23bb1  not     r10d
23bb4  mov     r8d, r10d
23bb7  xor     r8d, dword ptr [rdi + 0x48]
23bbb  xor     r10d, r9d
23bbe  mov     eax, r10d
23bc1  and     eax, edx
23bc3  xor     eax, r8d
23bc6  xor     edx, r10d
23bc9  xor     r9d, edx
23bcc  and     r8d, edx
23bcf  xor     r8d, r9d
23bd2  and     r9d, eax
23bd5  xor     r10d, r9d
23bd8  mov     ecx, eax
23bda  or      ecx, edx
23bdc  xor     ecx, r9d
23bdf  mov     dword ptr [rdi + 0x40], eax
23be2  mov     eax, r10d
23be5  and     eax, r8d
23be8  xor     eax, ecx
23bea  mov     dword ptr [rdi + 0x44], eax
23bed  mov     eax, r10d
23bf0  or      eax, r9d
23bf3  xor     eax, r8d
23bf6  not     eax
23bf8  mov     dword ptr [rdi + 0x48], eax
23bfb  mov     dword ptr [rdi + 0x4c], r10d
23bff  sub     rsi, 1
23c03  jne     0x140023940
23c09  mov     r10d, dword ptr [rdi + 0x50]
23c0d  mov     eax, dword ptr [rdi + 0x54]
23c10  mov     edx, dword ptr [rdi + 0x58]
23c13  mov     r8d, dword ptr [rdi + 0x5c]
23c17  mov     r9d, r10d
23c1a  or      r10d, r8d
23c1d  xor     r8d, eax
23c20  and     eax, r9d
23c23  xor     r9d, edx
23c26  xor     edx, r8d
23c29  or      r9d, eax
23c2c  and     r8d, r10d
23c2f  xor     r8d, r9d
23c32  xor     r10d, eax
23c35  and     r9d, r10d
23c38  xor     r9d, edx
23c3b  mov     ecx, r8d
23c3e  xor     ecx, eax
23c40  or      ecx, r10d
23c43  xor     ecx, edx
23c45  xor     r10d, r8d
23c48  mov     eax, r8d
23c4b  or      eax, ecx
23c4d  xor     eax, r10d
23c50  mov     dword ptr [rdi + 0x50], eax
23c53  mov     dword ptr [rdi + 0x54], ecx
23c56  mov     dword ptr [rdi + 0x58], r8d
23c5a  mov     dword ptr [rdi + 0x5c], r9d
23c5e  mov     rcx, qword ptr [rbp - 0x49]
23c62  cmp     qword ptr [rbp - 0x51], rcx
23c66  cmovb   rcx, qword ptr [rbp - 0x51]
23c6b  lea     rdx, [rbp - 0x79]
23c6f  mov     rax, qword ptr [rbp - 0x41]
23c73  cmp     rax, rdx
23c76  jne     0x140023c9c
23c78  mov     byte ptr [rbp - 0x58], 0
23c7c  lea     rax, [rax + rcx*4]
23c80  test    rcx, rcx
23c83  je      0x140023c9c
23c85  xor     edx, edx
23c87  nop     word ptr [rax + rax]
23c90  lea     rax, [rax - 4]
23c94  mov     dword ptr [rax], edx
23c96  sub     rcx, 1
23c9a  jne     0x140023c90
23c9c  mov     rcx, qword ptr [rbp + 0x27]
23ca0  xor     rcx, rsp
23ca3  call    0x1400246f0
23ca8  add     rsp, 0xd0
23caf  pop     r14
23cb1  pop     rdi
23cb2  pop     rsi
23cb3  pop     rbx
23cb4  pop     rbp
23cb5  ret     
23cb6  lea     rdx, [rip + 0x7b1b] ; "RoundUpToMultipleOf: integer overflow"
23cbd  lea     rcx, [rbp - 0x39]
23cc1  call    0x140004a30
23cc6  nop     
23cc7  lea     rdx, [rbp - 0x39]
23ccb  lea     rcx, [rbp - 0x19]
23ccf  call    0x140005b80
23cd4  lea     rdx, [rip + 0x4023d] ; 0x63f18
23cdb  lea     rcx, [rbp - 0x19]
23cdf  call    0x140025f7d
23ce4  int3    
23ce5  int3    
23ce6  int3    
23ce7  int3    
23ce8  int3    
23ce9  int3    
23cea  int3    
23ceb  int3    
23cec  int3    
23ced  int3    
23cee  int3    
23cef  int3    
23cf0  mov     rcx, qword ptr [rcx + 0x240]
23cf7  mov     r9d, r8d
23cfa  mov     r8, rdx
