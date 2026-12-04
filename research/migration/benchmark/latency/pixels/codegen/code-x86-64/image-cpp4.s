
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_Z14MandelbrotRowsiiiii>:
       0:      	cmpl	%r8d, %ecx
       3:      	jge	0x636 <_Z14MandelbrotRowsiiiii+0x636>
       9:      	pushq	%rbp
       a:      	pushq	%r15
       c:      	pushq	%r14
       e:      	pushq	%r13
      10:      	pushq	%r12
      12:      	pushq	%rbx
      13:      	movl	%edx, %r14d
      16:      	decl	%esi
      18:      	leal	-0x4(%rdi), %eax
      1b:      	leal	-0x1(%rdi), %edx
      1e:      	cltq
      20:      	movq	%rax, -0x20(%rsp)
      25:      	movl	%edi, %eax
      27:      	movq	%rax, -0x8(%rsp)
      2c:      	movl	%edx, -0x2c(%rsp)
      30:      	movd	%edx, %xmm0
      34:      	pshufd	$0x0, %xmm0, %xmm5      # xmm5 = xmm0[0,0,0,0]
      39:      	xorl	%r11d, %r11d
      3c:      	movdqa	(%rip), %xmm2           # 0x44 <_Z14MandelbrotRowsiiiii+0x44>
      44:      	movdqa	(%rip), %xmm3           # 0x4c <_Z14MandelbrotRowsiiiii+0x4c>
      4c:      	cvtdq2pd	%xmm5, %xmm4
      50:      	pshufd	$0xee, %xmm5, %xmm5     # xmm5 = xmm5[2,3,2,3]
      55:      	cvtdq2pd	%xmm5, %xmm5
      59:      	movdqa	(%rip), %xmm6           # 0x61 <_Z14MandelbrotRowsiiiii+0x61>
      61:      	movdqa	(%rip), %xmm1           # 0x69 <_Z14MandelbrotRowsiiiii+0x69>
      69:      	movq	%rdi, -0x28(%rsp)
      6e:      	movl	%r8d, -0x34(%rsp)
      73:      	movl	%esi, -0x38(%rsp)
      77:      	jmp	0x90 <_Z14MandelbrotRowsiiiii+0x90>
      79:      	nopl	(%rax)
      80:      	incl	%ecx
      82:      	cmpl	%r8d, %ecx
      85:      	movq	-0x28(%rsp), %rdi
      8a:      	je	0x63d <_Z14MandelbrotRowsiiiii+0x63d>
      90:      	movl	%ecx, %eax
      92:      	shll	$0xa, %eax
      95:      	leal	(%rax,%rax,8), %eax
      98:      	cltd
      99:      	idivl	%esi
      9b:      	movl	%eax, %r10d
      9e:      	addl	$0xffffee00, %r10d      # imm = 0xFFFFEE00
      a5:      	movslq	%ecx, %r9
      a8:      	cmpl	$0x4, %edi
      ab:      	jge	0xc0 <_Z14MandelbrotRowsiiiii+0xc0>
      ad:      	xorl	%edx, %edx
      af:      	jmp	0x557 <_Z14MandelbrotRowsiiiii+0x557>
      b4:      	nopw	%cs:(%rax,%rax)
      c0:      	movl	%ecx, -0x30(%rsp)
      c4:      	imulq	$0x78787879, %r9, %rax  # imm = 0x78787879
      cb:      	movq	%rax, %rcx
      ce:      	shrq	$0x3f, %rcx
      d2:      	sarq	$0x23, %rax
      d6:      	addl	%ecx, %eax
      d8:      	movl	%eax, %ecx
      da:      	shll	$0x4, %ecx
      dd:      	addl	%eax, %ecx
      df:      	movl	%r9d, %eax
      e2:      	subl	%ecx, %eax
      e4:      	negl	%ecx
      e6:      	movq	%r9, -0x18(%rsp)
      eb:      	addl	%r9d, %ecx
      ee:      	incl	%ecx
      f0:      	movslq	%eax, %rsi
      f3:      	leaq	(%rsi,%rsi,4), %rax
      f7:      	leaq	0xe(,%rax,2), %r13
      ff:      	shlq	$0x4, %rsi
     103:      	addq	$0x10, %rsi
     107:      	movslq	%ecx, %rbp
     10a:      	movd	%r10d, %xmm8
     10f:      	pshufd	$0x0, %xmm8, %xmm8      # xmm8 = xmm8[0,0,0,0]
     115:      	xorl	%edx, %edx
     117:      	movq	-0x20(%rsp), %rcx
     11c:      	movq	%rsi, -0x10(%rsp)
     121:      	jmp	0x14d <_Z14MandelbrotRowsiiiii+0x14d>
     123:      	nopw	%cs:(%rax,%rax)
     130:      	movl	%r14d, %r9d
     133:      	movl	%r9d, %eax
     136:      	imulq	%r13, %rax
     13a:      	addq	%rax, %r11
     13d:      	addq	$0x4, %rdx
     141:      	addq	%rsi, %r13
     144:      	cmpq	%rcx, %rdx
     147:      	jg	0x540 <_Z14MandelbrotRowsiiiii+0x540>
     14d:      	movd	%edx, %xmm9
     152:      	pshufd	$0x0, %xmm9, %xmm9      # xmm9 = xmm9[0,0,0,0]
     158:      	movdqa	%xmm9, %xmm10
     15d:      	pmuludq	(%rip), %xmm10          # 0x166 <_Z14MandelbrotRowsiiiii+0x166>
     166:      	pshufd	$0xa0, %xmm10, %xmm10   # xmm10 = xmm10[0,0,2,2]
     16c:      	por	%xmm2, %xmm10
     171:      	pmuludq	(%rip), %xmm9           # 0x17a <_Z14MandelbrotRowsiiiii+0x17a>
     17a:      	shufps	$0x1, %xmm9, %xmm10     # xmm10 = xmm10[1,0],xmm9[0,0]
     17f:      	shufps	$0xa2, %xmm9, %xmm10    # xmm10 = xmm10[2,0],xmm9[2,2]
     184:      	paddd	%xmm3, %xmm10
     189:      	cvtdq2pd	%xmm10, %xmm9
     18e:      	divpd	%xmm4, %xmm9
     193:      	cvttpd2dq	%xmm9, %xmm9
     198:      	pshufd	$0xee, %xmm10, %xmm10   # xmm10 = xmm10[2,3,2,3]
     19e:      	cvtdq2pd	%xmm10, %xmm10
     1a3:      	divpd	%xmm5, %xmm10
     1a8:      	cvttpd2dq	%xmm10, %xmm10
     1ad:      	unpcklpd	%xmm10, %xmm9           # xmm9 = xmm9[0],xmm10[0]
     1b2:      	paddd	%xmm6, %xmm9
     1b7:      	testl	%r14d, %r14d
     1ba:      	jle	0x2e0 <_Z14MandelbrotRowsiiiii+0x2e0>
     1c0:      	pxor	%xmm11, %xmm11
     1c5:      	xorl	%r9d, %r9d
     1c8:      	xorpd	%xmm10, %xmm10
     1cd:      	nopl	(%rax)
     1d0:      	movdqa	%xmm11, %xmm12
     1d5:      	pmuludq	%xmm11, %xmm12
     1da:      	pshufd	$0xe8, %xmm12, %xmm12   # xmm12 = xmm12[0,2,2,3]
     1e0:      	pshufd	$0xf5, %xmm11, %xmm13   # xmm13 = xmm11[1,1,3,3]
     1e6:      	movdqa	%xmm13, %xmm14
     1eb:      	pmuludq	%xmm13, %xmm14
     1f0:      	pshufd	$0xe8, %xmm14, %xmm14   # xmm14 = xmm14[0,2,2,3]
     1f6:      	punpckldq	%xmm14, %xmm12  # xmm12 = xmm12[0],xmm14[0],xmm12[1],xmm14[1]
     1fb:      	movapd	%xmm10, %xmm14
     200:      	pmuludq	%xmm10, %xmm14
     205:      	pshufd	$0xe8, %xmm14, %xmm15   # xmm15 = xmm14[0,2,2,3]
     20b:      	pshufd	$0xf5, %xmm10, %xmm0    # xmm0 = xmm10[1,1,3,3]
     211:      	movdqa	%xmm0, %xmm14
     216:      	pmuludq	%xmm0, %xmm14
     21b:      	pshufd	$0xe8, %xmm14, %xmm14   # xmm14 = xmm14[0,2,2,3]
     221:      	punpckldq	%xmm14, %xmm15  # xmm15 = xmm15[0],xmm14[0],xmm15[1],xmm14[1]
     226:      	movdqa	%xmm12, %xmm14
     22b:      	paddd	%xmm15, %xmm14
     230:      	movdqa	%xmm1, %xmm7
     234:      	psubd	%xmm14, %xmm7
     239:      	pshufd	$0xee, %xmm7, %xmm14    # xmm14 = xmm7[2,3,2,3]
     23f:      	por	%xmm7, %xmm14
     244:      	pshufd	$0x55, %xmm14, %xmm7    # xmm7 = xmm14[1,1,1,1]
     24a:      	por	%xmm14, %xmm7
     24f:      	movd	%xmm7, %eax
     253:      	testl	%eax, %eax
     255:      	js	0x2ed <_Z14MandelbrotRowsiiiii+0x2ed>
     25b:      	psubd	%xmm15, %xmm12
     260:      	pmuludq	%xmm10, %xmm11
     265:      	pshufd	$0xe8, %xmm11, %xmm7    # xmm7 = xmm11[0,2,2,3]
     26b:      	pmuludq	%xmm0, %xmm13
     270:      	pshufd	$0xe8, %xmm13, %xmm0    # xmm0 = xmm13[0,2,2,3]
     276:      	punpckldq	%xmm0, %xmm7    # xmm7 = xmm7[0],xmm0[0],xmm7[1],xmm0[1]
     27a:      	paddd	%xmm7, %xmm7
     27e:      	movdqa	%xmm7, %xmm10
     283:      	psrad	$0x1f, %xmm10
     289:      	psrld	$0x14, %xmm10
     28f:      	paddd	%xmm7, %xmm10
     294:      	psrad	$0xc, %xmm10
     29a:      	paddd	%xmm8, %xmm10
     29f:      	movdqa	%xmm12, %xmm11
     2a4:      	psrad	$0x1f, %xmm11
     2aa:      	psrld	$0x14, %xmm11
     2b0:      	paddd	%xmm12, %xmm11
     2b5:      	psrad	$0xc, %xmm11
     2bb:      	paddd	%xmm9, %xmm11
     2c0:      	incl	%r9d
     2c3:      	cmpl	%r9d, %r14d
     2c6:      	jne	0x1d0 <_Z14MandelbrotRowsiiiii+0x1d0>
     2cc:      	jmp	0x130 <_Z14MandelbrotRowsiiiii+0x130>
     2d1:      	nopw	%cs:(%rax,%rax)
     2e0:      	xorl	%r9d, %r9d
     2e3:      	pxor	%xmm11, %xmm11
     2e8:      	xorpd	%xmm10, %xmm10
     2ed:      	cmpl	%r14d, %r9d
     2f0:      	jge	0x133 <_Z14MandelbrotRowsiiiii+0x133>
     2f6:      	leaq	0x1(%rdx), %rsi
     2fa:      	movd	%xmm10, %r8d
     2ff:      	movd	%xmm11, %ebx
     304:      	movd	%xmm9, %edi
     309:      	movl	%r9d, %eax
     30c:      	nopl	(%rax)
     310:      	movl	%ebx, %ecx
     312:      	imull	%ecx, %ecx
     315:      	movl	%r8d, %r15d
     318:      	imull	%r15d, %r15d
     31c:      	leal	(%r15,%rcx), %r12d
     320:      	cmpl	$0x4000000, %r12d       # imm = 0x4000000
     327:      	ja	0x368 <_Z14MandelbrotRowsiiiii+0x368>
     329:      	subl	%r15d, %ecx
     32c:      	leal	0xfff(%rcx), %r15d
     333:      	testl	%ecx, %ecx
     335:      	cmovnsl	%ecx, %r15d
     339:      	sarl	$0xc, %r15d
     33d:      	addl	%edi, %r15d
     340:      	imull	%r8d, %ebx
     344:      	leal	0xfff(,%rbx,2), %r8d
     34c:      	movl	%ebx, %ecx
     34e:      	addl	%ebx, %ecx
     350:      	cmovnsl	%ecx, %r8d
     354:      	sarl	$0xc, %r8d
     358:      	addl	%r10d, %r8d
     35b:      	incl	%eax
     35d:      	movl	%r15d, %ebx
     360:      	cmpl	%eax, %r14d
     363:      	jne	0x310 <_Z14MandelbrotRowsiiiii+0x310>
     365:      	movl	%r14d, %eax
     368:      	imulq	%rbp, %rsi
     36c:      	incq	%rsi
     36f:      	cltq
     371:      	imulq	%rsi, %rax
     375:      	addq	%r11, %rax
     378:      	pshufd	$0x55, %xmm11, %xmm0    # xmm0 = xmm11[1,1,1,1]
     37e:      	movd	%xmm0, %r11d
     383:      	pshufd	$0x55, %xmm10, %xmm0    # xmm0 = xmm10[1,1,1,1]
     389:      	movd	%xmm0, %r8d
     38e:      	pshufd	$0x55, %xmm9, %xmm0     # xmm0 = xmm9[1,1,1,1]
     394:      	movd	%xmm0, %edi
     398:      	movl	%r9d, %esi
     39b:      	nopl	(%rax,%rax)
     3a0:      	movl	%r11d, %ecx
     3a3:      	imull	%ecx, %ecx
     3a6:      	movl	%r8d, %ebx
     3a9:      	imull	%ebx, %ebx
     3ac:      	leal	(%rbx,%rcx), %r15d
     3b0:      	cmpl	$0x4000000, %r15d       # imm = 0x4000000
     3b7:      	ja	0x3f5 <_Z14MandelbrotRowsiiiii+0x3f5>
     3b9:      	subl	%ebx, %ecx
     3bb:      	leal	0xfff(%rcx), %ebx
     3c1:      	testl	%ecx, %ecx
     3c3:      	cmovnsl	%ecx, %ebx
     3c6:      	sarl	$0xc, %ebx
     3c9:      	addl	%edi, %ebx
     3cb:      	imull	%r8d, %r11d
     3cf:      	leal	0xfff(,%r11,2), %r8d
     3d7:      	movl	%r11d, %ecx
     3da:      	addl	%r11d, %ecx
     3dd:      	cmovnsl	%ecx, %r8d
     3e1:      	sarl	$0xc, %r8d
     3e5:      	addl	%r10d, %r8d
     3e8:      	incl	%esi
     3ea:      	movl	%ebx, %r11d
     3ed:      	cmpl	%esi, %r14d
     3f0:      	jne	0x3a0 <_Z14MandelbrotRowsiiiii+0x3a0>
     3f2:      	movl	%r14d, %esi
     3f5:      	leaq	0x2(%rdx), %rcx
     3f9:      	imulq	%rbp, %rcx
     3fd:      	incq	%rcx
     400:      	movslq	%esi, %r11
     403:      	imulq	%rcx, %r11
     407:      	addq	%rax, %r11
     40a:      	pshufd	$0xee, %xmm11, %xmm0    # xmm0 = xmm11[2,3,2,3]
     410:      	movd	%xmm0, %r8d
     415:      	pshufd	$0xee, %xmm10, %xmm0    # xmm0 = xmm10[2,3,2,3]
     41b:      	movd	%xmm0, %edi
     41f:      	pshufd	$0xee, %xmm9, %xmm0     # xmm0 = xmm9[2,3,2,3]
     425:      	movd	%xmm0, %esi
     429:      	movl	%r9d, %eax
     42c:      	nopl	(%rax)
     430:      	movl	%r8d, %ecx
     433:      	imull	%ecx, %ecx
     436:      	movl	%edi, %ebx
     438:      	imull	%ebx, %ebx
     43b:      	leal	(%rbx,%rcx), %r15d
     43f:      	cmpl	$0x4000000, %r15d       # imm = 0x4000000
     446:      	ja	0x482 <_Z14MandelbrotRowsiiiii+0x482>
     448:      	subl	%ebx, %ecx
     44a:      	leal	0xfff(%rcx), %ebx
     450:      	testl	%ecx, %ecx
     452:      	cmovnsl	%ecx, %ebx
     455:      	sarl	$0xc, %ebx
     458:      	addl	%esi, %ebx
     45a:      	imull	%edi, %r8d
     45e:      	leal	0xfff(,%r8,2), %edi
     466:      	movl	%r8d, %ecx
     469:      	addl	%r8d, %ecx
     46c:      	cmovnsl	%ecx, %edi
     46f:      	sarl	$0xc, %edi
     472:      	addl	%r10d, %edi
     475:      	incl	%eax
     477:      	movl	%ebx, %r8d
     47a:      	cmpl	%eax, %r14d
     47d:      	jne	0x430 <_Z14MandelbrotRowsiiiii+0x430>
     47f:      	movl	%r14d, %eax
     482:      	leaq	0x3(%rdx), %rcx
     486:      	imulq	%rbp, %rcx
     48a:      	incq	%rcx
     48d:      	cltq
     48f:      	imulq	%rcx, %rax
     493:      	addq	%r11, %rax
     496:      	pshufd	$0xff, %xmm11, %xmm0    # xmm0 = xmm11[3,3,3,3]
     49c:      	movd	%xmm0, %r8d
     4a1:      	pshufd	$0xff, %xmm10, %xmm0    # xmm0 = xmm10[3,3,3,3]
     4a7:      	movd	%xmm0, %edi
     4ab:      	pshufd	$0xff, %xmm9, %xmm0     # xmm0 = xmm9[3,3,3,3]
     4b1:      	movd	%xmm0, %esi
     4b5:      	nopw	%cs:(%rax,%rax)
     4c0:      	movl	%r8d, %ecx
     4c3:      	imull	%ecx, %ecx
     4c6:      	movl	%edi, %r11d
     4c9:      	imull	%r11d, %r11d
     4cd:      	leal	(%r11,%rcx), %ebx
     4d1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     4d7:      	ja	0x519 <_Z14MandelbrotRowsiiiii+0x519>
     4d9:      	subl	%r11d, %ecx
     4dc:      	leal	0xfff(%rcx), %r11d
     4e3:      	testl	%ecx, %ecx
     4e5:      	cmovnsl	%ecx, %r11d
     4e9:      	sarl	$0xc, %r11d
     4ed:      	addl	%esi, %r11d
     4f0:      	imull	%edi, %r8d
     4f4:      	leal	0xfff(,%r8,2), %edi
     4fc:      	movl	%r8d, %ecx
     4ff:      	addl	%r8d, %ecx
     502:      	cmovnsl	%ecx, %edi
     505:      	sarl	$0xc, %edi
     508:      	addl	%r10d, %edi
     50b:      	incl	%r9d
     50e:      	movl	%r11d, %r8d
     511:      	cmpl	%r9d, %r14d
     514:      	jne	0x4c0 <_Z14MandelbrotRowsiiiii+0x4c0>
     516:      	movl	%r14d, %r9d
     519:      	leaq	0x4(%rdx), %rcx
     51d:      	imulq	%rbp, %rcx
     521:      	incq	%rcx
     524:      	movslq	%r9d, %r11
     527:      	imulq	%rcx, %r11
     52b:      	addq	%rax, %r11
     52e:      	movq	-0x20(%rsp), %rcx
     533:      	movq	-0x10(%rsp), %rsi
     538:      	jmp	0x13d <_Z14MandelbrotRowsiiiii+0x13d>
     53d:      	nopl	(%rax)
     540:      	movl	-0x34(%rsp), %r8d
     545:      	movl	-0x30(%rsp), %ecx
     549:      	movl	-0x38(%rsp), %esi
     54d:      	movq	-0x28(%rsp), %rdi
     552:      	movq	-0x18(%rsp), %r9
     557:      	testl	%r14d, %r14d
     55a:      	setle	%al
     55d:      	cmpl	%edi, %edx
     55f:      	setge	%dil
     563:      	orb	%al, %dil
     566:      	jne	0x80 <_Z14MandelbrotRowsiiiii+0x80>
     56c:      	imulq	$0x78787879, %r9, %rax  # imm = 0x78787879
     573:      	movq	%rax, %rdi
     576:      	shrq	$0x3f, %rdi
     57a:      	sarq	$0x23, %rax
     57e:      	addl	%edi, %eax
     580:      	movl	%eax, %edi
     582:      	shll	$0x4, %edi
     585:      	addl	%eax, %edi
     587:      	negl	%edi
     589:      	leal	(%r9,%rdi), %eax
     58d:      	incl	%eax
     58f:      	movl	%edx, %r9d
     592:      	movslq	%eax, %r12
     595:      	jmp	0x5c4 <_Z14MandelbrotRowsiiiii+0x5c4>
     597:      	nopw	(%rax,%rax)
     5a0:      	movl	%r14d, %edx
     5a3:      	incq	%r9
     5a6:      	movq	%r9, %rax
     5a9:      	imulq	%r12, %rax
     5ad:      	incq	%rax
     5b0:      	movl	%edx, %edx
     5b2:      	imulq	%rax, %rdx
     5b6:      	addq	%rdx, %r11
     5b9:      	cmpq	-0x8(%rsp), %r9
     5be:      	je	0x80 <_Z14MandelbrotRowsiiiii+0x80>
     5c4:      	movl	%r9d, %eax
     5c7:      	shll	$0xc, %eax
     5ca:      	leal	(%rax,%rax,2), %eax
     5cd:      	cltd
     5ce:      	idivl	-0x2c(%rsp)
     5d2:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     5d7:      	xorl	%r13d, %r13d
     5da:      	xorl	%ebp, %ebp
     5dc:      	xorl	%edx, %edx
     5de:      	nop
     5e0:      	movl	%r13d, %edi
     5e3:      	imull	%edi, %edi
     5e6:      	movl	%ebp, %r15d
     5e9:      	imull	%r15d, %r15d
     5ed:      	leal	(%r15,%rdi), %ebx
     5f1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     5f7:      	ja	0x5a3 <_Z14MandelbrotRowsiiiii+0x5a3>
     5f9:      	subl	%r15d, %edi
     5fc:      	leal	0xfff(%rdi), %ebx
     602:      	testl	%edi, %edi
     604:      	cmovnsl	%edi, %ebx
     607:      	sarl	$0xc, %ebx
     60a:      	addl	%eax, %ebx
     60c:      	imull	%ebp, %r13d
     610:      	leal	0xfff(,%r13,2), %ebp
     618:      	movl	%r13d, %edi
     61b:      	addl	%r13d, %edi
     61e:      	cmovnsl	%edi, %ebp
     621:      	sarl	$0xc, %ebp
     624:      	addl	%r10d, %ebp
     627:      	incl	%edx
     629:      	movl	%ebx, %r13d
     62c:      	cmpl	%edx, %r14d
     62f:      	jne	0x5e0 <_Z14MandelbrotRowsiiiii+0x5e0>
     631:      	jmp	0x5a0 <_Z14MandelbrotRowsiiiii+0x5a0>
     636:      	xorl	%r11d, %r11d
     639:      	movq	%r11, %rax
     63c:      	retq
     63d:      	popq	%rbx
     63e:      	popq	%r12
     640:      	popq	%r13
     642:      	popq	%r14
     644:      	popq	%r15
     646:      	popq	%rbp
     647:      	movq	%r11, %rax
     64a:      	retq
