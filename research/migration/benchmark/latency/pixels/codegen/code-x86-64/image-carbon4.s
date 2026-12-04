
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_CMandelbrotRows.Main>:
       0:      	pushq	%rbp
       1:      	pushq	%r15
       3:      	pushq	%r14
       5:      	pushq	%r13
       7:      	pushq	%r12
       9:      	pushq	%rbx
       a:      	movl	%r8d, -0x30(%rsp)
       f:      	cmpl	%r8d, %ecx
      12:      	jge	0x611 <_CMandelbrotRows.Main+0x611>
      18:      	movl	%edx, %r9d
      1b:      	decl	%esi
      1d:      	leal	-0x4(%rdi), %ebx
      20:      	leal	-0x1(%rdi), %eax
      23:      	movq	%rdi, -0x20(%rsp)
      28:      	movl	%edi, %edx
      2a:      	movq	%rdx, -0x8(%rsp)
      2f:      	movl	%eax, -0x24(%rsp)
      33:      	movd	%eax, %xmm0
      37:      	pshufd	$0x0, %xmm0, %xmm5      # xmm5 = xmm0[0,0,0,0]
      3c:      	movl	%r9d, %eax
      3f:      	movq	%rax, -0x10(%rsp)
      44:      	xorl	%r11d, %r11d
      47:      	movdqa	(%rip), %xmm0           # 0x4f <_CMandelbrotRows.Main+0x4f>
      4f:      	movq	(%rip), %xmm3           # 0x57 <_CMandelbrotRows.Main+0x57>
      57:      	pshufd	$0xee, %xmm5, %xmm4     # xmm4 = xmm5[2,3,2,3]
      5c:      	cvtdq2pd	%xmm4, %xmm4
      60:      	cvtdq2pd	%xmm5, %xmm5
      64:      	movdqa	(%rip), %xmm6           # 0x6c <_CMandelbrotRows.Main+0x6c>
      6c:      	movdqa	(%rip), %xmm2           # 0x74 <_CMandelbrotRows.Main+0x74>
      74:      	movl	%esi, -0x34(%rsp)
      78:      	movl	%ebx, -0x28(%rsp)
      7c:      	jmp	0x94 <_CMandelbrotRows.Main+0x94>
      7e:      	nop
      80:      	movl	-0x2c(%rsp), %ecx
      84:      	incl	%ecx
      86:      	cmpl	-0x30(%rsp), %ecx
      8a:      	movl	-0x34(%rsp), %esi
      8e:      	je	0x614 <_CMandelbrotRows.Main+0x614>
      94:      	movl	%ecx, %eax
      96:      	shll	$0xa, %eax
      99:      	leal	(%rax,%rax,8), %eax
      9c:      	cltd
      9d:      	idivl	%esi
      9f:      	movl	%eax, %r10d
      a2:      	addl	$0xffffee00, %r10d      # imm = 0xFFFFEE00
      a9:      	movl	%ecx, -0x2c(%rsp)
      ad:      	movslq	%ecx, %rdx
      b0:      	testl	%ebx, %ebx
      b2:      	movq	%rdx, -0x18(%rsp)
      b7:      	js	0x530 <_CMandelbrotRows.Main+0x530>
      bd:      	imulq	$0x78787879, %rdx, %rax # imm = 0x78787879
      c4:      	movq	%rax, %rcx
      c7:      	shrq	$0x3f, %rcx
      cb:      	sarq	$0x23, %rax
      cf:      	addl	%ecx, %eax
      d1:      	movl	%eax, %ecx
      d3:      	shll	$0x4, %ecx
      d6:      	addl	%eax, %ecx
      d8:      	negl	%ecx
      da:      	leal	(%rdx,%rcx), %r12d
      de:      	incl	%r12d
      e1:      	movd	%r10d, %xmm8
      e6:      	pshufd	$0x0, %xmm8, %xmm8      # xmm8 = xmm8[0,0,0,0]
      ec:      	xorl	%edx, %edx
      ee:      	jmp	0x148 <_CMandelbrotRows.Main+0x148>
      f0:      	xorl	%eax, %eax
      f2:      	leal	0x1(%rdx), %ecx
      f5:      	imull	%r12d, %ecx
      f9:      	incl	%ecx
      fb:      	movslq	%ecx, %rcx
      fe:      	imulq	%rax, %rcx
     102:      	addq	%r11, %rcx
     105:      	leal	0x2(%rdx), %esi
     108:      	imull	%r12d, %esi
     10c:      	incl	%esi
     10e:      	movslq	%esi, %rsi
     111:      	imulq	%rax, %rsi
     115:      	leal	0x3(%rdx), %edi
     118:      	imull	%r12d, %edi
     11c:      	incl	%edi
     11e:      	movslq	%edi, %r8
     121:      	imulq	%rax, %r8
     125:      	addq	%rsi, %r8
     128:      	addq	%rcx, %r8
     12b:      	addl	$0x4, %edx
     12e:      	movl	%edx, %ecx
     130:      	imull	%r12d, %ecx
     134:      	incl	%ecx
     136:      	movslq	%ecx, %r11
     139:      	imulq	%rax, %r11
     13d:      	addq	%r8, %r11
     140:      	cmpl	%ebx, %edx
     142:      	jg	0x532 <_CMandelbrotRows.Main+0x532>
     148:      	testl	%r9d, %r9d
     14b:      	jle	0xf0 <_CMandelbrotRows.Main+0xf0>
     14d:      	movd	%edx, %xmm9
     152:      	pshufd	$0x0, %xmm9, %xmm9      # xmm9 = xmm9[0,0,0,0]
     158:      	movdqa	%xmm9, %xmm10
     15d:      	pmuludq	%xmm0, %xmm10
     162:      	movdqa	%xmm9, %xmm11
     167:      	pmuludq	(%rip), %xmm11          # 0x170 <_CMandelbrotRows.Main+0x170>
     170:      	pmuludq	(%rip), %xmm9           # 0x179 <_CMandelbrotRows.Main+0x179>
     179:      	punpckldq	%xmm11, %xmm9   # xmm9 = xmm9[0],xmm11[0],xmm9[1],xmm11[1]
     17e:      	por	%xmm0, %xmm10
     183:      	punpckhqdq	%xmm11, %xmm10  # xmm10 = xmm10[1],xmm11[1]
     188:      	movdqa	%xmm9, %xmm11
     18d:      	shufps	$0x84, %xmm10, %xmm11   # xmm11 = xmm11[0,1],xmm10[0,2]
     192:      	paddd	%xmm3, %xmm9
     197:      	movhlps	%xmm11, %xmm11          # xmm11 = xmm11[1,1]
     19b:      	cvtdq2pd	%xmm11, %xmm10
     1a0:      	divpd	%xmm4, %xmm10
     1a5:      	cvttpd2dq	%xmm10, %xmm10
     1aa:      	cvtdq2pd	%xmm9, %xmm9
     1af:      	divpd	%xmm5, %xmm9
     1b4:      	cvttpd2dq	%xmm9, %xmm9
     1b9:      	unpcklpd	%xmm10, %xmm9           # xmm9 = xmm9[0],xmm10[0]
     1be:      	paddd	%xmm6, %xmm9
     1c3:      	xorps	%xmm11, %xmm11
     1c7:      	xorl	%r13d, %r13d
     1ca:      	xorpd	%xmm10, %xmm10
     1cf:      	nop
     1d0:      	movaps	%xmm11, %xmm12
     1d4:      	pmuludq	%xmm11, %xmm12
     1d9:      	pshufd	$0xe8, %xmm12, %xmm12   # xmm12 = xmm12[0,2,2,3]
     1df:      	pshufd	$0xf5, %xmm11, %xmm13   # xmm13 = xmm11[1,1,3,3]
     1e5:      	movdqa	%xmm13, %xmm14
     1ea:      	pmuludq	%xmm13, %xmm14
     1ef:      	pshufd	$0xe8, %xmm14, %xmm14   # xmm14 = xmm14[0,2,2,3]
     1f5:      	punpckldq	%xmm14, %xmm12  # xmm12 = xmm12[0],xmm14[0],xmm12[1],xmm14[1]
     1fa:      	movapd	%xmm10, %xmm14
     1ff:      	pmuludq	%xmm10, %xmm14
     204:      	pshufd	$0xe8, %xmm14, %xmm15   # xmm15 = xmm14[0,2,2,3]
     20a:      	pshufd	$0xf5, %xmm10, %xmm1    # xmm1 = xmm10[1,1,3,3]
     210:      	movdqa	%xmm1, %xmm14
     215:      	pmuludq	%xmm1, %xmm14
     21a:      	pshufd	$0xe8, %xmm14, %xmm14   # xmm14 = xmm14[0,2,2,3]
     220:      	punpckldq	%xmm14, %xmm15  # xmm15 = xmm15[0],xmm14[0],xmm15[1],xmm14[1]
     225:      	movdqa	%xmm12, %xmm14
     22a:      	paddd	%xmm15, %xmm14
     22f:      	movdqa	%xmm2, %xmm7
     233:      	psubd	%xmm14, %xmm7
     238:      	pshufd	$0xee, %xmm7, %xmm14    # xmm14 = xmm7[2,3,2,3]
     23e:      	por	%xmm7, %xmm14
     243:      	pshufd	$0x55, %xmm14, %xmm7    # xmm7 = xmm14[1,1,1,1]
     249:      	por	%xmm14, %xmm7
     24e:      	movd	%xmm7, %eax
     252:      	testl	%eax, %eax
     254:      	js	0x2e0 <_CMandelbrotRows.Main+0x2e0>
     25a:      	psubd	%xmm15, %xmm12
     25f:      	pmuludq	%xmm10, %xmm11
     264:      	pshufd	$0xe8, %xmm11, %xmm7    # xmm7 = xmm11[0,2,2,3]
     26a:      	pmuludq	%xmm1, %xmm13
     26f:      	pshufd	$0xe8, %xmm13, %xmm1    # xmm1 = xmm13[0,2,2,3]
     275:      	punpckldq	%xmm1, %xmm7    # xmm7 = xmm7[0],xmm1[0],xmm7[1],xmm1[1]
     279:      	paddd	%xmm7, %xmm7
     27d:      	movdqa	%xmm7, %xmm10
     282:      	psrad	$0x1f, %xmm10
     288:      	psrld	$0x14, %xmm10
     28e:      	paddd	%xmm7, %xmm10
     293:      	psrad	$0xc, %xmm10
     299:      	paddd	%xmm8, %xmm10
     29e:      	movdqa	%xmm12, %xmm11
     2a3:      	psrad	$0x1f, %xmm11
     2a9:      	psrld	$0x14, %xmm11
     2af:      	paddd	%xmm12, %xmm11
     2b4:      	psrad	$0xc, %xmm11
     2ba:      	paddd	%xmm9, %xmm11
     2bf:      	incl	%r13d
     2c2:      	cmpl	%r13d, %r9d
     2c5:      	jne	0x1d0 <_CMandelbrotRows.Main+0x1d0>
     2cb:      	movq	-0x10(%rsp), %rax
     2d0:      	jmp	0xf2 <_CMandelbrotRows.Main+0xf2>
     2d5:      	nopw	%cs:(%rax,%rax)
     2e0:      	leal	0x1(%r13), %esi
     2e4:      	cmpl	%esi, %r9d
     2e7:      	cmovgl	%r9d, %esi
     2eb:      	leal	0x1(%rdx), %r8d
     2ef:      	pshufd	$0xff, %xmm11, %xmm1    # xmm1 = xmm11[3,3,3,3]
     2f5:      	movd	%xmm1, %ecx
     2f9:      	pshufd	$0xff, %xmm10, %xmm1    # xmm1 = xmm10[3,3,3,3]
     2ff:      	movd	%xmm1, %r15d
     304:      	pshufd	$0xff, %xmm9, %xmm1     # xmm1 = xmm9[3,3,3,3]
     30a:      	movd	%xmm1, %edi
     30e:      	movl	%r13d, %eax
     311:      	nopw	%cs:(%rax,%rax)
     320:      	movl	%ecx, %r14d
     323:      	imull	%r14d, %r14d
     327:      	movl	%r15d, %ebp
     32a:      	imull	%ebp, %ebp
     32d:      	leal	(%r14,%rbp), %ebx
     331:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     337:      	jg	0x373 <_CMandelbrotRows.Main+0x373>
     339:      	subl	%ebp, %r14d
     33c:      	leal	0xfff(%r14), %ebx
     343:      	testl	%r14d, %r14d
     346:      	cmovnsl	%r14d, %ebx
     34a:      	sarl	$0xc, %ebx
     34d:      	addl	%edi, %ebx
     34f:      	imull	%r15d, %ecx
     353:      	leal	0xfff(,%rcx,2), %r15d
     35b:      	addl	%ecx, %ecx
     35d:      	cmovnsl	%ecx, %r15d
     361:      	sarl	$0xc, %r15d
     365:      	addl	%r10d, %r15d
     368:      	incl	%eax
     36a:      	movl	%ebx, %ecx
     36c:      	cmpl	%r9d, %eax
     36f:      	jl	0x320 <_CMandelbrotRows.Main+0x320>
     371:      	movl	%esi, %eax
     373:      	imull	%r12d, %r8d
     377:      	incl	%r8d
     37a:      	cltq
     37c:      	movslq	%r8d, %r8
     37f:      	imulq	%rax, %r8
     383:      	addq	%r11, %r8
     386:      	pshufd	$0xee, %xmm11, %xmm1    # xmm1 = xmm11[2,3,2,3]
     38c:      	movd	%xmm1, %r14d
     391:      	pshufd	$0xee, %xmm10, %xmm1    # xmm1 = xmm10[2,3,2,3]
     397:      	movd	%xmm1, %edi
     39b:      	pshufd	$0xee, %xmm9, %xmm1     # xmm1 = xmm9[2,3,2,3]
     3a1:      	movd	%xmm1, %eax
     3a5:      	movl	%r13d, %r11d
     3a8:      	nopl	(%rax,%rax)
     3b0:      	movl	%r14d, %ecx
     3b3:      	imull	%ecx, %ecx
     3b6:      	movl	%edi, %r15d
     3b9:      	imull	%r15d, %r15d
     3bd:      	leal	(%r15,%rcx), %ebx
     3c1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     3c7:      	jg	0x405 <_CMandelbrotRows.Main+0x405>
     3c9:      	subl	%r15d, %ecx
     3cc:      	leal	0xfff(%rcx), %ebx
     3d2:      	testl	%ecx, %ecx
     3d4:      	cmovnsl	%ecx, %ebx
     3d7:      	sarl	$0xc, %ebx
     3da:      	addl	%eax, %ebx
     3dc:      	imull	%edi, %r14d
     3e0:      	leal	0xfff(,%r14,2), %edi
     3e8:      	movl	%r14d, %ecx
     3eb:      	addl	%r14d, %ecx
     3ee:      	cmovnsl	%ecx, %edi
     3f1:      	sarl	$0xc, %edi
     3f4:      	addl	%r10d, %edi
     3f7:      	incl	%r11d
     3fa:      	movl	%ebx, %r14d
     3fd:      	cmpl	%r9d, %r11d
     400:      	jl	0x3b0 <_CMandelbrotRows.Main+0x3b0>
     402:      	movl	%esi, %r11d
     405:      	leal	0x2(%rdx), %eax
     408:      	imull	%r12d, %eax
     40c:      	incl	%eax
     40e:      	movslq	%r11d, %rcx
     411:      	movslq	%eax, %r11
     414:      	imulq	%rcx, %r11
     418:      	addq	%r8, %r11
     41b:      	pshufd	$0x55, %xmm11, %xmm1    # xmm1 = xmm11[1,1,1,1]
     421:      	movd	%xmm1, %r14d
     426:      	pshufd	$0x55, %xmm10, %xmm1    # xmm1 = xmm10[1,1,1,1]
     42c:      	movd	%xmm1, %edi
     430:      	pshufd	$0x55, %xmm9, %xmm1     # xmm1 = xmm9[1,1,1,1]
     436:      	movd	%xmm1, %eax
     43a:      	movl	%r13d, %r8d
     43d:      	nopl	(%rax)
     440:      	movl	%r14d, %ecx
     443:      	imull	%ecx, %ecx
     446:      	movl	%edi, %r15d
     449:      	imull	%r15d, %r15d
     44d:      	leal	(%r15,%rcx), %ebx
     451:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     457:      	jg	0x495 <_CMandelbrotRows.Main+0x495>
     459:      	subl	%r15d, %ecx
     45c:      	leal	0xfff(%rcx), %ebx
     462:      	testl	%ecx, %ecx
     464:      	cmovnsl	%ecx, %ebx
     467:      	sarl	$0xc, %ebx
     46a:      	addl	%eax, %ebx
     46c:      	imull	%edi, %r14d
     470:      	leal	0xfff(,%r14,2), %edi
     478:      	movl	%r14d, %ecx
     47b:      	addl	%r14d, %ecx
     47e:      	cmovnsl	%ecx, %edi
     481:      	sarl	$0xc, %edi
     484:      	addl	%r10d, %edi
     487:      	incl	%r8d
     48a:      	movl	%ebx, %r14d
     48d:      	cmpl	%r9d, %r8d
     490:      	jl	0x440 <_CMandelbrotRows.Main+0x440>
     492:      	movl	%esi, %r8d
     495:      	leal	0x3(%rdx), %eax
     498:      	imull	%r12d, %eax
     49c:      	incl	%eax
     49e:      	movslq	%r8d, %rcx
     4a1:      	movslq	%eax, %r8
     4a4:      	imulq	%rcx, %r8
     4a8:      	addq	%r11, %r8
     4ab:      	movd	%xmm11, %r11d
     4b0:      	movd	%xmm10, %edi
     4b5:      	movd	%xmm9, %eax
     4ba:      	nopw	(%rax,%rax)
     4c0:      	movl	%r11d, %ecx
     4c3:      	imull	%ecx, %ecx
     4c6:      	movl	%edi, %r14d
     4c9:      	imull	%r14d, %r14d
     4cd:      	leal	(%r14,%rcx), %ebx
     4d1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     4d7:      	jg	0x515 <_CMandelbrotRows.Main+0x515>
     4d9:      	subl	%r14d, %ecx
     4dc:      	leal	0xfff(%rcx), %ebx
     4e2:      	testl	%ecx, %ecx
     4e4:      	cmovnsl	%ecx, %ebx
     4e7:      	sarl	$0xc, %ebx
     4ea:      	addl	%eax, %ebx
     4ec:      	imull	%edi, %r11d
     4f0:      	leal	0xfff(,%r11,2), %edi
     4f8:      	movl	%r11d, %ecx
     4fb:      	addl	%r11d, %ecx
     4fe:      	cmovnsl	%ecx, %edi
     501:      	sarl	$0xc, %edi
     504:      	addl	%r10d, %edi
     507:      	incl	%r13d
     50a:      	movl	%ebx, %r11d
     50d:      	cmpl	%r9d, %r13d
     510:      	jl	0x4c0 <_CMandelbrotRows.Main+0x4c0>
     512:      	movl	%esi, %r13d
     515:      	movslq	%r13d, %rax
     518:      	movl	-0x28(%rsp), %ebx
     51c:      	jmp	0x12b <_CMandelbrotRows.Main+0x12b>
     521:      	nopw	%cs:(%rax,%rax)
     530:      	xorl	%edx, %edx
     532:      	cmpl	-0x20(%rsp), %edx
     536:      	jge	0x80 <_CMandelbrotRows.Main+0x80>
     53c:      	testl	%r9d, %r9d
     53f:      	jle	0x80 <_CMandelbrotRows.Main+0x80>
     545:      	movq	-0x18(%rsp), %rsi
     54a:      	imulq	$0x78787879, %rsi, %rax # imm = 0x78787879
     551:      	movq	%rax, %rcx
     554:      	shrq	$0x3f, %rcx
     558:      	sarq	$0x23, %rax
     55c:      	addl	%ecx, %eax
     55e:      	movl	%eax, %ecx
     560:      	shll	$0x4, %ecx
     563:      	addl	%eax, %ecx
     565:      	negl	%ecx
     567:      	leal	(%rsi,%rcx), %r8d
     56b:      	incl	%r8d
     56e:      	movl	%edx, %r12d
     571:      	jmp	0x5a5 <_CMandelbrotRows.Main+0x5a5>
     573:      	nopw	%cs:(%rax,%rax)
     580:      	movl	%r9d, %edx
     583:      	incq	%r12
     586:      	movl	%r8d, %eax
     589:      	imull	%r12d, %eax
     58d:      	incl	%eax
     58f:      	movl	%edx, %ecx
     591:      	cltq
     593:      	imulq	%rcx, %rax
     597:      	addq	%rax, %r11
     59a:      	cmpq	-0x8(%rsp), %r12
     59f:      	je	0x80 <_CMandelbrotRows.Main+0x80>
     5a5:      	movl	%r12d, %eax
     5a8:      	shll	$0xc, %eax
     5ab:      	leal	(%rax,%rax,2), %eax
     5ae:      	cltd
     5af:      	idivl	-0x24(%rsp)
     5b3:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     5b8:      	xorl	%edi, %edi
     5ba:      	xorl	%esi, %esi
     5bc:      	xorl	%edx, %edx
     5be:      	nop
     5c0:      	movl	%edi, %r14d
     5c3:      	imull	%r14d, %r14d
     5c7:      	movl	%esi, %ecx
     5c9:      	imull	%ecx, %ecx
     5cc:      	leal	(%rcx,%r14), %ebp
     5d0:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     5d6:      	jg	0x583 <_CMandelbrotRows.Main+0x583>
     5d8:      	subl	%ecx, %r14d
     5db:      	leal	0xfff(%r14), %ecx
     5e2:      	testl	%r14d, %r14d
     5e5:      	cmovnsl	%r14d, %ecx
     5e9:      	sarl	$0xc, %ecx
     5ec:      	addl	%eax, %ecx
     5ee:      	imull	%esi, %edi
     5f1:      	leal	0xfff(,%rdi,2), %esi
     5f8:      	addl	%edi, %edi
     5fa:      	cmovnsl	%edi, %esi
     5fd:      	sarl	$0xc, %esi
     600:      	addl	%r10d, %esi
     603:      	incl	%edx
     605:      	movl	%ecx, %edi
     607:      	cmpl	%edx, %r9d
     60a:      	jne	0x5c0 <_CMandelbrotRows.Main+0x5c0>
     60c:      	jmp	0x580 <_CMandelbrotRows.Main+0x580>
     611:      	xorl	%r11d, %r11d
     614:      	movq	%r11, %rax
     617:      	popq	%rbx
     618:      	popq	%r12
     61a:      	popq	%r13
     61c:      	popq	%r14
     61e:      	popq	%r15
     620:      	popq	%rbp
     621:      	retq
