05170  push    rbp
05172  push    rbx
05173  push    rsi
05174  push    rdi
05175  push    r14
05177  lea     rbp, [rsp - 0x370]
0517f  sub     rsp, 0x470
05186  mov     rax, qword ptr [rip + 0x62ab3] ; 0x67c40
0518d  xor     rax, rsp
05190  mov     qword ptr [rbp + 0x368], rax
05197  mov     rbx, r9
0519a  mov     rdi, r8
0519d  mov     rsi, rdx
051a0  mov     r14, rcx
051a3  mov     qword ptr [rsp + 0x48], rcx
051a8  xor     eax, eax
051aa  xorps   xmm0, xmm0
051ad  movups  xmmword ptr [rsp + 0x58], xmm0
051b2  mov     qword ptr [rsp + 0x68], rax
051b7  mov     qword ptr [rsp + 0x70], 0xf
051c0  mov     byte ptr [rsp + 0x58], al
051c4  lea     rcx, [rbp - 0x10]
051c8  call    0x140005710
051cd  nop     
051ce  lea     rax, [rip + 0x24e43] ; 0x2a018
051d5  mov     qword ptr [rbp - 0x10], rax
051d9  lea     rax, [rip + 0x24f40] ; 0x2a120
051e0  mov     qword ptr [rbp - 8], rax
051e4  lea     rax, [rip + 0x24fd5] ; 0x2a1c0
051eb  mov     qword ptr [rbp], rax
051ef  lea     rcx, [rbp + 0xe0]
051f6  call    0x140005520
051fb  nop     
051fc  mov     qword ptr [rsp + 0x20], 0x10
05205  mov     r9, rbx
05208  mov     r8d, 0x10
0520e  mov     rdx, rdi
05211  lea     rcx, [rbp - 0x10]
05215  call    0x14000d1b0
0521a  mov     ecx, 0x190
0521f  call    0x140024538
05224  mov     rdi, rax
05227  mov     qword ptr [rsp + 0x48], rax
0522c  mov     ecx, 0x20
05231  call    0x140024538
05236  mov     rbx, rax
05239  mov     qword ptr [rsp + 0x50], rax
0523e  xor     edx, edx
05240  mov     rcx, rax
05243  call    0x14000b8e0
05248  lea     rax, [rip + 0x23fd1] ; "pn"
0524f  mov     qword ptr [rbx], rax
05252  lea     rax, [rip + 0x24137] ; ",l"
05259  mov     qword ptr [rbx + 8], rax
0525d  lea     rax, [rsp + 0x58]
05262  mov     qword ptr [rbx + 0x18], rax
05266  mov     dword ptr [rsp + 0x30], 5
0526e  lea     rax, [rip + 0x61ed3] ; 0x67148
05275  mov     qword ptr [rsp + 0x28], rax
0527a  mov     dword ptr [rsp + 0x20], 0xffffffff
05282  xor     r9d, r9d
05285  mov     r8, rbx
05288  lea     rdx, [rbp - 0x10]
0528c  mov     rcx, rdi
0528f  call    0x14000fa40
05294  mov     rdi, rax
05297  mov     rcx, rsi
0529a  call    qword ptr [rip + 0x22ff8] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
052a0  mov     rbx, rax
052a3  mov     rcx, rsi
052a6  call    qword ptr [rip + 0x2300c] ; import ('Qt6Core.dll', '?constData@QByteArray@@QEBAPEBDXZ')
052ac  mov     qword ptr [rsp + 0x20], rdi
052b1  mov     r9b, 1
052b4  mov     r8, rbx
052b7  mov     rdx, rax
052ba  lea     rcx, [rbp - 0x80]
052be  call    0x140005f80
052c3  lea     rax, [rip + 0x2428e] ; 0x29558
052ca  mov     qword ptr [rbp - 0x80], rax
052ce  lea     rax, [rip + 0x2442b] ; " l"
052d5  mov     qword ptr [rbp - 0x78], rax
052d9  mov     rcx, qword ptr [rbp - 0x68]
052dd  test    rcx, rcx
052e0  je      0x1400052ec
052e2  mov     rax, qword ptr [rcx]
052e5  mov     edx, 1
052ea  call    qword ptr [rax]
052ec  movsxd  r8, dword ptr [rsp + 0x68]
052f1  lea     rdx, [rsp + 0x58]
052f6  cmp     qword ptr [rsp + 0x70], 0xf
052fc  cmova   rdx, qword ptr [rsp + 0x58]
05302  mov     rcx, r14
05305  call    qword ptr [rip + 0x22fe5] ; import ('Qt6Core.dll', '??0QByteArray@@QEAA@PEBD_J@Z')
0530b  nop     
0530c  lea     rcx, [rbp + 0xe0]
05313  call    0x140006820
05318  lea     rax, [rip + 0x24629] ; "`m"
0531f  mov     qword ptr [rbp + 0x48], rax
05323  lea     rax, [rip + 0x246c6] ; 0x299f0
0532a  mov     qword ptr [rbp + 0x50], rax
0532e  lea     rax, [rip + 0x24743] ; 0x29a78
05335  mov     qword ptr [rbp + 0x80], rax
0533c  lea     rax, [rip + 0x247a5] ; 0x29ae8
05343  mov     qword ptr [rbp + 0xa8], rax
0534a  lea     rcx, [rbp + 0x48]
0534e  call    0x140006790
05353  nop     
05354  mov     rax, qword ptr [rbp + 0x18]
05358  cmp     qword ptr [rbp + 0x10], rax
0535c  cmovb   rax, qword ptr [rbp + 0x10]
05361  mov     rcx, qword ptr [rbp + 0x20]
05365  lea     rdx, [rax + rcx]
05369  test    rax, rax
0536c  je      0x14000537d
0536e  nop     
05370  lea     rdx, [rdx - 1]
05374  mov     byte ptr [rdx], 0
05377  sub     rax, 1
0537b  jne     0x140005370
0537d  call    0x14001dc10
05382  nop     
05383  mov     rdx, qword ptr [rsp + 0x70]
05388  cmp     rdx, 0xf
0538c  jbe     0x1400053c3
0538e  inc     rdx
05391  mov     rcx, qword ptr [rsp + 0x58]
05396  mov     rax, rcx
05399  cmp     rdx, 0x1000
053a0  jb      0x1400053be
053a2  add     rdx, 0x27
053a6  mov     rcx, qword ptr [rcx - 8]
053aa  sub     rax, rcx
053ad  add     rax, -8
053b1  cmp     rax, 0x1f
053b5  jbe     0x1400053be
053b7  call    qword ptr [rip + 0x231ab] ; import ('api-ms-win-crt-runtime-l1-1-0.dll', '_invalid_parameter_noinfo_noreturn')
053bd  int3    
053be  call    0x140024574
053c3  mov     rax, r14
053c6  mov     rcx, qword ptr [rbp + 0x368]
053cd  xor     rcx, rsp
053d0  call    0x1400246f0
053d5  add     rsp, 0x470
053dc  pop     r14
053de  pop     rdi
053df  pop     rsi
053e0  pop     rbx
053e1  pop     rbp
053e2  ret     
053e3  int3    
053e4  int3    
053e5  int3    
053e6  int3    
053e7  int3    
053e8  int3    
053e9  int3    
053ea  int3    
053eb  int3    
053ec  int3    
053ed  int3    
053ee  int3    
053ef  int3    
