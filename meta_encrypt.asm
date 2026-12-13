03590  mov     r8d, 1
03596  lea     rdx, [rbp + 0x30]
0359a  lea     rcx, [rbp - 0x80]
0359e  call    qword ptr [rip + 0x24df4] ; import ('Qt6Xml.dll', '?toByteArray@QDomDocument@@QEBA?AVQByteArray@@H@Z')
035a4  mov     rdx, rax
035a7  lea     rcx, [rbp + 0x110]
035ae  call    qword ptr [rip + 0x24d6c] ; import ('Qt6Core.dll', '??4QByteArray@@QEAAAEAV0@$$QEAV0@@Z')
035b4  lea     rcx, [rbp + 0x30]
035b8  call    qword ptr [rip + 0x24d22] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
035be  lea     rcx, [rsp + 0x38]
035c3  call    qword ptr [rip + 0x24d2f] ; import ('Qt6Core.dll', '??0QByteArray@@QEAA@XZ')
035c9  nop     
035ca  lea     rdx, [rbp + 0x110]
035d1  lea     rcx, [rbp - 0x60]
035d5  call    qword ptr [rip + 0x24d0d] ; import ('Qt6Core.dll', '??0QByteArray@@QEAA@AEBV0@@Z')
035db  nop     
035dc  mov     r13d, 2
035e2  lea     rcx, [rbp - 0x60]
035e6  call    qword ptr [rip + 0x24cac] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
035ec  mov     rbx, rax
035ef  lea     rcx, [rbp - 0x60]
035f3  call    qword ptr [rip + 0x24cbf] ; import ('Qt6Core.dll', '?constData@QByteArray@@QEBAPEBDXZ')
035f9  mov     r9d, r15d
035fc  mov     r8, rbx
035ff  mov     rdx, rax
03602  lea     rcx, [rbp + 0x30]
03606  call    qword ptr [rip + 0x24c84] ; import ('Qt6Core.dll', '?qCompress@@YA?AVQByteArray@@PEBE_JH@Z')
0360c  or      r12d, 0x40
03610  lea     rdx, [rbp + 0x30]
03614  lea     rcx, [rsp + 0x38]
03619  call    qword ptr [rip + 0x24d01] ; import ('Qt6Core.dll', '??4QByteArray@@QEAAAEAV0@$$QEAV0@@Z')
0361f  lea     rcx, [rbp + 0x30]
03623  call    qword ptr [rip + 0x24cb7] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
03629  lea     rcx, [rsp + 0x38]
0362e  call    qword ptr [rip + 0x24c64] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
03634  mov     rdx, rax
03637  lea     rcx, [rbp - 0x60]
0363b  call    qword ptr [rip + 0x24c8f] ; import ('Qt6Core.dll', '?resize@QByteArray@@QEAAX_J@Z')
03641  xor     ebx, ebx
03643  lea     rcx, [rsp + 0x38]
03648  call    qword ptr [rip + 0x24c4a] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
0364e  test    rax, rax
03651  jle     0x1400036b4
03653  xor     r14d, r14d
03656  nop     word ptr [rax + rax]
03660  mov     rdx, r14
03663  lea     rcx, [rsp + 0x38]
03668  call    qword ptr [rip + 0x24c42] ; import ('Qt6Core.dll', '?at@QByteArray@@QEBAD_J@Z')
0366e  movzx   edi, al
03671  lea     rcx, [rsp + 0x38]
03676  call    qword ptr [rip + 0x24c1c] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
0367c  mov     rsi, rax
0367f  mov     ecx, ebx
03681  neg     ecx
03683  test    bl, 1
03686  cmovne  ecx, ebx
03689  sub     rsi, rcx
0368c  xor     sil, dil
0368f  mov     rdx, r14
03692  lea     rcx, [rbp - 0x60]
03696  call    qword ptr [rip + 0x24c0c] ; import ('Qt6Core.dll', '??AQByteArray@@QEAAAEAD_J@Z')
0369c  mov     byte ptr [rax], sil
0369f  inc     ebx
036a1  mov     r14d, ebx
036a4  lea     rcx, [rsp + 0x38]
036a9  call    qword ptr [rip + 0x24be9] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
036af  cmp     r14, rax
036b2  jl      0x140003660
036b4  sub     r13, 1
036b8  jne     0x1400035e2
036be  lea     rdx, [rbp - 0x60]
036c2  lea     rcx, [rbp + 0x198]
036c9  call    0x1400087c0
036ce  nop     
036cf  lea     rcx, [rbp - 0x60]
036d3  call    qword ptr [rip + 0x24c07] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
036d9  nop     
036da  lea     rcx, [rsp + 0x38]
036df  call    qword ptr [rip + 0x24bfb] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
036e5  nop     
036e6  lea     rcx, [rbp - 0x20]
036ea  call    qword ptr [rip + 0x24af8] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
