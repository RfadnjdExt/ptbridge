07b50  cmp     rdx, 0x10
07b54  ja      0x140007b5c
07b56  mov     eax, 0x10
07b5b  ret     
07b5c  cmp     rdx, 0x20
07b60  jb      0x140007b68
07b62  mov     eax, 0x20
07b67  ret     
07b68  lea     rcx, [rdx - 1]
07b6c  and     ecx, 7
07b6f  sub     rdx, rcx
07b72  lea     rax, [rdx + 7]
07b76  ret     
07b77  int3    
07b78  int3    
07b79  int3    
07b7a  int3    
07b7b  int3    
07b7c  int3    
07b7d  int3    
07b7e  int3    
07b7f  int3    
07b80  mov     rcx, qword ptr [rcx + 0x10]
07b84  mov     rax, qword ptr [rcx]
07b87  jmp     qword ptr [rax + 0x20]
07b8b  int3    
07b8c  int3    
07b8d  int3    
07b8e  int3    
07b8f  int3    
07b90  push    rbx
07b92  sub     rsp, 0x20
07b96  mov     rax, qword ptr [rcx]
07b99  mov     rbx, rdx
07b9c  call    qword ptr [rax + 0xf8]
07ba2  mov     rdx, rbx
07ba5  mov     rcx, qword ptr [rax]
07ba8  mov     r8, qword ptr [rcx + 0x20]
07bac  mov     rcx, rax
07baf  add     rsp, 0x20
07bb3  pop     rbx
07bb4  jmp     r8
07bb7  int3    
07bb8  int3    
07bb9  int3    
07bba  int3    
07bbb  int3    
07bbc  int3    
07bbd  int3    
07bbe  int3    
07bbf  int3    
07bc0  mov     eax, 4
07bc5  ret     
07bc6  int3    
07bc7  int3    
07bc8  int3    
07bc9  int3    
07bca  int3    
07bcb  int3    
07bcc  int3    
07bcd  int3    
07bce  int3    
07bcf  int3    
07bd0  mov     eax, dword ptr [rcx + 0x28]
07bd3  ret     
07bd4  int3    
07bd5  int3    
07bd6  int3    
07bd7  int3    
07bd8  int3    
07bd9  int3    
07bda  int3    
07bdb  int3    
07bdc  int3    
07bdd  int3    
07bde  int3    
07bdf  int3    
07be0  sub     rsp, 0x28
07be4  mov     rax, qword ptr [rcx]
07be7  call    qword ptr [rax + 0xf8]
07bed  lea     rcx, [rax + 8]
07bf1  mov     rax, qword ptr [rax + 8]
07bf5  add     rsp, 0x28
07bf9  jmp     qword ptr [rax + 0x40]
07bfd  int3    
07bfe  int3    
07bff  int3    
07c00  sub     rsp, 0x98
07c07  mov     rax, qword ptr [rip + 0x60032] ; 0x67c40
07c0e  xor     rax, rsp
07c11  mov     qword ptr [rsp + 0x80], rax
07c19  lea     rdx, [rip + 0x214f0] ; "RandomNumberGenerator: IncorporateEntropy not implemented"
07c20  lea     rcx, [rsp + 0x20]
07c25  call    0x140004a30
07c2a  nop     
07c2b  lea     rdx, [rsp + 0x20]
07c30  lea     rcx, [rsp + 0x40]
07c35  call    0x140005c40
07c3a  lea     rdx, [rip + 0x5c317] ; 0x63f58
07c41  lea     rcx, [rsp + 0x40]
07c46  call    0x140025f7d
07c4b  int3    
07c4c  int3    
07c4d  int3    
07c4e  int3    
07c4f  int3    
07c50  sub     rsp, 0x28
07c54  mov     rax, qword ptr [rcx - 8]
07c58  add     rcx, -8
07c5c  call    qword ptr [rax + 0x90]
07c62  mov     rcx, qword ptr [rax]
07c65  mov     rdx, qword ptr [rcx + 0x50]
07c69  mov     rcx, rax
07c6c  add     rsp, 0x28
07c70  jmp     rdx
07c73  int3    
07c74  int3    
07c75  int3    
07c76  int3    
07c77  int3    
07c78  int3    
07c79  int3    
07c7a  int3    
07c7b  int3    
07c7c  int3    
07c7d  int3    
07c7e  int3    
07c7f  int3    
07c80  mov     rcx, qword ptr [rcx + 0x10]
07c84  mov     rax, qword ptr [rcx]
07c87  jmp     qword ptr [rax + 0x28]
07c8b  int3    
07c8c  int3    
07c8d  int3    
07c8e  int3    
07c8f  int3    
