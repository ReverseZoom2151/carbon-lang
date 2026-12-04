
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_CPairCount.Main>:
       0:      	testl	%ecx, %ecx
       2:      	jle	0xd5 <_CPairCount.Main+0xd5>
       8:      	pushq	%rbp
       9:      	pushq	%r15
       b:      	pushq	%r14
       d:      	pushq	%r13
       f:      	pushq	%r12
      11:      	pushq	%rbx
      12:      	vmovd	%edx, %xmm0
      16:      	vpinsrd	$0x1, %edi, %xmm0, %xmm0
      1c:      	movl	%esi, -0x4(%rsp)
      20:      	vpinsrd	$0x3, %esi, %xmm0, %xmm0
      26:      	vpshufd	$0xc4, %xmm0, %xmm0     # xmm0 = xmm0[0,1,0,3]
      2b:      	vpxor	%xmm1, %xmm1, %xmm1
      2f:      	xorl	%esi, %esi
      31:      	nopw	%cs:(%rax,%rax)
      40:      	vpextrd	$0x1, %xmm1, %r14d
      46:      	movl	%r14d, %r10d
      49:      	imull	%r10d, %r10d
      4d:      	vmovd	%xmm1, %ebp
      51:      	movl	%ebp, %r11d
      54:      	imull	%r11d, %r11d
      58:      	movl	$0x4000000, %r12d       # imm = 0x4000000
      5e:      	subl	%r10d, %r12d
      61:      	subl	%r11d, %r12d
      64:      	vpextrd	$0x3, %xmm1, %r9d
      6a:      	movl	%r9d, %ebx
      6d:      	imull	%ebx, %ebx
      70:      	vpextrd	$0x2, %xmm1, %r8d
      76:      	movl	%r8d, %r15d
      79:      	imull	%r15d, %r15d
      7d:      	movl	$0x4000000, %eax        # imm = 0x4000000
      82:      	subl	%ebx, %eax
      84:      	subl	%r15d, %eax
      87:      	orl	%r12d, %eax
      8a:      	js	0xd8 <_CPairCount.Main+0xd8>
      8c:      	subl	%r11d, %r10d
      8f:      	subl	%r15d, %ebx
      92:      	vpshufd	$0xf5, %xmm1, %xmm2     # xmm2 = xmm1[1,1,3,3]
      97:      	vpaddd	%xmm2, %xmm2, %xmm2
      9b:      	vpmulld	%xmm1, %xmm2, %xmm1
      a0:      	vpinsrd	$0x1, %r10d, %xmm1, %xmm1
      a6:      	vpinsrd	$0x3, %ebx, %xmm1, %xmm1
      ac:      	vpsrad	$0x1f, %xmm1, %xmm2
      b1:      	vpsrld	$0x14, %xmm2, %xmm2
      b6:      	vpaddd	%xmm2, %xmm1, %xmm1
      ba:      	vpsrad	$0xc, %xmm1, %xmm1
      bf:      	vpaddd	%xmm0, %xmm1, %xmm1
      c3:      	incl	%esi
      c5:      	cmpl	%esi, %ecx
      c7:      	jne	0x40 <_CPairCount.Main+0x40>
      cd:      	leal	(%rcx,%rcx,2), %eax
      d0:      	jmp	0x1a5 <_CPairCount.Main+0x1a5>
      d5:      	xorl	%eax, %eax
      d7:      	retq
      d8:      	leal	0x1(%rsi), %r11d
      dc:      	cmpl	%r11d, %ecx
      df:      	movl	%r11d, %ebx
      e2:      	cmovgl	%ecx, %ebx
      e5:      	movl	%esi, %r10d
      e8:      	nopl	(%rax,%rax)
      f0:      	movl	%r14d, %r15d
      f3:      	imull	%r15d, %r15d
      f7:      	movl	%ebp, %r12d
      fa:      	imull	%r12d, %r12d
      fe:      	leal	(%r12,%r15), %eax
     102:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     107:      	jg	0x145 <_CPairCount.Main+0x145>
     109:      	subl	%r12d, %r15d
     10c:      	leal	0xfff(%r15), %eax
     113:      	testl	%r15d, %r15d
     116:      	cmovnsl	%r15d, %eax
     11a:      	sarl	$0xc, %eax
     11d:      	addl	%edi, %eax
     11f:      	imull	%ebp, %r14d
     123:      	leal	0xfff(,%r14,2), %ebp
     12b:      	addl	%r14d, %r14d
     12e:      	cmovnsl	%r14d, %ebp
     132:      	sarl	$0xc, %ebp
     135:      	addl	%edx, %ebp
     137:      	incl	%r10d
     13a:      	movl	%eax, %r14d
     13d:      	cmpl	%r10d, %ebx
     140:      	jne	0xf0 <_CPairCount.Main+0xf0>
     142:      	movl	%ebx, %r10d
     145:      	cmpl	%r11d, %ecx
     148:      	cmovgl	%ecx, %r11d
     14c:      	movl	-0x4(%rsp), %ebp
     150:      	movl	%r9d, %ecx
     153:      	imull	%ecx, %ecx
     156:      	movl	%r8d, %edi
     159:      	imull	%edi, %edi
     15c:      	leal	(%rdi,%rcx), %eax
     15f:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     164:      	jg	0x1a1 <_CPairCount.Main+0x1a1>
     166:      	subl	%edi, %ecx
     168:      	leal	0xfff(%rcx), %eax
     16e:      	testl	%ecx, %ecx
     170:      	cmovnsl	%ecx, %eax
     173:      	sarl	$0xc, %eax
     176:      	addl	%ebp, %eax
     178:      	imull	%r8d, %r9d
     17c:      	leal	0xfff(,%r9,2), %r8d
     184:      	movl	%r9d, %ecx
     187:      	addl	%r9d, %ecx
     18a:      	cmovnsl	%ecx, %r8d
     18e:      	sarl	$0xc, %r8d
     192:      	addl	%edx, %r8d
     195:      	incl	%esi
     197:      	movl	%eax, %r9d
     19a:      	cmpl	%esi, %r11d
     19d:      	jne	0x150 <_CPairCount.Main+0x150>
     19f:      	movl	%ebx, %esi
     1a1:      	leal	(%r10,%rsi,2), %eax
     1a5:      	popq	%rbx
     1a6:      	popq	%r12
     1a8:      	popq	%r13
     1aa:      	popq	%r14
     1ac:      	popq	%r15
     1ae:      	popq	%rbp
     1af:      	retq
