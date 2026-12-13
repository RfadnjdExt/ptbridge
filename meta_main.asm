02300  call    qword ptr [rip + 0x25f6a] ; import ('Qt6Core.dll', '??4QString@@QEAAAEAV0@AEBV0@@Z')
02306  mov     rcx, qword ptr [rsp + 0x38]
0230b  test    rcx, rcx
0230e  je      0x140002350
02310  mov     eax, r15d
02313  lock xadd dword ptr [rcx], eax
02317  cmp     eax, 1
0231a  jne     0x140002350
0231c  mov     rax, qword ptr [rsp + 0x48]
02321  lea     rcx, [rax + rax*2]
02325  mov     rbx, qword ptr [rsp + 0x40]
0232a  lea     rdi, [rbx + rcx*8]
0232e  cmp     rbx, rdi
02331  je      0x140002345
02333  mov     rcx, rbx
02336  call    qword ptr [rip + 0x25f3c] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0233c  add     rbx, 0x18
02340  cmp     rbx, rdi
02343  jne     0x140002333
02345  mov     rcx, qword ptr [rsp + 0x38]
0234a  call    qword ptr [rip + 0x26150] ; import ('api-ms-win-crt-heap-l1-1-0.dll', 'free')
02350  inc     r14d
02353  cmp     r14d, dword ptr [rbp - 0x78]
02357  lea     rdi, [rip + 0x2656e] ; "-i"
0235e  jb      0x140002080
02364  lea     rcx, [rsp + 0x38]
02369  call    qword ptr [rip + 0x25e79] ; import ('Qt6Core.dll', '?arguments@QCoreApplication@@SA?AV?$QList@VQString@@@@XZ')
0236f  nop     
02370  mov     rdx, qword ptr [rax + 8]
02374  add     rdx, 0x30
02378  lea     rcx, [rbp + 0x48]
0237c  call    qword ptr [rip + 0x25e36] ; import ('Qt6Core.dll', '??0QFile@@QEAA@AEBVQString@@@Z')
02382  nop     
02383  mov     rcx, qword ptr [rsp + 0x38]
02388  test    rcx, rcx
0238b  je      0x1400023cd
0238d  mov     eax, r15d
02390  lock xadd dword ptr [rcx], eax
02394  cmp     eax, 1
02397  jne     0x1400023cd
02399  mov     rax, qword ptr [rsp + 0x48]
0239e  lea     rcx, [rax + rax*2]
023a2  mov     rbx, qword ptr [rsp + 0x40]
023a7  lea     rdi, [rbx + rcx*8]
023ab  cmp     rbx, rdi
023ae  je      0x1400023c2
023b0  mov     rcx, rbx
023b3  call    qword ptr [rip + 0x25ebf] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
023b9  add     rbx, 0x18
023bd  cmp     rbx, rdi
023c0  jne     0x1400023b0
023c2  mov     rcx, qword ptr [rsp + 0x38]
023c7  call    qword ptr [rip + 0x260d3] ; import ('api-ms-win-crt-heap-l1-1-0.dll', 'free')
023cd  mov     edx, 1
023d2  lea     rcx, [rbp + 0x48]
023d6  call    qword ptr [rip + 0x25dcc] ; import ('Qt6Core.dll', '?open@QFile@@UEAA_NV?$QFlags@W4OpenModeFlag@QIODeviceBase@@@@@Z')
023dc  test    al, al
023de  jne     0x14000240a
023e0  xor     r9d, r9d
023e3  xor     r8d, r8d
023e6  xor     edx, edx
023e8  lea     rcx, [rbp + 0x1b0]
023ef  call    qword ptr [rip + 0x25f33] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
023f5  lea     rdx, [rip + 0x268ec] ; "Open original file failed"
023fc  mov     rcx, rax
023ff  call    qword ptr [rip + 0x25ed3] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
02405  jmp     0x1400037f0
0240a  lea     rcx, [rbp + 0x98]
02411  call    qword ptr [rip + 0x25e71] ; import ('Qt6Core.dll', '??0QString@@QEAA@XZ')
02417  nop     
02418  lea     rcx, [rbp + 0x80]
0241f  call    qword ptr [rip + 0x25e33] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02425  test    rax, rax
02428  je      0x140002533
0242e  lea     rdx, [rbp + 0x48]
02432  lea     rcx, [rbp + 0x10]
02436  call    qword ptr [rip + 0x25d54] ; import ('Qt6Core.dll', '??0QFileInfo@@QEAA@AEBVQFileDevice@@@Z')
0243c  nop     
0243d  lea     rdx, [rbp + 0x30]
02441  lea     rcx, [rbp + 0x10]
02445  call    qword ptr [rip + 0x25d35] ; import ('Qt6Core.dll', '?absolutePath@QFileInfo@@QEBA?AVQString@@XZ')
0244b  nop     
0244c  lea     rdx, [rip + 0x268b1] ; 0x28d04
02453  mov     rcx, rax
02456  call    qword ptr [rip + 0x25dac] ; import ('Qt6Core.dll', '??YQString@@QEAAAEAV0@PEBD@Z')
0245c  mov     rdx, rax
0245f  lea     rcx, [rbp + 0x58]
02463  call    qword ptr [rip + 0x25dff] ; import ('Qt6Core.dll', '??0QString@@QEAA@$$QEAV0@@Z')
02469  nop     
0246a  lea     rdx, [rbp + 0x80]
02471  lea     rcx, [rbp + 0x58]
02475  call    qword ptr [rip + 0x25db5] ; import ('Qt6Core.dll', '?append@QString@@QEAAAEAV1@AEBV1@@Z')
0247b  mov     rdx, rax
0247e  lea     rcx, [rbp - 0x20]
02482  call    qword ptr [rip + 0x25de0] ; import ('Qt6Core.dll', '??0QString@@QEAA@$$QEAV0@@Z')
02488  mov     r12d, 0x18
0248e  lea     rcx, [rbp + 0x58]
02492  call    qword ptr [rip + 0x25de0] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02498  nop     
02499  lea     rcx, [rbp + 0x30]
0249d  call    qword ptr [rip + 0x25dd5] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
024a3  lea     rdx, [rbp - 0x20]
024a7  lea     rcx, [rsp + 0x50]
024ac  call    0x140001b60
024b1  mov     rdx, rax
024b4  lea     rcx, [rbp + 0x98]
024bb  call    qword ptr [rip + 0x25d9f] ; import ('Qt6Core.dll', '??4QString@@QEAAAEAV0@$$QEAV0@@Z')
024c1  lea     rcx, [rsp + 0x50]
024c6  call    qword ptr [rip + 0x25dac] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
024cc  lea     rcx, [rbp + 0x98]
024d3  call    qword ptr [rip + 0x25d7f] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
024d9  test    rax, rax
024dc  jne     0x14000251e
024de  xor     r9d, r9d
024e1  xor     r8d, r8d
024e4  xor     edx, edx
024e6  lea     rcx, [rbp + 0x1b0]
024ed  call    qword ptr [rip + 0x25e35] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
024f3  lea     rdx, [rip + 0x2680e] ; "Open integrity file failed"
024fa  mov     rcx, rax
024fd  call    qword ptr [rip + 0x25dd5] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
02503  nop     
02504  lea     rcx, [rbp - 0x20]
02508  call    qword ptr [rip + 0x25d6a] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0250e  nop     
0250f  lea     rcx, [rbp + 0x10]
02513  call    qword ptr [rip + 0x25c6f] ; import ('Qt6Core.dll', '??1QFileInfo@@QEAA@XZ')
02519  jmp     0x1400037e2
0251e  lea     rcx, [rbp - 0x20]
02522  call    qword ptr [rip + 0x25d50] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02528  nop     
02529  lea     rcx, [rbp + 0x10]
0252d  call    qword ptr [rip + 0x25c55] ; import ('Qt6Core.dll', '??1QFileInfo@@QEAA@XZ')
02533  lea     rdx, [rbp + 0x110]
0253a  lea     rcx, [rbp + 0x48]
0253e  call    qword ptr [rip + 0x25c94] ; import ('Qt6Core.dll', '?readAll@QIODevice@@QEAA?AVQByteArray@@XZ')
02544  nop     
02545  lea     rcx, [rbp + 0x48]
02549  call    qword ptr [rip + 0x25c79] ; import ('Qt6Core.dll', '?close@QFileDevice@@UEAAXXZ')
0254f  lea     rdx, [rip + 0x267d2] ; "cepMetaDoc"
02556  lea     rcx, [rbp - 0x20]
0255a  call    qword ptr [rip + 0x25cb8] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02560  nop     
02561  lea     rdx, [rbp - 0x20]
02565  lea     rcx, [rbp - 0x80]
02569  call    qword ptr [rip + 0x25e19] ; import ('Qt6Xml.dll', '??0QDomDocument@@QEAA@AEBVQString@@@Z')
0256f  nop     
02570  lea     rcx, [rbp - 0x20]
02574  call    qword ptr [rip + 0x25cfe] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0257a  xor     r9d, r9d
0257d  lea     r8, [rbp + 0x110]
02584  lea     rdx, [rbp + 0x1b0]
0258b  lea     rcx, [rbp - 0x80]
0258f  call    qword ptr [rip + 0x25e33] ; import ('Qt6Xml.dll', '?setContentImpl@QDomDocument@@AEAA?AUParseResult@1@AEBVQByteArray@@V?$QFlags@W4ParseOption@QDomDocument@@@@@Z')
02595  or      r12d, 4
02599  lea     rcx, [rbp + 0x1b0]
025a0  call    qword ptr [rip + 0x25caa] ; import ('Qt6Core.dll', '?isEmpty@QString@@QEBA_NXZ')
025a6  movzx   ebx, al
025a9  lea     rcx, [rbp + 0x1b0]
025b0  call    qword ptr [rip + 0x25cc2] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
025b6  test    bl, bl
025b8  jne     0x1400025e4
025ba  xor     r9d, r9d
025bd  xor     r8d, r8d
025c0  xor     edx, edx
025c2  lea     rcx, [rbp + 0x1b0]
025c9  call    qword ptr [rip + 0x25d59] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
025cf  lea     rdx, [rip + 0x26762] ; "Invalid meta file"
025d6  mov     rcx, rax
025d9  call    qword ptr [rip + 0x25cf9] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
025df  jmp     0x1400037c9
025e4  lea     rdx, [rsp + 0x30]
025e9  lea     rcx, [rbp - 0x80]
025ed  call    qword ptr [rip + 0x25dad] ; import ('Qt6Xml.dll', '?lastChild@QDomNode@@QEBA?AV1@XZ')
025f3  nop     
025f4  lea     rcx, [rbp + 0x80]
025fb  call    qword ptr [rip + 0x25c57] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02601  test    rax, rax
02604  je      0x140002770
0260a  lea     rdx, [rip + 0x2673f] ; "INTEGRITY_FILE"
02611  lea     rcx, [rbp - 0x20]
02615  call    qword ptr [rip + 0x25bfd] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
0261b  nop     
0261c  lea     r8, [rbp - 0x20]
02620  lea     rdx, [rbp]
02624  lea     rcx, [rbp - 0x80]
02628  call    qword ptr [rip + 0x25d4a] ; import ('Qt6Xml.dll', '?createElement@QDomDocument@@QEAA?AVQDomElement@@AEBVQString@@@Z')
0262e  nop     
0262f  mov     r8, rax
02632  lea     rdx, [rsp + 0x70]
02637  lea     rcx, [rsp + 0x30]
0263c  call    qword ptr [rip + 0x25d6e] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
02642  lea     rcx, [rsp + 0x70]
02647  call    qword ptr [rip + 0x25d6b] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
0264d  nop     
0264e  lea     rcx, [rbp]
02652  call    qword ptr [rip + 0x25d78] ; import ('Qt6Xml.dll', '??1QDomElement@@QEAA@XZ')
02658  nop     
02659  lea     rcx, [rbp - 0x20]
0265d  call    qword ptr [rip + 0x25c15] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02663  lea     rdx, [rbp - 0x28]
02667  lea     rcx, [rsp + 0x30]
0266c  call    qword ptr [rip + 0x25d2e] ; import ('Qt6Xml.dll', '?lastChild@QDomNode@@QEBA?AV1@XZ')
02672  mov     rbx, rax
02675  lea     r8, [rbp + 0x80]
0267c  lea     rdx, [rbp]
02680  lea     rcx, [rbp - 0x80]
02684  call    qword ptr [rip + 0x25d36] ; import ('Qt6Xml.dll', '?createTextNode@QDomDocument@@QEAA?AVQDomText@@AEBVQString@@@Z')
0268a  nop     
0268b  mov     r8, rax
0268e  lea     rdx, [rsp + 0x70]
02693  mov     rcx, rbx
02696  call    qword ptr [rip + 0x25d14] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
0269c  lea     rcx, [rsp + 0x70]
026a1  call    qword ptr [rip + 0x25d11] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
026a7  nop     
026a8  lea     rcx, [rbp]
026ac  call    qword ptr [rip + 0x25d26] ; import ('Qt6Xml.dll', '??1QDomText@@QEAA@XZ')
026b2  nop     
026b3  lea     rcx, [rbp - 0x28]
026b7  call    qword ptr [rip + 0x25cfb] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
026bd  lea     rdx, [rip + 0x2669c] ; "INTEGRITY_FILE_HASH"
026c4  lea     rcx, [rbp - 0x20]
026c8  call    qword ptr [rip + 0x25b4a] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
026ce  nop     
026cf  lea     r8, [rbp - 0x20]
026d3  lea     rdx, [rbp]
026d7  lea     rcx, [rbp - 0x80]
026db  call    qword ptr [rip + 0x25c97] ; import ('Qt6Xml.dll', '?createElement@QDomDocument@@QEAA?AVQDomElement@@AEBVQString@@@Z')
026e1  nop     
026e2  mov     r8, rax
026e5  lea     rdx, [rsp + 0x70]
026ea  lea     rcx, [rsp + 0x30]
026ef  call    qword ptr [rip + 0x25cbb] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
026f5  lea     rcx, [rsp + 0x70]
026fa  call    qword ptr [rip + 0x25cb8] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02700  nop     
02701  lea     rcx, [rbp]
02705  call    qword ptr [rip + 0x25cc5] ; import ('Qt6Xml.dll', '??1QDomElement@@QEAA@XZ')
0270b  nop     
0270c  lea     rcx, [rbp - 0x20]
02710  call    qword ptr [rip + 0x25b62] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02716  lea     rdx, [rbp - 0x28]
0271a  lea     rcx, [rsp + 0x30]
0271f  call    qword ptr [rip + 0x25c7b] ; import ('Qt6Xml.dll', '?lastChild@QDomNode@@QEBA?AV1@XZ')
02725  mov     rbx, rax
02728  lea     r8, [rbp + 0x98]
0272f  lea     rdx, [rbp]
02733  lea     rcx, [rbp - 0x80]
02737  call    qword ptr [rip + 0x25c83] ; import ('Qt6Xml.dll', '?createTextNode@QDomDocument@@QEAA?AVQDomText@@AEBVQString@@@Z')
0273d  nop     
0273e  mov     r8, rax
02741  lea     rdx, [rsp + 0x70]
02746  mov     rcx, rbx
02749  call    qword ptr [rip + 0x25c61] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
0274f  lea     rcx, [rsp + 0x70]
02754  call    qword ptr [rip + 0x25c5e] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
0275a  nop     
0275b  lea     rcx, [rbp]
0275f  call    qword ptr [rip + 0x25c73] ; import ('Qt6Xml.dll', '??1QDomText@@QEAA@XZ')
02765  nop     
02766  lea     rcx, [rbp - 0x28]
0276a  call    qword ptr [rip + 0x25c48] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02770  lea     rcx, [rbp + 0x128]
02777  call    qword ptr [rip + 0x25adb] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
0277d  test    rax, rax
02780  je      0x140003590
02786  lea     rcx, [rip + 0x265eb] ; "Enter .p12 file pass phrase: "
0278d  call    0x140003860
02792  xorps   xmm0, xmm0
02795  movups  xmmword ptr [rbp + 0x1b0], xmm0
0279c  mov     qword ptr [rbp + 0x1c0], 0
027a7  mov     qword ptr [rbp + 0x1c8], 0xf
027b2  mov     byte ptr [rbp + 0x1b0], 0
027b9  mov     ecx, 0xfffffff6
027be  call    qword ptr [rip + 0x25924] ; import ('KERNEL32.dll', 'GetStdHandle')
027c4  mov     rdi, rax
027c7  mov     dword ptr [rbp - 0x30], 0
027ce  lea     rdx, [rbp - 0x30]
027d2  mov     rcx, rax
027d5  call    qword ptr [rip + 0x25905] ; import ('KERNEL32.dll', 'GetConsoleMode')
027db  mov     edx, dword ptr [rbp - 0x30]
027de  and     edx, 0xfffffffb
027e1  mov     rcx, rdi
027e4  call    qword ptr [rip + 0x258ee] ; import ('KERNEL32.dll', 'SetConsoleMode')
027ea  mov     rbx, qword ptr [rip + 0x2596f] ; import ('MSVCP140.dll', '?cin@std@@3V?$basic_istream@DU?$char_traits@D@std@@@1@A')
027f1  mov     rdx, qword ptr [rbx]
027f4  movsxd  rcx, dword ptr [rdx + 4]
027f8  add     rcx, rbx
027fb  mov     dl, 0xa
027fd  call    qword ptr [rip + 0x2594d] ; import ('MSVCP140.dll', '?widen@?$basic_ios@DU?$char_traits@D@std@@@std@@QEBADD@Z')
02803  movzx   r8d, al
02807  lea     rdx, [rbp + 0x1b0]
0280e  mov     rcx, rbx
02811  call    0x1400015d0
02816  mov     edx, dword ptr [rbp - 0x30]
02819  mov     rcx, rdi
0281c  call    qword ptr [rip + 0x258b6] ; import ('KERNEL32.dll', 'SetConsoleMode')
02822  xor     edx, edx
02824  mov     ecx, 0xc
02829  call    0x140023d89
0282e  xor     edx, edx
02830  mov     ecx, 2
02835  call    0x140023d89
0283a  mov     qword ptr [rbp - 0x28], 0
02842  lea     rdx, [rsp + 0x50]
02847  lea     rcx, [rbp + 0x128]
0284e  call    qword ptr [rip + 0x259d4] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
02854  nop     
02855  mov     rcx, rax
02858  call    qword ptr [rip + 0x25a6a] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBDXZ')
0285e  mov     rcx, rax
02861  lea     rdx, [rip + 0x26530] ; "rb"
02868  call    qword ptr [rip + 0x25da2] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fopen')
0286e  mov     rdi, rax
02871  lea     rcx, [rsp + 0x50]
02876  call    qword ptr [rip + 0x25a64] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
0287c  xor     edx, edx
0287e  test    rdi, rdi
02881  jne     0x1400028a9
02883  xor     r9d, r9d
02886  xor     r8d, r8d
02889  lea     rcx, [rsp + 0x50]
0288e  call    qword ptr [rip + 0x25a94] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
02894  lea     rdx, [rip + 0x26505] ; "Error opening .p12 file."
0289b  mov     rcx, rax
0289e  call    qword ptr [rip + 0x25a34] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
028a4  jmp     0x14000324f
028a9  mov     rcx, rdi
028ac  call    0x140023de9
028b1  mov     rbx, rax
028b4  mov     rcx, rdi
028b7  call    qword ptr [rip + 0x25cdb] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', 'fclose')
028bd  test    rbx, rbx
028c0  jne     0x1400028ea
028c2  xor     r9d, r9d
028c5  xor     r8d, r8d
028c8  xor     edx, edx
028ca  lea     rcx, [rsp + 0x50]
028cf  call    qword ptr [rip + 0x25a53] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
028d5  lea     rdx, [rip + 0x264e4] ; "The .p12 file is invalid."
028dc  mov     rcx, rax
028df  call    qword ptr [rip + 0x259f3] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
028e5  jmp     0x14000324f
028ea  lea     rdx, [rbp + 0x1b0]
028f1  cmp     qword ptr [rbp + 0x1c8], 0xf
028f9  cmova   rdx, qword ptr [rbp + 0x1b0]
02901  lea     rax, [rbp - 0x28]
02905  mov     qword ptr [rsp + 0x20], rax
0290a  lea     r9, [rbp]
0290e  lea     r8, [rsp + 0x70]
02913  mov     rcx, rbx
02916  call    0x140023de3
0291b  test    eax, eax
0291d  jne     0x140002947
0291f  xor     r9d, r9d
02922  xor     r8d, r8d
02925  xor     edx, edx
02927  lea     rcx, [rsp + 0x50]
0292c  call    qword ptr [rip + 0x259f6] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
02932  lea     rdx, [rip + 0x264a7] ; "The .p12 file or pass phrase is invalid."
02939  mov     rcx, rax
0293c  call    qword ptr [rip + 0x25996] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
02942  jmp     0x14000324f
02947  mov     rcx, rbx
0294a  call    0x140023ddd
0294f  mov     rcx, qword ptr [rbp - 0x28]
02953  test    rcx, rcx
02956  je      0x14000296a
02958  call    0x140023d7d
0295d  test    eax, eax
0295f  je      0x14000296a
02961  mov     rcx, qword ptr [rbp - 0x28]
02965  call    0x140023d83
0296a  cmp     qword ptr [rsp + 0x70], 0
02970  jne     0x14000299a
02972  xor     r9d, r9d
02975  xor     r8d, r8d
02978  xor     edx, edx
0297a  lea     rcx, [rsp + 0x50]
0297f  call    qword ptr [rip + 0x259a3] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
02985  lea     rdx, [rip + 0x26484] ; "The .p12 file does not contain private key."
0298c  mov     rcx, rax
0298f  call    qword ptr [rip + 0x25943] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
02995  jmp     0x14000324f
0299a  cmp     qword ptr [rbp], 0
0299f  jne     0x1400029c9
029a1  xor     r9d, r9d
029a4  xor     r8d, r8d
029a7  xor     edx, edx
029a9  lea     rcx, [rsp + 0x50]
029ae  call    qword ptr [rip + 0x25974] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
029b4  lea     rdx, [rip + 0x26485] ; "The .p12 file does not contain certificate."
029bb  mov     rcx, rax
029be  call    qword ptr [rip + 0x25914] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
029c4  jmp     0x14000324f
029c9  call    0x140023da1
029ce  mov     rcx, rax
029d1  call    0x140023d8f
029d6  mov     rdi, rax
029d9  mov     rdx, qword ptr [rbp]
029dd  mov     rcx, rax
029e0  call    0x140023dd7
029e5  mov     r8d, 0x1000
029eb  lea     rdx, [rbp + 0x1e0]
029f2  mov     rcx, rdi
029f5  call    0x140023d9b
029fa  movsxd  rbx, eax
029fd  mov     rcx, rdi
02a00  call    0x140023d95
02a05  mov     rcx, qword ptr [rbp]
02a09  call    0x140023dd1
02a0e  mov     r8, rbx
02a11  lea     rdx, [rbp + 0x1e0]
02a18  lea     rcx, [rsp + 0x38]
02a1d  call    qword ptr [rip + 0x258cd] ; import ('Qt6Core.dll', '??0QByteArray@@QEAA@PEBD_J@Z')
02a23  nop     
02a24  mov     ecx, 8
02a29  call    0x140024538
02a2e  mov     qword ptr [rbp - 0x60], rax
02a32  xor     r8d, r8d
02a35  lea     rdx, [rsp + 0x38]
02a3a  mov     rcx, rax
02a3d  call    qword ptr [rip + 0x25925] ; import ('Qt6Network.dll', '??0QSslCertificate@@QEAA@AEBVQByteArray@@W4EncodingFormat@QSsl@@@Z')
02a43  mov     rsi, rax
02a46  lea     rdx, [rbp - 0x70]
02a4a  mov     rcx, rax
02a4d  call    qword ptr [rip + 0x258fd] ; import ('Qt6Network.dll', '?expiryDate@QSslCertificate@@QEBA?AVQDateTime@@XZ')
02a53  mov     rbx, rax
02a56  or      r12d, 1
02a5a  mov     dword ptr [rsp + 0x78], r12d
02a5f  lea     rdx, [rbp - 0x40]
02a63  mov     rcx, rsi
02a66  call    qword ptr [rip + 0x258dc] ; import ('Qt6Network.dll', '?effectiveDate@QSslCertificate@@QEBA?AVQDateTime@@XZ')
02a6c  nop     
02a6d  or      r12d, 2
02a71  mov     dword ptr [rsp + 0x78], r12d
02a76  mov     rdx, rbx
02a79  mov     rcx, rax
02a7c  call    0x140004e50
02a81  test    al, al
02a83  je      0x140002a96
02a85  mov     rcx, rsi
02a88  call    qword ptr [rip + 0x258aa] ; import ('Qt6Network.dll', '?isBlacklisted@QSslCertificate@@QEBA_NXZ')
02a8e  test    al, al
02a90  jne     0x140002a96
02a92  xor     bl, bl
02a94  jmp     0x140002a98
02a96  mov     bl, 1
02a98  test    r12b, 2
02a9c  je      0x140002aad
02a9e  and     r12d, 0xfffffffd
02aa2  lea     rcx, [rbp - 0x40]
02aa6  call    qword ptr [rip + 0x256ec] ; import ('Qt6Core.dll', '??1QDateTime@@QEAA@XZ')
02aac  nop     
02aad  test    r12b, 1
02ab1  je      0x140002ac1
02ab3  and     r12d, 0xfffffffe
02ab7  lea     rcx, [rbp - 0x70]
02abb  call    qword ptr [rip + 0x256d7] ; import ('Qt6Core.dll', '??1QDateTime@@QEAA@XZ')
02ac1  test    bl, bl
02ac3  je      0x140002aed
02ac5  xor     r9d, r9d
02ac8  xor     r8d, r8d
02acb  xor     edx, edx
02acd  lea     rcx, [rsp + 0x50]
02ad2  call    qword ptr [rip + 0x25850] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
02ad8  lea     rdx, [rip + 0x26391] ; "The effective dates of certificate are invalid or the certificate is blacklisted."
02adf  mov     rcx, rax
02ae2  call    qword ptr [rip + 0x257f0] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
02ae8  jmp     0x140003243
02aed  lea     rdx, [rip + 0x263d0] ; "NAME"
02af4  lea     rcx, [rbp + 0x18]
02af8  call    qword ptr [rip + 0x2571a] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02afe  nop     
02aff  lea     r8, [rbp + 0x18]
02b03  lea     rdx, [rbp - 0x40]
02b07  lea     rcx, [rsp + 0x30]
02b0c  call    qword ptr [rip + 0x2587e] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02b12  nop     
02b13  lea     rdx, [rbp - 0x70]
02b17  mov     rcx, rax
02b1a  call    qword ptr [rip + 0x25888] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02b20  nop     
02b21  lea     rdx, [rbp - 0x20]
02b25  mov     rcx, rax
02b28  call    qword ptr [rip + 0x258b2] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02b2e  nop     
02b2f  lea     rcx, [rbp - 0x70]
02b33  call    qword ptr [rip + 0x2587f] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02b39  nop     
02b3a  lea     rcx, [rbp - 0x40]
02b3e  call    qword ptr [rip + 0x25874] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02b44  nop     
02b45  lea     rcx, [rbp + 0x18]
02b49  call    qword ptr [rip + 0x25729] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02b4f  lea     rdx, [rip + 0x2637a] ; "VERSION"
02b56  lea     rcx, [rsp + 0x50]
02b5b  call    qword ptr [rip + 0x256b7] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02b61  nop     
02b62  lea     r8, [rsp + 0x50]
02b67  lea     rdx, [rbp - 0x60]
02b6b  lea     rcx, [rsp + 0x30]
02b70  call    qword ptr [rip + 0x2581a] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02b76  nop     
02b77  lea     rdx, [rsp + 0x78]
02b7c  mov     rcx, rax
02b7f  call    qword ptr [rip + 0x25823] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02b85  nop     
02b86  lea     rdx, [rbp + 0x58]
02b8a  mov     rcx, rax
02b8d  call    qword ptr [rip + 0x2584d] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02b93  nop     
02b94  lea     rcx, [rsp + 0x78]
02b99  call    qword ptr [rip + 0x25819] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02b9f  nop     
02ba0  lea     rcx, [rbp - 0x60]
02ba4  call    qword ptr [rip + 0x2580e] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02baa  nop     
02bab  lea     rcx, [rsp + 0x50]
02bb0  call    qword ptr [rip + 0x256c2] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02bb6  lea     rdx, [rip + 0x2631b] ; "PT_VERSION"
02bbd  lea     rcx, [rbp + 0x18]
02bc1  call    qword ptr [rip + 0x25651] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02bc7  nop     
02bc8  lea     r8, [rbp + 0x18]
02bcc  lea     rdx, [rbp - 0x40]
02bd0  lea     rcx, [rsp + 0x30]
02bd5  call    qword ptr [rip + 0x257b5] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02bdb  nop     
02bdc  lea     rdx, [rbp - 0x70]
02be0  mov     rcx, rax
02be3  call    qword ptr [rip + 0x257bf] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02be9  nop     
02bea  lea     rdx, [rbp + 0xe0]
02bf1  mov     rcx, rax
02bf4  call    qword ptr [rip + 0x257e6] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02bfa  nop     
02bfb  lea     rcx, [rbp - 0x70]
02bff  call    qword ptr [rip + 0x257b3] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02c05  nop     
02c06  lea     rcx, [rbp - 0x40]
02c0a  call    qword ptr [rip + 0x257a8] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02c10  nop     
02c11  lea     rcx, [rbp + 0x18]
02c15  call    qword ptr [rip + 0x2565d] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02c1b  lea     rdx, [rip + 0x262c2] ; "ID"
02c22  lea     rcx, [rsp + 0x50]
02c27  call    qword ptr [rip + 0x255eb] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02c2d  nop     
02c2e  lea     r8, [rsp + 0x50]
02c33  lea     rdx, [rsp + 0x78]
02c38  lea     rcx, [rsp + 0x30]
02c3d  call    qword ptr [rip + 0x2574d] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02c43  nop     
02c44  lea     rdx, [rbp - 0x60]
02c48  mov     rcx, rax
02c4b  call    qword ptr [rip + 0x25757] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02c51  nop     
02c52  lea     rdx, [rbp + 0xc8]
02c59  mov     rcx, rax
02c5c  call    qword ptr [rip + 0x2577e] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02c62  nop     
02c63  lea     rcx, [rbp - 0x60]
02c67  call    qword ptr [rip + 0x2574b] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02c6d  nop     
02c6e  lea     rcx, [rsp + 0x78]
02c73  call    qword ptr [rip + 0x2573f] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02c79  nop     
02c7a  lea     rcx, [rsp + 0x50]
02c7f  call    qword ptr [rip + 0x255f3] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02c85  lea     rdx, [rip + 0x2625c] ; "DESCRIPTION"
02c8c  lea     rcx, [rbp + 0x18]
02c90  call    qword ptr [rip + 0x25582] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02c96  nop     
02c97  lea     r8, [rbp + 0x18]
02c9b  lea     rdx, [rbp - 0x40]
02c9f  lea     rcx, [rsp + 0x30]
02ca4  call    qword ptr [rip + 0x256e6] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02caa  nop     
02cab  lea     rdx, [rbp - 0x70]
02caf  mov     rcx, rax
02cb2  call    qword ptr [rip + 0x256f0] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02cb8  nop     
02cb9  lea     rdx, [rbp + 0xb0]
02cc0  mov     rcx, rax
02cc3  call    qword ptr [rip + 0x25717] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02cc9  nop     
02cca  lea     rcx, [rbp - 0x70]
02cce  call    qword ptr [rip + 0x256e4] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02cd4  nop     
02cd5  lea     rcx, [rbp - 0x40]
02cd9  call    qword ptr [rip + 0x256d9] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02cdf  nop     
02ce0  lea     rcx, [rbp + 0x18]
02ce4  call    qword ptr [rip + 0x2558e] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02cea  lea     rdx, [rip + 0x26203] ; "AUTHOR"
02cf1  lea     rcx, [rsp + 0x50]
02cf6  call    qword ptr [rip + 0x2551c] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02cfc  nop     
02cfd  lea     r8, [rsp + 0x50]
02d02  lea     rdx, [rsp + 0x78]
02d07  lea     rcx, [rsp + 0x30]
02d0c  call    qword ptr [rip + 0x2567e] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02d12  nop     
02d13  lea     rdx, [rbp - 0x60]
02d17  mov     rcx, rax
02d1a  call    qword ptr [rip + 0x25688] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02d20  nop     
02d21  lea     rdx, [rbp + 0x170]
02d28  mov     rcx, rax
02d2b  call    qword ptr [rip + 0x256af] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02d31  nop     
02d32  lea     rcx, [rbp - 0x60]
02d36  call    qword ptr [rip + 0x2567c] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02d3c  nop     
02d3d  lea     rcx, [rsp + 0x78]
02d42  call    qword ptr [rip + 0x25670] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02d48  nop     
02d49  lea     rcx, [rsp + 0x50]
02d4e  call    qword ptr [rip + 0x25524] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02d54  lea     rdx, [rip + 0x261a5] ; "CONTACT"
02d5b  lea     rcx, [rbp + 0x18]
02d5f  call    qword ptr [rip + 0x254b3] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02d65  nop     
02d66  lea     r8, [rbp + 0x18]
02d6a  lea     rdx, [rbp - 0x40]
02d6e  lea     rcx, [rsp + 0x30]
02d73  call    qword ptr [rip + 0x25617] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02d79  nop     
02d7a  lea     rdx, [rbp - 0x70]
02d7e  mov     rcx, rax
02d81  call    qword ptr [rip + 0x25621] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02d87  nop     
02d88  lea     rdx, [rbp + 0x158]
02d8f  mov     rcx, rax
02d92  call    qword ptr [rip + 0x25648] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02d98  nop     
02d99  lea     rcx, [rbp - 0x70]
02d9d  call    qword ptr [rip + 0x25615] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02da3  nop     
02da4  lea     rcx, [rbp - 0x40]
02da8  call    qword ptr [rip + 0x2560a] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02dae  nop     
02daf  lea     rcx, [rbp + 0x18]
02db3  call    qword ptr [rip + 0x254bf] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02db9  lea     rdx, [rip + 0x26148] ; "KEY"
02dc0  lea     rcx, [rsp + 0x50]
02dc5  call    qword ptr [rip + 0x2544d] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02dcb  nop     
02dcc  lea     r8, [rsp + 0x50]
02dd1  lea     rdx, [rsp + 0x78]
02dd6  lea     rcx, [rsp + 0x30]
02ddb  call    qword ptr [rip + 0x255af] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02de1  nop     
02de2  lea     rdx, [rbp - 0x60]
02de6  mov     rcx, rax
02de9  call    qword ptr [rip + 0x255b9] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02def  nop     
02df0  lea     rdx, [rbp + 0x140]
02df7  mov     rcx, rax
02dfa  call    qword ptr [rip + 0x255e0] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02e00  nop     
02e01  lea     rcx, [rbp - 0x60]
02e05  call    qword ptr [rip + 0x255ad] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02e0b  nop     
02e0c  lea     rcx, [rsp + 0x78]
02e11  call    qword ptr [rip + 0x255a1] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02e17  nop     
02e18  lea     rcx, [rsp + 0x50]
02e1d  call    qword ptr [rip + 0x25455] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02e23  lea     rdx, [rip + 0x260e6] ; "Mandatory"
02e2a  lea     rcx, [rbp + 0x18]
02e2e  call    qword ptr [rip + 0x253e4] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
02e34  nop     
02e35  lea     r8, [rbp + 0x18]
02e39  lea     rdx, [rbp - 0x40]
02e3d  lea     rcx, [rsp + 0x30]
02e42  call    qword ptr [rip + 0x25548] ; import ('Qt6Xml.dll', '?namedItem@QDomNode@@QEBA?AV1@AEBVQString@@@Z')
02e48  nop     
02e49  lea     rdx, [rbp - 0x70]
02e4d  mov     rcx, rax
02e50  call    qword ptr [rip + 0x25552] ; import ('Qt6Xml.dll', '?firstChild@QDomNode@@QEBA?AV1@XZ')
02e56  nop     
02e57  lea     rdx, [rbp + 0x30]
02e5b  mov     rcx, rax
02e5e  call    qword ptr [rip + 0x2557c] ; import ('Qt6Xml.dll', '?nodeValue@QDomNode@@QEBA?AVQString@@XZ')
02e64  nop     
02e65  lea     rcx, [rbp - 0x70]
02e69  call    qword ptr [rip + 0x25549] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02e6f  nop     
02e70  lea     rcx, [rbp - 0x40]
02e74  call    qword ptr [rip + 0x2553e] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
02e7a  nop     
02e7b  lea     rcx, [rbp + 0x18]
02e7f  call    qword ptr [rip + 0x253f3] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
02e85  lea     rdx, [rbp + 0x98]
02e8c  lea     rcx, [rbp + 0xf8]
02e93  call    qword ptr [rip + 0x253e7] ; import ('Qt6Core.dll', '??0QString@@QEAA@AEBV0@@Z')
02e99  nop     
02e9a  call    0x140023da7
02e9f  mov     rdi, rax
02ea2  call    0x140023dc5
02ea7  mov     rdx, rax
02eaa  mov     rcx, rdi
02ead  call    0x140023db9
02eb2  lea     rcx, [rbp - 0x20]
02eb6  call    qword ptr [rip + 0x2539c] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02ebc  mov     rbx, rax
02ebf  lea     rdx, [rsp + 0x50]
02ec4  lea     rcx, [rbp - 0x20]
02ec8  call    qword ptr [rip + 0x2535a] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
02ece  nop     
02ecf  mov     rcx, rax
02ed2  call    qword ptr [rip + 0x253e8] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
02ed8  mov     r8, rbx
02edb  mov     rdx, rax
02ede  mov     rcx, rdi
02ee1  call    0x140023db3
02ee6  nop     
02ee7  lea     rcx, [rsp + 0x50]
02eec  call    qword ptr [rip + 0x253ee] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
02ef2  lea     rcx, [rbp + 0x58]
02ef6  call    qword ptr [rip + 0x2535c] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02efc  mov     rbx, rax
02eff  lea     rdx, [rsp + 0x50]
02f04  lea     rcx, [rbp + 0x58]
02f08  call    qword ptr [rip + 0x2531a] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
02f0e  nop     
02f0f  mov     rcx, rax
02f12  call    qword ptr [rip + 0x253a8] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
02f18  mov     r8, rbx
02f1b  mov     rdx, rax
02f1e  mov     rcx, rdi
02f21  call    0x140023db3
02f26  nop     
02f27  lea     rcx, [rsp + 0x50]
02f2c  call    qword ptr [rip + 0x253ae] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
02f32  lea     rcx, [rbp + 0xe0]
02f39  call    qword ptr [rip + 0x25319] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02f3f  mov     rbx, rax
02f42  lea     rdx, [rsp + 0x50]
02f47  lea     rcx, [rbp + 0xe0]
02f4e  call    qword ptr [rip + 0x252d4] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
02f54  nop     
02f55  mov     rcx, rax
02f58  call    qword ptr [rip + 0x25362] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
02f5e  mov     r8, rbx
02f61  mov     rdx, rax
02f64  mov     rcx, rdi
02f67  call    0x140023db3
02f6c  nop     
02f6d  lea     rcx, [rsp + 0x50]
02f72  call    qword ptr [rip + 0x25368] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
02f78  lea     rcx, [rbp + 0xc8]
02f7f  call    qword ptr [rip + 0x252d3] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02f85  mov     rbx, rax
02f88  lea     rdx, [rsp + 0x50]
02f8d  lea     rcx, [rbp + 0xc8]
02f94  call    qword ptr [rip + 0x2528e] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
02f9a  nop     
02f9b  mov     rcx, rax
02f9e  call    qword ptr [rip + 0x2531c] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
02fa4  mov     r8, rbx
02fa7  mov     rdx, rax
02faa  mov     rcx, rdi
02fad  call    0x140023db3
02fb2  nop     
02fb3  lea     rcx, [rsp + 0x50]
02fb8  call    qword ptr [rip + 0x25322] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
02fbe  lea     rcx, [rbp + 0xb0]
02fc5  call    qword ptr [rip + 0x2528d] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
02fcb  mov     rbx, rax
02fce  lea     rdx, [rsp + 0x50]
02fd3  lea     rcx, [rbp + 0xb0]
02fda  call    qword ptr [rip + 0x25248] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
02fe0  nop     
02fe1  mov     rcx, rax
02fe4  call    qword ptr [rip + 0x252d6] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
02fea  mov     r8, rbx
02fed  mov     rdx, rax
02ff0  mov     rcx, rdi
02ff3  call    0x140023db3
02ff8  nop     
02ff9  lea     rcx, [rsp + 0x50]
02ffe  call    qword ptr [rip + 0x252dc] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
03004  lea     rcx, [rbp + 0x170]
0300b  call    qword ptr [rip + 0x25247] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
03011  mov     rbx, rax
03014  lea     rdx, [rsp + 0x50]
03019  lea     rcx, [rbp + 0x170]
03020  call    qword ptr [rip + 0x25202] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
03026  nop     
03027  mov     rcx, rax
0302a  call    qword ptr [rip + 0x25290] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
03030  mov     r8, rbx
03033  mov     rdx, rax
03036  mov     rcx, rdi
03039  call    0x140023db3
0303e  nop     
0303f  lea     rcx, [rsp + 0x50]
03044  call    qword ptr [rip + 0x25296] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
0304a  lea     rcx, [rbp + 0x158]
03051  call    qword ptr [rip + 0x25201] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
03057  mov     rbx, rax
0305a  lea     rdx, [rsp + 0x50]
0305f  lea     rcx, [rbp + 0x158]
03066  call    qword ptr [rip + 0x251bc] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
0306c  nop     
0306d  mov     rcx, rax
03070  call    qword ptr [rip + 0x2524a] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
03076  mov     r8, rbx
03079  mov     rdx, rax
0307c  mov     rcx, rdi
0307f  call    0x140023db3
03084  nop     
03085  lea     rcx, [rsp + 0x50]
0308a  call    qword ptr [rip + 0x25250] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
03090  lea     rcx, [rbp + 0x140]
03097  call    qword ptr [rip + 0x251bb] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
0309d  mov     rbx, rax
030a0  lea     rdx, [rsp + 0x50]
030a5  lea     rcx, [rbp + 0x140]
030ac  call    qword ptr [rip + 0x25176] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
030b2  nop     
030b3  mov     rcx, rax
030b6  call    qword ptr [rip + 0x25204] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
030bc  mov     r8, rbx
030bf  mov     rdx, rax
030c2  mov     rcx, rdi
030c5  call    0x140023db3
030ca  nop     
030cb  lea     rcx, [rsp + 0x50]
030d0  call    qword ptr [rip + 0x2520a] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
030d6  lea     rcx, [rbp + 0xf8]
030dd  call    qword ptr [rip + 0x25175] ; import ('Qt6Core.dll', '?size@QString@@QEBA_JXZ')
030e3  mov     rbx, rax
030e6  lea     rdx, [rsp + 0x50]
030eb  lea     rcx, [rbp + 0xf8]
030f2  call    qword ptr [rip + 0x25130] ; import ('Qt6Core.dll', '?toLatin1@QString@@QEGBA?AVQByteArray@@XZ')
030f8  nop     
030f9  mov     rcx, rax
030fc  call    qword ptr [rip + 0x251be] ; import ('Qt6Core.dll', '??BQByteArray@@QEBAPEBXXZ')
03102  mov     r8, rbx
03105  mov     rdx, rax
03108  mov     rcx, rdi
0310b  call    0x140023db3
03110  nop     
03111  lea     rcx, [rsp + 0x50]
03116  call    qword ptr [rip + 0x251c4] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
0311c  lea     rdx, [rsp + 0x50]
03121  mov     rcx, rsi
03124  call    qword ptr [rip + 0x25236] ; import ('Qt6Network.dll', '?toDer@QSslCertificate@@QEBA?AVQByteArray@@XZ')
0312a  mov     rdx, rax
0312d  lea     rcx, [rsp + 0x38]
03132  call    qword ptr [rip + 0x251e8] ; import ('Qt6Core.dll', '??4QByteArray@@QEAAAEAV0@$$QEAV0@@Z')
03138  lea     rcx, [rsp + 0x50]
0313d  call    qword ptr [rip + 0x2519d] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
03143  lea     rcx, [rsp + 0x38]
03148  call    qword ptr [rip + 0x2514a] ; import ('Qt6Core.dll', '?size@QByteArray@@QEBA_JXZ')
0314e  mov     rbx, rax
03151  lea     rcx, [rsp + 0x38]
03156  call    qword ptr [rip + 0x2515c] ; import ('Qt6Core.dll', '?constData@QByteArray@@QEBAPEBDXZ')
0315c  mov     r8, rbx
0315f  mov     rdx, rax
03162  mov     rcx, rdi
03165  call    0x140023db3
0316a  mov     dword ptr [rbp + 0x10], 0x1000
03171  mov     r9, qword ptr [rsp + 0x70]
03176  lea     r8, [rbp + 0x10]
0317a  lea     rdx, [rbp + 0x11e0]
03181  mov     rcx, rdi
03184  call    0x140023dbf
03189  mov     ebx, eax
0318b  mov     rcx, rdi
0318e  call    0x140023dad
03193  cmp     ebx, 1
03196  je      0x140003299
0319c  xor     r9d, r9d
0319f  xor     r8d, r8d
031a2  xor     edx, edx
031a4  lea     rcx, [rsp + 0x50]
031a9  call    qword ptr [rip + 0x25179] ; import ('Qt6Core.dll', '??0QMessageLogger@@QEAA@PEBDH0@Z')
031af  lea     rdx, [rip + 0x25d6a] ; "Error calculating signature."
031b6  mov     rcx, rax
031b9  call    qword ptr [rip + 0x25119] ; import ('Qt6Core.dll', '?critical@QMessageLogger@@QEBAXPEBDZZ')
031bf  nop     
031c0  lea     rcx, [rbp + 0xf8]
031c7  call    qword ptr [rip + 0x250ab] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
031cd  nop     
031ce  lea     rcx, [rbp + 0x30]
031d2  call    qword ptr [rip + 0x250a0] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
031d8  nop     
031d9  lea     rcx, [rbp + 0x140]
031e0  call    qword ptr [rip + 0x25092] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
031e6  nop     
031e7  lea     rcx, [rbp + 0x158]
031ee  call    qword ptr [rip + 0x25084] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
031f4  nop     
031f5  lea     rcx, [rbp + 0x170]
031fc  call    qword ptr [rip + 0x25076] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03202  nop     
03203  lea     rcx, [rbp + 0xb0]
0320a  call    qword ptr [rip + 0x25068] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03210  nop     
03211  lea     rcx, [rbp + 0xc8]
03218  call    qword ptr [rip + 0x2505a] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0321e  nop     
0321f  lea     rcx, [rbp + 0xe0]
03226  call    qword ptr [rip + 0x2504c] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0322c  nop     
0322d  lea     rcx, [rbp + 0x58]
03231  call    qword ptr [rip + 0x25041] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03237  nop     
03238  lea     rcx, [rbp - 0x20]
0323c  call    qword ptr [rip + 0x25036] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03242  nop     
03243  lea     rcx, [rsp + 0x38]
03248  call    qword ptr [rip + 0x25092] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
0324e  nop     
0324f  mov     rdx, qword ptr [rbp + 0x1c8]
03256  cmp     rdx, 0xf
0325a  jbe     0x1400037bd
03260  inc     rdx
03263  mov     rcx, qword ptr [rbp + 0x1b0]
0326a  mov     rax, rcx
0326d  cmp     rdx, 0x1000
03274  jb      0x14000328f
03276  add     rdx, 0x27
0327a  mov     rcx, qword ptr [rcx - 8]
0327e  sub     rax, rcx
03281  add     rax, -8
03285  cmp     rax, 0x1f
03289  ja      0x140003584
0328f  call    0x140024574
03294  jmp     0x1400037bd
03299  mov     r8d, dword ptr [rbp + 0x10]
0329d  lea     rdx, [rbp + 0x11e0]
032a4  lea     rcx, [rsp + 0x50]
032a9  call    qword ptr [rip + 0x25041] ; import ('Qt6Core.dll', '??0QByteArray@@QEAA@PEBD_J@Z')
032af  mov     rdx, rax
032b2  lea     rcx, [rsp + 0x38]
032b7  call    qword ptr [rip + 0x25063] ; import ('Qt6Core.dll', '??4QByteArray@@QEAAAEAV0@$$QEAV0@@Z')
032bd  lea     rcx, [rsp + 0x50]
032c2  call    qword ptr [rip + 0x25018] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
032c8  lea     rdx, [rip + 0x25c71] ; "CERTIFICATE"
032cf  lea     rcx, [rsp + 0x50]
032d4  call    qword ptr [rip + 0x24f3e] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
032da  nop     
032db  lea     r8, [rsp + 0x50]
032e0  lea     rdx, [rbp - 0x70]
032e4  lea     rcx, [rbp - 0x80]
032e8  call    qword ptr [rip + 0x2508a] ; import ('Qt6Xml.dll', '?createElement@QDomDocument@@QEAA?AVQDomElement@@AEBVQString@@@Z')
032ee  nop     
032ef  mov     r8, rax
032f2  lea     rdx, [rbp - 0x60]
032f6  lea     rcx, [rsp + 0x30]
032fb  call    qword ptr [rip + 0x250af] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
03301  lea     rcx, [rbp - 0x60]
03305  call    qword ptr [rip + 0x250ad] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
0330b  nop     
0330c  lea     rcx, [rbp - 0x70]
03310  call    qword ptr [rip + 0x250ba] ; import ('Qt6Xml.dll', '??1QDomElement@@QEAA@XZ')
03316  nop     
03317  lea     rcx, [rsp + 0x50]
0331c  call    qword ptr [rip + 0x24f56] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03322  lea     rdx, [rbp - 0x40]
03326  lea     rcx, [rsp + 0x30]
0332b  call    qword ptr [rip + 0x2506f] ; import ('Qt6Xml.dll', '?lastChild@QDomNode@@QEBA?AV1@XZ')
03331  mov     rbx, rax
03334  lea     rdx, [rbp + 0x18]
03338  mov     rcx, rsi
0333b  call    qword ptr [rip + 0x25017] ; import ('Qt6Network.dll', '?toPem@QSslCertificate@@QEBA?AVQByteArray@@XZ')
03341  nop     
03342  mov     rdx, rax
03345  lea     rcx, [rsp + 0x50]
0334a  call    qword ptr [rip + 0x24ec0] ; import ('Qt6Core.dll', '??0QString@@QEAA@AEBVQByteArray@@@Z')
03350  nop     
03351  lea     r8, [rsp + 0x50]
03356  lea     rdx, [rbp - 0x70]
0335a  lea     rcx, [rbp - 0x80]
0335e  call    qword ptr [rip + 0x2505c] ; import ('Qt6Xml.dll', '?createTextNode@QDomDocument@@QEAA?AVQDomText@@AEBVQString@@@Z')
03364  nop     
03365  mov     r8, rax
03368  lea     rdx, [rbp - 0x60]
0336c  mov     rcx, rbx
0336f  call    qword ptr [rip + 0x2503b] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
03375  lea     rcx, [rbp - 0x60]
03379  call    qword ptr [rip + 0x25039] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
0337f  nop     
03380  lea     rcx, [rbp - 0x70]
03384  call    qword ptr [rip + 0x2504e] ; import ('Qt6Xml.dll', '??1QDomText@@QEAA@XZ')
0338a  nop     
0338b  lea     rcx, [rsp + 0x50]
03390  call    qword ptr [rip + 0x24ee2] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03396  nop     
03397  lea     rcx, [rbp + 0x18]
0339b  call    qword ptr [rip + 0x24f3f] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
033a1  nop     
033a2  lea     rcx, [rbp - 0x40]
033a6  call    qword ptr [rip + 0x2500c] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
033ac  lea     rdx, [rip + 0x25b9d] ; "SIGNATURE"
033b3  lea     rcx, [rsp + 0x50]
033b8  call    qword ptr [rip + 0x24e5a] ; import ('Qt6Core.dll', '??0QString@@QEAA@PEBD@Z')
033be  nop     
033bf  lea     r8, [rsp + 0x50]
033c4  lea     rdx, [rbp - 0x70]
033c8  lea     rcx, [rbp - 0x80]
033cc  call    qword ptr [rip + 0x24fa6] ; import ('Qt6Xml.dll', '?createElement@QDomDocument@@QEAA?AVQDomElement@@AEBVQString@@@Z')
033d2  nop     
033d3  mov     r8, rax
033d6  lea     rdx, [rbp - 0x60]
033da  lea     rcx, [rsp + 0x30]
033df  call    qword ptr [rip + 0x24fcb] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
033e5  lea     rcx, [rbp - 0x60]
033e9  call    qword ptr [rip + 0x24fc9] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
033ef  nop     
033f0  lea     rcx, [rbp - 0x70]
033f4  call    qword ptr [rip + 0x24fd6] ; import ('Qt6Xml.dll', '??1QDomElement@@QEAA@XZ')
033fa  nop     
033fb  lea     rcx, [rsp + 0x50]
03400  call    qword ptr [rip + 0x24e72] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03406  lea     rdx, [rsp + 0x78]
0340b  lea     rcx, [rsp + 0x30]
03410  call    qword ptr [rip + 0x24f8a] ; import ('Qt6Xml.dll', '?lastChild@QDomNode@@QEBA?AV1@XZ')
03416  mov     rbx, rax
03419  xor     r8d, r8d
0341c  lea     rdx, [rbp + 0x18]
03420  lea     rcx, [rsp + 0x38]
03425  call    qword ptr [rip + 0x24e75] ; import ('Qt6Core.dll', '?toBase64@QByteArray@@QEBA?AV1@V?$QFlags@W4Base64Option@QByteArray@@@@@Z')
0342b  nop     
0342c  mov     rdx, rax
0342f  lea     rcx, [rsp + 0x50]
03434  call    qword ptr [rip + 0x24dd6] ; import ('Qt6Core.dll', '??0QString@@QEAA@AEBVQByteArray@@@Z')
0343a  nop     
0343b  lea     r8, [rsp + 0x50]
03440  lea     rdx, [rbp - 0x70]
03444  lea     rcx, [rbp - 0x80]
03448  call    qword ptr [rip + 0x24f72] ; import ('Qt6Xml.dll', '?createTextNode@QDomDocument@@QEAA?AVQDomText@@AEBVQString@@@Z')
0344e  nop     
0344f  mov     r8, rax
03452  lea     rdx, [rbp - 0x60]
03456  mov     rcx, rbx
03459  call    qword ptr [rip + 0x24f51] ; import ('Qt6Xml.dll', '?appendChild@QDomNode@@QEAA?AV1@AEBV1@@Z')
0345f  lea     rcx, [rbp - 0x60]
03463  call    qword ptr [rip + 0x24f4f] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
03469  nop     
0346a  lea     rcx, [rbp - 0x70]
0346e  call    qword ptr [rip + 0x24f64] ; import ('Qt6Xml.dll', '??1QDomText@@QEAA@XZ')
03474  nop     
03475  lea     rcx, [rsp + 0x50]
0347a  call    qword ptr [rip + 0x24df8] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03480  nop     
03481  lea     rcx, [rbp + 0x18]
03485  call    qword ptr [rip + 0x24e55] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
0348b  nop     
0348c  lea     rcx, [rsp + 0x78]
03491  call    qword ptr [rip + 0x24f21] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
03497  test    rsi, rsi
0349a  je      0x1400034b2
0349c  mov     rcx, rsi
0349f  call    qword ptr [rip + 0x24e9b] ; import ('Qt6Network.dll', '??1QSslCertificate@@QEAA@XZ')
034a5  mov     edx, 8
034aa  mov     rcx, rsi
034ad  call    0x140024574
034b2  mov     rcx, qword ptr [rsp + 0x70]
034b7  call    0x140023dcb
034bc  nop     
034bd  lea     rcx, [rbp + 0xf8]
034c4  call    qword ptr [rip + 0x24dae] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
034ca  nop     
034cb  lea     rcx, [rbp + 0x30]
034cf  call    qword ptr [rip + 0x24da3] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
034d5  nop     
034d6  lea     rcx, [rbp + 0x140]
034dd  call    qword ptr [rip + 0x24d95] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
034e3  nop     
034e4  lea     rcx, [rbp + 0x158]
034eb  call    qword ptr [rip + 0x24d87] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
034f1  nop     
034f2  lea     rcx, [rbp + 0x170]
034f9  call    qword ptr [rip + 0x24d79] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
034ff  nop     
03500  lea     rcx, [rbp + 0xb0]
03507  call    qword ptr [rip + 0x24d6b] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0350d  nop     
0350e  lea     rcx, [rbp + 0xc8]
03515  call    qword ptr [rip + 0x24d5d] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0351b  nop     
0351c  lea     rcx, [rbp + 0xe0]
03523  call    qword ptr [rip + 0x24d4f] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03529  nop     
0352a  lea     rcx, [rbp + 0x58]
0352e  call    qword ptr [rip + 0x24d44] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03534  nop     
03535  lea     rcx, [rbp - 0x20]
03539  call    qword ptr [rip + 0x24d39] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
0353f  nop     
03540  lea     rcx, [rsp + 0x38]
03545  call    qword ptr [rip + 0x24d95] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
0354b  nop     
0354c  mov     rdx, qword ptr [rbp + 0x1c8]
03553  cmp     rdx, 0xf
03557  jbe     0x140003590
03559  inc     rdx
0355c  mov     rcx, qword ptr [rbp + 0x1b0]
03563  mov     rax, rcx
03566  cmp     rdx, 0x1000
0356d  jb      0x14000358b
0356f  add     rdx, 0x27
03573  mov     rcx, qword ptr [rcx - 8]
03577  sub     rax, rcx
0357a  add     rax, -8
0357e  cmp     rax, 0x1f
03582  jbe     0x14000358b
03584  call    qword ptr [rip + 0x24fde] ; import ('api-ms-win-crt-runtime-l1-1-0.dll', '_invalid_parameter_noinfo_noreturn')
0358a  int3    
0358b  call    0x140024574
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
037bd  lea     rcx, [rsp + 0x30]
037c2  call    qword ptr [rip + 0x24bf0] ; import ('Qt6Xml.dll', '??1QDomNode@@QEAA@XZ')
037c8  nop     
037c9  lea     rcx, [rbp - 0x80]
037cd  call    qword ptr [rip + 0x24bad] ; import ('Qt6Xml.dll', '??1QDomDocument@@QEAA@XZ')
037d3  nop     
037d4  lea     rcx, [rbp + 0x110]
037db  call    qword ptr [rip + 0x24aff] ; import ('Qt6Core.dll', '??1QByteArray@@QEAA@XZ')
037e1  nop     
037e2  lea     rcx, [rbp + 0x98]
037e9  call    qword ptr [rip + 0x24a89] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
037ef  nop     
037f0  lea     rcx, [rbp + 0x48]
037f4  call    qword ptr [rip + 0x249b6] ; import ('Qt6Core.dll', '??1QFile@@UEAA@XZ')
037fa  jmp     0x140003809
037fc  lea     rcx, [rip + 0x250dd] ; 0x288e0
03803  call    0x140003860
03808  nop     
03809  lea     rcx, [rbp + 0x128]
03810  call    qword ptr [rip + 0x24a62] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03816  nop     
03817  lea     rcx, [rbp + 0x80]
0381e  call    qword ptr [rip + 0x24a54] ; import ('Qt6Core.dll', '??1QString@@QEAA@XZ')
03824  nop     
03825  lea     rcx, [rbp + 0x188]
0382c  call    qword ptr [rip + 0x249be] ; import ('Qt6Core.dll', '??1QCoreApplication@@UEAA@XZ')
03832  mov     eax, r15d
03835  mov     rcx, qword ptr [rbp + 0x21e0]
0383c  xor     rcx, rsp
0383f  call    0x1400246f0
03844  mov     rbx, qword ptr [rsp + 0x2340]
0384c  add     rsp, 0x22f0
03853  pop     r15
03855  pop     r14
03857  pop     r13
03859  pop     r12
0385b  pop     rdi
0385c  pop     rsi
0385d  pop     rbp
0385e  ret     
0385f  int3    
03860  mov     qword ptr [rsp + 8], rcx
03865  mov     qword ptr [rsp + 0x10], rdx
0386a  mov     qword ptr [rsp + 0x18], r8
0386f  mov     qword ptr [rsp + 0x20], r9
03874  push    rbx
03875  push    rdi
03876  sub     rsp, 0x38
0387a  mov     ecx, 1
0387f  lea     rdi, [rsp + 0x58]
03884  call    qword ptr [rip + 0x24d3e] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '__acrt_iob_func')
0388a  mov     rbx, rax
0388d  call    0x140001f20
03892  mov     r8, qword ptr [rsp + 0x50]
03897  xor     r9d, r9d
0389a  mov     rdx, rbx
0389d  mov     qword ptr [rsp + 0x20], rdi
038a2  mov     rcx, qword ptr [rax]
038a5  call    qword ptr [rip + 0x24d6d] ; import ('api-ms-win-crt-stdio-l1-1-0.dll', '__stdio_common_vfprintf')
038ab  add     rsp, 0x38
038af  pop     rdi
038b0  pop     rbx
038b1  ret     
038b2  int3    
038b3  int3    
038b4  int3    
038b5  int3    
038b6  int3    
038b7  int3    
038b8  int3    
038b9  int3    
038ba  int3    
038bb  int3    
038bc  int3    
038bd  int3    
038be  int3    
038bf  int3    
038c0  mov     qword ptr [rsp + 0x18], rbx
038c5  mov     qword ptr [rsp + 0x20], rsi
038ca  push    rdi
038cb  sub     rsp, 0x30
038cf  mov     rax, qword ptr [rip + 0x6436a] ; 0x67c40
038d6  xor     rax, rsp
038d9  mov     qword ptr [rsp + 0x28], rax
038de  xor     ebx, ebx
038e0  mov     rdi, rdx
038e3  mov     r8d, ebx
038e6  lea     rdx, [rsp + 0x22]
038eb  mov     rsi, rcx
038ee  mov     r9d, 2
038f4  nop     dword ptr [rax]
038f8  nop     dword ptr [rax + rax]
03900  mov     eax, r8d
03903  lea     rdx, [rdx + 4]
03907  inc     r8d
0390a  lea     rcx, [rdi + rax*4]
0390e  movzx   eax, byte ptr [rdi + rax*4 + 0x10]
03913  mov     byte ptr [rdx - 6], al
03916  movzx   eax, byte ptr [rcx + 0x11]
0391a  mov     byte ptr [rdx - 5], al
