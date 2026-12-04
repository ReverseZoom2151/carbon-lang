
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_CPairCount.Main>:
       0:      	pushq	%rbp
       1:      	pushq	%r15
       3:      	pushq	%r14
       5:      	pushq	%r13
       7:      	pushq	%r12
       9:      	pushq	%rbx
       a:      	movl	%esi, %ebp
       c:      	testl	%ecx, %ecx
       e:      	jle	0xf3 <_CPairCount.Main+0xf3>
      14:      	movd	%edi, %xmm0
      18:      	movl	%ebp, -0x4(%rsp)
      1c:      	movd	%ebp, %xmm1
      20:      	punpckldq	%xmm0, %xmm1    # xmm1 = xmm1[0],xmm0[0],xmm1[1],xmm0[1]
      24:      	movl	%edx, -0x8(%rsp)
      28:      	movd	%edx, %xmm0
      2c:      	punpcklqdq	%xmm0, %xmm1    # xmm1 = xmm1[0],xmm0[0]
      30:      	pshufd	$0xa4, %xmm1, %xmm0     # xmm0 = xmm1[0,1,2,2]
      35:      	pxor	%xmm1, %xmm1
      39:      	xorl	%esi, %esi
      3b:      	nopl	(%rax,%rax)
      40:      	pshufd	$0x55, %xmm1, %xmm2     # xmm2 = xmm1[1,1,1,1]
      45:      	movd	%xmm2, %ebx
      49:      	movl	%ebx, %r10d
      4c:      	imull	%r10d, %r10d
      50:      	pshufd	$0xff, %xmm1, %xmm2     # xmm2 = xmm1[3,3,3,3]
      55:      	movd	%xmm2, %r11d
      5a:      	movl	%r11d, %r14d
      5d:      	imull	%r14d, %r14d
      61:      	movl	$0x4000000, %ebp        # imm = 0x4000000
      66:      	subl	%r10d, %ebp
      69:      	subl	%r14d, %ebp
      6c:      	movd	%xmm1, %r9d
      71:      	movl	%r9d, %r15d
      74:      	imull	%r15d, %r15d
      78:      	pshufd	$0xee, %xmm1, %xmm3     # xmm3 = xmm1[2,3,2,3]
      7d:      	movd	%xmm3, %r8d
      82:      	movl	%r8d, %r12d
      85:      	imull	%r12d, %r12d
      89:      	movl	$0x4000000, %eax        # imm = 0x4000000
      8e:      	subl	%r15d, %eax
      91:      	subl	%r12d, %eax
      94:      	orl	%ebp, %eax
      96:      	js	0x1c9 <_CPairCount.Main+0x1c9>
      9c:      	subl	%r14d, %r10d
      9f:      	subl	%r12d, %r15d
      a2:      	movd	%r10d, %xmm4
      a7:      	movd	%r15d, %xmm5
      ac:      	punpckldq	%xmm4, %xmm5    # xmm5 = xmm5[0],xmm4[0],xmm5[1],xmm4[1]
      b0:      	pshufd	$0xf5, %xmm1, %xmm4     # xmm4 = xmm1[1,1,3,3]
      b5:      	pmuludq	%xmm2, %xmm4
      b9:      	pmuludq	%xmm1, %xmm3
      bd:      	punpckldq	%xmm4, %xmm3    # xmm3 = xmm3[0],xmm4[0],xmm3[1],xmm4[1]
      c1:      	paddd	%xmm3, %xmm3
      c5:      	punpcklqdq	%xmm3, %xmm5    # xmm5 = xmm5[0],xmm3[0]
      c9:      	movdqa	%xmm5, %xmm1
      cd:      	psrad	$0x1f, %xmm1
      d2:      	psrld	$0x14, %xmm1
      d7:      	paddd	%xmm5, %xmm1
      db:      	psrad	$0xc, %xmm1
      e0:      	paddd	%xmm0, %xmm1
      e4:      	incl	%esi
      e6:      	cmpl	%esi, %ecx
      e8:      	jne	0x40 <_CPairCount.Main+0x40>
      ee:      	jmp	0x1db <_CPairCount.Main+0x1db>
      f3:      	xorl	%r9d, %r9d
      f6:      	xorl	%ebx, %ebx
      f8:      	xorl	%r8d, %r8d
      fb:      	xorl	%r11d, %r11d
      fe:      	xorl	%esi, %esi
     100:      	cmpl	%ecx, %esi
     102:      	jge	0x1d9 <_CPairCount.Main+0x1d9>
     108:      	movl	%esi, %r10d
     10b:      	nopl	(%rax,%rax)
     110:      	movl	%ebx, %r14d
     113:      	imull	%r14d, %r14d
     117:      	movl	%r11d, %r15d
     11a:      	imull	%r15d, %r15d
     11e:      	leal	(%r15,%r14), %eax
     122:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     127:      	jg	0x170 <_CPairCount.Main+0x170>
     129:      	subl	%r15d, %r14d
     12c:      	leal	0xfff(%r14), %eax
     133:      	testl	%r14d, %r14d
     136:      	cmovnsl	%r14d, %eax
     13a:      	sarl	$0xc, %eax
     13d:      	addl	%edi, %eax
     13f:      	imull	%r11d, %ebx
     143:      	leal	0xfff(,%rbx,2), %r11d
     14b:      	addl	%ebx, %ebx
     14d:      	cmovnsl	%ebx, %r11d
     151:      	sarl	$0xc, %r11d
     155:      	addl	%edx, %r11d
     158:      	incl	%r10d
     15b:      	movl	%eax, %ebx
     15d:      	cmpl	%r10d, %ecx
     160:      	jne	0x110 <_CPairCount.Main+0x110>
     162:      	movl	%ecx, %r10d
     165:      	nopw	%cs:(%rax,%rax)
     170:      	movl	%r9d, %edi
     173:      	imull	%edi, %edi
     176:      	movl	%r8d, %r11d
     179:      	imull	%r11d, %r11d
     17d:      	leal	(%r11,%rdi), %eax
     181:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     186:      	jg	0x1c3 <_CPairCount.Main+0x1c3>
     188:      	subl	%r11d, %edi
     18b:      	leal	0xfff(%rdi), %eax
     191:      	testl	%edi, %edi
     193:      	cmovnsl	%edi, %eax
     196:      	sarl	$0xc, %eax
     199:      	addl	%ebp, %eax
     19b:      	imull	%r8d, %r9d
     19f:      	leal	0xfff(,%r9,2), %r8d
     1a7:      	movl	%r9d, %edi
     1aa:      	addl	%r9d, %edi
     1ad:      	cmovnsl	%edi, %r8d
     1b1:      	sarl	$0xc, %r8d
     1b5:      	addl	%edx, %r8d
     1b8:      	incl	%esi
     1ba:      	movl	%eax, %r9d
     1bd:      	cmpl	%esi, %ecx
     1bf:      	jne	0x170 <_CPairCount.Main+0x170>
     1c1:      	movl	%ecx, %esi
     1c3:      	leal	(%r10,%rsi,2), %eax
     1c7:      	jmp	0x1de <_CPairCount.Main+0x1de>
     1c9:      	movl	-0x4(%rsp), %ebp
     1cd:      	movl	-0x8(%rsp), %edx
     1d1:      	cmpl	%ecx, %esi
     1d3:      	jl	0x108 <_CPairCount.Main+0x108>
     1d9:      	movl	%esi, %ecx
     1db:      	leal	(%rcx,%rcx,2), %eax
     1de:      	popq	%rbx
     1df:      	popq	%r12
     1e1:      	popq	%r13
     1e3:      	popq	%r14
     1e5:      	popq	%r15
     1e7:      	popq	%rbp
     1e8:      	retq
