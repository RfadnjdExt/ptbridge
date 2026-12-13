036e6  lea     rcx, [rbp - 0x20]
036ea  call    qword ptr [rip + 0x24af8] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
036f0  nop     
036f1  mov     rdx, qword ptr [rax + 8]
036f5  add     rdx, 0x18
036f9  lea     rcx, [rbp + 0x70]
036fd  call    qword ptr [rip + 0x24ab5] ; import ('Qt6Core.dll', '??0QFile@@QEAA@AEBVQString@@@Z')
03703  nop     
03704  mov     rcx, qword ptr [rbp - 0x20]
03708  test    rcx, rcx
0370b  je      0x14000374c
0370d  mov     eax, r15d
03710  lock xadd dword ptr [rcx], eax
03714  cmp     eax, 1
03717  jne     0x14000374c
03719  mov     rax, qword ptr [rbp - 0x10]
0371d  lea     rcx, [rax + rax*2]
03721  mov     rbx, qword ptr [rbp - 0x18]
03725  lea     rdi, [rbx + rcx*8]
03729  cmp     rbx, rdi
0372c  je      0x140003742
0372e  nop     
03730  mov     rcx, rbx
03733  call    qword ptr [rip + 0x24b3f] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03739  add     rbx, 0x18
0373d  cmp     rbx, rdi
03740  jne     0x140003730
03742  mov     rcx, qword ptr [rbp - 0x20]
03746  call    qword ptr [rip + 0x24d54] ; import ('api-ms-win-crt-heap-l1-1-0.dll', 'free')
0374c  mov     edx, 2
03751  lea     rcx, [rbp + 0x70]
03755  call    qword ptr [rip + 0x24a4d] ; import ('Qt6Core.dll', '?open@QFile@@UEAA_NV?$QFlags@W4OpenModeFlag@QIODeviceBase@@@@@Z')
0375b  test    al, al
0375d  jne     0x140003786
0375f  xor     r9d, r9d
03762  xor     r8d, r8d
03765  xor     edx, edx
03767  lea     rcx, [rbp + 0x1b0]
0376e  call    qword ptr [rip + 0x24bb4] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
03774  lea     rdx, [rip + 0x257e5] ; "Cannot save to file"
0377b  mov     rcx, rax
0377e  call    qword ptr [rip + 0x24b54] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
03784  jmp     0x1400037a4
03786  lea     rdx, [rbp + 0x198]
0378d  lea     rcx, [rbp + 0x70]
03791  call    qword ptr [rip + 0x24a39] ; import ('Qt6Core.dll', '?write@QIODevice@@QEAA_JAEBVQByteArray@@@Z')
03797  lea     rcx, [rbp + 0x70]
0379b  call    qword ptr [rip + 0x24a27] ; import ('Qt6Core.dll', '?close@QFileDevice@@UEAAXXZ')
037a1  xor     r15d, r15d
037a4  lea     rcx, [rbp + 0x70]
037a8  call    qword ptr [rip + 0x24a02] ; import ('Qt6Core.dll', '??1QFile@@UEAA@XZ')
037ae  nop     
037af  lea     rcx, [rbp + 0x198]
037b6  call    qword ptr [rip + 0x24b24] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
037bc  nop     
