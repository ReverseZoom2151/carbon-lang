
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
      12:      	jge	0x501 <_CMandelbrotRows.Main+0x501>
      18:      	movl	%edx, %r9d
      1b:      	decl	%esi
      1d:      	leal	-0x4(%rdi), %ebx
      20:      	leal	-0x1(%rdi), %eax
      23:      	movq	%rdi, -0x20(%rsp)
      28:      	movl	%edi, %edx
      2a:      	movq	%rdx, -0x8(%rsp)
      2f:      	movl	%eax, -0x24(%rsp)
      33:      	vmovd	%eax, %xmm0
      37:      	vpbroadcastd	%xmm0, %xmm2
      3c:      	movl	%r9d, %eax
      3f:      	movq	%rax, -0x10(%rsp)
      44:      	vpbroadcastd	(%rip), %xmm0   # 0x4d <_CMandelbrotRows.Main+0x4d>
      4d:      	xorl	%r11d, %r11d
      50:      	vmovdqa	(%rip), %xmm1           # 0x58 <_CMandelbrotRows.Main+0x58>
      58:      	vcvtdq2pd	%xmm2, %ymm2
      5c:      	vpbroadcastd	(%rip), %xmm3   # 0x65 <_CMandelbrotRows.Main+0x65>
      65:      	vpbroadcastd	(%rip), %xmm4   # 0x6e <_CMandelbrotRows.Main+0x6e>
      6e:      	movl	%esi, -0x34(%rsp)
      72:      	movl	%ebx, -0x28(%rsp)
      76:      	jmp	0x94 <_CMandelbrotRows.Main+0x94>
      78:      	nopl	(%rax,%rax)
      80:      	movl	-0x2c(%rsp), %ecx
      84:      	incl	%ecx
      86:      	cmpl	-0x30(%rsp), %ecx
      8a:      	movl	-0x34(%rsp), %esi
      8e:      	je	0x504 <_CMandelbrotRows.Main+0x504>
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
      b7:      	js	0x420 <_CMandelbrotRows.Main+0x420>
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
      e1:      	vmovd	%r10d, %xmm5
      e6:      	vpbroadcastd	%xmm5, %xmm5
      eb:      	xorl	%edx, %edx
      ed:      	jmp	0x148 <_CMandelbrotRows.Main+0x148>
      ef:      	nop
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
     142:      	jg	0x422 <_CMandelbrotRows.Main+0x422>
     148:      	testl	%r9d, %r9d
     14b:      	jle	0xf0 <_CMandelbrotRows.Main+0xf0>
     14d:      	vmovd	%edx, %xmm6
     151:      	vpbroadcastd	%xmm6, %xmm6
     156:      	vpmulld	%xmm0, %xmm6, %xmm6
     15b:      	vpor	%xmm0, %xmm6, %xmm7
     15f:      	vpblendd	$0x2, %xmm7, %xmm6, %xmm6 # xmm6 = xmm6[0],xmm7[1],xmm6[2,3]
     165:      	vpaddd	%xmm1, %xmm6, %xmm6
     169:      	vcvtdq2pd	%xmm6, %ymm6
     16d:      	vdivpd	%ymm2, %ymm6, %ymm6
     171:      	vcvttpd2dq	%ymm6, %xmm6
     175:      	vpaddd	%xmm3, %xmm6, %xmm6
     179:      	vpxor	%xmm7, %xmm7, %xmm7
     17d:      	xorl	%r13d, %r13d
     180:      	vpxor	%xmm8, %xmm8, %xmm8
     185:      	nopw	%cs:(%rax,%rax)
     190:      	vpmulld	%xmm7, %xmm7, %xmm9
     195:      	vpmulld	%xmm8, %xmm8, %xmm10
     19a:      	vpaddd	%xmm10, %xmm9, %xmm11
     19f:      	vpsubd	%xmm11, %xmm4, %xmm11
     1a4:      	vpshufd	$0xee, %xmm11, %xmm12   # xmm12 = xmm11[2,3,2,3]
     1aa:      	vpor	%xmm12, %xmm11, %xmm11
     1af:      	vpshufd	$0x55, %xmm11, %xmm12   # xmm12 = xmm11[1,1,1,1]
     1b5:      	vpor	%xmm12, %xmm11, %xmm11
     1ba:      	vmovd	%xmm11, %eax
     1be:      	testl	%eax, %eax
     1c0:      	js	0x210 <_CMandelbrotRows.Main+0x210>
     1c2:      	vpsubd	%xmm10, %xmm9, %xmm9
     1c7:      	vpmulld	%xmm8, %xmm7, %xmm7
     1cc:      	vpaddd	%xmm7, %xmm7, %xmm7
     1d0:      	vinserti128	$0x1, %xmm9, %ymm7, %ymm7
     1d6:      	vpsrad	$0x1f, %ymm7, %ymm8
     1db:      	vpsrld	$0x14, %ymm8, %ymm8
     1e1:      	vpaddd	%ymm7, %ymm8, %ymm7
     1e5:      	vpsrad	$0xc, %ymm7, %ymm7
     1ea:      	vpaddd	%xmm5, %xmm7, %xmm8
     1ee:      	vextracti128	$0x1, %ymm7, %xmm7
     1f4:      	vpaddd	%xmm6, %xmm7, %xmm7
     1f8:      	incl	%r13d
     1fb:      	cmpl	%r13d, %r9d
     1fe:      	jne	0x190 <_CMandelbrotRows.Main+0x190>
     200:      	movq	-0x10(%rsp), %rax
     205:      	jmp	0xf2 <_CMandelbrotRows.Main+0xf2>
     20a:      	nopw	(%rax,%rax)
     210:      	leal	0x1(%rdx), %r8d
     214:      	leal	0x1(%r13), %esi
     218:      	cmpl	%esi, %r9d
     21b:      	cmovgl	%r9d, %esi
     21f:      	vmovd	%xmm7, %ecx
     223:      	vmovd	%xmm8, %r15d
     228:      	vmovd	%xmm6, %edi
     22c:      	movl	%r13d, %eax
     22f:      	nop
     230:      	movl	%ecx, %r14d
     233:      	imull	%r14d, %r14d
     237:      	movl	%r15d, %ebp
     23a:      	imull	%ebp, %ebp
     23d:      	leal	(%r14,%rbp), %ebx
     241:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     247:      	jg	0x283 <_CMandelbrotRows.Main+0x283>
     249:      	subl	%ebp, %r14d
     24c:      	leal	0xfff(%r14), %ebx
     253:      	testl	%r14d, %r14d
     256:      	cmovnsl	%r14d, %ebx
     25a:      	sarl	$0xc, %ebx
     25d:      	addl	%edi, %ebx
     25f:      	imull	%r15d, %ecx
     263:      	leal	0xfff(,%rcx,2), %r15d
     26b:      	addl	%ecx, %ecx
     26d:      	cmovnsl	%ecx, %r15d
     271:      	sarl	$0xc, %r15d
     275:      	addl	%r10d, %r15d
     278:      	incl	%eax
     27a:      	movl	%ebx, %ecx
     27c:      	cmpl	%r9d, %eax
     27f:      	jl	0x230 <_CMandelbrotRows.Main+0x230>
     281:      	movl	%esi, %eax
     283:      	imull	%r12d, %r8d
     287:      	incl	%r8d
     28a:      	cltq
     28c:      	movslq	%r8d, %r8
     28f:      	imulq	%rax, %r8
     293:      	vpextrd	$0x1, %xmm7, %r15d
     299:      	vpextrd	$0x1, %xmm8, %edi
     29f:      	addq	%r11, %r8
     2a2:      	vpextrd	$0x1, %xmm6, %eax
     2a8:      	movl	%r13d, %r11d
     2ab:      	nopl	(%rax,%rax)
     2b0:      	movl	%r15d, %ecx
     2b3:      	imull	%ecx, %ecx
     2b6:      	movl	%edi, %r14d
     2b9:      	imull	%r14d, %r14d
     2bd:      	leal	(%r14,%rcx), %ebx
     2c1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     2c7:      	jg	0x305 <_CMandelbrotRows.Main+0x305>
     2c9:      	subl	%r14d, %ecx
     2cc:      	leal	0xfff(%rcx), %ebx
     2d2:      	testl	%ecx, %ecx
     2d4:      	cmovnsl	%ecx, %ebx
     2d7:      	sarl	$0xc, %ebx
     2da:      	addl	%eax, %ebx
     2dc:      	imull	%edi, %r15d
     2e0:      	leal	0xfff(,%r15,2), %edi
     2e8:      	movl	%r15d, %ecx
     2eb:      	addl	%r15d, %ecx
     2ee:      	cmovnsl	%ecx, %edi
     2f1:      	sarl	$0xc, %edi
     2f4:      	addl	%r10d, %edi
     2f7:      	incl	%r11d
     2fa:      	movl	%ebx, %r15d
     2fd:      	cmpl	%r9d, %r11d
     300:      	jl	0x2b0 <_CMandelbrotRows.Main+0x2b0>
     302:      	movl	%esi, %r11d
     305:      	leal	0x2(%rdx), %eax
     308:      	imull	%r12d, %eax
     30c:      	incl	%eax
     30e:      	movslq	%r11d, %rcx
     311:      	movslq	%eax, %r11
     314:      	imulq	%rcx, %r11
     318:      	vpextrd	$0x2, %xmm7, %r15d
     31e:      	vpextrd	$0x2, %xmm8, %edi
     324:      	addq	%r8, %r11
     327:      	vpextrd	$0x2, %xmm6, %eax
     32d:      	movl	%r13d, %r8d
     330:      	movl	%r15d, %ecx
     333:      	imull	%ecx, %ecx
     336:      	movl	%edi, %r14d
     339:      	imull	%r14d, %r14d
     33d:      	leal	(%r14,%rcx), %ebx
     341:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     347:      	jg	0x385 <_CMandelbrotRows.Main+0x385>
     349:      	subl	%r14d, %ecx
     34c:      	leal	0xfff(%rcx), %ebx
     352:      	testl	%ecx, %ecx
     354:      	cmovnsl	%ecx, %ebx
     357:      	sarl	$0xc, %ebx
     35a:      	addl	%eax, %ebx
     35c:      	imull	%edi, %r15d
     360:      	leal	0xfff(,%r15,2), %edi
     368:      	movl	%r15d, %ecx
     36b:      	addl	%r15d, %ecx
     36e:      	cmovnsl	%ecx, %edi
     371:      	sarl	$0xc, %edi
     374:      	addl	%r10d, %edi
     377:      	incl	%r8d
     37a:      	movl	%ebx, %r15d
     37d:      	cmpl	%r9d, %r8d
     380:      	jl	0x330 <_CMandelbrotRows.Main+0x330>
     382:      	movl	%esi, %r8d
     385:      	leal	0x3(%rdx), %eax
     388:      	imull	%r12d, %eax
     38c:      	incl	%eax
     38e:      	movslq	%r8d, %rcx
     391:      	movslq	%eax, %r8
     394:      	imulq	%rcx, %r8
     398:      	addq	%r11, %r8
     39b:      	vpextrd	$0x3, %xmm7, %r11d
     3a1:      	vpextrd	$0x3, %xmm8, %edi
     3a7:      	vpextrd	$0x3, %xmm6, %eax
     3ad:      	nopl	(%rax)
     3b0:      	movl	%r11d, %ecx
     3b3:      	imull	%ecx, %ecx
     3b6:      	movl	%edi, %r14d
     3b9:      	imull	%r14d, %r14d
     3bd:      	leal	(%r14,%rcx), %ebx
     3c1:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     3c7:      	jg	0x405 <_CMandelbrotRows.Main+0x405>
     3c9:      	subl	%r14d, %ecx
     3cc:      	leal	0xfff(%rcx), %ebx
     3d2:      	testl	%ecx, %ecx
     3d4:      	cmovnsl	%ecx, %ebx
     3d7:      	sarl	$0xc, %ebx
     3da:      	addl	%eax, %ebx
     3dc:      	imull	%edi, %r11d
     3e0:      	leal	0xfff(,%r11,2), %edi
     3e8:      	movl	%r11d, %ecx
     3eb:      	addl	%r11d, %ecx
     3ee:      	cmovnsl	%ecx, %edi
     3f1:      	sarl	$0xc, %edi
     3f4:      	addl	%r10d, %edi
     3f7:      	incl	%r13d
     3fa:      	movl	%ebx, %r11d
     3fd:      	cmpl	%r9d, %r13d
     400:      	jl	0x3b0 <_CMandelbrotRows.Main+0x3b0>
     402:      	movl	%esi, %r13d
     405:      	movslq	%r13d, %rax
     408:      	movl	-0x28(%rsp), %ebx
     40c:      	jmp	0x12b <_CMandelbrotRows.Main+0x12b>
     411:      	nopw	%cs:(%rax,%rax)
     420:      	xorl	%edx, %edx
     422:      	cmpl	-0x20(%rsp), %edx
     426:      	jge	0x80 <_CMandelbrotRows.Main+0x80>
     42c:      	testl	%r9d, %r9d
     42f:      	jle	0x80 <_CMandelbrotRows.Main+0x80>
     435:      	movq	-0x18(%rsp), %rsi
     43a:      	imulq	$0x78787879, %rsi, %rax # imm = 0x78787879
     441:      	movq	%rax, %rcx
     444:      	shrq	$0x3f, %rcx
     448:      	sarq	$0x23, %rax
     44c:      	addl	%ecx, %eax
     44e:      	movl	%eax, %ecx
     450:      	shll	$0x4, %ecx
     453:      	addl	%eax, %ecx
     455:      	negl	%ecx
     457:      	leal	(%rsi,%rcx), %r8d
     45b:      	incl	%r8d
     45e:      	movl	%edx, %r12d
     461:      	jmp	0x495 <_CMandelbrotRows.Main+0x495>
     463:      	nopw	%cs:(%rax,%rax)
     470:      	movl	%r9d, %edx
     473:      	incq	%r12
     476:      	movl	%r8d, %eax
     479:      	imull	%r12d, %eax
     47d:      	incl	%eax
     47f:      	movl	%edx, %ecx
     481:      	cltq
     483:      	imulq	%rcx, %rax
     487:      	addq	%rax, %r11
     48a:      	cmpq	-0x8(%rsp), %r12
     48f:      	je	0x80 <_CMandelbrotRows.Main+0x80>
     495:      	movl	%r12d, %eax
     498:      	shll	$0xc, %eax
     49b:      	leal	(%rax,%rax,2), %eax
     49e:      	cltd
     49f:      	idivl	-0x24(%rsp)
     4a3:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     4a8:      	xorl	%edi, %edi
     4aa:      	xorl	%esi, %esi
     4ac:      	xorl	%edx, %edx
     4ae:      	nop
     4b0:      	movl	%edi, %r14d
     4b3:      	imull	%r14d, %r14d
     4b7:      	movl	%esi, %ecx
     4b9:      	imull	%ecx, %ecx
     4bc:      	leal	(%rcx,%r14), %ebp
     4c0:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     4c6:      	jg	0x473 <_CMandelbrotRows.Main+0x473>
     4c8:      	subl	%ecx, %r14d
     4cb:      	leal	0xfff(%r14), %ecx
     4d2:      	testl	%r14d, %r14d
     4d5:      	cmovnsl	%r14d, %ecx
     4d9:      	sarl	$0xc, %ecx
     4dc:      	addl	%eax, %ecx
     4de:      	imull	%esi, %edi
     4e1:      	leal	0xfff(,%rdi,2), %esi
     4e8:      	addl	%edi, %edi
     4ea:      	cmovnsl	%edi, %esi
     4ed:      	sarl	$0xc, %esi
     4f0:      	addl	%r10d, %esi
     4f3:      	incl	%edx
     4f5:      	movl	%ecx, %edi
     4f7:      	cmpl	%edx, %r9d
     4fa:      	jne	0x4b0 <_CMandelbrotRows.Main+0x4b0>
     4fc:      	jmp	0x470 <_CMandelbrotRows.Main+0x470>
     501:      	xorl	%r11d, %r11d
     504:      	movq	%r11, %rax
     507:      	popq	%rbx
     508:      	popq	%r12
     50a:      	popq	%r13
     50c:      	popq	%r14
     50e:      	popq	%r15
     510:      	popq	%rbp
     511:      	vzeroupper
     514:      	retq
