
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_CPairCount.Main>:
       0:      	pushq	%rbp
       1:      	pushq	%r15
       3:      	pushq	%r14
       5:      	pushq	%r13
       7:      	pushq	%r12
       9:      	pushq	%rbx
       a:      	movl	%esi, -0x4(%rsp)
       e:      	testl	%ecx, %ecx
      10:      	jle	0xe5 <_CPairCount.Main+0xe5>
      16:      	xorl	%r9d, %r9d
      19:      	xorl	%r11d, %r11d
      1c:      	xorl	%r8d, %r8d
      1f:      	xorl	%r10d, %r10d
      22:      	xorl	%esi, %esi
      24:      	nopw	%cs:(%rax,%rax)
      30:      	movl	%r11d, %r15d
      33:      	imull	%r15d, %r15d
      37:      	movl	%r10d, %r12d
      3a:      	imull	%r12d, %r12d
      3e:      	movl	$0x4000000, %ebp        # imm = 0x4000000
      43:      	subl	%r15d, %ebp
      46:      	subl	%r12d, %ebp
      49:      	movl	%r9d, %ebx
      4c:      	imull	%ebx, %ebx
      4f:      	movl	%r8d, %r14d
      52:      	imull	%r14d, %r14d
      56:      	movl	$0x4000000, %eax        # imm = 0x4000000
      5b:      	subl	%ebx, %eax
      5d:      	subl	%r14d, %eax
      60:      	orl	%ebp, %eax
      62:      	js	0xec <_CPairCount.Main+0xec>
      68:      	imull	%r10d, %r11d
      6c:      	leal	0xfff(,%r11,2), %r10d
      74:      	movl	%r11d, %eax
      77:      	addl	%r11d, %eax
      7a:      	cmovnsl	%eax, %r10d
      7e:      	sarl	$0xc, %r10d
      82:      	addl	%edx, %r10d
      85:      	subl	%r12d, %r15d
      88:      	leal	0xfff(%r15), %r11d
      8f:      	testl	%r15d, %r15d
      92:      	cmovnsl	%r15d, %r11d
      96:      	sarl	$0xc, %r11d
      9a:      	addl	%edi, %r11d
      9d:      	imull	%r8d, %r9d
      a1:      	leal	0xfff(,%r9,2), %r8d
      a9:      	movl	%r9d, %eax
      ac:      	addl	%r9d, %eax
      af:      	cmovnsl	%eax, %r8d
      b3:      	sarl	$0xc, %r8d
      b7:      	addl	%edx, %r8d
      ba:      	subl	%r14d, %ebx
      bd:      	leal	0xfff(%rbx), %r9d
      c4:      	testl	%ebx, %ebx
      c6:      	cmovnsl	%ebx, %r9d
      ca:      	sarl	$0xc, %r9d
      ce:      	addl	-0x4(%rsp), %r9d
      d3:      	incl	%esi
      d5:      	cmpl	%esi, %ecx
      d7:      	jne	0x30 <_CPairCount.Main+0x30>
      dd:      	leal	(%rcx,%rcx,2), %eax
      e0:      	jmp	0x1b6 <_CPairCount.Main+0x1b6>
      e5:      	xorl	%eax, %eax
      e7:      	jmp	0x1b6 <_CPairCount.Main+0x1b6>
      ec:      	leal	0x1(%rsi), %ebp
      ef:      	cmpl	%ebp, %ecx
      f1:      	movl	%ebp, %r14d
      f4:      	cmovgl	%ecx, %r14d
      f8:      	movl	%esi, %ebx
      fa:      	nopw	(%rax,%rax)
     100:      	movl	%r11d, %r15d
     103:      	imull	%r15d, %r15d
     107:      	movl	%r10d, %r12d
     10a:      	imull	%r12d, %r12d
     10e:      	leal	(%r12,%r15), %eax
     112:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     117:      	jg	0x156 <_CPairCount.Main+0x156>
     119:      	subl	%r12d, %r15d
     11c:      	leal	0xfff(%r15), %eax
     123:      	testl	%r15d, %r15d
     126:      	cmovnsl	%r15d, %eax
     12a:      	sarl	$0xc, %eax
     12d:      	addl	%edi, %eax
     12f:      	imull	%r10d, %r11d
     133:      	leal	0xfff(,%r11,2), %r10d
     13b:      	addl	%r11d, %r11d
     13e:      	cmovnsl	%r11d, %r10d
     142:      	sarl	$0xc, %r10d
     146:      	addl	%edx, %r10d
     149:      	incl	%ebx
     14b:      	movl	%eax, %r11d
     14e:      	cmpl	%ebx, %r14d
     151:      	jne	0x100 <_CPairCount.Main+0x100>
     153:      	movl	%r14d, %ebx
     156:      	cmpl	%ebp, %ecx
     158:      	cmovgl	%ecx, %ebp
     15b:      	nopl	(%rax,%rax)
     160:      	movl	%r9d, %ecx
     163:      	imull	%ecx, %ecx
     166:      	movl	%r8d, %edi
     169:      	imull	%edi, %edi
     16c:      	leal	(%rdi,%rcx), %eax
     16f:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     174:      	jg	0x1b3 <_CPairCount.Main+0x1b3>
     176:      	subl	%edi, %ecx
     178:      	leal	0xfff(%rcx), %eax
     17e:      	testl	%ecx, %ecx
     180:      	cmovnsl	%ecx, %eax
     183:      	sarl	$0xc, %eax
     186:      	addl	-0x4(%rsp), %eax
     18a:      	imull	%r8d, %r9d
     18e:      	leal	0xfff(,%r9,2), %r8d
     196:      	movl	%r9d, %ecx
     199:      	addl	%r9d, %ecx
     19c:      	cmovnsl	%ecx, %r8d
     1a0:      	sarl	$0xc, %r8d
     1a4:      	addl	%edx, %r8d
     1a7:      	incl	%esi
     1a9:      	movl	%eax, %r9d
     1ac:      	cmpl	%esi, %ebp
     1ae:      	jne	0x160 <_CPairCount.Main+0x160>
     1b0:      	movl	%r14d, %esi
     1b3:      	leal	(%rbx,%rsi,2), %eax
     1b6:      	popq	%rbx
     1b7:      	popq	%r12
     1b9:      	popq	%r13
     1bb:      	popq	%r14
     1bd:      	popq	%r15
     1bf:      	popq	%rbp
     1c0:      	retq
