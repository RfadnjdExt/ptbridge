01b00  push    rbx
01b02  sub     rsp, 0x20
01b06  cmp     dl, 0x62
01b09  mov     eax, 0x8000
01b0e  mov     ebx, 0x4000
01b13  cmove   ebx, eax
01b16  call    qword ptr [rip + 0x26abc] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '_fileno')
01b1c  mov     ecx, eax
01b1e  mov     edx, ebx
01b20  add     rsp, 0x20
01b24  pop     rbx
01b25  jmp     qword ptr [rip + 0x26ac4]
01b2c  int3    
01b2d  int3    
01b2e  int3    
01b2f  int3    
01b30  mov     ecx, 2
01b35  jmp     qword ptr [rip + 0x26a8c]
01b3c  int3    
01b3d  int3    
01b3e  int3    
01b3f  int3    
01b40  xor     ecx, ecx
01b42  jmp     qword ptr [rip + 0x26a7f]
01b49  int3    
01b4a  int3    
01b4b  int3    
01b4c  int3    
01b4d  int3    
01b4e  int3    
01b4f  int3    
01b50  mov     ecx, 1
01b55  jmp     qword ptr [rip + 0x26a6c]
01b5c  int3    
01b5d  int3    
01b5e  int3    
01b5f  int3    
01b60  mov     qword ptr [rsp + 0x18], rbx
01b65  mov     qword ptr [rsp + 0x20], rsi
01b6a  push    rbp
01b6b  push    rdi
01b6c  push    r14
01b6e  lea     rbp, [rsp - 0x410]
01b76  sub     rsp, 0x510
01b7d  mov     rax, qword ptr [rip + 0x660bc] ; 0x67c40
01b84  xor     rax, rsp
01b87  mov     qword ptr [rbp + 0x400], rax
01b8e  mov     rdi, rcx
01b91  mov     qword ptr [rsp + 0x30], rcx
01b96  lea     rcx, [rsp + 0x30]
01b9b  call    qword ptr [rip + 0x26617] ; import ('Qt6Core.dll', '??0QFile@@QEAA@AEBVQString@@@Z')
01ba1  nop     
01ba2  mov     edx, 1
01ba7  lea     rcx, [rsp + 0x30]
01bac  call    qword ptr [rip + 0x265f6] ; import ('Qt6Core.dll', '?open@QFile@@UEAA_NV?$QFlags@W4OpenModeFlag@QIODeviceBase@@@@@Z')
01bb2  test    al, al
01bb4  jne     0x140001bcb
01bb6  lea     rdx, [rip + 0x26d0b] ; 0x288c8
01bbd  mov     rcx, rdi
01bc0  call    qword ptr [rip + 0x26652] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
01bc6  jmp     0x140001d5d
01bcb  lea     rcx, [rbp - 0x70]
01bcf  call    0x1400039f0
01bd4  mov     r8d, 0x400
01bda  lea     rdx, [rbp]
01bde  lea     rcx, [rsp + 0x30]
01be3  call    qword ptr [rip + 0x265f7] ; import ('Qt6Core.dll', '?read@QIODevice@@QEAA_JPEAD_J@Z')
01be9  mov     r8d, eax
01bec  lea     rdx, [rbp]
01bf0  lea     rcx, [rbp - 0x70]
01bf4  call    0x140004330
01bf9  xor     edx, edx
01bfb  lea     rcx, [rsp + 0x30]
01c00  call    qword ptr [rip + 0x265ba] ; import ('Qt6Core.dll', '?seek@QFileDevice@@UEAA_N_J@Z')
01c06  mov     r8d, 0x400
01c0c  lea     rdx, [rbp]
01c10  lea     rcx, [rsp + 0x30]
01c15  call    qword ptr [rip + 0x265c5] ; import ('Qt6Core.dll', '?read@QIODevice@@QEAA_JPEAD_J@Z')
01c1b  test    rax, rax
01c1e  jle     0x140001c4a
01c20  mov     r8d, eax
01c23  lea     rdx, [rbp]
01c27  lea     rcx, [rbp - 0x70]
01c2b  call    0x140004330
01c30  mov     r8d, 0x400
01c36  lea     rdx, [rbp]
01c3a  lea     rcx, [rsp + 0x30]
01c3f  call    qword ptr [rip + 0x2659b] ; import ('Qt6Core.dll', '?read@QIODevice@@QEAA_JPEAD_J@Z')
01c45  test    rax, rax
01c48  jg      0x140001c20
01c4a  lea     rcx, [rsp + 0x30]
01c4f  call    qword ptr [rip + 0x2654b] ; import ('Qt6Core.dll', '?size@QFile@@UEBA_JXZ')
01c55  lea     rcx, [rsp + 0x30]
01c5a  cmp     rax, 0x400
01c60  jle     0x140001c76
01c62  call    qword ptr [rip + 0x26538] ; import ('Qt6Core.dll', '?size@QFile@@UEBA_JXZ')
01c68  lea     rdx, [rax - 0x400]
01c6f  lea     rcx, [rsp + 0x30]
01c74  jmp     0x140001c78
01c76  xor     edx, edx
01c78  call    qword ptr [rip + 0x26542] ; import ('Qt6Core.dll', '?seek@QFileDevice@@UEAA_N_J@Z')
01c7e  mov     r8d, 0x400
01c84  lea     rdx, [rbp]
01c88  lea     rcx, [rsp + 0x30]
01c8d  call    qword ptr [rip + 0x2654d] ; import ('Qt6Core.dll', '?read@QIODevice@@QEAA_JPEAD_J@Z')
01c93  mov     r8d, eax
01c96  lea     rdx, [rbp]
01c9a  lea     rcx, [rbp - 0x70]
01c9e  call    0x140004330
01ca3  lea     rdx, [rbp - 0x70]
01ca7  lea     rcx, [rbp - 0x10]
01cab  call    0x1400038c0
01cb0  lea     rcx, [rsp + 0x48]
01cb5  call    qword ptr [rip + 0x265cd] ; import ('Qt6Core.dll', '??0QString@@QEAA@XZ')
01cbb  nop     
01cbc  lea     rsi, [rbp - 0x10]
01cc0  mov     r14d, 0x10
01cc6  nop     word ptr [rax + rax]
01cd0  movzx   edx, byte ptr [rsi]
01cd3  mov     r8d, 0x10
01cd9  lea     rcx, [rsp + 0x78]
01cde  call    qword ptr [rip + 0x2653c] ; import ('Qt6Core.dll', '?number@QString@@SA?AV1@IH@Z')
01ce4  mov     rbx, rax
01ce7  mov     dl, 0x30
01ce9  lea     rcx, [rsp + 0x40]
01cee  call    qword ptr [rip + 0x26624] ; import ('Qt6Core.dll', '??0QChar@@QEAA@D@Z')
01cf4  mov     byte ptr [rsp + 0x20], 0
01cf9  movzx   r9d, word ptr [rax]
01cfd  mov     r8d, 2
01d03  lea     rdx, [rsp + 0x60]
01d08  mov     rcx, rbx
01d0b  call    qword ptr [rip + 0x2652f] ; import ('Qt6Core.dll', '?rightJustified@QString@@QEBA?AV1@_JVQChar@@_N@Z')
01d11  nop     
01d12  mov     rdx, rax
01d15  lea     rcx, [rsp + 0x48]
01d1a  call    qword ptr [rip + 0x26510] ; import ('Qt6Core.dll', '?append@QString@@QEAAAEAV1@AEBV1@@Z')
01d20  nop     
01d21  lea     rcx, [rsp + 0x60]
01d26  call    qword ptr [rip + 0x2654c] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
01d2c  nop     
01d2d  lea     rcx, [rsp + 0x78]
01d32  call    qword ptr [rip + 0x26540] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
01d38  lea     rsi, [rsi + 1]
01d3c  sub     r14, 1
01d40  jne     0x140001cd0
01d42  mov     rdx, rdi
01d45  lea     rcx, [rsp + 0x48]
01d4a  call    qword ptr [rip + 0x264e8] ; import ('Qt6Core.dll', '?toUpper@QString@@QEGBA?AV1@XZ')
01d50  nop     
01d51  lea     rcx, [rsp + 0x48]
01d56  call    qword ptr [rip + 0x2651c] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
01d5c  nop     
01d5d  lea     rcx, [rsp + 0x30]
01d62  call    qword ptr [rip + 0x26448] ; import ('Qt6Core.dll', '??1QFile@@UEAA@XZ')
01d68  mov     rax, rdi
01d6b  mov     rcx, qword ptr [rbp + 0x400]
01d72  xor     rcx, rsp
01d75  call    0x1400246f0
01d7a  lea     r11, [rsp + 0x510]
01d82  mov     rbx, qword ptr [r11 + 0x30]
01d86  mov     rsi, qword ptr [r11 + 0x38]
01d8a  mov     rsp, r11
01d8d  pop     r14
01d8f  pop     rdi
01d90  pop     rbp
01d91  ret     
01d92  int3    
01d93  int3    
01d94  int3    
01d95  int3    
01d96  int3    
01d97  int3    
01d98  int3    
01d99  int3    
01d9a  int3    
01d9b  int3    
01d9c  int3    
01d9d  int3    
01d9e  int3    
01d9f  int3    
01da0  mov     rdx, qword ptr [rcx + 8]
01da4  lea     rax, [rip + 0x26aad] ; "Unknown exception"
01dab  test    rdx, rdx
01dae  cmovne  rax, rdx
01db2  ret     
01db3  int3    
01db4  int3    
01db5  int3    
01db6  int3    
01db7  int3    
01db8  int3    
01db9  int3    
01dba  int3    
01dbb  int3    
01dbc  int3    
01dbd  int3    
01dbe  int3    
01dbf  int3    
01dc0  cmp     dword ptr [rip + 0x65239], 0
01dc7  je      0x140001f0b
01dcd  lea     rax, [rip - 0x294]
01dd4  mov     dword ptr [rip + 0x65222], 0
01dde  mov     qword ptr [rip + 0x65233], rax
01de5  lea     rax, [rip - 0x29c]
01dec  mov     qword ptr [rip + 0x6522d], rax
01df3  lea     rax, [rip - 0x2ca]
01dfa  mov     qword ptr [rip + 0x65227], rax
01e01  lea     rax, [rip + 0x128] ; 0x1f30
01e08  mov     qword ptr [rip + 0x65221], rax
01e0f  mov     rax, qword ptr [rip + 0x267aa] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fgets')
01e16  mov     qword ptr [rip + 0x6521b], rax
01e1d  mov     rax, qword ptr [rip + 0x26814] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fread')
01e24  mov     qword ptr [rip + 0x65215], rax
01e2b  mov     rax, qword ptr [rip + 0x267ee] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fwrite')
01e32  mov     qword ptr [rip + 0x6520f], rax
01e39  lea     rax, [rip - 0x340]
01e40  mov     qword ptr [rip + 0x65209], rax
01e47  lea     rax, [rip - 0x37e]
01e4e  mov     qword ptr [rip + 0x65203], rax
01e55  mov     rax, qword ptr [rip + 0x2673c] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fclose')
01e5c  mov     qword ptr [rip + 0x651fd], rax
01e63  mov     rax, qword ptr [rip + 0x267a6] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fopen')
01e6a  mov     qword ptr [rip + 0x651f7], rax
01e71  mov     rax, qword ptr [rip + 0x267b8] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fseek')
01e78  mov     qword ptr [rip + 0x651f1], rax
01e7f  mov     rax, qword ptr [rip + 0x267a2] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'ftell')
01e86  mov     qword ptr [rip + 0x651eb], rax
01e8d  mov     rax, qword ptr [rip + 0x26724] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fflush')
01e94  mov     qword ptr [rip + 0x651e5], rax
01e9b  lea     rax, [rip - 0x3c2]
01ea2  mov     qword ptr [rip + 0x651df], rax
01ea9  lea     rax, [rip - 0x3f0]
01eb0  mov     qword ptr [rip + 0x651d9], rax
01eb7  lea     rax, [rip - 0x3ce]
01ebe  mov     qword ptr [rip + 0x651d3], rax
01ec5  lea     rax, [rip - 0x44c]
01ecc  mov     qword ptr [rip + 0x651cd], rax
01ed3  mov     rax, qword ptr [rip + 0x2671e] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '_read')
01eda  mov     qword ptr [rip + 0x651c7], rax
01ee1  mov     rax, qword ptr [rip + 0x266f8] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '_write')
01ee8  mov     qword ptr [rip + 0x651c1], rax
01eef  mov     rax, qword ptr [rip + 0x2670a] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '_lseek')
01ef6  mov     qword ptr [rip + 0x651bb], rax
01efd  mov     rax, qword ptr [rip + 0x26704] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '_close')
01f04  mov     qword ptr [rip + 0x651b5], rax
01f0b  lea     rax, [rip + 0x650fe] ; 0x67010
01f12  ret     
01f13  int3    
01f14  int3    
01f15  int3    
01f16  int3    
01f17  int3    
01f18  int3    
01f19  int3    
01f1a  int3    
01f1b  int3    
01f1c  int3    
01f1d  int3    
01f1e  int3    
01f1f  int3    
01f20  lea     rax, [rip + 0x68669] ; 0x6a590
01f27  ret     
01f28  int3    
01f29  int3    
01f2a  int3    
01f2b  int3    
01f2c  int3    
01f2d  int3    
01f2e  int3    
01f2f  int3    
01f30  mov     qword ptr [rsp + 0x10], rdx
01f35  mov     qword ptr [rsp + 0x18], r8
01f3a  mov     qword ptr [rsp + 0x20], r9
01f3f  push    rbx
01f40  push    rsi
01f41  push    rdi
01f42  sub     rsp, 0x30
01f46  mov     rdi, rdx
01f49  lea     rsi, [rsp + 0x60]
01f4e  mov     rbx, rcx
01f51  call    0x140001f20
01f56  xor     r9d, r9d
01f59  mov     qword ptr [rsp + 0x20], rsi
01f5e  mov     r8, rdi
01f61  mov     rdx, rbx
01f64  mov     rcx, qword ptr [rax]
01f67  call    qword ptr [rip + 0x266ab] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '__stdio_common_vfprintf')
01f6d  add     rsp, 0x30
01f71  pop     rdi
01f72  pop     rsi
01f73  pop     rbx
01f74  ret     
01f75  int3    
01f76  int3    
01f77  int3    
01f78  int3    
01f79  int3    
01f7a  int3    
01f7b  int3    
01f7c  int3    
01f7d  int3    
01f7e  int3    
01f7f  int3    
01f80  mov     qword ptr [rsp + 0x18], rbx
01f85  push    rbp
01f86  push    rsi
01f87  push    rdi
01f88  push    r12
01f8a  push    r13
01f8c  push    r14
01f8e  push    r15
01f90  lea     rbp, [rsp - 0x21f0]
01f98  mov     eax, 0x22f0
01f9d  call    0x140024690
01fa2  sub     rsp, rax
01fa5  mov     rax, qword ptr [rip + 0x65c94] ; 0x67c40
01fac  xor     rax, rsp
01faf  mov     qword ptr [rbp + 0x21e0], rax
01fb6  mov     dword ptr [rbp - 0x78], ecx
01fb9  xor     r12d, r12d
01fbc  mov     dword ptr [rsp + 0x78], r12d
01fc1  mov     r9d, 0x60803
01fc7  mov     r8, rdx
01fca  lea     rdx, [rbp - 0x78]
01fce  lea     rcx, [rbp + 0x188]
01fd5  call    qword ptr [rip + 0x2621d] ; import ('Qt6Core.dll', '??0QCoreApplication@@QEAA@AEAHPEAPEADH@Z')
01fdb  nop     
01fdc  lea     rcx, [rbp + 0x80]
01fe3  call    qword ptr [rip + 0x2629f] ; import ('Qt6Core.dll', '??0QString@@QEAA@XZ')
01fe9  nop     
01fea  lea     rcx, [rbp + 0x128]
01ff1  call    qword ptr [rip + 0x26291] ; import ('Qt6Core.dll', '??0QString@@QEAA@XZ')
01ff7  nop     
01ff8  lea     rcx, [rsp + 0x38]
01ffd  call    qword ptr [rip + 0x261e5] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
02003  mov     rsi, qword ptr [rax + 0x10]
02007  mov     r15d, 0xffffffff
0200d  mov     rcx, qword ptr [rsp + 0x38]
02012  test    rcx, rcx
02015  je      0x14000205d
02017  mov     eax, r15d
0201a  lock xadd dword ptr [rcx], eax
0201e  cmp     eax, 1
02021  jne     0x14000205d
02023  mov     rax, qword ptr [rsp + 0x48]
02028  lea     rcx, [rax + rax*2]
0202c  mov     rbx, qword ptr [rsp + 0x40]
02031  lea     rdi, [rbx + rcx*8]
02035  cmp     rbx, rdi
02038  je      0x140002052
0203a  nop     word ptr [rax + rax]
02040  mov     rcx, rbx
02043  call    qword ptr [rip + 0x2622f] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02049  add     rbx, 0x18
0204d  cmp     rbx, rdi
02050  jne     0x140002040
02052  mov     rcx, qword ptr [rsp + 0x38]
02057  call    qword ptr [rip + 0x26443] ; import ('api-ms-win-crt-heap-l1-1-0.dll', 'free')
0205d  cmp     rsi, 3
02061  jl      0x1400037fc
02067  mov     r14d, 3
0206d  cmp     dword ptr [rbp - 0x78], r14d
02071  jbe     0x140002364
02077  lea     rdi, [rip + 0x2684e] ; "-i"
0207e  nop     
02080  lea     rcx, [rsp + 0x38]
02085  call    qword ptr [rip + 0x2615d] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
0208b  mov     ecx, r14d
0208e  lea     rdx, [rcx + rcx*2]
02092  lea     r13, [rdx*8]
0209a  mov     rbx, qword ptr [rax + 8]
0209e  add     rbx, r13
020a1  mov     qword ptr [rsp + 0x70], rbx
020a6  xor     eax, eax
020a8  nop     dword ptr [rax + rax]
020b0  inc     rax
020b3  cmp     byte ptr [rax + rdi], 0
020b7  jne     0x1400020b0
020b9  mov     qword ptr [rbp - 0x60], rax
020bd  mov     rcx, rdi
020c0  call    qword ptr [rip + 0x2624a] ; import ('Qt6Core.dll', '?castHelper@QByteArrayView@@CAPEBDPEBD@Z')
020c6  mov     qword ptr [rbp - 0x58], rax
020ca  movaps  xmm0, xmmword ptr [rbp - 0x60]
020ce  movdqa  xmmword ptr [rbp - 0x70], xmm0
020d3  lea     rcx, [rbp - 0x70]
020d7  call    qword ptr [rip + 0x2622b] ; import ('Qt6Core.dll', '?size@QByteArrayView@@QEBA_JXZ')
020dd  mov     rsi, rax
020e0  lea     rcx, [rbp - 0x70]
020e4  call    qword ptr [rip + 0x26216] ; import ('Qt6Core.dll', '?constData@QByteArrayView@@QEBAPEBDXZ')
020ea  mov     rdi, rax
020ed  mov     rcx, rbx
020f0  call    qword ptr [rip + 0x26162] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
020f6  mov     rbx, rax
020f9  mov     rcx, qword ptr [rsp + 0x70]
020fe  call    qword ptr [rip + 0x26144] ; import ('Qt6Core.dll', '?constData@QString@@QEBAPEBVQChar@@XZ')
02104  mov     dword ptr [rsp + 0x20], 1
0210c  mov     r9, rsi
0210f  mov     r8, rdi
02112  mov     rdx, rbx
02115  mov     rcx, rax
02118  call    qword ptr [rip + 0x260e2] ; import ('Qt6Core.dll', '?compare_helper@QString@@CAHPEBVQChar@@_JPEBD1W4CaseSensitivity@Qt@@@Z')
0211e  mov     esi, eax
02120  mov     rdx, qword ptr [rsp + 0x38]
02125  test    rdx, rdx
02128  je      0x14000216d
0212a  mov     ecx, r15d
0212d  lock xadd dword ptr [rdx], ecx
02131  cmp     ecx, 1
02134  jne     0x14000216d
02136  mov     rcx, qword ptr [rsp + 0x48]
0213b  lea     rax, [rcx + rcx*2]
0213f  mov     rbx, qword ptr [rsp + 0x40]
02144  lea     rdi, [rbx + rax*8]
02148  cmp     rbx, rdi
0214b  je      0x140002162
0214d  nop     dword ptr [rax]
02150  mov     rcx, rbx
02153  call    qword ptr [rip + 0x2611f] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02159  add     rbx, 0x18
0215d  cmp     rbx, rdi
02160  jne     0x140002150
02162  mov     rcx, qword ptr [rsp + 0x38]
02167  call    qword ptr [rip + 0x26333] ; import ('api-ms-win-crt-heap-l1-1-0.dll', 'free')
0216d  test    esi, esi
0216f  jne     0x1400021f7
02175  inc     r14d
02178  cmp     r14d, dword ptr [rbp - 0x78]
0217c  je      0x1400037fc
02182  lea     rcx, [rsp + 0x38]
02187  call    qword ptr [rip + 0x2605b] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
0218d  lea     rdx, [r14 + r14*2]
02191  mov     rax, qword ptr [rax + 8]
02195  lea     rdx, [rax + rdx*8]
02199  lea     rcx, [rbp + 0x80]
021a0  call    qword ptr [rip + 0x260ca] ; import ('Qt6Core.dll', '??4QString@@QEAAAEAV0@AEBV0@@Z')
021a6  mov     rcx, qword ptr [rsp + 0x38]
021ab  test    rcx, rcx
021ae  je      0x140002350
021b4  mov     eax, r15d
021b7  lock xadd dword ptr [rcx], eax
021bb  cmp     eax, 1
021be  jne     0x140002350
021c4  mov     rax, qword ptr [rsp + 0x48]
021c9  lea     rcx, [rax + rax*2]
021cd  mov     rbx, qword ptr [rsp + 0x40]
021d2  lea     rdi, [rbx + rcx*8]
021d6  cmp     rbx, rdi
021d9  je      0x140002345
021df  nop     
021e0  mov     rcx, rbx
021e3  call    qword ptr [rip + 0x2608f] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
021e9  add     rbx, 0x18
021ed  cmp     rbx, rdi
021f0  jne     0x1400021e0
021f2  jmp     0x140002345
021f7  lea     rcx, [rsp + 0x38]
021fc  call    qword ptr [rip + 0x25fe6] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
02202  add     r13, qword ptr [rax + 8]
02206  xor     eax, eax
02208  lea     rcx, [rip + 0x266c1] ; "-c"
0220f  nop     
02210  inc     rax
02213  cmp     byte ptr [rax + rcx], 0
02217  jne     0x140002210
02219  mov     qword ptr [rbp - 0x40], rax
0221d  call    qword ptr [rip + 0x260ed] ; import ('Qt6Core.dll', '?castHelper@QByteArrayView@@CAPEBDPEBD@Z')
02223  mov     qword ptr [rbp - 0x38], rax
02227  movaps  xmm0, xmmword ptr [rbp - 0x40]
0222b  movdqa  xmmword ptr [rbp], xmm0
02230  lea     rcx, [rbp]
02234  call    qword ptr [rip + 0x260ce] ; import ('Qt6Core.dll', '?size@QByteArrayView@@QEBA_JXZ')
0223a  mov     rsi, rax
0223d  lea     rcx, [rbp]
02241  call    qword ptr [rip + 0x260b9] ; import ('Qt6Core.dll', '?constData@QByteArrayView@@QEBAPEBDXZ')
02247  mov     rdi, rax
0224a  mov     rcx, r13
0224d  call    qword ptr [rip + 0x26005] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02253  mov     rbx, rax
02256  mov     rcx, r13
02259  call    qword ptr [rip + 0x25fe9] ; import ('Qt6Core.dll', '?constData@QString@@QEBAPEBVQChar@@XZ')
0225f  mov     dword ptr [rsp + 0x20], 1
02267  mov     r9, rsi
0226a  mov     r8, rdi
0226d  mov     rdx, rbx
02270  mov     rcx, rax
02273  call    qword ptr [rip + 0x25f87] ; import ('Qt6Core.dll', '?compare_helper@QString@@CAHPEBVQChar@@_JPEBD1W4CaseSensitivity@Qt@@@Z')
02279  mov     esi, eax
0227b  mov     rdx, qword ptr [rsp + 0x38]
02280  test    rdx, rdx
02283  je      0x1400022cd
02285  mov     ecx, r15d
02288  lock xadd dword ptr [rdx], ecx
0228c  cmp     ecx, 1
0228f  jne     0x1400022cd
02291  mov     rcx, qword ptr [rsp + 0x48]
02296  lea     rax, [rcx + rcx*2]
0229a  mov     rbx, qword ptr [rsp + 0x40]
0229f  lea     rdi, [rbx + rax*8]
022a3  cmp     rbx, rdi
022a6  je      0x1400022c2
022a8  nop     dword ptr [rax + rax]
022b0  mov     rcx, rbx
022b3  call    qword ptr [rip + 0x25fbf] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
022b9  add     rbx, 0x18
022bd  cmp     rbx, rdi
022c0  jne     0x1400022b0
022c2  mov     rcx, qword ptr [rsp + 0x38]
022c7  call    qword ptr [rip + 0x261d3] ; import ('api-ms-win-crt-heap-l1-1-0.dll', 'free')
022cd  test    esi, esi
022cf  jne     0x1400037fc
022d5  inc     r14d
022d8  cmp     r14d, dword ptr [rbp - 0x78]
022dc  je      0x1400037fc
022e2  lea     rcx, [rsp + 0x38]
022e7  call    qword ptr [rip + 0x25efb] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
022ed  lea     rdx, [r14 + r14*2]
022f1  mov     rax, qword ptr [rax + 8]
022f5  lea     rdx, [rax + rdx*8]
022f9  lea     rcx, [rbp + 0x128]
