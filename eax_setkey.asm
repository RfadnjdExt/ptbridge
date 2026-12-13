0d1b0  mov     r11, rsp
0d1b3  mov     qword ptr [r11 + 8], rbx
0d1b7  mov     qword ptr [r11 + 0x10], rsi
0d1bb  mov     qword ptr [r11 + 0x18], rdi
0d1bf  push    r14
0d1c1  sub     rsp, 0x70
0d1c5  mov     rdi, r8
0d1c8  mov     rsi, rdx
0d1cb  mov     r14, rcx
0d1ce  mov     rax, qword ptr [rcx]
0d1d1  mov     rbx, qword ptr [rax + 0x30]
0d1d5  mov     qword ptr [r11 - 0x20], 0xffffffffffffffff
0d1dd  xor     eax, eax
0d1df  mov     qword ptr [r11 - 0x18], rax
0d1e3  mov     qword ptr [r11 - 0x10], rax
0d1e7  mov     qword ptr [r11 - 0x38], r9
0d1eb  mov     rax, qword ptr [rsp + 0xa0]
0d1f3  mov     qword ptr [r11 - 0x30], rax
0d1f7  mov     byte ptr [rsp + 0x38], 0
0d1fc  mov     r9b, 1
0d1ff  lea     r8, [r11 - 0x40]
0d203  lea     rdx, [rip + 0x1f9a2] ; "IV"
0d20a  lea     rcx, [r11 - 0x58]
0d20e  call    0x140004fa0
0d213  nop     
0d214  mov     r9, rax
0d217  mov     r8, rdi
0d21a  mov     rdx, rsi
0d21d  mov     rcx, r14
0d220  call    rbx
0d222  nop     
0d223  mov     rcx, qword ptr [rsp + 0x28]
0d228  test    rcx, rcx
0d22b  je      0x14000d238
0d22d  mov     rax, qword ptr [rcx]
0d230  mov     edx, 1
0d235  call    qword ptr [rax]
0d237  nop     
0d238  lea     rax, [rip + 0x1bdc1] ; "0o"
0d23f  mov     qword ptr [rsp + 0x20], rax
0d244  mov     rax, qword ptr [rsp + 0x60]
0d249  cmp     qword ptr [rsp + 0x58], rax
0d24e  cmovb   rax, qword ptr [rsp + 0x58]
0d254  mov     rcx, qword ptr [rsp + 0x68]
0d259  test    rax, rax
0d25c  je      0x14000d26a
0d25e  nop     
0d260  sub     rax, 1
0d264  mov     byte ptr [rcx + rax], 0
0d268  jne     0x14000d260
0d26a  call    0x14001dc10
0d26f  nop     
0d270  lea     r11, [rsp + 0x70]
0d275  mov     rbx, qword ptr [r11 + 0x10]
0d279  mov     rsi, qword ptr [r11 + 0x18]
0d27d  mov     rdi, qword ptr [r11 + 0x20]
0d281  mov     rsp, r11
0d284  pop     r14
0d286  ret     
0d287  int3    
0d288  int3    
0d289  int3    
0d28a  int3    
0d28b  int3    
0d28c  int3    
0d28d  int3    
0d28e  int3    
0d28f  int3    
0d290  mov     qword ptr [rsp + 8], rbx
0d295  push    rdi
0d296  sub     rsp, 0x20
0d29a  mov     rax, qword ptr [rcx]
0d29d  mov     rdi, rdx
0d2a0  mov     rbx, rcx
0d2a3  call    qword ptr [rax + 0x150]
0d2a9  test    rax, rax
0d2ac  je      0x14000d2cd
0d2ae  mov     rax, qword ptr [rbx]
0d2b1  mov     rcx, rbx
0d2b4  call    qword ptr [rax + 0x150]
0d2ba  mov     rdx, rdi
0d2bd  mov     rcx, qword ptr [rax]
0d2c0  mov     r8, qword ptr [rcx + 0x138]
0d2c7  mov     rcx, rax
0d2ca  call    r8
0d2cd  mov     rbx, qword ptr [rsp + 0x30]
0d2d2  add     rsp, 0x20
0d2d6  pop     rdi
0d2d7  ret     
0d2d8  int3    
0d2d9  int3    
0d2da  int3    
0d2db  int3    
0d2dc  int3    
0d2dd  int3    
0d2de  int3    
0d2df  int3    
0d2e0  mov     qword ptr [rsp + 0x10], rbx
0d2e5  push    rdi
0d2e6  sub     rsp, 0x30
0d2ea  mov     rax, qword ptr [rcx]
0d2ed  mov     rdi, rdx
0d2f0  mov     rbx, rcx
0d2f3  call    qword ptr [rax + 0x150]
0d2f9  test    rax, rax
0d2fc  je      0x14000d327
0d2fe  mov     rax, qword ptr [rbx]
0d301  mov     rcx, rbx
0d304  call    qword ptr [rax + 0x150]
0d30a  mov     rdx, rdi
0d30d  mov     rcx, qword ptr [rax]
0d310  mov     r8, qword ptr [rcx + 0xb0]
0d317  mov     rcx, rax
0d31a  mov     rbx, qword ptr [rsp + 0x48]
0d31f  add     rsp, 0x30
0d323  pop     rdi
0d324  jmp     r8
0d327  mov     qword ptr [rsp + 0x40], rdi
0d32c  call    0x14000d730
0d331  mov     rcx, qword ptr [rbx]
0d334  lea     r9, [rip + 0x59e0d] ; 0x67148
0d33b  lea     r8, [rsp + 0x40]
0d340  mov     byte ptr [rsp + 0x20], 1
0d345  mov     rdx, rax
0d348  mov     r10, qword ptr [rcx + 0x100]
0d34f  mov     rcx, rbx
0d352  call    r10
0d355  mov     rax, qword ptr [rsp + 0x40]
0d35a  mov     rbx, qword ptr [rsp + 0x48]
0d35f  add     rsp, 0x30
0d363  pop     rdi
0d364  ret     
0d365  int3    
0d366  int3    
0d367  int3    
0d368  int3    
0d369  int3    
0d36a  int3    
0d36b  int3    
0d36c  int3    
0d36d  int3    
0d36e  int3    
0d36f  int3    
0d370  push    rbx
0d372  sub     rsp, 0x20
0d376  mov     rax, qword ptr [rcx]
0d379  mov     rbx, rcx
0d37c  call    qword ptr [rax + 0x150]
0d382  test    rax, rax
0d385  je      0x14000d3b0
0d387  mov     rax, qword ptr [rbx]
0d38a  mov     rcx, rbx
0d38d  call    qword ptr [rax + 0x150]
0d393  mov     rcx, qword ptr [rax]
0d396  mov     rdx, qword ptr [rcx + 0xe0]
0d39d  mov     rcx, rax
0d3a0  add     rsp, 0x20
0d3a4  pop     rbx
0d3a5  jmp     rdx
0d3a8  nop     dword ptr [rax + rax]
0d3b0  mov     rax, qword ptr [rbx]
0d3b3  mov     edx, 0xffffffff
0d3b8  mov     rcx, rbx
0d3bb  call    qword ptr [rax + 0xd8]
0d3c1  test    eax, eax
0d3c3  jne     0x14000d3b0
0d3c5  nop     word ptr [rax + rax]
0d3d0  mov     rax, qword ptr [rbx]
0d3d3  mov     rdx, 0xffffffffffffffff
0d3da  mov     rcx, rbx
0d3dd  call    qword ptr [rax + 0xb0]
0d3e3  test    rax, rax
0d3e6  jne     0x14000d3d0
0d3e8  add     rsp, 0x20
0d3ec  pop     rbx
0d3ed  ret     
0d3ee  int3    
0d3ef  int3    
0d3f0  mov     qword ptr [rsp + 0x10], rbx
0d3f5  push    rdi
0d3f6  sub     rsp, 0x30
0d3fa  mov     rax, qword ptr [rcx]
0d3fd  mov     edi, edx
