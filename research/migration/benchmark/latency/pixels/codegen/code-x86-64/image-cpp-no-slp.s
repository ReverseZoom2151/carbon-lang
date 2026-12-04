
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_Z14MandelbrotRowsiiiii>:
       0:      	pushq	%rbp
       1:      	pushq	%r15
       3:      	pushq	%r14
       5:      	pushq	%r13
       7:      	pushq	%r12
       9:      	pushq	%rbx
       a:      	movl	%r8d, -0x40(%rsp)
       f:      	cmpl	%r8d, %ecx
      12:      	jge	0x464 <_Z14MandelbrotRowsiiiii+0x464>
      18:      	movl	%edx, %r13d
      1b:      	decl	%esi
      1d:      	leal	-0x2(%rdi), %eax
      20:      	leal	-0x1(%rdi), %r8d
      24:      	cltq
      26:      	movq	%rax, -0x10(%rsp)
      2b:      	movq	%rdi, -0x38(%rsp)
      30:      	movl	%edi, %eax
      32:      	movq	%rax, -0x18(%rsp)
      37:      	xorl	%r11d, %r11d
      3a:      	movl	%r8d, -0x60(%rsp)
      3f:      	movl	%esi, -0x44(%rsp)
      43:      	jmp	0x64 <_Z14MandelbrotRowsiiiii+0x64>
      45:      	nopw	%cs:(%rax,%rax)
      50:      	movl	-0x3c(%rsp), %ecx
      54:      	incl	%ecx
      56:      	cmpl	-0x40(%rsp), %ecx
      5a:      	movl	-0x44(%rsp), %esi
      5e:      	je	0x467 <_Z14MandelbrotRowsiiiii+0x467>
      64:      	movl	%ecx, %eax
      66:      	shll	$0xa, %eax
      69:      	leal	(%rax,%rax,8), %eax
      6c:      	cltd
      6d:      	idivl	%esi
      6f:      	movl	%eax, %r10d
      72:      	addl	$0xffffee00, %r10d      # imm = 0xFFFFEE00
      79:      	movl	%ecx, -0x3c(%rsp)
      7d:      	movslq	%ecx, %rax
      80:      	movq	-0x38(%rsp), %rcx
      85:      	cmpl	$0x2, %ecx
      88:      	movq	%rax, -0x20(%rsp)
      8d:      	jge	0xa0 <_Z14MandelbrotRowsiiiii+0xa0>
      8f:      	xorl	%esi, %esi
      91:      	jmp	0x385 <_Z14MandelbrotRowsiiiii+0x385>
      96:      	nopw	%cs:(%rax,%rax)
      a0:      	movq	%rax, %rdx
      a3:      	imulq	$0x78787879, %rax, %rax # imm = 0x78787879
      aa:      	movq	%rax, %rcx
      ad:      	shrq	$0x3f, %rcx
      b1:      	sarq	$0x23, %rax
      b5:      	addl	%ecx, %eax
      b7:      	movl	%eax, %ecx
      b9:      	shll	$0x4, %ecx
      bc:      	addl	%eax, %ecx
      be:      	movl	%edx, %eax
      c0:      	subl	%ecx, %eax
      c2:      	negl	%ecx
      c4:      	addl	%edx, %ecx
      c6:      	incl	%ecx
      c8:      	cltq
      ca:      	leaq	0x5(%rax,%rax,2), %rbx
      cf:      	leaq	0x4(,%rax,4), %rax
      d7:      	movq	%rax, -0x8(%rsp)
      dc:      	movslq	%ecx, %rax
      df:      	movq	%rax, -0x30(%rsp)
      e4:      	xorl	%esi, %esi
      e6:      	jmp	0x125 <_Z14MandelbrotRowsiiiii+0x125>
      e8:      	nopl	(%rax,%rax)
      f0:      	movl	%r13d, %r9d
      f3:      	movl	-0x60(%rsp), %r8d
      f8:      	movq	-0x28(%rsp), %r11
      fd:      	movq	-0x50(%rsp), %rsi
     102:      	movq	-0x58(%rsp), %rbx
     107:      	movl	%r9d, %eax
     10a:      	imulq	%rbx, %rax
     10e:      	addq	%rax, %r11
     111:      	addq	$0x2, %rsi
     115:      	addq	-0x8(%rsp), %rbx
     11a:      	cmpq	-0x10(%rsp), %rsi
     11f:      	jg	0x380 <_Z14MandelbrotRowsiiiii+0x380>
     125:      	movl	%esi, %ecx
     127:      	shll	$0xc, %ecx
     12a:      	leal	(%rcx,%rcx,2), %eax
     12d:      	cltd
     12e:      	idivl	%r8d
     131:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     136:      	movl	%eax, -0x5c(%rsp)
     13a:      	leal	(%rcx,%rcx,2), %eax
     13d:      	addl	$0x3000, %eax           # imm = 0x3000
     142:      	cltd
     143:      	idivl	%r8d
     146:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     14b:      	testl	%r13d, %r13d
     14e:      	movq	%rsi, -0x50(%rsp)
     153:      	movq	%rbx, -0x58(%rsp)
     158:      	jle	0x230 <_Z14MandelbrotRowsiiiii+0x230>
     15e:      	movq	%r11, -0x28(%rsp)
     163:      	xorl	%r14d, %r14d
     166:      	xorl	%ebp, %ebp
     168:      	xorl	%edi, %edi
     16a:      	xorl	%ecx, %ecx
     16c:      	xorl	%r9d, %r9d
     16f:      	nop
     170:      	movl	%r13d, %ebx
     173:      	movl	%ebp, %r15d
     176:      	imull	%r15d, %r15d
     17a:      	movl	%ecx, %r12d
     17d:      	imull	%r12d, %r12d
     181:      	movl	$0x4000000, %r11d       # imm = 0x4000000
     187:      	subl	%r15d, %r11d
     18a:      	subl	%r12d, %r11d
     18d:      	movl	%r14d, %edx
     190:      	imull	%edx, %edx
     193:      	movl	%edi, %esi
     195:      	imull	%esi, %esi
     198:      	movl	$0x4000000, %r8d        # imm = 0x4000000
     19e:      	subl	%edx, %r8d
     1a1:      	subl	%esi, %r8d
     1a4:      	orl	%r11d, %r8d
     1a7:      	js	0x250 <_Z14MandelbrotRowsiiiii+0x250>
     1ad:      	imull	%ecx, %ebp
     1b0:      	leal	0xfff(,%rbp,2), %ecx
     1b7:      	movl	%ebp, %r8d
     1ba:      	addl	%ebp, %r8d
     1bd:      	cmovnsl	%r8d, %ecx
     1c1:      	sarl	$0xc, %ecx
     1c4:      	addl	%r10d, %ecx
     1c7:      	subl	%r12d, %r15d
     1ca:      	leal	0xfff(%r15), %ebp
     1d1:      	testl	%r15d, %r15d
     1d4:      	cmovnsl	%r15d, %ebp
     1d8:      	sarl	$0xc, %ebp
     1db:      	addl	-0x5c(%rsp), %ebp
     1df:      	imull	%edi, %r14d
     1e3:      	leal	0xfff(,%r14,2), %edi
     1eb:      	movl	%r14d, %r8d
     1ee:      	addl	%r14d, %r8d
     1f1:      	cmovnsl	%r8d, %edi
     1f5:      	sarl	$0xc, %edi
     1f8:      	addl	%r10d, %edi
     1fb:      	subl	%esi, %edx
     1fd:      	leal	0xfff(%rdx), %r14d
     204:      	testl	%edx, %edx
     206:      	cmovnsl	%edx, %r14d
     20a:      	sarl	$0xc, %r14d
     20e:      	addl	%eax, %r14d
     211:      	incl	%r9d
     214:      	movl	%ebx, %r13d
     217:      	cmpl	%r9d, %ebx
     21a:      	jne	0x170 <_Z14MandelbrotRowsiiiii+0x170>
     220:      	jmp	0xf0 <_Z14MandelbrotRowsiiiii+0xf0>
     225:      	nopw	%cs:(%rax,%rax)
     230:      	xorl	%r14d, %r14d
     233:      	xorl	%ebp, %ebp
     235:      	xorl	%edi, %edi
     237:      	xorl	%ecx, %ecx
     239:      	xorl	%r9d, %r9d
     23c:      	cmpl	%r13d, %r9d
     23f:      	jge	0x107 <_Z14MandelbrotRowsiiiii+0x107>
     245:      	jmp	0x270 <_Z14MandelbrotRowsiiiii+0x270>
     247:      	nopw	(%rax,%rax)
     250:      	movl	%ebx, %r13d
     253:      	movl	-0x60(%rsp), %r8d
     258:      	movq	-0x28(%rsp), %r11
     25d:      	movq	-0x50(%rsp), %rsi
     262:      	movq	-0x58(%rsp), %rbx
     267:      	cmpl	%r13d, %r9d
     26a:      	jge	0x107 <_Z14MandelbrotRowsiiiii+0x107>
     270:      	movq	%r11, %rbx
     273:      	incq	%rsi
     276:      	movl	%r9d, %edx
     279:      	nopl	(%rax)
     280:      	movl	%ebp, %r15d
     283:      	imull	%r15d, %r15d
     287:      	movl	%ecx, %r12d
     28a:      	imull	%r12d, %r12d
     28e:      	leal	(%r12,%r15), %r8d
     292:      	cmpl	$0x4000000, %r8d        # imm = 0x4000000
     299:      	ja	0x2dc <_Z14MandelbrotRowsiiiii+0x2dc>
     29b:      	subl	%r12d, %r15d
     29e:      	leal	0xfff(%r15), %r8d
     2a5:      	testl	%r15d, %r15d
     2a8:      	cmovnsl	%r15d, %r8d
     2ac:      	sarl	$0xc, %r8d
     2b0:      	addl	-0x5c(%rsp), %r8d
     2b5:      	imull	%ecx, %ebp
     2b8:      	leal	0xfff(,%rbp,2), %ecx
     2bf:      	movl	%ebp, %r11d
     2c2:      	addl	%ebp, %r11d
     2c5:      	cmovnsl	%r11d, %ecx
     2c9:      	sarl	$0xc, %ecx
     2cc:      	addl	%r10d, %ecx
     2cf:      	incl	%edx
     2d1:      	movl	%r8d, %ebp
     2d4:      	cmpl	%edx, %r13d
     2d7:      	jne	0x280 <_Z14MandelbrotRowsiiiii+0x280>
     2d9:      	movl	%r13d, %edx
     2dc:      	imulq	-0x30(%rsp), %rsi
     2e2:      	incq	%rsi
     2e5:      	movslq	%edx, %rcx
     2e8:      	imulq	%rsi, %rcx
     2ec:      	addq	%rbx, %rcx
     2ef:      	movq	-0x58(%rsp), %rbx
     2f4:      	nopw	%cs:(%rax,%rax)
     300:      	movl	%r14d, %edx
     303:      	imull	%edx, %edx
     306:      	movl	%edi, %esi
     308:      	imull	%esi, %esi
     30b:      	leal	(%rsi,%rdx), %r8d
     30f:      	cmpl	$0x4000000, %r8d        # imm = 0x4000000
     316:      	ja	0x353 <_Z14MandelbrotRowsiiiii+0x353>
     318:      	subl	%esi, %edx
     31a:      	leal	0xfff(%rdx), %esi
     320:      	testl	%edx, %edx
     322:      	cmovnsl	%edx, %esi
     325:      	sarl	$0xc, %esi
     328:      	addl	%eax, %esi
     32a:      	imull	%edi, %r14d
     32e:      	leal	0xfff(,%r14,2), %edi
     336:      	movl	%r14d, %edx
     339:      	addl	%r14d, %edx
     33c:      	cmovnsl	%edx, %edi
     33f:      	sarl	$0xc, %edi
     342:      	addl	%r10d, %edi
     345:      	incl	%r9d
     348:      	movl	%esi, %r14d
     34b:      	cmpl	%r9d, %r13d
     34e:      	jne	0x300 <_Z14MandelbrotRowsiiiii+0x300>
     350:      	movl	%r13d, %r9d
     353:      	movq	-0x50(%rsp), %rsi
     358:      	leaq	0x2(%rsi), %rax
     35c:      	imulq	-0x30(%rsp), %rax
     362:      	incq	%rax
     365:      	movslq	%r9d, %r11
     368:      	imulq	%rax, %r11
     36c:      	addq	%rcx, %r11
     36f:      	movl	-0x60(%rsp), %r8d
     374:      	jmp	0x111 <_Z14MandelbrotRowsiiiii+0x111>
     379:      	nopl	(%rax)
     380:      	movq	-0x38(%rsp), %rcx
     385:      	testl	%r13d, %r13d
     388:      	setle	%al
     38b:      	cmpl	%ecx, %esi
     38d:      	setge	%cl
     390:      	orb	%al, %cl
     392:      	jne	0x50 <_Z14MandelbrotRowsiiiii+0x50>
     398:      	movq	-0x20(%rsp), %rdx
     39d:      	imulq	$0x78787879, %rdx, %rax # imm = 0x78787879
     3a4:      	movq	%rax, %rcx
     3a7:      	shrq	$0x3f, %rcx
     3ab:      	sarq	$0x23, %rax
     3af:      	addl	%ecx, %eax
     3b1:      	movl	%eax, %ecx
     3b3:      	shll	$0x4, %ecx
     3b6:      	addl	%eax, %ecx
     3b8:      	negl	%ecx
     3ba:      	leal	(%rdx,%rcx), %eax
     3bd:      	incl	%eax
     3bf:      	movl	%esi, %ecx
     3c1:      	movslq	%eax, %rsi
     3c4:      	jmp	0x3f4 <_Z14MandelbrotRowsiiiii+0x3f4>
     3c6:      	nopw	%cs:(%rax,%rax)
     3d0:      	movl	%r13d, %edx
     3d3:      	incq	%rcx
     3d6:      	movq	%rcx, %rax
     3d9:      	imulq	%rsi, %rax
     3dd:      	incq	%rax
     3e0:      	movl	%edx, %edx
     3e2:      	imulq	%rax, %rdx
     3e6:      	addq	%rdx, %r11
     3e9:      	cmpq	-0x18(%rsp), %rcx
     3ee:      	je	0x50 <_Z14MandelbrotRowsiiiii+0x50>
     3f4:      	movl	%ecx, %eax
     3f6:      	shll	$0xc, %eax
     3f9:      	leal	(%rax,%rax,2), %eax
     3fc:      	cltd
     3fd:      	idivl	%r8d
     400:      	addl	$0xffffe000, %eax       # imm = 0xFFFFE000
     405:      	xorl	%r9d, %r9d
     408:      	xorl	%edi, %edi
     40a:      	xorl	%edx, %edx
     40c:      	nopl	(%rax)
     410:      	movl	%r9d, %ebx
     413:      	imull	%ebx, %ebx
     416:      	movl	%edi, %r14d
     419:      	imull	%r14d, %r14d
     41d:      	leal	(%r14,%rbx), %ebp
     421:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     427:      	ja	0x3d3 <_Z14MandelbrotRowsiiiii+0x3d3>
     429:      	subl	%r14d, %ebx
     42c:      	leal	0xfff(%rbx), %ebp
     432:      	testl	%ebx, %ebx
     434:      	cmovnsl	%ebx, %ebp
     437:      	sarl	$0xc, %ebp
     43a:      	addl	%eax, %ebp
     43c:      	imull	%edi, %r9d
     440:      	leal	0xfff(,%r9,2), %edi
     448:      	addl	%r9d, %r9d
     44b:      	cmovnsl	%r9d, %edi
     44f:      	sarl	$0xc, %edi
     452:      	addl	%r10d, %edi
     455:      	incl	%edx
     457:      	movl	%ebp, %r9d
     45a:      	cmpl	%edx, %r13d
     45d:      	jne	0x410 <_Z14MandelbrotRowsiiiii+0x410>
     45f:      	jmp	0x3d0 <_Z14MandelbrotRowsiiiii+0x3d0>
     464:      	xorl	%r11d, %r11d
     467:      	movq	%r11, %rax
     46a:      	popq	%rbx
     46b:      	popq	%r12
     46d:      	popq	%r13
     46f:      	popq	%r14
     471:      	popq	%r15
     473:      	popq	%rbp
     474:      	retq
