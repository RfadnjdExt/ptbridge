053f0  push    rbx
053f2  push    rbp
053f3  push    rsi
053f4  push    rdi
053f5  push    r14
053f7  sub     rsp, 0x70
053fb  mov     rax, qword ptr [rip + 0x6283e] ; 0x67c40
05402  xor     rax, rsp
05405  mov     qword ptr [rsp + 0x68], rax
0540a  movzx   ebx, r9b
0540e  mov     rdi, rdx
05411  mov     r14, rcx
05414  mov     qword ptr [rsp + 0x40], rcx
05419  xor     ebp, ebp
0541b  mov     dword ptr [rsp + 0x20], ebp
0541f  movzx   r8d, r8b
05423  mov     edx, 0x10
05428  mov     r9d, edx
0542b  lea     rcx, [rsp + 0x58]
05430  call    0x140023df0
05435  mov     r8d, ebx
05438  mov     edx, 0x10
0543d  mov     r9d, edx
05440  lea     rcx, [rsp + 0x48]
05445  call    0x140023df0
0544a  lea     r9, [rsp + 0x48]
0544f  lea     r8, [rsp + 0x58]
05454  mov     rdx, rdi
05457  lea     rcx, [rsp + 0x28]
0545c  call    0x140005170
05461  nop     
05462  lea     rdx, [rsp + 0x28]
05467  mov     rcx, r14
0546a  call    qword ptr [rip + 0x22e78] ; import ('Qt6Core.dll', '??0QByteArray@@QEAA@AEBV0@@Z')
05470  mov     dword ptr [rsp + 0x20], 1
05478  lea     rcx, [rsp + 0x28]
0547d  call    qword ptr [rip + 0x22e15] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
05483  test    rax, rax
05486  jle     0x1400054f7
05488  mov     ebx, ebp
0548a  nop     word ptr [rax + rax]
05490  mov     rdx, rbx
05493  lea     rcx, [rsp + 0x28]
05498  call    qword ptr [rip + 0x22e12] ; import ('Qt6Core.dll', '?at@QByteArray@@QEBAD_J@Z')
0549e  movzx   esi, al
054a1  lea     rcx, [rsp + 0x28]
054a6  call    qword ptr [rip + 0x22dec] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
054ac  mov     rdi, rax
054af  imul    rdi, rbx
054b3  lea     rcx, [rsp + 0x28]
054b8  call    qword ptr [rip + 0x22dda] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
054be  sub     rax, rdi
054c1  xor     sil, al
054c4  lea     rcx, [rsp + 0x28]
054c9  call    qword ptr [rip + 0x22dc9] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
054cf  not     rbx
054d2  lea     rdx, [rbx + rax]
054d6  mov     rcx, r14
054d9  call    qword ptr [rip + 0x22dc9] ; import ('Qt6Core.dll', '??AQByteArray@@QEAAAEAD_J@Z')
054df  mov     byte ptr [rax], sil
054e2  inc     ebp
054e4  movsxd  rbx, ebp
054e7  lea     rcx, [rsp + 0x28]
054ec  call    qword ptr [rip + 0x22da6] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
054f2  cmp     rbx, rax
054f5  jl      0x140005490
054f7  lea     rcx, [rsp + 0x28]
054fc  call    qword ptr [rip + 0x22dde] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
05502  mov     rax, r14
05505  mov     rcx, qword ptr [rsp + 0x68]
0550a  xor     rcx, rsp
0550d  call    0x1400246f0
05512  add     rsp, 0x70
05516  pop     r14
05518  pop     rdi
05519  pop     rsi
0551a  pop     rbp
0551b  pop     rbx
0551c  ret     
0551d  int3    
0551e  int3    
0551f  int3    
05520  mov     qword ptr [rsp + 0x18], rbx
05525  mov     qword ptr [rsp + 0x20], rsi
0552a  mov     qword ptr [rsp + 8], rcx
0552f  push    rdi
05530  sub     rsp, 0x20
05534  mov     rsi, rcx
05537  mov     dl, 1
05539  add     rcx, 8
0553d  call    0x14000b8e0
05542  mov     qword ptr [rsi + 0x18], 0xffffffffffffffff
0554a  xor     eax, eax
0554c  mov     qword ptr [rsi + 0x20], rax
05550  mov     qword ptr [rsi + 0x28], rax
05554  mov     dword ptr [rsi + 0x30], eax
05557  lea     rax, [rip + 0x24992] ; " m"
0555e  mov     qword ptr [rsi], rax
05561  lea     rax, [rip + 0x24a10] ; 0x29f78
05568  mov     qword ptr [rsi + 8], rax
0556c  lea     rbx, [rsi + 0x40]
05570  mov     qword ptr [rsp + 0x38], rbx
05575  mov     dl, 1
05577  lea     rcx, [rbx + 8]
0557b  call    0x14000b8e0
05580  lea     rax, [rbx + 0x18]
05584  movabs  rcx, 0x3fffffffffffffff
0558e  mov     qword ptr [rax + 0x218], rcx
05595  mov     qword ptr [rax + 0x220], 0x84
055a0  mov     byte ptr [rax + 0x211], 1
055a7  mov     qword ptr [rax + 0x228], rax
055ae  lea     rax, [rip + 0x2485b] ; 0x29e10
055b5  mov     qword ptr [rbx], rax
055b8  lea     rax, [rip + 0x248d1] ; 0x29e90
055bf  mov     qword ptr [rbx + 8], rax
055c3  mov     rax, rsi
055c6  mov     rbx, qword ptr [rsp + 0x40]
055cb  mov     rsi, qword ptr [rsp + 0x48]
055d0  add     rsp, 0x20
055d4  pop     rdi
055d5  ret     
055d6  int3    
055d7  int3    
055d8  int3    
055d9  int3    
055da  int3    
055db  int3    
055dc  int3    
055dd  int3    
055de  int3    
055df  int3    
055e0  mov     qword ptr [rsp + 8], rbx
055e5  push    rdi
055e6  sub     rsp, 0x20
055ea  mov     rax, qword ptr [rdx + 8]
055ee  mov     rbx, rcx
055f1  mov     qword ptr [rcx + 8], rax
055f5  mov     rdi, rdx
055f8  mov     rax, qword ptr [rdx + 0x10]
055fc  mov     qword ptr [rcx + 0x10], rax
