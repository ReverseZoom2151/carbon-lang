
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_Z14MandelbrotRowsiiiii>:
       0:      	pushq	%rbp
       1:      	pushq	%r15
       3:      	pushq	%r14
       5:      	pushq	%r13
       7:      	pushq	%r12
       9:      	pushq	%rbx
       a:      	movl	%r8d, -0x44(%rsp)
       f:      	cmpl	%r8d, %ecx
      12:      	jge	0x457 <_Z14MandelbrotRowsiiiii+0x457>
      18:      	movl	%edx, %ebx
      1a:      	decl	%esi
      1c:      	leal	-0x2(%rdi), %eax
      1f:      	leal	-0x1(%rdi), %edx
      22:      	cltq
      24:      	movq	%rax, -0x10(%rsp)
      29:      	movq	%rdi, -0x38(%rsp)
      2e:      	movl	%edi, %eax
      30:      	movq	%rax, -0x18(%rsp)
      35:      	movl	%edx, -0x3c(%rsp)
      39:      	movd	%edx, %xmm0
      3d:      	pshufd	$0x0, %xmm0, %xmm1      # xmm1 = xmm0[0,0,0,0]
      42:      	xorl	%r12d, %r12d
      45:      	movd	(%rip), %xmm0           # 0x4d <_Z14MandelbrotRowsiiiii+0x4d>
      4d:      	cvtdq2pd	%xmm1, %xmm1
      51:      	movq	(%rip), %xmm2           # 0x59 <_Z14MandelbrotRowsiiiii+0x59>
      59:      	movl	%esi, -0x48(%rsp)
      5d:      	jmp	0x74 <_Z14MandelbrotRowsiiiii+0x74>
      5f:      	nop
      60:      	movl	-0x40(%rsp), %ecx
      64:      	incl	%ecx
      66:      	cmpl	-0x44(%rsp), %ecx
      6a:      	movl	-0x48(%rsp), %esi
      6e:      	je	0x45a <_Z14MandelbrotRowsiiiii+0x45a>
      74:      	movl	%ecx, %eax
      76:      	shll	$0xa, %eax
      79:      	leal	(%rax,%rax,8), %eax
      7c:      	cltd
      7d:      	idivl	%esi
      7f:      	movl	%eax, %r10d
      82:      	addl	$0xffffee00, %r10d      # imm = 0xFFFFEE00
      89:      	movl	%ecx, -0x40(%rsp)
      8d:      	movslq	%ecx, %rdx
      90:      	movq	-0x38(%rsp), %rcx
      95:      	cmpl	$0x2, %ecx
      98:      	movq	%rdx, -0x20(%rsp)
      9d:      	jge	0xb0 <_Z14MandelbrotRowsiiiii+0xb0>
      9f:      	xorl	%edx, %edx
      a1:      	jmp	0x375 <_Z14MandelbrotRowsiiiii+0x375>
      a6:      	nopw	%cs:(%rax,%rax)
      b0:      	imulq	$0x78787879, %rdx, %rax # imm = 0x78787879
      b7:      	movq	%rax, %rcx
      ba:      	shrq	$0x3f, %rcx
      be:      	sarq	$0x23, %rax
      c2:      	addl	%ecx, %eax
      c4:      	movl	%eax, %ecx
      c6:      	shll	$0x4, %ecx
      c9:      	addl	%eax, %ecx
      cb:      	movl	%edx, %eax
      cd:      	subl	%ecx, %eax
      cf:      	negl	%ecx
      d1:      	addl	%edx, %ecx
      d3:      	incl	%ecx
      d5:      	cltq
      d7:      	leaq	0x5(%rax,%rax,2), %rdi
      dc:      	leaq	0x4(,%rax,4), %rax
      e4:      	movq	%rax, -0x8(%rsp)
      e9:      	movslq	%ecx, %rax
      ec:      	movq	%rax, -0x30(%rsp)
      f1:      	movd	%r10d, %xmm3
      f6:      	pshufd	$0x0, %xmm3, %xmm3      # xmm3 = xmm3[0,0,0,0]
      fb:      	xorl	%edx, %edx
      fd:      	jmp	0x12b <_Z14MandelbrotRowsiiiii+0x12b>
      ff:      	nop
     100:      	movl	%ebx, %r14d
     103:      	movq	-0x28(%rsp), %r12
     108:      	movq	-0x50(%rsp), %rdi
     10d:      	movl	%r14d, %eax
     110:      	imulq	%rdi, %rax
     114:      	addq	%rax, %r12
     117:      	addq	$0x2, %rdx
     11b:      	addq	-0x8(%rsp), %rdi
     120:      	cmpq	-0x10(%rsp), %rdx
     125:      	jg	0x370 <_Z14MandelbrotRowsiiiii+0x370>
     12b:      	movl	%edx, %eax
     12d:      	shll	$0xc, %eax
     130:      	leal	(%rax,%rax,2), %eax
     133:      	movd	%eax, %xmm4
     137:      	pshufd	$0x0, %xmm4, %xmm4      # xmm4 = xmm4[0,0,0,0]
     13c:      	paddd	%xmm0, %xmm4
     140:      	cvtdq2pd	%xmm4, %xmm4
     144:      	divpd	%xmm1, %xmm4
     148:      	cvttpd2dq	%xmm4, %xmm4
     14c:      	shufpd	$0x2, %xmm3, %xmm4      # xmm4 = xmm4[0],xmm3[1]
     151:      	paddd	%xmm2, %xmm4
     155:      	testl	%ebx, %ebx
     157:      	movq	%rdi, -0x50(%rsp)
     15c:      	jle	0x230 <_Z14MandelbrotRowsiiiii+0x230>
     162:      	movq	%r12, -0x28(%rsp)
     167:      	pxor	%xmm5, %xmm5
     16b:      	xorl	%r14d, %r14d
     16e:      	nop
     170:      	pshufd	$0x55, %xmm5, %xmm6     # xmm6 = xmm5[1,1,1,1]
     175:      	movd	%xmm6, %ebp
     179:      	movl	%ebp, %ecx
     17b:      	imull	%ecx, %ecx
     17e:      	pshufd	$0xff, %xmm5, %xmm6     # xmm6 = xmm5[3,3,3,3]
     183:      	movd	%xmm6, %r8d
     188:      	movl	%r8d, %r9d
     18b:      	imull	%r9d, %r9d
     18f:      	movl	$0x4000000, %r13d       # imm = 0x4000000
     195:      	subl	%ecx, %r13d
     198:      	subl	%r9d, %r13d
     19b:      	movd	%xmm5, %eax
     19f:      	movl	%eax, %r15d
     1a2:      	imull	%r15d, %r15d
     1a6:      	pshufd	$0xee, %xmm5, %xmm7     # xmm7 = xmm5[2,3,2,3]
     1ab:      	movd	%xmm7, %esi
     1af:      	movl	%esi, %edi
     1b1:      	imull	%edi, %edi
     1b4:      	movl	$0x4000000, %r12d       # imm = 0x4000000
     1ba:      	subl	%r15d, %r12d
     1bd:      	subl	%edi, %r12d
     1c0:      	orl	%r13d, %r12d
     1c3:      	js	0x250 <_Z14MandelbrotRowsiiiii+0x250>
     1c9:      	subl	%r9d, %ecx
     1cc:      	subl	%edi, %r15d
     1cf:      	movd	%ecx, %xmm8
     1d4:      	movd	%r15d, %xmm9
     1d9:      	punpckldq	%xmm8, %xmm9    # xmm9 = xmm9[0],xmm8[0],xmm9[1],xmm8[1]
     1de:      	pshufd	$0xf5, %xmm5, %xmm8     # xmm8 = xmm5[1,1,3,3]
     1e4:      	pmuludq	%xmm6, %xmm8
     1e9:      	pmuludq	%xmm5, %xmm7
     1ed:      	punpckldq	%xmm8, %xmm7    # xmm7 = xmm7[0],xmm8[0],xmm7[1],xmm8[1]
     1f2:      	paddd	%xmm7, %xmm7
     1f6:      	punpcklqdq	%xmm7, %xmm9    # xmm9 = xmm9[0],xmm7[0]
     1fb:      	movdqa	%xmm9, %xmm5
     200:      	psrad	$0x1f, %xmm5
     205:      	psrld	$0x14, %xmm5
     20a:      	paddd	%xmm9, %xmm5
     20f:      	psrad	$0xc, %xmm5
     214:      	paddd	%xmm4, %xmm5
     218:      	incl	%r14d
     21b:      	cmpl	%r14d, %ebx
     21e:      	jne	0x170 <_Z14MandelbrotRowsiiiii+0x170>
     224:      	jmp	0x100 <_Z14MandelbrotRowsiiiii+0x100>
     229:      	nopl	(%rax)
     230:      	xorl	%eax, %eax
     232:      	xorl	%ebp, %ebp
     234:      	xorl	%esi, %esi
     236:      	xorl	%r8d, %r8d
     239:      	xorl	%r14d, %r14d
     23c:      	cmpl	%ebx, %r14d
     23f:      	jge	0x10d <_Z14MandelbrotRowsiiiii+0x10d>
     245:      	jmp	0x263 <_Z14MandelbrotRowsiiiii+0x263>
     247:      	nopw	(%rax,%rax)
     250:      	movq	-0x28(%rsp), %r12
     255:      	movq	-0x50(%rsp), %rdi
     25a:      	cmpl	%ebx, %r14d
     25d:      	jge	0x10d <_Z14MandelbrotRowsiiiii+0x10d>
     263:      	leaq	0x1(%rdx), %rcx
     267:      	pshufd	$0x55, %xmm4, %xmm5     # xmm5 = xmm4[1,1,1,1]
     26c:      	movd	%xmm5, %r15d
     271:      	movl	%r14d, %r9d
     274:      	nopw	%cs:(%rax,%rax)
     280:      	movl	%ebp, %edi
     282:      	imull	%edi, %edi
     285:      	movl	%r8d, %r13d
     288:      	imull	%r13d, %r13d
     28c:      	leal	(%rdi,%r13), %r11d
     290:      	cmpl	$0x4000000, %r11d       # imm = 0x4000000
     297:      	ja	0x2d9 <_Z14MandelbrotRowsiiiii+0x2d9>
     299:      	subl	%r13d, %edi
     29c:      	leal	0xfff(%rdi), %r11d
     2a3:      	testl	%edi, %edi
     2a5:      	cmovnsl	%edi, %r11d
     2a9:      	sarl	$0xc, %r11d
     2ad:      	addl	%r15d, %r11d
     2b0:      	imull	%r8d, %ebp
     2b4:      	leal	0xfff(,%rbp,2), %r8d
     2bc:      	movl	%ebp, %edi
     2be:      	addl	%ebp, %edi
     2c0:      	cmovnsl	%edi, %r8d
     2c4:      	sarl	$0xc, %r8d
     2c8:      	addl	%r10d, %r8d
     2cb:      	incl	%r9d
     2ce:      	movl	%r11d, %ebp
     2d1:      	cmpl	%r9d, %ebx
     2d4:      	jne	0x280 <_Z14MandelbrotRowsiiiii+0x280>
     2d6:      	movl	%ebx, %r9d
     2d9:      	imulq	-0x30(%rsp), %rcx
     2df:      	incq	%rcx
     2e2:      	movslq	%r9d, %rdi
     2e5:      	imulq	%rcx, %rdi
     2e9:      	addq	%r12, %rdi
     2ec:      	movd	%xmm4, %ecx
     2f0:      	movl	%eax, %r8d
     2f3:      	imull	%r8d, %r8d
     2f7:      	movl	%esi, %r9d
     2fa:      	imull	%r9d, %r9d
     2fe:      	leal	(%r9,%r8), %r11d
     302:      	cmpl	$0x4000000, %r11d       # imm = 0x4000000
     309:      	ja	0x346 <_Z14MandelbrotRowsiiiii+0x346>
     30b:      	subl	%r9d, %r8d
     30e:      	leal	0xfff(%r8), %r9d
     315:      	testl	%r8d, %r8d
     318:      	cmovnsl	%r8d, %r9d
     31c:      	sarl	$0xc, %r9d
     320:      	addl	%ecx, %r9d
     323:      	imull	%esi, %eax
     326:      	leal	0xfff(,%rax,2), %esi
     32d:      	addl	%eax, %eax
     32f:      	cmovnsl	%eax, %esi
     332:      	sarl	$0xc, %esi
     335:      	addl	%r10d, %esi
     338:      	incl	%r14d
     33b:      	movl	%r9d, %eax
     33e:      	cmpl	%r14d, %ebx
     341:      	jne	0x2f0 <_Z14MandelbrotRowsiiiii+0x2f0>
     343:      	movl	%ebx, %r14d
     346:      	leaq	0x2(%rdx), %rax
     34a:      	imulq	-0x30(%rsp), %rax
     350:      	incq	%rax
     353:      	movslq	%r14d, %r12
     356:      	imulq	%rax, %r12
     35a:      	addq	%rdi, %r12
     35d:      	movq	-0x50(%rsp), %rdi
     362:      	jmp	0x117 <_Z14MandelbrotRowsiiiii+0x117>
     367:      	nopw	(%rax,%rax)
     370:      	movq	-0x38(%rsp), %rcx
     375:      	testl	%ebx, %ebx
     377:      	setle	%al
     37a:      	cmpl	%ecx, %edx
     37c:      	setge	%cl
     37f:      	orb	%al, %cl
     381:      	jne	0x60 <_Z14MandelbrotRowsiiiii+0x60>
     387:      	movq	-0x20(%rsp), %rsi
     38c:      	imulq	$0x78787879, %rsi, %rax # imm = 0x78787879
     393:      	movq	%rax, %rcx
     396:      	shrq	$0x3f, %rcx
     39a:      	sarq	$0x23, %rax
     39e:      	addl	%ecx, %eax
     3a0:      	movl	%eax, %ecx
     3a2:      	shll	$0x4, %ecx
     3a5:      	addl	%eax, %ecx
     3a7:      	negl	%ecx
     3a9:      	leal	(%rsi,%rcx), %eax
     3ac:      	incl	%eax
     3ae:      	movl	%edx, %esi
     3b0:      	movslq	%eax, %rdi
     3b3:      	jmp	0x3e3 <_Z14MandelbrotRowsiiiii+0x3e3>
     3b5:      	nopw	%cs:(%rax,%rax)
     3c0:      	movl	%ebx, %ecx
     3c2:      	incq	%rsi
     3c5:      	movq	%rsi, %rax
     3c8:      	imulq	%rdi, %rax
     3cc:      	incq	%rax
     3cf:      	movl	%ecx, %ecx
     3d1:      	imulq	%rax, %rcx
     3d5:      	addq	%rcx, %r12
     3d8:      	cmpq	-0x18(%rsp), %rsi
     3dd:      	je	0x60 <_Z14MandelbrotRowsiiiii+0x60>
     3e3:      	movl	%esi, %eax
     3e5:      	shll	$0xc, %eax
     3e8:      	leal	(%rax,%rax,2), %eax
     3eb:      	cltd
     3ec:      	idivl	-0x3c(%rsp)
     3f0:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     3f5:      	xorl	%r8d, %r8d
     3f8:      	xorl	%edx, %edx
     3fa:      	xorl	%ecx, %ecx
     3fc:      	nopl	(%rax)
     400:      	movl	%r8d, %r9d
     403:      	imull	%r9d, %r9d
     407:      	movl	%edx, %r14d
     40a:      	imull	%r14d, %r14d
     40e:      	leal	(%r14,%r9), %ebp
     412:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     418:      	ja	0x3c2 <_Z14MandelbrotRowsiiiii+0x3c2>
     41a:      	subl	%r14d, %r9d
     41d:      	leal	0xfff(%r9), %ebp
     424:      	testl	%r9d, %r9d
     427:      	cmovnsl	%r9d, %ebp
     42b:      	sarl	$0xc, %ebp
     42e:      	addl	%eax, %ebp
     430:      	imull	%edx, %r8d
     434:      	leal	0xfff(,%r8,2), %edx
     43c:      	addl	%r8d, %r8d
     43f:      	cmovnsl	%r8d, %edx
     443:      	sarl	$0xc, %edx
     446:      	addl	%r10d, %edx
     449:      	incl	%ecx
     44b:      	movl	%ebp, %r8d
     44e:      	cmpl	%ecx, %ebx
     450:      	jne	0x400 <_Z14MandelbrotRowsiiiii+0x400>
     452:      	jmp	0x3c0 <_Z14MandelbrotRowsiiiii+0x3c0>
     457:      	xorl	%r12d, %r12d
     45a:      	movq	%r12, %rax
     45d:      	popq	%rbx
     45e:      	popq	%r12
     460:      	popq	%r13
     462:      	popq	%r14
     464:      	popq	%r15
     466:      	popq	%rbp
     467:      	retq
