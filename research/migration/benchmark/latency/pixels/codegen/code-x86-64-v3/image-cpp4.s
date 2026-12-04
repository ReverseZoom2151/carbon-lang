
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_Z14MandelbrotRowsiiiii>:
       0:      	cmpl	%r8d, %ecx
       3:      	jge	0x536 <_Z14MandelbrotRowsiiiii+0x536>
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
      30:      	vmovd	%edx, %xmm0
      34:      	vpbroadcastd	%xmm0, %xmm2
      39:      	vpbroadcastd	(%rip), %xmm0   # 0x42 <_Z14MandelbrotRowsiiiii+0x42>
      42:      	xorl	%r11d, %r11d
      45:      	vmovdqa	(%rip), %xmm1           # 0x4d <_Z14MandelbrotRowsiiiii+0x4d>
      4d:      	vcvtdq2pd	%xmm2, %ymm2
      51:      	vmovdqa	(%rip), %ymm3           # 0x59 <_Z14MandelbrotRowsiiiii+0x59>
      59:      	vpbroadcastd	(%rip), %xmm4   # 0x62 <_Z14MandelbrotRowsiiiii+0x62>
      62:      	vmovdqa	(%rip), %ymm5           # 0x6a <_Z14MandelbrotRowsiiiii+0x6a>
      6a:      	movq	%rdi, -0x28(%rsp)
      6f:      	movl	%r8d, -0x34(%rsp)
      74:      	movl	%esi, -0x38(%rsp)
      78:      	jmp	0x90 <_Z14MandelbrotRowsiiiii+0x90>
      7a:      	nopw	(%rax,%rax)
      80:      	incl	%ecx
      82:      	cmpl	%r8d, %ecx
      85:      	movq	-0x28(%rsp), %rdi
      8a:      	je	0x53d <_Z14MandelbrotRowsiiiii+0x53d>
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
      af:      	jmp	0x457 <_Z14MandelbrotRowsiiiii+0x457>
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
     10a:      	vmovd	%r10d, %xmm6
     10f:      	vpbroadcastd	%xmm6, %xmm6
     114:      	xorl	%edx, %edx
     116:      	movq	-0x20(%rsp), %rcx
     11b:      	movq	%rsi, -0x10(%rsp)
     120:      	jmp	0x14d <_Z14MandelbrotRowsiiiii+0x14d>
     122:      	nopw	%cs:(%rax,%rax)
     130:      	movl	%r14d, %r9d
     133:      	movl	%r9d, %eax
     136:      	imulq	%r13, %rax
     13a:      	addq	%rax, %r11
     13d:      	addq	$0x4, %rdx
     141:      	addq	%rsi, %r13
     144:      	cmpq	%rcx, %rdx
     147:      	jg	0x440 <_Z14MandelbrotRowsiiiii+0x440>
     14d:      	vmovd	%edx, %xmm7
     151:      	vpbroadcastd	%xmm7, %xmm7
     156:      	vpmulld	%xmm0, %xmm7, %xmm7
     15b:      	vpor	%xmm0, %xmm7, %xmm8
     15f:      	vpblendd	$0x2, %xmm8, %xmm7, %xmm7 # xmm7 = xmm7[0],xmm8[1],xmm7[2,3]
     165:      	vpaddd	%xmm1, %xmm7, %xmm7
     169:      	vcvtdq2pd	%xmm7, %ymm7
     16d:      	vdivpd	%ymm2, %ymm7, %ymm7
     171:      	vcvttpd2dq	%ymm7, %xmm7
     175:      	vinsertf128	$0x1, %xmm6, %ymm7, %ymm7
     17b:      	vpaddd	%ymm3, %ymm7, %ymm7
     17f:      	xorl	%r9d, %r9d
     182:      	vpxor	%xmm8, %xmm8, %xmm8
     187:      	testl	%r14d, %r14d
     18a:      	jle	0x210 <_Z14MandelbrotRowsiiiii+0x210>
     190:      	vpmulld	%xmm8, %xmm8, %xmm10
     195:      	vextracti128	$0x1, %ymm8, %xmm9
     19b:      	vpmulld	%xmm9, %xmm9, %xmm9
     1a0:      	vpaddd	%xmm9, %xmm10, %xmm11
     1a5:      	vpsubd	%xmm11, %xmm4, %xmm11
     1aa:      	vpshufd	$0xee, %xmm11, %xmm12   # xmm12 = xmm11[2,3,2,3]
     1b0:      	vpor	%xmm12, %xmm11, %xmm11
     1b5:      	vpshufd	$0x55, %xmm11, %xmm12   # xmm12 = xmm11[1,1,1,1]
     1bb:      	vpor	%xmm12, %xmm11, %xmm11
     1c0:      	vmovd	%xmm11, %eax
     1c4:      	testl	%eax, %eax
     1c6:      	js	0x210 <_Z14MandelbrotRowsiiiii+0x210>
     1c8:      	vinserti128	$0x1, %xmm8, %ymm10, %ymm10
     1ce:      	vpsllvd	%ymm5, %ymm10, %ymm10
     1d3:      	vpsubd	%ymm9, %ymm10, %ymm9
     1d8:      	vpmulld	%ymm8, %ymm10, %ymm8
     1dd:      	vpblendd	$0xf0, %ymm8, %ymm9, %ymm8 # ymm8 = ymm9[0,1,2,3],ymm8[4,5,6,7]
     1e3:      	vpsrad	$0x1f, %ymm8, %ymm9
     1e9:      	vpsrld	$0x14, %ymm9, %ymm9
     1ef:      	vpaddd	%ymm9, %ymm8, %ymm8
     1f4:      	vpsrad	$0xc, %ymm8, %ymm8
     1fa:      	vpaddd	%ymm7, %ymm8, %ymm8
     1fe:      	incl	%r9d
     201:      	cmpl	%r9d, %r14d
     204:      	jne	0x190 <_Z14MandelbrotRowsiiiii+0x190>
     206:      	jmp	0x130 <_Z14MandelbrotRowsiiiii+0x130>
     20b:      	nopl	(%rax,%rax)
     210:      	cmpl	%r14d, %r9d
     213:      	jge	0x133 <_Z14MandelbrotRowsiiiii+0x133>
     219:      	leaq	0x1(%rdx), %rsi
     21d:      	vextracti128	$0x1, %ymm8, %xmm9
     223:      	vmovd	%xmm9, %r8d
     228:      	vmovd	%xmm8, %ebx
     22c:      	vmovd	%xmm7, %edi
     230:      	movl	%r9d, %eax
     233:      	nopw	%cs:(%rax,%rax)
     240:      	movl	%ebx, %ecx
     242:      	imull	%ecx, %ecx
     245:      	movl	%r8d, %r15d
     248:      	imull	%r15d, %r15d
     24c:      	leal	(%r15,%rcx), %r12d
     250:      	cmpl	$0x4000000, %r12d       # imm = 0x4000000
     257:      	ja	0x298 <_Z14MandelbrotRowsiiiii+0x298>
     259:      	subl	%r15d, %ecx
     25c:      	leal	0xfff(%rcx), %r15d
     263:      	testl	%ecx, %ecx
     265:      	cmovnsl	%ecx, %r15d
     269:      	sarl	$0xc, %r15d
     26d:      	addl	%edi, %r15d
     270:      	imull	%r8d, %ebx
     274:      	leal	0xfff(,%rbx,2), %r8d
     27c:      	movl	%ebx, %ecx
     27e:      	addl	%ebx, %ecx
     280:      	cmovnsl	%ecx, %r8d
     284:      	sarl	$0xc, %r8d
     288:      	addl	%r10d, %r8d
     28b:      	incl	%eax
     28d:      	movl	%r15d, %ebx
     290:      	cmpl	%eax, %r14d
     293:      	jne	0x240 <_Z14MandelbrotRowsiiiii+0x240>
     295:      	movl	%r14d, %eax
     298:      	imulq	%rbp, %rsi
     29c:      	incq	%rsi
     29f:      	cltq
     2a1:      	imulq	%rsi, %rax
     2a5:      	vpextrd	$0x1, %xmm8, %ecx
     2ab:      	vpextrd	$0x1, %xmm9, %r8d
     2b1:      	addq	%r11, %rax
     2b4:      	vpextrd	$0x1, %xmm7, %edi
     2ba:      	movl	%r9d, %esi
     2bd:      	nopl	(%rax)
     2c0:      	movl	%ecx, %r11d
     2c3:      	imull	%r11d, %r11d
     2c7:      	movl	%r8d, %ebx
     2ca:      	imull	%ebx, %ebx
     2cd:      	leal	(%rbx,%r11), %r15d
     2d1:      	cmpl	$0x4000000, %r15d       # imm = 0x4000000
     2d8:      	ja	0x315 <_Z14MandelbrotRowsiiiii+0x315>
     2da:      	subl	%ebx, %r11d
     2dd:      	leal	0xfff(%r11), %ebx
     2e4:      	testl	%r11d, %r11d
     2e7:      	cmovnsl	%r11d, %ebx
     2eb:      	sarl	$0xc, %ebx
     2ee:      	addl	%edi, %ebx
     2f0:      	imull	%r8d, %ecx
     2f4:      	leal	0xfff(,%rcx,2), %r8d
     2fc:      	addl	%ecx, %ecx
     2fe:      	cmovnsl	%ecx, %r8d
     302:      	sarl	$0xc, %r8d
     306:      	addl	%r10d, %r8d
     309:      	incl	%esi
     30b:      	movl	%ebx, %ecx
     30d:      	cmpl	%esi, %r14d
     310:      	jne	0x2c0 <_Z14MandelbrotRowsiiiii+0x2c0>
     312:      	movl	%r14d, %esi
     315:      	leaq	0x2(%rdx), %rcx
     319:      	imulq	%rbp, %rcx
     31d:      	incq	%rcx
     320:      	movslq	%esi, %r11
     323:      	imulq	%rcx, %r11
     327:      	vpextrd	$0x2, %xmm8, %ecx
     32d:      	vpextrd	$0x2, %xmm9, %edi
     333:      	addq	%rax, %r11
     336:      	vpextrd	$0x2, %xmm7, %esi
     33c:      	movl	%r9d, %eax
     33f:      	nop
     340:      	movl	%ecx, %r8d
     343:      	imull	%r8d, %r8d
     347:      	movl	%edi, %ebx
     349:      	imull	%ebx, %ebx
     34c:      	leal	(%rbx,%r8), %r15d
     350:      	cmpl	$0x4000000, %r15d       # imm = 0x4000000
     357:      	ja	0x390 <_Z14MandelbrotRowsiiiii+0x390>
     359:      	subl	%ebx, %r8d
     35c:      	leal	0xfff(%r8), %ebx
     363:      	testl	%r8d, %r8d
     366:      	cmovnsl	%r8d, %ebx
     36a:      	sarl	$0xc, %ebx
     36d:      	addl	%esi, %ebx
     36f:      	imull	%edi, %ecx
     372:      	leal	0xfff(,%rcx,2), %edi
     379:      	addl	%ecx, %ecx
     37b:      	cmovnsl	%ecx, %edi
     37e:      	sarl	$0xc, %edi
     381:      	addl	%r10d, %edi
     384:      	incl	%eax
     386:      	movl	%ebx, %ecx
     388:      	cmpl	%eax, %r14d
     38b:      	jne	0x340 <_Z14MandelbrotRowsiiiii+0x340>
     38d:      	movl	%r14d, %eax
     390:      	leaq	0x3(%rdx), %rcx
     394:      	imulq	%rbp, %rcx
     398:      	incq	%rcx
     39b:      	cltq
     39d:      	imulq	%rcx, %rax
     3a1:      	addq	%r11, %rax
     3a4:      	vpextrd	$0x3, %xmm8, %ecx
     3aa:      	vpextrd	$0x3, %xmm9, %edi
     3b0:      	vpextrd	$0x3, %xmm7, %esi
     3b6:      	nopw	%cs:(%rax,%rax)
     3c0:      	movl	%ecx, %r8d
     3c3:      	imull	%r8d, %r8d
     3c7:      	movl	%edi, %r11d
     3ca:      	imull	%r11d, %r11d
     3ce:      	leal	(%r11,%r8), %ebx
     3d2:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     3d8:      	ja	0x415 <_Z14MandelbrotRowsiiiii+0x415>
     3da:      	subl	%r11d, %r8d
     3dd:      	leal	0xfff(%r8), %r11d
     3e4:      	testl	%r8d, %r8d
     3e7:      	cmovnsl	%r8d, %r11d
     3eb:      	sarl	$0xc, %r11d
     3ef:      	addl	%esi, %r11d
     3f2:      	imull	%edi, %ecx
     3f5:      	leal	0xfff(,%rcx,2), %edi
     3fc:      	addl	%ecx, %ecx
     3fe:      	cmovnsl	%ecx, %edi
     401:      	sarl	$0xc, %edi
     404:      	addl	%r10d, %edi
     407:      	incl	%r9d
     40a:      	movl	%r11d, %ecx
     40d:      	cmpl	%r9d, %r14d
     410:      	jne	0x3c0 <_Z14MandelbrotRowsiiiii+0x3c0>
     412:      	movl	%r14d, %r9d
     415:      	leaq	0x4(%rdx), %rcx
     419:      	imulq	%rbp, %rcx
     41d:      	incq	%rcx
     420:      	movslq	%r9d, %r11
     423:      	imulq	%rcx, %r11
     427:      	addq	%rax, %r11
     42a:      	movq	-0x20(%rsp), %rcx
     42f:      	movq	-0x10(%rsp), %rsi
     434:      	jmp	0x13d <_Z14MandelbrotRowsiiiii+0x13d>
     439:      	nopl	(%rax)
     440:      	movl	-0x34(%rsp), %r8d
     445:      	movl	-0x30(%rsp), %ecx
     449:      	movl	-0x38(%rsp), %esi
     44d:      	movq	-0x28(%rsp), %rdi
     452:      	movq	-0x18(%rsp), %r9
     457:      	testl	%r14d, %r14d
     45a:      	setle	%al
     45d:      	cmpl	%edi, %edx
     45f:      	setge	%dil
     463:      	orb	%al, %dil
     466:      	jne	0x80 <_Z14MandelbrotRowsiiiii+0x80>
     46c:      	imulq	$0x78787879, %r9, %rax  # imm = 0x78787879
     473:      	movq	%rax, %rdi
     476:      	shrq	$0x3f, %rdi
     47a:      	sarq	$0x23, %rax
     47e:      	addl	%edi, %eax
     480:      	movl	%eax, %edi
     482:      	shll	$0x4, %edi
     485:      	addl	%eax, %edi
     487:      	negl	%edi
     489:      	leal	(%r9,%rdi), %eax
     48d:      	incl	%eax
     48f:      	movl	%edx, %r9d
     492:      	movslq	%eax, %r12
     495:      	jmp	0x4c4 <_Z14MandelbrotRowsiiiii+0x4c4>
     497:      	nopw	(%rax,%rax)
     4a0:      	movl	%r14d, %edx
     4a3:      	incq	%r9
     4a6:      	movq	%r9, %rax
     4a9:      	imulq	%r12, %rax
     4ad:      	incq	%rax
     4b0:      	movl	%edx, %edx
     4b2:      	imulq	%rax, %rdx
     4b6:      	addq	%rdx, %r11
     4b9:      	cmpq	-0x8(%rsp), %r9
     4be:      	je	0x80 <_Z14MandelbrotRowsiiiii+0x80>
     4c4:      	movl	%r9d, %eax
     4c7:      	shll	$0xc, %eax
     4ca:      	leal	(%rax,%rax,2), %eax
     4cd:      	cltd
     4ce:      	idivl	-0x2c(%rsp)
     4d2:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     4d7:      	xorl	%r13d, %r13d
     4da:      	xorl	%ebp, %ebp
     4dc:      	xorl	%edx, %edx
     4de:      	nop
     4e0:      	movl	%r13d, %edi
     4e3:      	imull	%edi, %edi
     4e6:      	movl	%ebp, %r15d
     4e9:      	imull	%r15d, %r15d
     4ed:      	leal	(%r15,%rdi), %ebx
     4f1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     4f7:      	ja	0x4a3 <_Z14MandelbrotRowsiiiii+0x4a3>
     4f9:      	subl	%r15d, %edi
     4fc:      	leal	0xfff(%rdi), %ebx
     502:      	testl	%edi, %edi
     504:      	cmovnsl	%edi, %ebx
     507:      	sarl	$0xc, %ebx
     50a:      	addl	%eax, %ebx
     50c:      	imull	%ebp, %r13d
     510:      	leal	0xfff(,%r13,2), %ebp
     518:      	movl	%r13d, %edi
     51b:      	addl	%r13d, %edi
     51e:      	cmovnsl	%edi, %ebp
     521:      	sarl	$0xc, %ebp
     524:      	addl	%r10d, %ebp
     527:      	incl	%edx
     529:      	movl	%ebx, %r13d
     52c:      	cmpl	%edx, %r14d
     52f:      	jne	0x4e0 <_Z14MandelbrotRowsiiiii+0x4e0>
     531:      	jmp	0x4a0 <_Z14MandelbrotRowsiiiii+0x4a0>
     536:      	xorl	%r11d, %r11d
     539:      	movq	%r11, %rax
     53c:      	retq
     53d:      	popq	%rbx
     53e:      	popq	%r12
     540:      	popq	%r13
     542:      	popq	%r14
     544:      	popq	%r15
     546:      	popq	%rbp
     547:      	movq	%r11, %rax
     54a:      	vzeroupper
     54d:      	retq
