
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_Z14MandelbrotRowsiiiii>:
       0:      	cmpl	%r8d, %ecx
       3:      	jge	0x416 <_Z14MandelbrotRowsiiiii+0x416>
       9:      	pushq	%rbp
       a:      	pushq	%r15
       c:      	pushq	%r14
       e:      	pushq	%r13
      10:      	pushq	%r12
      12:      	pushq	%rbx
      13:      	movl	%edx, %r14d
      16:      	decl	%esi
      18:      	leal	-0x2(%rdi), %eax
      1b:      	leal	-0x1(%rdi), %ebp
      1e:      	cltq
      20:      	movq	%rax, -0x20(%rsp)
      25:      	movl	%edi, %eax
      27:      	movq	%rax, -0x8(%rsp)
      2c:      	vmovd	%ebp, %xmm0
      30:      	vpbroadcastd	%xmm0, %xmm2
      35:      	vpbroadcastd	(%rip), %xmm0   # 0x3e <_Z14MandelbrotRowsiiiii+0x3e>
      3e:      	xorl	%r11d, %r11d
      41:      	vmovd	(%rip), %xmm1           # 0x49 <_Z14MandelbrotRowsiiiii+0x49>
      49:      	vcvtdq2pd	%xmm2, %xmm2
      4d:      	vmovq	(%rip), %xmm3           # 0x55 <_Z14MandelbrotRowsiiiii+0x55>
      55:      	vpbroadcastd	(%rip), %xmm4   # 0x5e <_Z14MandelbrotRowsiiiii+0x5e>
      5e:      	vmovdqa	(%rip), %xmm5           # 0x66 <_Z14MandelbrotRowsiiiii+0x66>
      66:      	movq	%rdi, -0x28(%rsp)
      6b:      	movl	%r8d, -0x38(%rsp)
      70:      	movl	%esi, -0x30(%rsp)
      74:      	movl	%ebp, -0x2c(%rsp)
      78:      	jmp	0x94 <_Z14MandelbrotRowsiiiii+0x94>
      7a:      	nopw	(%rax,%rax)
      80:      	incl	%ecx
      82:      	cmpl	%r8d, %ecx
      85:      	movl	-0x30(%rsp), %esi
      89:      	movq	-0x28(%rsp), %rdi
      8e:      	je	0x41d <_Z14MandelbrotRowsiiiii+0x41d>
      94:      	movl	%ecx, %eax
      96:      	shll	$0xa, %eax
      99:      	leal	(%rax,%rax,8), %eax
      9c:      	cltd
      9d:      	idivl	%esi
      9f:      	movl	%eax, %r10d
      a2:      	addl	$0xffffee00, %r10d      # imm = 0xFFFFEE00
      a9:      	movslq	%ecx, %r9
      ac:      	cmpl	$0x2, %edi
      af:      	jge	0xc0 <_Z14MandelbrotRowsiiiii+0xc0>
      b1:      	xorl	%edx, %edx
      b3:      	jmp	0x333 <_Z14MandelbrotRowsiiiii+0x333>
      b8:      	nopl	(%rax,%rax)
      c0:      	movl	%ecx, -0x34(%rsp)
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
      f0:      	cltq
      f2:      	leaq	0x5(%rax,%rax,2), %r12
      f7:      	leaq	0x4(,%rax,4), %rsi
      ff:      	movslq	%ecx, %r13
     102:      	vmovd	%r10d, %xmm6
     107:      	vpbroadcastd	%xmm6, %xmm6
     10c:      	xorl	%edx, %edx
     10e:      	movq	-0x20(%rsp), %rcx
     113:      	movq	%rsi, -0x10(%rsp)
     118:      	jmp	0x13d <_Z14MandelbrotRowsiiiii+0x13d>
     11a:      	nopw	(%rax,%rax)
     120:      	movl	%r14d, %r9d
     123:      	movl	%r9d, %eax
     126:      	imulq	%r12, %rax
     12a:      	addq	%rax, %r11
     12d:      	addq	$0x2, %rdx
     131:      	addq	%rsi, %r12
     134:      	cmpq	%rcx, %rdx
     137:      	jg	0x320 <_Z14MandelbrotRowsiiiii+0x320>
     13d:      	vmovd	%edx, %xmm7
     141:      	vpbroadcastd	%xmm7, %xmm7
     146:      	vpmulld	%xmm0, %xmm7, %xmm7
     14b:      	vpaddd	%xmm1, %xmm7, %xmm7
     14f:      	vcvtdq2pd	%xmm7, %xmm7
     153:      	vdivpd	%xmm2, %xmm7, %xmm7
     157:      	vcvttpd2dq	%xmm7, %xmm7
     15b:      	vblendpd	$0x2, %xmm6, %xmm7, %xmm7 # xmm7 = xmm7[0],xmm6[1]
     161:      	vpaddd	%xmm3, %xmm7, %xmm7
     165:      	testl	%r14d, %r14d
     168:      	jle	0x1f0 <_Z14MandelbrotRowsiiiii+0x1f0>
     16e:      	vpxor	%xmm8, %xmm8, %xmm8
     173:      	xorl	%r9d, %r9d
     176:      	nopw	%cs:(%rax,%rax)
     180:      	vpmulld	%xmm8, %xmm8, %xmm10
     185:      	vpshufd	$0xee, %xmm10, %xmm9    # xmm9 = xmm10[2,3,2,3]
     18b:      	vpaddd	%xmm9, %xmm10, %xmm11
     190:      	vpsubd	%xmm11, %xmm4, %xmm11
     195:      	vpshufd	$0x55, %xmm11, %xmm12   # xmm12 = xmm11[1,1,1,1]
     19b:      	vpmaxud	%xmm12, %xmm11, %xmm11
     1a0:      	vmovd	%xmm11, %eax
     1a4:      	testl	%eax, %eax
     1a6:      	js	0x1f8 <_Z14MandelbrotRowsiiiii+0x1f8>
     1a8:      	vpunpcklqdq	%xmm8, %xmm10, %xmm10 # xmm10 = xmm10[0],xmm8[0]
     1ad:      	vpsllvd	%xmm5, %xmm10, %xmm10
     1b2:      	vpsubd	%xmm9, %xmm10, %xmm9
     1b7:      	vpmulld	%xmm8, %xmm10, %xmm8
     1bc:      	vpblendd	$0xc, %xmm8, %xmm9, %xmm8 # xmm8 = xmm9[0,1],xmm8[2,3]
     1c2:      	vpsrad	$0x1f, %xmm8, %xmm9
     1c8:      	vpsrld	$0x14, %xmm9, %xmm9
     1ce:      	vpaddd	%xmm9, %xmm8, %xmm8
     1d3:      	vpsrad	$0xc, %xmm8, %xmm8
     1d9:      	vpaddd	%xmm7, %xmm8, %xmm8
     1dd:      	incl	%r9d
     1e0:      	cmpl	%r9d, %r14d
     1e3:      	jne	0x180 <_Z14MandelbrotRowsiiiii+0x180>
     1e5:      	jmp	0x120 <_Z14MandelbrotRowsiiiii+0x120>
     1ea:      	nopw	(%rax,%rax)
     1f0:      	xorl	%r9d, %r9d
     1f3:      	vpxor	%xmm8, %xmm8, %xmm8
     1f8:      	cmpl	%r14d, %r9d
     1fb:      	jge	0x123 <_Z14MandelbrotRowsiiiii+0x123>
     201:      	vpextrd	$0x3, %xmm8, %r8d
     207:      	vpextrd	$0x1, %xmm8, %ebx
     20d:      	leaq	0x1(%rdx), %rsi
     211:      	vpextrd	$0x1, %xmm7, %edi
     217:      	movl	%r9d, %eax
     21a:      	nopw	(%rax,%rax)
     220:      	movl	%ebx, %ecx
     222:      	imull	%ecx, %ecx
     225:      	movl	%r8d, %r15d
     228:      	imull	%r15d, %r15d
     22c:      	leal	(%r15,%rcx), %ebp
     230:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     236:      	ja	0x272 <_Z14MandelbrotRowsiiiii+0x272>
     238:      	subl	%r15d, %ecx
     23b:      	leal	0xfff(%rcx), %ebp
     241:      	testl	%ecx, %ecx
     243:      	cmovnsl	%ecx, %ebp
     246:      	sarl	$0xc, %ebp
     249:      	addl	%edi, %ebp
     24b:      	imull	%r8d, %ebx
     24f:      	leal	0xfff(,%rbx,2), %r8d
     257:      	movl	%ebx, %ecx
     259:      	addl	%ebx, %ecx
     25b:      	cmovnsl	%ecx, %r8d
     25f:      	sarl	$0xc, %r8d
     263:      	addl	%r10d, %r8d
     266:      	incl	%eax
     268:      	movl	%ebp, %ebx
     26a:      	cmpl	%eax, %r14d
     26d:      	jne	0x220 <_Z14MandelbrotRowsiiiii+0x220>
     26f:      	movl	%r14d, %eax
     272:      	imulq	%r13, %rsi
     276:      	incq	%rsi
     279:      	cltq
     27b:      	imulq	%rsi, %rax
     27f:      	addq	%r11, %rax
     282:      	vmovd	%xmm8, %ecx
     286:      	vpextrd	$0x2, %xmm8, %edi
     28c:      	vmovd	%xmm7, %esi
     290:      	movl	-0x2c(%rsp), %ebp
     294:      	nopw	%cs:(%rax,%rax)
     2a0:      	movl	%ecx, %r8d
     2a3:      	imull	%r8d, %r8d
     2a7:      	movl	%edi, %r11d
     2aa:      	imull	%r11d, %r11d
     2ae:      	leal	(%r11,%r8), %ebx
     2b2:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     2b8:      	ja	0x2f5 <_Z14MandelbrotRowsiiiii+0x2f5>
     2ba:      	subl	%r11d, %r8d
     2bd:      	leal	0xfff(%r8), %r11d
     2c4:      	testl	%r8d, %r8d
     2c7:      	cmovnsl	%r8d, %r11d
     2cb:      	sarl	$0xc, %r11d
     2cf:      	addl	%esi, %r11d
     2d2:      	imull	%edi, %ecx
     2d5:      	leal	0xfff(,%rcx,2), %edi
     2dc:      	addl	%ecx, %ecx
     2de:      	cmovnsl	%ecx, %edi
     2e1:      	sarl	$0xc, %edi
     2e4:      	addl	%r10d, %edi
     2e7:      	incl	%r9d
     2ea:      	movl	%r11d, %ecx
     2ed:      	cmpl	%r9d, %r14d
     2f0:      	jne	0x2a0 <_Z14MandelbrotRowsiiiii+0x2a0>
     2f2:      	movl	%r14d, %r9d
     2f5:      	leaq	0x2(%rdx), %rcx
     2f9:      	imulq	%r13, %rcx
     2fd:      	incq	%rcx
     300:      	movslq	%r9d, %r11
     303:      	imulq	%rcx, %r11
     307:      	addq	%rax, %r11
     30a:      	movq	-0x20(%rsp), %rcx
     30f:      	movq	-0x10(%rsp), %rsi
     314:      	jmp	0x12d <_Z14MandelbrotRowsiiiii+0x12d>
     319:      	nopl	(%rax)
     320:      	movl	-0x38(%rsp), %r8d
     325:      	movl	-0x34(%rsp), %ecx
     329:      	movq	-0x28(%rsp), %rdi
     32e:      	movq	-0x18(%rsp), %r9
     333:      	testl	%r14d, %r14d
     336:      	setle	%al
     339:      	cmpl	%edi, %edx
     33b:      	setge	%sil
     33f:      	orb	%al, %sil
     342:      	jne	0x80 <_Z14MandelbrotRowsiiiii+0x80>
     348:      	imulq	$0x78787879, %r9, %rax  # imm = 0x78787879
     34f:      	movq	%rax, %rsi
     352:      	shrq	$0x3f, %rsi
     356:      	sarq	$0x23, %rax
     35a:      	addl	%esi, %eax
     35c:      	movl	%eax, %esi
     35e:      	shll	$0x4, %esi
     361:      	addl	%eax, %esi
     363:      	negl	%esi
     365:      	leal	(%r9,%rsi), %eax
     369:      	incl	%eax
     36b:      	movl	%edx, %r9d
     36e:      	movslq	%eax, %r12
     371:      	jmp	0x3a4 <_Z14MandelbrotRowsiiiii+0x3a4>
     373:      	nopw	%cs:(%rax,%rax)
     380:      	movl	%r14d, %edx
     383:      	incq	%r9
     386:      	movq	%r9, %rax
     389:      	imulq	%r12, %rax
     38d:      	incq	%rax
     390:      	movl	%edx, %edx
     392:      	imulq	%rax, %rdx
     396:      	addq	%rdx, %r11
     399:      	cmpq	-0x8(%rsp), %r9
     39e:      	je	0x80 <_Z14MandelbrotRowsiiiii+0x80>
     3a4:      	movl	%r9d, %eax
     3a7:      	shll	$0xc, %eax
     3aa:      	leal	(%rax,%rax,2), %eax
     3ad:      	cltd
     3ae:      	idivl	%ebp
     3b0:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     3b5:      	xorl	%r13d, %r13d
     3b8:      	xorl	%esi, %esi
     3ba:      	xorl	%edx, %edx
     3bc:      	nopl	(%rax)
     3c0:      	movl	%r13d, %edi
     3c3:      	imull	%edi, %edi
     3c6:      	movl	%esi, %r15d
     3c9:      	imull	%r15d, %r15d
     3cd:      	leal	(%r15,%rdi), %ebx
     3d1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     3d7:      	ja	0x383 <_Z14MandelbrotRowsiiiii+0x383>
     3d9:      	subl	%r15d, %edi
     3dc:      	leal	0xfff(%rdi), %ebx
     3e2:      	testl	%edi, %edi
     3e4:      	cmovnsl	%edi, %ebx
     3e7:      	sarl	$0xc, %ebx
     3ea:      	addl	%eax, %ebx
     3ec:      	imull	%esi, %r13d
     3f0:      	leal	0xfff(,%r13,2), %esi
     3f8:      	movl	%r13d, %edi
     3fb:      	addl	%r13d, %edi
     3fe:      	cmovnsl	%edi, %esi
     401:      	sarl	$0xc, %esi
     404:      	addl	%r10d, %esi
     407:      	incl	%edx
     409:      	movl	%ebx, %r13d
     40c:      	cmpl	%edx, %r14d
     40f:      	jne	0x3c0 <_Z14MandelbrotRowsiiiii+0x3c0>
     411:      	jmp	0x380 <_Z14MandelbrotRowsiiiii+0x380>
     416:      	xorl	%r11d, %r11d
     419:      	movq	%r11, %rax
     41c:      	retq
     41d:      	popq	%rbx
     41e:      	popq	%r12
     420:      	popq	%r13
     422:      	popq	%r14
     424:      	popq	%r15
     426:      	popq	%rbp
     427:      	movq	%r11, %rax
     42a:      	retq
