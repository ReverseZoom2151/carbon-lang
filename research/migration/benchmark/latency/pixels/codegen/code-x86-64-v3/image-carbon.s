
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
      12:      	jge	0x3d1 <_CMandelbrotRows.Main+0x3d1>
      18:      	movl	%edx, %r9d
      1b:      	decl	%esi
      1d:      	leal	-0x2(%rdi), %ebx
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
      4d:      	xorl	%r10d, %r10d
      50:      	vmovq	(%rip), %xmm1           # 0x58 <_CMandelbrotRows.Main+0x58>
      58:      	vcvtdq2pd	%xmm2, %xmm2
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
      8e:      	je	0x3d4 <_CMandelbrotRows.Main+0x3d4>
      94:      	movl	%ecx, %eax
      96:      	shll	$0xa, %eax
      99:      	leal	(%rax,%rax,8), %eax
      9c:      	cltd
      9d:      	idivl	%esi
      9f:      	movl	%eax, %r11d
      a2:      	addl	$0xffffee00, %r11d      # imm = 0xFFFFEE00
      a9:      	movl	%ecx, -0x2c(%rsp)
      ad:      	movslq	%ecx, %rdx
      b0:      	testl	%ebx, %ebx
      b2:      	movq	%rdx, -0x18(%rsp)
      b7:      	js	0x2f0 <_CMandelbrotRows.Main+0x2f0>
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
      e1:      	vmovd	%r11d, %xmm5
      e6:      	vpbroadcastd	%xmm5, %xmm5
      eb:      	xorl	%edx, %edx
      ed:      	jmp	0x125 <_CMandelbrotRows.Main+0x125>
      ef:      	nop
      f0:      	xorl	%eax, %eax
      f2:      	leal	0x1(%rdx), %ecx
      f5:      	imull	%r12d, %ecx
      f9:      	incl	%ecx
      fb:      	movslq	%ecx, %r8
      fe:      	imulq	%rax, %r8
     102:      	movq	%r10, %rcx
     105:      	addq	%r8, %rcx
     108:      	addl	$0x2, %edx
     10b:      	movl	%edx, %esi
     10d:      	imull	%r12d, %esi
     111:      	incl	%esi
     113:      	movslq	%esi, %r10
     116:      	imulq	%rax, %r10
     11a:      	addq	%rcx, %r10
     11d:      	cmpl	%ebx, %edx
     11f:      	jg	0x2f2 <_CMandelbrotRows.Main+0x2f2>
     125:      	testl	%r9d, %r9d
     128:      	jle	0xf0 <_CMandelbrotRows.Main+0xf0>
     12a:      	vmovd	%edx, %xmm6
     12e:      	vpmulld	%xmm0, %xmm6, %xmm6
     133:      	vpbroadcastd	%xmm6, %xmm6
     138:      	vpaddd	%xmm1, %xmm6, %xmm6
     13c:      	vcvtdq2pd	%xmm6, %xmm6
     140:      	vdivpd	%xmm2, %xmm6, %xmm6
     144:      	vcvttpd2dq	%xmm6, %xmm6
     148:      	vpaddd	%xmm3, %xmm6, %xmm6
     14c:      	vpxor	%xmm7, %xmm7, %xmm7
     150:      	xorl	%r13d, %r13d
     153:      	vpxor	%xmm8, %xmm8, %xmm8
     158:      	nopl	(%rax,%rax)
     160:      	vpmulld	%xmm7, %xmm7, %xmm9
     165:      	vpmulld	%xmm8, %xmm8, %xmm10
     16a:      	vpaddd	%xmm10, %xmm9, %xmm11
     16f:      	vpsubd	%xmm11, %xmm4, %xmm11
     174:      	vpshufd	$0x55, %xmm11, %xmm12   # xmm12 = xmm11[1,1,1,1]
     17a:      	vpmaxud	%xmm12, %xmm11, %xmm11
     17f:      	vmovd	%xmm11, %eax
     183:      	testl	%eax, %eax
     185:      	js	0x1e0 <_CMandelbrotRows.Main+0x1e0>
     187:      	vpmulld	%xmm8, %xmm7, %xmm7
     18c:      	vpaddd	%xmm7, %xmm7, %xmm7
     190:      	vpsubd	%xmm10, %xmm9, %xmm8
     195:      	vpunpckldq	%xmm8, %xmm7, %xmm7 # xmm7 = xmm7[0],xmm8[0],xmm7[1],xmm8[1]
     19a:      	vpsrad	$0x1f, %xmm7, %xmm8
     19f:      	vpsrld	$0x14, %xmm8, %xmm8
     1a5:      	vpaddd	%xmm7, %xmm8, %xmm7
     1a9:      	vpsrad	$0xc, %xmm7, %xmm7
     1ae:      	vpshufd	$0xe8, %xmm7, %xmm8     # xmm8 = xmm7[0,2,2,3]
     1b3:      	vpaddd	%xmm5, %xmm8, %xmm8
     1b7:      	vpshufd	$0xed, %xmm7, %xmm7     # xmm7 = xmm7[1,3,2,3]
     1bc:      	vpaddd	%xmm6, %xmm7, %xmm7
     1c0:      	incl	%r13d
     1c3:      	cmpl	%r13d, %r9d
     1c6:      	jne	0x160 <_CMandelbrotRows.Main+0x160>
     1c8:      	movq	-0x10(%rsp), %rax
     1cd:      	jmp	0xf2 <_CMandelbrotRows.Main+0xf2>
     1d2:      	nopw	%cs:(%rax,%rax)
     1e0:      	leal	0x1(%rdx), %r8d
     1e4:      	leal	0x1(%r13), %esi
     1e8:      	cmpl	%esi, %r9d
     1eb:      	cmovgl	%r9d, %esi
     1ef:      	vmovd	%xmm7, %ecx
     1f3:      	vmovd	%xmm8, %r15d
     1f8:      	vmovd	%xmm6, %edi
     1fc:      	movl	%r13d, %eax
     1ff:      	nop
     200:      	movl	%ecx, %r14d
     203:      	imull	%r14d, %r14d
     207:      	movl	%r15d, %ebp
     20a:      	imull	%ebp, %ebp
     20d:      	leal	(%r14,%rbp), %ebx
     211:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     217:      	jg	0x253 <_CMandelbrotRows.Main+0x253>
     219:      	subl	%ebp, %r14d
     21c:      	leal	0xfff(%r14), %ebx
     223:      	testl	%r14d, %r14d
     226:      	cmovnsl	%r14d, %ebx
     22a:      	sarl	$0xc, %ebx
     22d:      	addl	%edi, %ebx
     22f:      	imull	%r15d, %ecx
     233:      	leal	0xfff(,%rcx,2), %r15d
     23b:      	addl	%ecx, %ecx
     23d:      	cmovnsl	%ecx, %r15d
     241:      	sarl	$0xc, %r15d
     245:      	addl	%r11d, %r15d
     248:      	incl	%eax
     24a:      	movl	%ebx, %ecx
     24c:      	cmpl	%r9d, %eax
     24f:      	jl	0x200 <_CMandelbrotRows.Main+0x200>
     251:      	movl	%esi, %eax
     253:      	imull	%r12d, %r8d
     257:      	incl	%r8d
     25a:      	cltq
     25c:      	movslq	%r8d, %r8
     25f:      	imulq	%rax, %r8
     263:      	vpextrd	$0x1, %xmm7, %r14d
     269:      	vpextrd	$0x1, %xmm8, %edi
     26f:      	vpextrd	$0x1, %xmm6, %eax
     275:      	nopw	%cs:(%rax,%rax)
     280:      	movl	%r14d, %ecx
     283:      	imull	%ecx, %ecx
     286:      	movl	%edi, %r15d
     289:      	imull	%r15d, %r15d
     28d:      	leal	(%r15,%rcx), %ebx
     291:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     297:      	jg	0x2d5 <_CMandelbrotRows.Main+0x2d5>
     299:      	subl	%r15d, %ecx
     29c:      	leal	0xfff(%rcx), %ebx
     2a2:      	testl	%ecx, %ecx
     2a4:      	cmovnsl	%ecx, %ebx
     2a7:      	sarl	$0xc, %ebx
     2aa:      	addl	%eax, %ebx
     2ac:      	imull	%edi, %r14d
     2b0:      	leal	0xfff(,%r14,2), %edi
     2b8:      	movl	%r14d, %ecx
     2bb:      	addl	%r14d, %ecx
     2be:      	cmovnsl	%ecx, %edi
     2c1:      	sarl	$0xc, %edi
     2c4:      	addl	%r11d, %edi
     2c7:      	incl	%r13d
     2ca:      	movl	%ebx, %r14d
     2cd:      	cmpl	%r9d, %r13d
     2d0:      	jl	0x280 <_CMandelbrotRows.Main+0x280>
     2d2:      	movl	%esi, %r13d
     2d5:      	movslq	%r13d, %rax
     2d8:      	movl	-0x28(%rsp), %ebx
     2dc:      	jmp	0x102 <_CMandelbrotRows.Main+0x102>
     2e1:      	nopw	%cs:(%rax,%rax)
     2f0:      	xorl	%edx, %edx
     2f2:      	cmpl	-0x20(%rsp), %edx
     2f6:      	jge	0x80 <_CMandelbrotRows.Main+0x80>
     2fc:      	testl	%r9d, %r9d
     2ff:      	jle	0x80 <_CMandelbrotRows.Main+0x80>
     305:      	movq	-0x18(%rsp), %rsi
     30a:      	imulq	$0x78787879, %rsi, %rax # imm = 0x78787879
     311:      	movq	%rax, %rcx
     314:      	shrq	$0x3f, %rcx
     318:      	sarq	$0x23, %rax
     31c:      	addl	%ecx, %eax
     31e:      	movl	%eax, %ecx
     320:      	shll	$0x4, %ecx
     323:      	addl	%eax, %ecx
     325:      	negl	%ecx
     327:      	leal	(%rsi,%rcx), %r8d
     32b:      	incl	%r8d
     32e:      	movl	%edx, %r12d
     331:      	jmp	0x365 <_CMandelbrotRows.Main+0x365>
     333:      	nopw	%cs:(%rax,%rax)
     340:      	movl	%r9d, %edx
     343:      	incq	%r12
     346:      	movl	%r8d, %eax
     349:      	imull	%r12d, %eax
     34d:      	incl	%eax
     34f:      	movl	%edx, %ecx
     351:      	cltq
     353:      	imulq	%rcx, %rax
     357:      	addq	%rax, %r10
     35a:      	cmpq	-0x8(%rsp), %r12
     35f:      	je	0x80 <_CMandelbrotRows.Main+0x80>
     365:      	movl	%r12d, %eax
     368:      	shll	$0xc, %eax
     36b:      	leal	(%rax,%rax,2), %eax
     36e:      	cltd
     36f:      	idivl	-0x24(%rsp)
     373:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     378:      	xorl	%edi, %edi
     37a:      	xorl	%esi, %esi
     37c:      	xorl	%edx, %edx
     37e:      	nop
     380:      	movl	%edi, %r14d
     383:      	imull	%r14d, %r14d
     387:      	movl	%esi, %ecx
     389:      	imull	%ecx, %ecx
     38c:      	leal	(%rcx,%r14), %ebp
     390:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     396:      	jg	0x343 <_CMandelbrotRows.Main+0x343>
     398:      	subl	%ecx, %r14d
     39b:      	leal	0xfff(%r14), %ecx
     3a2:      	testl	%r14d, %r14d
     3a5:      	cmovnsl	%r14d, %ecx
     3a9:      	sarl	$0xc, %ecx
     3ac:      	addl	%eax, %ecx
     3ae:      	imull	%esi, %edi
     3b1:      	leal	0xfff(,%rdi,2), %esi
     3b8:      	addl	%edi, %edi
     3ba:      	cmovnsl	%edi, %esi
     3bd:      	sarl	$0xc, %esi
     3c0:      	addl	%r11d, %esi
     3c3:      	incl	%edx
     3c5:      	movl	%ecx, %edi
     3c7:      	cmpl	%edx, %r9d
     3ca:      	jne	0x380 <_CMandelbrotRows.Main+0x380>
     3cc:      	jmp	0x340 <_CMandelbrotRows.Main+0x340>
     3d1:      	xorl	%r10d, %r10d
     3d4:      	movq	%r10, %rax
     3d7:      	popq	%rbx
     3d8:      	popq	%r12
     3da:      	popq	%r13
     3dc:      	popq	%r14
     3de:      	popq	%r15
     3e0:      	popq	%rbp
     3e1:      	retq
