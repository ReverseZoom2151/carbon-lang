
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
      12:      	jge	0x3f4 <_CMandelbrotRows.Main+0x3f4>
      18:      	movl	%edx, %r10d
      1b:      	decl	%esi
      1d:      	leal	-0x2(%rdi), %eax
      20:      	movl	%eax, -0x48(%rsp)
      24:      	leal	-0x1(%rdi), %r9d
      28:      	movq	%rdi, -0x20(%rsp)
      2d:      	movl	%edi, %eax
      2f:      	movq	%rax, -0x8(%rsp)
      34:      	movl	%edx, %eax
      36:      	movq	%rax, -0x10(%rsp)
      3b:      	xorl	%r11d, %r11d
      3e:      	movl	%esi, -0x34(%rsp)
      42:      	movl	%r9d, -0x54(%rsp)
      47:      	movl	%edx, -0x44(%rsp)
      4b:      	jmp	0x64 <_CMandelbrotRows.Main+0x64>
      4d:      	nopl	(%rax)
      50:      	movl	-0x2c(%rsp), %ecx
      54:      	incl	%ecx
      56:      	cmpl	-0x30(%rsp), %ecx
      5a:      	movl	-0x34(%rsp), %esi
      5e:      	je	0x3f7 <_CMandelbrotRows.Main+0x3f7>
      64:      	movl	%ecx, %eax
      66:      	shll	$0xa, %eax
      69:      	leal	(%rax,%rax,8), %eax
      6c:      	cltd
      6d:      	idivl	%esi
      6f:      	movl	%eax, %r13d
      72:      	addl	$0xffffee00, %r13d      # imm = 0xFFFFEE00
      79:      	movl	%ecx, -0x2c(%rsp)
      7d:      	movslq	%ecx, %rdx
      80:      	cmpl	$0x0, -0x48(%rsp)
      85:      	movq	%rdx, -0x18(%rsp)
      8a:      	js	0x320 <_CMandelbrotRows.Main+0x320>
      90:      	imulq	$0x78787879, %rdx, %rax # imm = 0x78787879
      97:      	movq	%rax, %rcx
      9a:      	shrq	$0x3f, %rcx
      9e:      	sarq	$0x23, %rax
      a2:      	addl	%ecx, %eax
      a4:      	movl	%eax, %ecx
      a6:      	shll	$0x4, %ecx
      a9:      	addl	%eax, %ecx
      ab:      	negl	%ecx
      ad:      	leal	(%rdx,%rcx), %r14d
      b1:      	incl	%r14d
      b4:      	xorl	%esi, %esi
      b6:      	movl	%r14d, -0x4c(%rsp)
      bb:      	jmp	0xf7 <_CMandelbrotRows.Main+0xf7>
      bd:      	nopl	(%rax)
      c0:      	xorl	%eax, %eax
      c2:      	leal	0x1(%rsi), %ecx
      c5:      	imull	%r14d, %ecx
      c9:      	incl	%ecx
      cb:      	movslq	%ecx, %rbx
      ce:      	imulq	%rax, %rbx
      d2:      	movq	%r11, %rcx
      d5:      	addq	%rbx, %rcx
      d8:      	addl	$0x2, %esi
      db:      	movl	%esi, %edx
      dd:      	imull	%r14d, %edx
      e1:      	incl	%edx
      e3:      	movslq	%edx, %r11
      e6:      	imulq	%rax, %r11
      ea:      	addq	%rcx, %r11
      ed:      	cmpl	-0x48(%rsp), %esi
      f1:      	jg	0x322 <_CMandelbrotRows.Main+0x322>
      f7:      	movl	%esi, %ecx
      f9:      	shll	$0xc, %ecx
      fc:      	leal	(%rcx,%rcx,2), %eax
      ff:      	cltd
     100:      	idivl	%r9d
     103:      	movl	%eax, %r8d
     106:      	leal	(%rcx,%rcx,2), %eax
     109:      	addl	$0x3000, %eax           # imm = 0x3000
     10e:      	cltd
     10f:      	idivl	%r9d
     112:      	testl	%r10d, %r10d
     115:      	jle	0xc0 <_CMandelbrotRows.Main+0xc0>
     117:      	movq	%rsi, -0x40(%rsp)
     11c:      	movq	%r11, -0x28(%rsp)
     121:      	addl	$0xffffe000, %r8d       # imm = 0xFFFFE000
     128:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     12d:      	xorl	%edi, %edi
     12f:      	xorl	%r15d, %r15d
     132:      	xorl	%esi, %esi
     134:      	xorl	%r12d, %r12d
     137:      	xorl	%edx, %edx
     139:      	nopl	(%rax)
     140:      	movl	%r8d, %r11d
     143:      	movl	%r13d, %ebx
     146:      	movl	%r15d, %ebp
     149:      	imull	%ebp, %ebp
     14c:      	movl	%r12d, %r8d
     14f:      	imull	%r8d, %r8d
     153:      	movl	$0x4000000, %r13d       # imm = 0x4000000
     159:      	subl	%ebp, %r13d
     15c:      	subl	%r8d, %r13d
     15f:      	movl	%edi, %ecx
     161:      	imull	%ecx, %ecx
     164:      	movl	%esi, %r14d
     167:      	imull	%r14d, %r14d
     16b:      	movl	$0x4000000, %r9d        # imm = 0x4000000
     171:      	subl	%ecx, %r9d
     174:      	subl	%r14d, %r9d
     177:      	orl	%r13d, %r9d
     17a:      	js	0x210 <_CMandelbrotRows.Main+0x210>
     180:      	imull	%r12d, %r15d
     184:      	leal	0xfff(,%r15,2), %r12d
     18c:      	movl	%r15d, %r9d
     18f:      	addl	%r15d, %r9d
     192:      	cmovnsl	%r9d, %r12d
     196:      	sarl	$0xc, %r12d
     19a:      	movl	%ebx, %r13d
     19d:      	addl	%ebx, %r12d
     1a0:      	subl	%r8d, %ebp
     1a3:      	leal	0xfff(%rbp), %r15d
     1aa:      	testl	%ebp, %ebp
     1ac:      	cmovnsl	%ebp, %r15d
     1b0:      	sarl	$0xc, %r15d
     1b4:      	movl	%r11d, %r8d
     1b7:      	addl	%r11d, %r15d
     1ba:      	imull	%esi, %edi
     1bd:      	leal	0xfff(,%rdi,2), %esi
     1c4:      	addl	%edi, %edi
     1c6:      	cmovnsl	%edi, %esi
     1c9:      	sarl	$0xc, %esi
     1cc:      	addl	%ebx, %esi
     1ce:      	subl	%r14d, %ecx
     1d1:      	leal	0xfff(%rcx), %edi
     1d7:      	testl	%ecx, %ecx
     1d9:      	cmovnsl	%ecx, %edi
     1dc:      	sarl	$0xc, %edi
     1df:      	addl	%eax, %edi
     1e1:      	incl	%edx
     1e3:      	movl	-0x44(%rsp), %r10d
     1e8:      	cmpl	%edx, %r10d
     1eb:      	jne	0x140 <_CMandelbrotRows.Main+0x140>
     1f1:      	movq	-0x10(%rsp), %rax
     1f6:      	movl	-0x54(%rsp), %r9d
     1fb:      	movq	-0x28(%rsp), %r11
     200:      	movq	-0x40(%rsp), %rsi
     205:      	movl	-0x4c(%rsp), %r14d
     20a:      	jmp	0xc2 <_CMandelbrotRows.Main+0xc2>
     20f:      	nop
     210:      	movq	-0x40(%rsp), %rcx
     215:      	leal	0x1(%rcx), %ebp
     218:      	leal	0x1(%rdx), %ecx
     21b:      	movl	-0x44(%rsp), %r10d
     220:      	cmpl	%ecx, %r10d
     223:      	cmovgl	%r10d, %ecx
     227:      	movl	%ecx, -0x50(%rsp)
     22b:      	movl	%edx, %ecx
     22d:      	movl	%ebx, %r13d
     230:      	movl	%r15d, %r8d
     233:      	imull	%r8d, %r8d
     237:      	movl	%r12d, %r14d
     23a:      	imull	%r14d, %r14d
     23e:      	leal	(%r14,%r8), %r9d
     242:      	cmpl	$0x4000000, %r9d        # imm = 0x4000000
     249:      	jg	0x28e <_CMandelbrotRows.Main+0x28e>
     24b:      	subl	%r14d, %r8d
     24e:      	leal	0xfff(%r8), %r9d
     255:      	testl	%r8d, %r8d
     258:      	cmovnsl	%r8d, %r9d
     25c:      	sarl	$0xc, %r9d
     260:      	addl	%r11d, %r9d
     263:      	imull	%r12d, %r15d
     267:      	leal	0xfff(,%r15,2), %r12d
     26f:      	movl	%r15d, %r8d
     272:      	addl	%r15d, %r8d
     275:      	cmovnsl	%r8d, %r12d
     279:      	sarl	$0xc, %r12d
     27d:      	addl	%r13d, %r12d
     280:      	incl	%ecx
     282:      	movl	%r9d, %r15d
     285:      	cmpl	%r10d, %ecx
     288:      	jl	0x230 <_CMandelbrotRows.Main+0x230>
     28a:      	movl	-0x50(%rsp), %ecx
     28e:      	movl	-0x4c(%rsp), %r14d
     293:      	imull	%r14d, %ebp
     297:      	incl	%ebp
     299:      	movslq	%ecx, %rcx
     29c:      	movslq	%ebp, %rbx
     29f:      	imulq	%rcx, %rbx
     2a3:      	movq	-0x28(%rsp), %r11
     2a8:      	nopl	(%rax,%rax)
     2b0:      	movl	%edi, %ecx
     2b2:      	imull	%ecx, %ecx
     2b5:      	movl	%esi, %r8d
     2b8:      	imull	%r8d, %r8d
     2bc:      	leal	(%r8,%rcx), %r9d
     2c0:      	cmpl	$0x4000000, %r9d        # imm = 0x4000000
     2c7:      	jg	0x307 <_CMandelbrotRows.Main+0x307>
     2c9:      	subl	%r8d, %ecx
     2cc:      	leal	0xfff(%rcx), %r8d
     2d3:      	testl	%ecx, %ecx
     2d5:      	cmovnsl	%ecx, %r8d
     2d9:      	sarl	$0xc, %r8d
     2dd:      	addl	%eax, %r8d
     2e0:      	imull	%esi, %edi
     2e3:      	leal	0xfff(,%rdi,2), %esi
     2ea:      	movl	%edi, %ecx
     2ec:      	addl	%edi, %ecx
     2ee:      	cmovnsl	%ecx, %esi
     2f1:      	sarl	$0xc, %esi
     2f4:      	addl	%r13d, %esi
     2f7:      	incl	%edx
     2f9:      	movl	%r8d, %edi
     2fc:      	cmpl	%r10d, %edx
     2ff:      	jl	0x2b0 <_CMandelbrotRows.Main+0x2b0>
     301:      	movl	-0x50(%rsp), %eax
     305:      	movl	%eax, %edx
     307:      	movslq	%edx, %rax
     30a:      	movl	-0x54(%rsp), %r9d
     30f:      	movq	-0x40(%rsp), %rsi
     314:      	jmp	0xd2 <_CMandelbrotRows.Main+0xd2>
     319:      	nopl	(%rax)
     320:      	xorl	%esi, %esi
     322:      	cmpl	-0x20(%rsp), %esi
     326:      	jge	0x50 <_CMandelbrotRows.Main+0x50>
     32c:      	testl	%r10d, %r10d
     32f:      	jle	0x50 <_CMandelbrotRows.Main+0x50>
     335:      	movq	-0x18(%rsp), %rdx
     33a:      	imulq	$0x78787879, %rdx, %rax # imm = 0x78787879
     341:      	movq	%rax, %rcx
     344:      	shrq	$0x3f, %rcx
     348:      	sarq	$0x23, %rax
     34c:      	addl	%ecx, %eax
     34e:      	movl	%eax, %ecx
     350:      	shll	$0x4, %ecx
     353:      	addl	%eax, %ecx
     355:      	negl	%ecx
     357:      	addl	%edx, %ecx
     359:      	incl	%ecx
     35b:      	movl	%esi, %esi
     35d:      	jmp	0x383 <_CMandelbrotRows.Main+0x383>
     35f:      	nop
     360:      	movl	%r10d, %edx
     363:      	incq	%rsi
     366:      	movl	%ecx, %eax
     368:      	imull	%esi, %eax
     36b:      	incl	%eax
     36d:      	movl	%edx, %edx
     36f:      	cltq
     371:      	imulq	%rdx, %rax
     375:      	addq	%rax, %r11
     378:      	cmpq	-0x8(%rsp), %rsi
     37d:      	je	0x50 <_CMandelbrotRows.Main+0x50>
     383:      	movl	%esi, %eax
     385:      	shll	$0xc, %eax
     388:      	leal	(%rax,%rax,2), %eax
     38b:      	cltd
     38c:      	idivl	%r9d
     38f:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     394:      	xorl	%r8d, %r8d
     397:      	xorl	%edi, %edi
     399:      	xorl	%edx, %edx
     39b:      	nopl	(%rax,%rax)
     3a0:      	movl	%r8d, %ebx
     3a3:      	imull	%ebx, %ebx
     3a6:      	movl	%edi, %r14d
     3a9:      	imull	%r14d, %r14d
     3ad:      	leal	(%r14,%rbx), %ebp
     3b1:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     3b7:      	jg	0x363 <_CMandelbrotRows.Main+0x363>
     3b9:      	subl	%r14d, %ebx
     3bc:      	leal	0xfff(%rbx), %ebp
     3c2:      	testl	%ebx, %ebx
     3c4:      	cmovnsl	%ebx, %ebp
     3c7:      	sarl	$0xc, %ebp
     3ca:      	addl	%eax, %ebp
     3cc:      	imull	%edi, %r8d
     3d0:      	leal	0xfff(,%r8,2), %edi
     3d8:      	addl	%r8d, %r8d
     3db:      	cmovnsl	%r8d, %edi
     3df:      	sarl	$0xc, %edi
     3e2:      	addl	%r13d, %edi
     3e5:      	incl	%edx
     3e7:      	movl	%ebp, %r8d
     3ea:      	cmpl	%edx, %r10d
     3ed:      	jne	0x3a0 <_CMandelbrotRows.Main+0x3a0>
     3ef:      	jmp	0x360 <_CMandelbrotRows.Main+0x360>
     3f4:      	xorl	%r11d, %r11d
     3f7:      	movq	%r11, %rax
     3fa:      	popq	%rbx
     3fb:      	popq	%r12
     3fd:      	popq	%r13
     3ff:      	popq	%r14
     401:      	popq	%r15
     403:      	popq	%rbp
     404:      	retq
