0b000  mov     byte ptr [rax - 1], 0
0b004  lea     rax, [rax - 1]
0b008  sub     rcx, 1
0b00c  jne     0x14000b000
0b00e  mov     rcx, r9
0b011  call    0x14001dc10
0b016  test    rbx, rbx
0b019  jne     0x14000b020
0b01b  xor     r9d, r9d
0b01e  jmp     0x14000b02b
0b020  mov     rcx, rbx
0b023  call    0x14001dba0
0b028  mov     r9, rax
0b02b  mov     qword ptr [r14 + 0x28], r9
0b02f  mov     qword ptr [r14 + 0x20], rbx
0b033  test    r9, r9
0b036  je      0x14000b045
0b038  mov     r8, rbx
0b03b  xor     edx, edx
0b03d  mov     rcx, r9
0b040  call    0x140025f8f
0b045  mov     qword ptr [r14 + 0x18], 0xffffffffffffffff
0b04d  xor     r8d, r8d
0b050  mov     rdx, qword ptr [r14 + 0x28]
0b054  mov     rcx, r15
0b057  mov     dword ptr [r14 + 0x30], 0
0b05f  mov     rax, qword ptr [r15]
0b062  lea     r9, [rdx + rsi]
0b066  call    qword ptr [rax + 0x20]
0b069  mov     rcx, qword ptr [r14 + 0x28]
0b06d  mov     edx, esi
0b06f  add     rcx, rsi
0b072  call    0x14000ad30
0b077  mov     rcx, qword ptr [r14 + 0x28]
0b07b  lea     ebx, [rsi + rsi]
0b07e  mov     r8, rsi
0b081  lea     rdx, [rcx + rsi]
0b085  add     rcx, rbx
0b088  call    0x140025f89
0b08d  mov     rcx, qword ptr [r14 + 0x28]
0b091  mov     edx, esi
0b093  add     rcx, rbx
0b096  mov     rbx, qword ptr [rsp + 0x40]
0b09b  mov     rbp, qword ptr [rsp + 0x48]
0b0a0  mov     rsi, qword ptr [rsp + 0x50]
0b0a5  add     rsp, 0x20
0b0a9  pop     r15
0b0ab  pop     r14
0b0ad  pop     rdi
0b0ae  jmp     0x14000ad30
0b0b3  int3    
0b0b4  int3    
0b0b5  int3    
0b0b6  int3    
0b0b7  int3    
0b0b8  int3    
0b0b9  int3    
0b0ba  int3    
0b0bb  int3    
0b0bc  int3    
0b0bd  int3    
0b0be  int3    
0b0bf  int3    
0b0c0  test    r8, r8
0b0c3  je      0x14000b200
0b0c9  push    rsi
0b0ca  push    rdi
0b0cb  push    r14
0b0cd  sub     rsp, 0x40
0b0d1  mov     rax, qword ptr [rcx - 8]
0b0d5  mov     rsi, rcx
0b0d8  mov     qword ptr [rsp + 0x60], rbx
0b0dd  add     rcx, -8
0b0e1  mov     qword ptr [rsp + 0x68], rbp
0b0e6  mov     rdi, r8
0b0e9  mov     qword ptr [rsp + 0x78], r12
0b0ee  mov     r14, rdx
0b0f1  mov     qword ptr [rsp + 0x38], r13
0b0f6  mov     qword ptr [rsp + 0x30], r15
0b0fb  call    qword ptr [rax + 0x78]
0b0fe  mov     rcx, qword ptr [rax + 8]
0b102  mov     rbp, rax
0b105  mov     qword ptr [rsp + 0x70], rax
0b10a  lea     r13, [rax + 8]
0b10e  mov     rdx, qword ptr [rcx + 0x28]
0b112  mov     rcx, r13
0b115  call    rdx
0b117  mov     r8d, dword ptr [rsi + 0x28]
0b11b  lea     rbx, [rsi + 0x28]
0b11f  mov     r12d, eax
0b122  test    r8d, r8d
0b125  je      0x14000b18d
0b127  mov     ecx, r12d
0b12a  mov     ebp, edi
0b12c  sub     ecx, r8d
0b12f  mov     edx, ecx
0b131  cmp     rdi, rdx
0b134  cmovae  ebp, ecx
0b137  test    ebp, ebp
0b139  je      0x14000b15c
0b13b  mov     ecx, r8d
0b13e  mov     ebx, ebp
0b140  add     rcx, qword ptr [rsi + 0x20]
0b144  mov     rdx, r14
0b147  mov     r8d, ebp
0b14a  call    0x14001e330
0b14f  sub     rdi, rbx
0b152  add     r14, rbx
0b155  add     dword ptr [rsi + 0x28], ebp
0b158  mov     r8d, dword ptr [rsi + 0x28]
0b15c  lea     rbp, [rsi + 0x28]
0b160  mov     rbx, rbp
0b163  cmp     r8d, r12d
0b166  jne     0x14000b188
0b168  test    rdi, rdi
0b16b  je      0x14000b188
0b16d  mov     rdx, qword ptr [rsi + 0x20]
0b171  xor     r8d, r8d
0b174  mov     rax, qword ptr [r13]
0b178  mov     r9, rdx
0b17b  mov     rcx, r13
0b17e  call    qword ptr [rax + 0x20]
0b181  mov     dword ptr [rsi + 0x28], 0
0b188  mov     rbp, qword ptr [rsp + 0x70]
0b18d  mov     r15, qword ptr [rsp + 0x30]
0b192  cmp     rdi, r12
0b195  mov     r12, qword ptr [rsp + 0x78]
0b19a  jbe     0x14000b1d1
0b19c  mov     rax, qword ptr [rbp + 8]
0b1a0  mov     r8, r14
0b1a3  mov     rdx, qword ptr [rsi + 0x20]
0b1a7  mov     rcx, r13
0b1aa  mov     dword ptr [rsp + 0x28], 6
0b1b2  mov     r9, rdx
0b1b5  mov     r10, qword ptr [rax + 0x50]
0b1b9  lea     rax, [rdi - 1]
0b1bd  mov     qword ptr [rsp + 0x20], rax
0b1c2  call    r10
0b1c5  inc     rax
0b1c8  sub     rdi, rax
0b1cb  add     r14, rdi
0b1ce  mov     rdi, rax
0b1d1  mov     r13, qword ptr [rsp + 0x38]
0b1d6  mov     rbp, qword ptr [rsp + 0x68]
0b1db  test    rdi, rdi
0b1de  je      0x14000b1f3
0b1e0  mov     ecx, dword ptr [rbx]
0b1e2  mov     r8, rdi
0b1e5  add     rcx, qword ptr [rsi + 0x20]
0b1e9  mov     rdx, r14
0b1ec  call    0x14001e330
0b1f1  add     dword ptr [rbx], edi
0b1f3  mov     rbx, qword ptr [rsp + 0x60]
0b1f8  add     rsp, 0x40
0b1fc  pop     r14
0b1fe  pop     rdi
0b1ff  pop     rsi
0b200  ret     
0b201  int3    
0b202  int3    
0b203  int3    
0b204  int3    
0b205  int3    
0b206  int3    
0b207  int3    
0b208  int3    
0b209  int3    
0b20a  int3    
0b20b  int3    
0b20c  int3    
0b20d  int3    
0b20e  int3    
0b20f  int3    
0b210  mov     qword ptr [rsp + 8], rbx
0b215  mov     qword ptr [rsp + 0x10], rbp
0b21a  mov     qword ptr [rsp + 0x18], rsi
0b21f  mov     qword ptr [rsp + 0x20], rdi
0b224  push    r12
0b226  push    r14
0b228  push    r15
0b22a  sub     rsp, 0x40
0b22e  mov     rax, qword ptr [rip + 0x5ca0b] ; 0x67c40
0b235  xor     rax, rsp
0b238  mov     qword ptr [rsp + 0x30], rax
0b23d  xor     eax, eax
0b23f  xor     ecx, ecx
0b241  cpuid   
0b243  mov     ebp, ecx
0b245  mov     r12d, eax
0b248  xor     ecx, ecx
0b24a  mov     eax, 1
0b24f  mov     esi, edx
0b251  mov     r14d, ebx
0b254  cpuid   
0b256  mov     edi, ecx
0b258  mov     r15d, eax
0b25b  bt      edx, 0x1a
0b25f  jae     0x14000b296
0b261  bt      ecx, 0x1b
0b265  jb      0x14000b28c
0b267  call    0x1400076b0
0b26c  test    al, al
0b26e  jne     0x14000b28c
0b270  mov     byte ptr [rip + 0x5f353], al
0b276  xor     cl, cl
0b278  mov     byte ptr [rip + 0x5f34c], cl
0b27e  test    al, al
0b280  je      0x14000b2ab
0b282  bt      edi, 0x13
0b286  jae     0x14000b2ab
0b288  mov     cl, 1
0b28a  jmp     0x14000b2ad
0b28c  mov     al, 1
0b28e  mov     byte ptr [rip + 0x5f335], al
0b294  jmp     0x14000b2a1
0b296  movzx   eax, byte ptr [rip + 0x5f32c]
0b29d  test    al, al
0b29f  je      0x14000b276
0b2a1  bt      edi, 9
0b2a5  jae     0x14000b276
0b2a7  mov     cl, 1
0b2a9  jmp     0x14000b278
0b2ab  xor     cl, cl
0b2ad  mov     byte ptr [rip + 0x5f318], cl
0b2b3  test    al, al
0b2b5  je      0x14000b2c1
0b2b7  bt      edi, 0x14
0b2bb  jae     0x14000b2c1
0b2bd  mov     cl, 1
0b2bf  jmp     0x14000b2c3
0b2c1  xor     cl, cl
0b2c3  mov     byte ptr [rip + 0x5f303], cl
0b2c9  test    al, al
0b2cb  je      0x14000b2d7
0b2cd  bt      edi, 0x19
0b2d1  jae     0x14000b2d7
0b2d3  mov     cl, 1
0b2d5  jmp     0x14000b2d9
0b2d7  xor     cl, cl
0b2d9  mov     byte ptr [rip + 0x5f2f0], cl
0b2df  test    al, al
0b2e1  je      0x14000b2ed
0b2e3  test    dil, 2
0b2e7  je      0x14000b2ed
0b2e9  mov     al, 1
0b2eb  jmp     0x14000b2ef
0b2ed  xor     al, al
0b2ef  mov     byte ptr [rip + 0x5f2db], al
0b2f5  mov     eax, edi
0b2f7  and     eax, 0x18000000
0b2fc  cmp     eax, 0x18000000
0b301  jne     0x14000b30a
0b303  mov     byte ptr [rip + 0x5f2c3], 0
0b30a  cmp     r14d, 0x756e6547
0b311  jne     0x14000b3a8
0b317  cmp     ebp, 0x6c65746e
0b31d  jne     0x14000b3a8
0b323  cmp     esi, 0x49656e69
0b329  jne     0x14000b3a8
0b32b  and     r15d, 0xf00
0b332  cmp     r15d, 0xf00
0b339  sete    byte ptr [rip + 0x5f293]
0b340  shr     ebx, 8
0b343  shr     edi, 0x1e
0b346  and     dil, 1
0b34a  movzx   eax, bl
0b34d  shl     eax, 3
0b350  mov     dword ptr [rip + 0x5bde2], eax
0b356  mov     byte ptr [rip + 0x5f277], dil
0b35d  cmp     r12d, 7
0b361  jb      0x14000b4d2
0b367  xor     ecx, ecx
0b369  mov     eax, 7
0b36e  cpuid   
0b370  mov     eax, ebx
0b372  shr     eax, 0x12
0b375  and     al, 1
0b377  mov     byte ptr [rip + 0x5f258], al
0b37d  mov     eax, ebx
0b37f  shr     eax, 0x13
0b382  and     al, 1
0b384  mov     byte ptr [rip + 0x5f248], al
0b38a  mov     eax, ebx
0b38c  shr     eax, 0x1d
0b38f  and     al, 1
0b391  shr     ebx, 5
0b394  and     bl, 1
0b397  mov     byte ptr [rip + 0x5f234], al
0b39d  mov     byte ptr [rip + 0x5f22b], bl
0b3a3  jmp     0x14000b4d2
0b3a8  cmp     r14d, 0x68747541
0b3af  jne     0x14000b3c1
0b3b1  cmp     ebp, 0x444d4163
0b3b7  jne     0x14000b3c1
0b3b9  cmp     esi, 0x69746e65
0b3bf  je      0x14000b3da
0b3c1  cmp     r14d, 0x6f677948
0b3c8  jne     0x14000b445
0b3ca  cmp     ebp, 0x656e6975
0b3d0  jne     0x14000b445
0b3d2  cmp     esi, 0x6e65476e
0b3d8  jne     0x14000b445
0b3da  xor     ecx, ecx
0b3dc  shr     edi, 0x1e
0b3df  and     dil, 1
0b3e3  mov     eax, 0x80000005
0b3e8  mov     byte ptr [rip + 0x5f1e5], dil
0b3ef  cpuid   
0b3f1  movzx   eax, cl
0b3f4  mov     dword ptr [rip + 0x5bd3e], eax
0b3fa  cmp     r12d, 7
0b3fe  jb      0x14000b4d2
0b404  xor     ecx, ecx
0b406  mov     eax, 7
0b40b  cpuid   
0b40d  mov     eax, ebx
0b40f  shr     eax, 0x12
0b412  and     al, 1
0b414  mov     byte ptr [rip + 0x5f1bb], al
0b41a  mov     eax, ebx
0b41c  shr     eax, 0x13
0b41f  and     al, 1
0b421  mov     byte ptr [rip + 0x5f1ab], al
0b427  mov     eax, ebx
0b429  shr     eax, 0x1d
0b42c  and     al, 1
0b42e  shr     ebx, 5
0b431  and     bl, 1
0b434  mov     byte ptr [rip + 0x5f197], al
0b43a  mov     byte ptr [rip + 0x5f18e], bl
0b440  jmp     0x14000b4d2
0b445  cmp     r14d, 0x746e6543
0b44c  jne     0x14000b4d2
0b452  cmp     ebp, 0x736c7561
0b458  jne     0x14000b4d2
0b45a  cmp     esi, 0x48727561
0b460  jne     0x14000b4d2
0b462  xor     ecx, ecx
0b464  mov     eax, 0xc0000000
0b469  cpuid   
0b46b  cmp     eax, 0xc0000001
0b470  jb      0x14000b4d2
0b472  xor     ecx, ecx
0b474  mov     eax, 0xc0000001
0b479  cpuid   
0b47b  mov     eax, edx
0b47d  and     eax, 0xc
0b480  cmp     al, 0xc
0b482  mov     eax, edx
0b484  sete    byte ptr [rip + 0x5f14b]
0b48b  and     eax, 0xc0
0b490  cmp     al, 0xc0
0b492  mov     eax, edx
0b494  sete    byte ptr [rip + 0x5f13c]
0b49b  and     eax, 0x300
0b4a0  cmp     eax, 0x300
0b4a5  mov     eax, edx
0b4a7  sete    byte ptr [rip + 0x5f12a]
0b4ae  and     eax, 0xc00
0b4b3  cmp     eax, 0xc00
0b4b8  sete    byte ptr [rip + 0x5f11a]
0b4bf  and     edx, 0x3000
0b4c5  cmp     edx, 0x3000
0b4cb  sete    byte ptr [rip + 0x5f108]
0b4d2  cmp     dword ptr [rip + 0x5bc5f], 0
0b4d9  jne     0x14000b4e5
0b4db  mov     dword ptr [rip + 0x5bc53], 0x40
0b4e5  mov     byte ptr [rip + 0x5f0dc], 1
0b4ec  mov     rcx, qword ptr [rsp + 0x30]
0b4f1  xor     rcx, rsp
0b4f4  call    0x1400246f0
0b4f9  mov     rbx, qword ptr [rsp + 0x60]
