
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_Z9PairCountiiii>:
       0:      	pushq	%rbp
       1:      	pushq	%r15
       3:      	pushq	%r14
       5:      	pushq	%r13
       7:      	pushq	%r12
       9:      	pushq	%rbx
       a:      	movl	%esi, -0x4(%rsp)
       e:      	xorl	%r9d, %r9d
      11:      	xorl	%r11d, %r11d
      14:      	xorl	%r8d, %r8d
      17:      	xorl	%r10d, %r10d
      1a:      	xorl	%esi, %esi
      1c:      	testl	%ecx, %ecx
      1e:      	jle	0xde <_Z9PairCountiiii+0xde>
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
      62:      	js	0xde <_Z9PairCountiiii+0xde>
      64:      	imull	%r10d, %r11d
      68:      	leal	0xfff(,%r11,2), %r10d
      70:      	movl	%r11d, %eax
      73:      	addl	%r11d, %eax
      76:      	cmovnsl	%eax, %r10d
      7a:      	sarl	$0xc, %r10d
      7e:      	addl	%edx, %r10d
      81:      	subl	%r12d, %r15d
      84:      	leal	0xfff(%r15), %r11d
      8b:      	testl	%r15d, %r15d
      8e:      	cmovnsl	%r15d, %r11d
      92:      	sarl	$0xc, %r11d
      96:      	addl	%edi, %r11d
      99:      	imull	%r8d, %r9d
      9d:      	leal	0xfff(,%r9,2), %r8d
      a5:      	movl	%r9d, %eax
      a8:      	addl	%r9d, %eax
      ab:      	cmovnsl	%eax, %r8d
      af:      	sarl	$0xc, %r8d
      b3:      	addl	%edx, %r8d
      b6:      	subl	%r14d, %ebx
      b9:      	leal	0xfff(%rbx), %r9d
      c0:      	testl	%ebx, %ebx
      c2:      	cmovnsl	%ebx, %r9d
      c6:      	sarl	$0xc, %r9d
      ca:      	addl	-0x4(%rsp), %r9d
      cf:      	incl	%esi
      d1:      	cmpl	%esi, %ecx
      d3:      	jne	0x30 <_Z9PairCountiiii+0x30>
      d9:      	jmp	0x1ac <_Z9PairCountiiii+0x1ac>
      de:      	cmpl	%ecx, %esi
      e0:      	jge	0x1aa <_Z9PairCountiiii+0x1aa>
      e6:      	movl	%esi, %ebx
      e8:      	nopl	(%rax,%rax)
      f0:      	movl	%r11d, %r14d
      f3:      	imull	%r14d, %r14d
      f7:      	movl	%r10d, %r15d
      fa:      	imull	%r15d, %r15d
      fe:      	leal	(%r15,%r14), %eax
     102:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     107:      	ja	0x150 <_Z9PairCountiiii+0x150>
     109:      	subl	%r15d, %r14d
     10c:      	leal	0xfff(%r14), %eax
     113:      	testl	%r14d, %r14d
     116:      	cmovnsl	%r14d, %eax
     11a:      	sarl	$0xc, %eax
     11d:      	addl	%edi, %eax
     11f:      	imull	%r10d, %r11d
     123:      	leal	0xfff(,%r11,2), %r10d
     12b:      	addl	%r11d, %r11d
     12e:      	cmovnsl	%r11d, %r10d
     132:      	sarl	$0xc, %r10d
     136:      	addl	%edx, %r10d
     139:      	incl	%ebx
     13b:      	movl	%eax, %r11d
     13e:      	cmpl	%ebx, %ecx
     140:      	jne	0xf0 <_Z9PairCountiiii+0xf0>
     142:      	movl	%ecx, %ebx
     144:      	nopw	%cs:(%rax,%rax)
     150:      	movl	%r9d, %edi
     153:      	imull	%edi, %edi
     156:      	movl	%r8d, %r10d
     159:      	imull	%r10d, %r10d
     15d:      	leal	(%r10,%rdi), %eax
     161:      	cmpl	$0x4000000, %eax        # imm = 0x4000000
     166:      	ja	0x1a5 <_Z9PairCountiiii+0x1a5>
     168:      	subl	%r10d, %edi
     16b:      	leal	0xfff(%rdi), %eax
     171:      	testl	%edi, %edi
     173:      	cmovnsl	%edi, %eax
     176:      	sarl	$0xc, %eax
     179:      	addl	-0x4(%rsp), %eax
     17d:      	imull	%r8d, %r9d
     181:      	leal	0xfff(,%r9,2), %r8d
     189:      	movl	%r9d, %edi
     18c:      	addl	%r9d, %edi
     18f:      	cmovnsl	%edi, %r8d
     193:      	sarl	$0xc, %r8d
     197:      	addl	%edx, %r8d
     19a:      	incl	%esi
     19c:      	movl	%eax, %r9d
     19f:      	cmpl	%esi, %ecx
     1a1:      	jne	0x150 <_Z9PairCountiiii+0x150>
     1a3:      	movl	%ecx, %esi
     1a5:      	leal	(%rbx,%rsi,2), %eax
     1a8:      	jmp	0x1af <_Z9PairCountiiii+0x1af>
     1aa:      	movl	%esi, %ecx
     1ac:      	leal	(%rcx,%rcx,2), %eax
     1af:      	popq	%rbx
     1b0:      	popq	%r12
     1b2:      	popq	%r13
     1b4:      	popq	%r14
     1b6:      	popq	%r15
     1b8:      	popq	%rbp
     1b9:      	retq
