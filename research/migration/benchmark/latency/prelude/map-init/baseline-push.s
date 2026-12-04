
/mnt/carbon-depfiles-build/prelude-validation/opt-baseline/lib/carbon/carbon-busybox:     file format elf64-x86-64


Disassembly of section .text:

00000000027f4540 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE>:
 27f4540:	53                   	push   %rbx
 27f4541:	48 83 ec 10          	sub    $0x10,%rsp
 27f4545:	48 89 74 24 08       	mov    %rsi,0x8(%rsp)
 27f454a:	48 8b 07             	mov    (%rdi),%rax
 27f454d:	48 85 c0             	test   %rax,%rax
 27f4550:	0f 85 fe 00 00 00    	jne    27f4654 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x114>
 27f4556:	8b 47 10             	mov    0x10(%rdi),%eax
 27f4559:	3b 47 14             	cmp    0x14(%rdi),%eax
 27f455c:	0f 83 1b 01 00 00    	jae    27f467d <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x13d>
 27f4562:	48 8b 4f 08          	mov    0x8(%rdi),%rcx
 27f4566:	48 89 34 c1          	mov    %rsi,(%rcx,%rax,8)
 27f456a:	ff 47 10             	incl   0x10(%rdi)
 27f456d:	8b 47 50             	mov    0x50(%rdi),%eax
 27f4570:	8b b7 90 00 00 00    	mov    0x90(%rdi),%esi
 27f4576:	3b 47 54             	cmp    0x54(%rdi),%eax
 27f4579:	0f 83 22 01 00 00    	jae    27f46a1 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x161>
 27f457f:	48 8b 4f 48          	mov    0x48(%rdi),%rcx
 27f4583:	89 34 81             	mov    %esi,(%rcx,%rax,4)
 27f4586:	ff 47 50             	incl   0x50(%rdi)
 27f4589:	8b 87 d0 00 00 00    	mov    0xd0(%rdi),%eax
 27f458f:	8b b7 10 01 00 00    	mov    0x110(%rdi),%esi
 27f4595:	3b 87 d4 00 00 00    	cmp    0xd4(%rdi),%eax
 27f459b:	0f 83 2a 01 00 00    	jae    27f46cb <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x18b>
 27f45a1:	48 8b 8f c8 00 00 00 	mov    0xc8(%rdi),%rcx
 27f45a8:	89 34 81             	mov    %esi,(%rcx,%rax,4)
 27f45ab:	ff 87 d0 00 00 00    	incl   0xd0(%rdi)
 27f45b1:	48 81 c7 48 01 00 00 	add    $0x148,%rdi
 27f45b8:	e8 b3 03 00 00       	call   27f4970 <_ZN6Carbon11StableStackINS_3MapINS_5SemIR6InstIdES3_Ll256ENS_17DefaultKeyContextEEELi8EE8PushSlotEv>
 27f45bd:	48 89 c3             	mov    %rax,%rbx
 27f45c0:	48 8d 78 10          	lea    0x10(%rax),%rdi
 27f45c4:	ba 10 09 00 00       	mov    $0x910,%edx
 27f45c9:	31 f6                	xor    %esi,%esi
 27f45cb:	e8 f0 b3 ab 05       	call   82af9c0 <memset@plt>
 27f45d0:	48 8d 43 20          	lea    0x20(%rbx),%rax
 27f45d4:	c7 43 14 00 01 00 00 	movl   $0x100,0x14(%rbx)
 27f45db:	48 c7 03 00 01 00 00 	movq   $0x100,(%rbx)
 27f45e2:	48 89 43 08          	mov    %rax,0x8(%rbx)
 27f45e6:	0f 57 c0             	xorps  %xmm0,%xmm0
 27f45e9:	0f 29 43 20          	movaps %xmm0,0x20(%rbx)
 27f45ed:	0f 29 43 30          	movaps %xmm0,0x30(%rbx)
 27f45f1:	0f 29 43 40          	movaps %xmm0,0x40(%rbx)
 27f45f5:	0f 29 43 50          	movaps %xmm0,0x50(%rbx)
 27f45f9:	0f 29 43 60          	movaps %xmm0,0x60(%rbx)
 27f45fd:	0f 29 43 70          	movaps %xmm0,0x70(%rbx)
 27f4601:	0f 29 83 80 00 00 00 	movaps %xmm0,0x80(%rbx)
 27f4608:	0f 29 83 90 00 00 00 	movaps %xmm0,0x90(%rbx)
 27f460f:	0f 29 83 a0 00 00 00 	movaps %xmm0,0xa0(%rbx)
 27f4616:	0f 29 83 b0 00 00 00 	movaps %xmm0,0xb0(%rbx)
 27f461d:	0f 29 83 c0 00 00 00 	movaps %xmm0,0xc0(%rbx)
 27f4624:	0f 29 83 d0 00 00 00 	movaps %xmm0,0xd0(%rbx)
 27f462b:	0f 29 83 e0 00 00 00 	movaps %xmm0,0xe0(%rbx)
 27f4632:	0f 29 83 f0 00 00 00 	movaps %xmm0,0xf0(%rbx)
 27f4639:	0f 29 83 00 01 00 00 	movaps %xmm0,0x100(%rbx)
 27f4640:	0f 29 83 10 01 00 00 	movaps %xmm0,0x110(%rbx)
 27f4647:	c7 43 10 e0 00 00 00 	movl   $0xe0,0x10(%rbx)
 27f464e:	48 83 c4 10          	add    $0x10,%rsp
 27f4652:	5b                   	pop    %rbx
 27f4653:	c3                   	ret
 27f4654:	48 8d 54 24 0c       	lea    0xc(%rsp),%rdx
 27f4659:	48 8d 74 24 08       	lea    0x8(%rsp),%rsi
 27f465e:	48 89 fb             	mov    %rdi,%rbx
 27f4661:	48 89 c7             	mov    %rax,%rdi
 27f4664:	e8 87 00 00 00       	call   27f46f0 <_ZN6Carbon8Internal8VLogImplITnNS_14TemplateStringEXtlNS2_ILi28EEEtlA29_cLc71ELc101ELc110ELc101ELc114ELc105ELc99ELc82ELc101ELc103ELc105ELc111ELc110ELc32ELc80ELc117ELc115ELc104ELc58ELc32ELc123ELc48ELc125ELc32ELc123ELc49ELc125ELc10EEEEJRNS_5SemIR9GenericIdERNS5_16GenericInstIndex6RegionEEEEvPN4llvm11raw_ostreamEDpOT0_>
 27f4669:	48 89 df             	mov    %rbx,%rdi
 27f466c:	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
 27f4671:	8b 47 10             	mov    0x10(%rdi),%eax
 27f4674:	3b 47 14             	cmp    0x14(%rdi),%eax
 27f4677:	0f 82 e5 fe ff ff    	jb     27f4562 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x22>
 27f467d:	48 8d 47 08          	lea    0x8(%rdi),%rax
 27f4681:	48 89 fb             	mov    %rdi,%rbx
 27f4684:	48 89 c7             	mov    %rax,%rdi
 27f4687:	e8 a4 02 00 00       	call   27f4930 <_ZN4llvm23SmallVectorTemplateBaseIN6Carbon5Check18GenericRegionStack14PendingGenericELb1EE15growAndPushBackES4_>
 27f468c:	48 89 df             	mov    %rbx,%rdi
 27f468f:	8b 47 50             	mov    0x50(%rdi),%eax
 27f4692:	8b b7 90 00 00 00    	mov    0x90(%rdi),%esi
 27f4698:	3b 47 54             	cmp    0x54(%rdi),%eax
 27f469b:	0f 82 de fe ff ff    	jb     27f457f <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x3f>
 27f46a1:	48 8d 47 48          	lea    0x48(%rdi),%rax
 27f46a5:	48 89 fb             	mov    %rdi,%rbx
 27f46a8:	48 89 c7             	mov    %rax,%rdi
 27f46ab:	e8 80 e0 e0 ff       	call   2602730 <_ZN4llvm23SmallVectorTemplateBaseIiLb1EE15growAndPushBackEi>
 27f46b0:	48 89 df             	mov    %rbx,%rdi
 27f46b3:	8b 87 d0 00 00 00    	mov    0xd0(%rdi),%eax
 27f46b9:	8b b7 10 01 00 00    	mov    0x110(%rdi),%esi
 27f46bf:	3b 87 d4 00 00 00    	cmp    0xd4(%rdi),%eax
 27f46c5:	0f 82 d6 fe ff ff    	jb     27f45a1 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x61>
 27f46cb:	48 8d 87 c8 00 00 00 	lea    0xc8(%rdi),%rax
 27f46d2:	48 89 fb             	mov    %rdi,%rbx
 27f46d5:	48 89 c7             	mov    %rax,%rdi
 27f46d8:	e8 53 e0 e0 ff       	call   2602730 <_ZN4llvm23SmallVectorTemplateBaseIiLb1EE15growAndPushBackEi>
 27f46dd:	48 89 df             	mov    %rbx,%rdi
 27f46e0:	e9 cc fe ff ff       	jmp    27f45b1 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x71>

Disassembly of section .init:

Disassembly of section .fini:

Disassembly of section __lcxx_override:

Disassembly of section google_malloc:

Disassembly of section malloc_hook:

Disassembly of section .plt:
