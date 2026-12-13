087c0  push    rbx
087c2  sub     rsp, 0x30
087c6  mov     r9b, 0xcd
087c9  mov     r8b, 0xab
087cc  mov     rbx, rcx
087cf  call    0x1400053f0
087d4  mov     rax, rbx
087d7  add     rsp, 0x30
087db  pop     rbx
087dc  ret     
087dd  int3    
087de  int3    
087df  int3    
087e0  cmp     qword ptr [rcx + 0x38], 0xf
087e5  lea     rax, [rcx + 0x20]
087e9  jbe     0x1400087ee
087eb  mov     rax, qword ptr [rax]
087ee  ret     
087ef  int3    
087f0  mov     qword ptr [rsp + 0x20], rbx
087f5  push    rbp
087f6  push    rsi
087f7  push    rdi
087f8  push    r12
087fa  push    r13
087fc  push    r14
087fe  push    r15
08800  sub     rsp, 0x90
08807  mov     rax, qword ptr [rip + 0x5f432] ; 0x67c40
0880e  xor     rax, rsp
08811  mov     qword ptr [rsp + 0x80], rax
08819  mov     eax, edx
0881b  mov     dword ptr [rsp + 0x20], edx
0881f  mov     r14, rcx
08822  mov     qword ptr [rsp + 0x30], rcx
08827  mov     ecx, r8d
0882a  shr     ecx, 0x1a
0882d  mov     dword ptr [rsp + 0x28], ecx
08831  btr     r8d, 0x1f
08836  mov     dword ptr [rsp + 0x24], r8d
0883b  xorps   xmm0, xmm0
0883e  test    edx, edx
08840  jne     0x14000889a
08842  movups  xmmword ptr [r14], xmm0
08846  mov     qword ptr [r14 + 0x10], 0
0884e  mov     qword ptr [r14 + 0x18], 0
08856  mov     qword ptr [r14 + 0x10], 1
0885e  mov     qword ptr [r14 + 0x18], 0xf
08866  mov     word ptr [r14], 0x30
0886c  mov     rax, r14
0886f  mov     rcx, qword ptr [rsp + 0x80]
08877  xor     rcx, rsp
0887a  call    0x1400246f0
0887f  mov     rbx, qword ptr [rsp + 0xe8]
08887  add     rsp, 0x90
0888e  pop     r15
08890  pop     r14
08892  pop     r13
08894  pop     r12
08896  pop     rdi
08897  pop     rsi
08898  pop     rbp
08899  ret     
0889a  movups  xmmword ptr [rsp + 0x40], xmm0
0889f  xor     r15d, r15d
088a2  mov     qword ptr [rsp + 0x50], r15
088a7  mov     r13d, 0xf
088ad  mov     qword ptr [rsp + 0x58], r13
088b2  mov     byte ptr [rsp + 0x40], r15b
088b7  mov     r11d, 0x16
088bd  movabs  r10, 0x8000000000000000
088c7  movabs  r9, 0x7fffffffffffffff
088d1  xor     edx, edx
088d3  div     r8d
088d6  mov     ebp, edx
088d8  cmp     edx, 0xa
088db  jae     0x1400088e4
088dd  mov     eax, 0x30
088e2  jmp     0x1400088f1
088e4  mov     eax, ecx
088e6  not     eax
088e8  and     eax, 0x20
088eb  or      eax, 0x41
088ee  sub     eax, 0xa
088f1  add     bpl, al
088f4  cmp     r15, r9
088f7  je      0x140008a4c
088fd  lea     rax, [rsp + 0x40]
08902  mov     rsi, qword ptr [rsp + 0x40]
08907  cmp     r13, 0xf
0890b  cmova   rax, rsi
0890f  mov     qword ptr [rsp + 0x30], rax
08914  xorps   xmm0, xmm0
08917  movups  xmmword ptr [rsp + 0x60], xmm0
0891c  lea     r12, [r15 + 1]
08920  mov     ebx, 0xf
08925  lea     rdi, [rsp + 0x60]
0892a  cmp     r12, rbx
0892d  jbe     0x1400089a0
0892f  mov     rbx, r12
08932  or      rbx, 0xf
08936  cmp     rbx, r9
08939  jbe     0x140008944
0893b  mov     rbx, r9
0893e  lea     rax, [r10 + 0x27]
08942  jmp     0x14000896f
08944  cmp     rbx, 0x16
08948  cmovb   rbx, r11
0894c  lea     rcx, [rbx + 1]
08950  test    rcx, rcx
08953  jne     0x140008959
08955  xor     edi, edi
08957  jmp     0x14000899b
08959  cmp     rcx, 0x1000
08960  jb      0x14000898e
08962  lea     rax, [rcx + 0x27]
08966  cmp     rax, rcx
08969  jbe     0x140008a46
0896f  mov     rcx, rax
08972  call    0x140024538
08977  test    rax, rax
0897a  je      0x140008a31
08980  lea     rdi, [rax + 0x27]
08984  and     rdi, 0xffffffffffffffe0
08988  mov     qword ptr [rdi - 8], rax
0898c  jmp     0x140008996
0898e  call    0x140024538
08993  mov     rdi, rax
08996  mov     rax, qword ptr [rsp + 0x30]
0899b  mov     qword ptr [rsp + 0x60], rdi
089a0  mov     qword ptr [rsp + 0x70], r12
089a5  mov     qword ptr [rsp + 0x78], rbx
089aa  mov     byte ptr [rdi], bpl
089ad  lea     rcx, [rdi + 1]
089b1  mov     r8, r15
089b4  mov     rdx, rax
089b7  call    0x140025f89
089bc  mov     byte ptr [rdi + r12], 0
089c1  cmp     r13, 0xf
089c5  jbe     0x1400089f4
089c7  lea     rdx, [r13 + 1]
089cb  mov     rax, rsi
089ce  cmp     rdx, 0x1000
089d5  jb      0x1400089ec
089d7  add     rdx, 0x27
089db  mov     rsi, qword ptr [rsi - 8]
089df  sub     rax, rsi
089e2  add     rax, -8
089e6  cmp     rax, 0x1f
089ea  ja      0x140008a31
089ec  mov     rcx, rsi
089ef  call    0x140024574
089f4  movups  xmm1, xmmword ptr [rsp + 0x60]
089f9  movups  xmmword ptr [rsp + 0x40], xmm1
089fe  movups  xmm2, xmmword ptr [rsp + 0x70]
08a03  movups  xmmword ptr [rsp + 0x50], xmm2
08a08  xor     edx, edx
08a0a  mov     eax, dword ptr [rsp + 0x20]
08a0e  mov     r8d, dword ptr [rsp + 0x24]
08a13  div     r8d
08a16  mov     dword ptr [rsp + 0x20], eax
08a1a  test    eax, eax
08a1c  je      0x140008a38
08a1e  mov     r13, qword ptr [rsp + 0x58]
08a23  mov     r15, qword ptr [rsp + 0x50]
08a28  mov     ecx, dword ptr [rsp + 0x28]
08a2c  jmp     0x1400088b7
08a31  call    qword ptr [rip + 0x1fb31] ; import ('api-ms-win-crt-runtime-l1-1-0.dll', '_invalid_parameter_noinfo_noreturn')
08a37  int3    
08a38  movups  xmmword ptr [r14], xmm1
08a3c  movups  xmmword ptr [r14 + 0x10], xmm2
08a41  jmp     0x14000886c
08a46  call    0x140001a40
08a4b  int3    
08a4c  call    0x140001a60
08a51  int3    
08a52  int3    
08a53  int3    
08a54  int3    
08a55  int3    
08a56  int3    
08a57  int3    
08a58  int3    
08a59  int3    
08a5a  int3    
08a5b  int3    
08a5c  int3    
08a5d  int3    
08a5e  int3    
08a5f  int3    
08a60  mov     qword ptr [rsp + 0x10], rbx
08a65  mov     qword ptr [rsp + 8], rcx
08a6a  push    rdi
08a6b  sub     rsp, 0x20
08a6f  mov     rbx, rcx
08a72  lea     rax, [rip + 0x217ef] ; 0x2a268
08a79  mov     qword ptr [rcx], rax
08a7c  xor     ecx, ecx
08a7e  mov     qword ptr [rbx + 8], rcx
08a82  movzx   eax, byte ptr [rdx + 0x10]
08a86  mov     byte ptr [rbx + 0x10], al
08a89  mov     rdi, qword ptr [rdx + 8]
08a8d  mov     qword ptr [rdx + 8], rcx
08a91  mov     rcx, qword ptr [rbx + 8]
08a95  test    rcx, rcx
08a98  je      0x140008aa4
08a9a  mov     rax, qword ptr [rcx]
08a9d  mov     edx, 1
08aa2  call    qword ptr [rax]
08aa4  mov     qword ptr [rbx + 8], rdi
08aa8  mov     rax, rbx
08aab  mov     rbx, qword ptr [rsp + 0x38]
08ab0  add     rsp, 0x20
08ab4  pop     rdi
08ab5  ret     
08ab6  int3    
08ab7  int3    
08ab8  int3    
08ab9  int3    
08aba  int3    
08abb  int3    
08abc  int3    
08abd  int3    
08abe  int3    
08abf  int3    
08ac0  lea     rax, [rip + 0x217a1] ; 0x2a268
08ac7  mov     qword ptr [rcx], rax
08aca  mov     rax, rcx
08acd  mov     qword ptr [rcx + 8], 0
08ad5  mov     byte ptr [rcx + 0x10], 1
08ad9  ret     
08ada  int3    
08adb  int3    
08adc  int3    
08add  int3    
08ade  int3    
08adf  int3    
08ae0  mov     qword ptr [rsp + 8], rbx
08ae5  push    rdi
08ae6  sub     rsp, 0x20
08aea  mov     edi, edx
08aec  mov     rbx, rcx
08aef  mov     rcx, qword ptr [rcx + 8]
08af3  test    rcx, rcx
08af6  je      0x140008b03
08af8  mov     rax, qword ptr [rcx]
08afb  mov     edx, 1
