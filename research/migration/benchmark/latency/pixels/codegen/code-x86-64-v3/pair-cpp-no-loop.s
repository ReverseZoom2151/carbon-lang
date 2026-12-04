
kernel.o:	file format elf64-x86-64

Disassembly of section .text:

0000000000000000 <_Z9PairCountiiii>:
       0:      	pushq	%rbp
       1:      	pushq	%r14
       3:      	pushq	%rbx
       4:      	testl	%ecx, %ecx
       6:      	jle	0xca <_Z9PairCountiiii+0xca>
       c:      	vmovd	%edi, %xmm0
      10:      	vpinsrd	$0x1, %edx, %xmm0, %xmm0
      16:      	vpinsrd	$0x2, %esi, %xmm0, %xmm0
      1c:      	vpshufd	$0x64, %xmm0, %xmm1     # xmm1 = xmm0[0,1,2,1]
      21:      	vpxor	%xmm0, %xmm0, %xmm0
      25:      	xorl	%eax, %eax
      27:      	vmovdqa	(%rip), %xmm2           # 0x2f <_Z9PairCountiiii+0x2f>
      2f:      	nop
      30:      	vmovd	%xmm0, %r9d
      35:      	imull	%r9d, %r9d
      39:      	vpextrd	$0x1, %xmm0, %r8d
      3f:      	imull	%r8d, %r8d
      43:      	movl	$0x4000000, %ebx        # imm = 0x4000000
      48:      	subl	%r9d, %ebx
      4b:      	subl	%r8d, %ebx
      4e:      	vpextrd	$0x2, %xmm0, %r11d
      54:      	imull	%r11d, %r11d
      58:      	vpextrd	$0x3, %xmm0, %r10d
      5e:      	imull	%r10d, %r10d
      62:      	movl	$0x4000000, %r14d       # imm = 0x4000000
      68:      	subl	%r11d, %r14d
      6b:      	subl	%r10d, %r14d
      6e:      	orl	%ebx, %r14d
      71:      	js	0xd0 <_Z9PairCountiiii+0xd0>
      73:      	vpshufd	$0xa0, %xmm0, %xmm3     # xmm3 = xmm0[0,0,2,2]
      78:      	vpinsrd	$0x0, %r9d, %xmm3, %xmm3
      7e:      	vpinsrd	$0x2, %r11d, %xmm3, %xmm3
      84:      	vpsllvd	%xmm2, %xmm3, %xmm3
      89:      	vpinsrd	$0x0, %r8d, %xmm0, %xmm4
      8f:      	vpinsrd	$0x2, %r10d, %xmm4, %xmm4
      95:      	vpsubd	%xmm4, %xmm3, %xmm4
      99:      	vpmulld	%xmm0, %xmm3, %xmm0
      9e:      	vpblendd	$0xa, %xmm0, %xmm4, %xmm0 # xmm0 = xmm4[0],xmm0[1],xmm4[2],xmm0[3]
      a4:      	vpsrad	$0x1f, %xmm0, %xmm3
      a9:      	vpsrld	$0x14, %xmm3, %xmm3
      ae:      	vpaddd	%xmm3, %xmm0, %xmm0
      b2:      	vpsrad	$0xc, %xmm0, %xmm0
      b7:      	vpaddd	%xmm1, %xmm0, %xmm0
      bb:      	incl	%eax
      bd:      	cmpl	%eax, %ecx
      bf:      	jne	0x30 <_Z9PairCountiiii+0x30>
      c5:      	jmp	0x1c0 <_Z9PairCountiiii+0x1c0>
      ca:      	vpxor	%xmm0, %xmm0, %xmm0
      ce:      	xorl	%eax, %eax
      d0:      	cmpl	%ecx, %eax
      d2:      	jge	0x1be <_Z9PairCountiiii+0x1be>
      d8:      	vpextrd	$0x1, %xmm0, %r9d
      de:      	vmovd	%xmm0, %r10d
      e3:      	movl	%eax, %r8d
      e6:      	nopw	%cs:(%rax,%rax)
      f0:      	movl	%r10d, %r11d
      f3:      	imull	%r11d, %r11d
      f7:      	movl	%r9d, %ebx
      fa:      	imull	%ebx, %ebx
      fd:      	leal	(%rbx,%r11), %ebp
     101:      	cmpl	$0x4000000, %ebp        # imm = 0x4000000
     107:      	ja	0x147 <_Z9PairCountiiii+0x147>
     109:      	subl	%ebx, %r11d
     10c:      	leal	0xfff(%r11), %ebx
     113:      	testl	%r11d, %r11d
     116:      	cmovnsl	%r11d, %ebx
     11a:      	sarl	$0xc, %ebx
     11d:      	addl	%edi, %ebx
     11f:      	imull	%r9d, %r10d
     123:      	leal	0xfff(,%r10,2), %r9d
     12b:      	addl	%r10d, %r10d
     12e:      	cmovnsl	%r10d, %r9d
     132:      	sarl	$0xc, %r9d
     136:      	addl	%edx, %r9d
     139:      	incl	%r8d
     13c:      	movl	%ebx, %r10d
     13f:      	cmpl	%r8d, %ecx
     142:      	jne	0xf0 <_Z9PairCountiiii+0xf0>
     144:      	movl	%ecx, %r8d
     147:      	vpextrd	$0x2, %xmm0, %r9d
     14d:      	vpextrd	$0x3, %xmm0, %edi
     153:      	nopw	%cs:(%rax,%rax)
     160:      	movl	%r9d, %r10d
     163:      	imull	%r10d, %r10d
     167:      	movl	%edi, %r11d
     16a:      	imull	%r11d, %r11d
     16e:      	leal	(%r11,%r10), %ebx
     172:      	cmpl	$0x4000000, %ebx        # imm = 0x4000000
     178:      	ja	0x1b5 <_Z9PairCountiiii+0x1b5>
     17a:      	subl	%r11d, %r10d
     17d:      	leal	0xfff(%r10), %r11d
     184:      	testl	%r10d, %r10d
     187:      	cmovnsl	%r10d, %r11d
     18b:      	sarl	$0xc, %r11d
     18f:      	addl	%esi, %r11d
     192:      	imull	%edi, %r9d
     196:      	leal	0xfff(,%r9,2), %edi
     19e:      	addl	%r9d, %r9d
     1a1:      	cmovnsl	%r9d, %edi
     1a5:      	sarl	$0xc, %edi
     1a8:      	addl	%edx, %edi
     1aa:      	incl	%eax
     1ac:      	movl	%r11d, %r9d
     1af:      	cmpl	%eax, %ecx
     1b1:      	jne	0x160 <_Z9PairCountiiii+0x160>
     1b3:      	movl	%ecx, %eax
     1b5:      	leal	(%r8,%rax,2), %eax
     1b9:      	popq	%rbx
     1ba:      	popq	%r14
     1bc:      	popq	%rbp
     1bd:      	retq
     1be:      	movl	%eax, %ecx
     1c0:      	leal	(%rcx,%rcx,2), %eax
     1c3:      	popq	%rbx
     1c4:      	popq	%r14
     1c6:      	popq	%rbp
     1c7:      	retq
