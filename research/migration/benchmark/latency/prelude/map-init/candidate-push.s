
/mnt/carbon-roadmap-build/prelude/map-init/install/lib/carbon/carbon-busybox:     file format elf64-x86-64


Disassembly of section .text:

00000000027f4510 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE>:
 27f4510:	53                   	push   %rbx
 27f4511:	48 83 ec 10          	sub    $0x10,%rsp
 27f4515:	48 89 74 24 08       	mov    %rsi,0x8(%rsp)
 27f451a:	48 8b 07             	mov    (%rdi),%rax
 27f451d:	48 85 c0             	test   %rax,%rax
 27f4520:	0f 85 eb 00 00 00    	jne    27f4611 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x101>
 27f4526:	8b 47 10             	mov    0x10(%rdi),%eax
 27f4529:	3b 47 14             	cmp    0x14(%rdi),%eax
 27f452c:	0f 83 08 01 00 00    	jae    27f463a <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x12a>
 27f4532:	48 8b 4f 08          	mov    0x8(%rdi),%rcx
 27f4536:	48 89 34 c1          	mov    %rsi,(%rcx,%rax,8)
 27f453a:	ff 47 10             	incl   0x10(%rdi)
 27f453d:	8b 47 50             	mov    0x50(%rdi),%eax
 27f4540:	8b b7 90 00 00 00    	mov    0x90(%rdi),%esi
 27f4546:	3b 47 54             	cmp    0x54(%rdi),%eax
 27f4549:	0f 83 0f 01 00 00    	jae    27f465e <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x14e>
 27f454f:	48 8b 4f 48          	mov    0x48(%rdi),%rcx
 27f4553:	89 34 81             	mov    %esi,(%rcx,%rax,4)
 27f4556:	ff 47 50             	incl   0x50(%rdi)
 27f4559:	8b 87 d0 00 00 00    	mov    0xd0(%rdi),%eax
 27f455f:	8b b7 10 01 00 00    	mov    0x110(%rdi),%esi
 27f4565:	3b 87 d4 00 00 00    	cmp    0xd4(%rdi),%eax
 27f456b:	0f 83 17 01 00 00    	jae    27f4688 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x178>
 27f4571:	48 8b 8f c8 00 00 00 	mov    0xc8(%rdi),%rcx
 27f4578:	89 34 81             	mov    %esi,(%rcx,%rax,4)
 27f457b:	ff 87 d0 00 00 00    	incl   0xd0(%rdi)
 27f4581:	48 81 c7 48 01 00 00 	add    $0x148,%rdi
 27f4588:	e8 a3 03 00 00       	call   27f4930 <_ZN6Carbon11StableStackINS_3MapINS_5SemIR6InstIdES3_Ll256ENS_17DefaultKeyContextEEELi8EE8PushSlotEv>
 27f458d:	48 8d 48 20          	lea    0x20(%rax),%rcx
 27f4591:	c7 40 14 00 01 00 00 	movl   $0x100,0x14(%rax)
 27f4598:	48 c7 00 00 01 00 00 	movq   $0x100,(%rax)
 27f459f:	48 89 48 08          	mov    %rcx,0x8(%rax)
 27f45a3:	0f 57 c0             	xorps  %xmm0,%xmm0
 27f45a6:	0f 29 40 20          	movaps %xmm0,0x20(%rax)
 27f45aa:	0f 29 40 30          	movaps %xmm0,0x30(%rax)
 27f45ae:	0f 29 40 40          	movaps %xmm0,0x40(%rax)
 27f45b2:	0f 29 40 50          	movaps %xmm0,0x50(%rax)
 27f45b6:	0f 29 40 60          	movaps %xmm0,0x60(%rax)
 27f45ba:	0f 29 40 70          	movaps %xmm0,0x70(%rax)
 27f45be:	0f 29 80 80 00 00 00 	movaps %xmm0,0x80(%rax)
 27f45c5:	0f 29 80 90 00 00 00 	movaps %xmm0,0x90(%rax)
 27f45cc:	0f 29 80 a0 00 00 00 	movaps %xmm0,0xa0(%rax)
 27f45d3:	0f 29 80 b0 00 00 00 	movaps %xmm0,0xb0(%rax)
 27f45da:	0f 29 80 c0 00 00 00 	movaps %xmm0,0xc0(%rax)
 27f45e1:	0f 29 80 d0 00 00 00 	movaps %xmm0,0xd0(%rax)
 27f45e8:	0f 29 80 e0 00 00 00 	movaps %xmm0,0xe0(%rax)
 27f45ef:	0f 29 80 f0 00 00 00 	movaps %xmm0,0xf0(%rax)
 27f45f6:	0f 29 80 00 01 00 00 	movaps %xmm0,0x100(%rax)
 27f45fd:	0f 29 80 10 01 00 00 	movaps %xmm0,0x110(%rax)
 27f4604:	c7 40 10 e0 00 00 00 	movl   $0xe0,0x10(%rax)
 27f460b:	48 83 c4 10          	add    $0x10,%rsp
 27f460f:	5b                   	pop    %rbx
 27f4610:	c3                   	ret
 27f4611:	48 8d 54 24 0c       	lea    0xc(%rsp),%rdx
 27f4616:	48 8d 74 24 08       	lea    0x8(%rsp),%rsi
 27f461b:	48 89 fb             	mov    %rdi,%rbx
 27f461e:	48 89 c7             	mov    %rax,%rdi
 27f4621:	e8 8a 00 00 00       	call   27f46b0 <_ZN6Carbon8Internal8VLogImplITnNS_14TemplateStringEXtlNS2_ILi28EEEtlA29_cLc71ELc101ELc110ELc101ELc114ELc105ELc99ELc82ELc101ELc103ELc105ELc111ELc110ELc32ELc80ELc117ELc115ELc104ELc58ELc32ELc123ELc48ELc125ELc32ELc123ELc49ELc125ELc10EEEEJRNS_5SemIR9GenericIdERNS5_16GenericInstIndex6RegionEEEEvPN4llvm11raw_ostreamEDpOT0_>
 27f4626:	48 89 df             	mov    %rbx,%rdi
 27f4629:	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
 27f462e:	8b 47 10             	mov    0x10(%rdi),%eax
 27f4631:	3b 47 14             	cmp    0x14(%rdi),%eax
 27f4634:	0f 82 f8 fe ff ff    	jb     27f4532 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x22>
 27f463a:	48 8d 47 08          	lea    0x8(%rdi),%rax
 27f463e:	48 89 fb             	mov    %rdi,%rbx
 27f4641:	48 89 c7             	mov    %rax,%rdi
 27f4644:	e8 a7 02 00 00       	call   27f48f0 <_ZN4llvm23SmallVectorTemplateBaseIN6Carbon5Check18GenericRegionStack14PendingGenericELb1EE15growAndPushBackES4_>
 27f4649:	48 89 df             	mov    %rbx,%rdi
 27f464c:	8b 47 50             	mov    0x50(%rdi),%eax
 27f464f:	8b b7 90 00 00 00    	mov    0x90(%rdi),%esi
 27f4655:	3b 47 54             	cmp    0x54(%rdi),%eax
 27f4658:	0f 82 f1 fe ff ff    	jb     27f454f <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x3f>
 27f465e:	48 8d 47 48          	lea    0x48(%rdi),%rax
 27f4662:	48 89 fb             	mov    %rdi,%rbx
 27f4665:	48 89 c7             	mov    %rax,%rdi
 27f4668:	e8 c3 e0 e0 ff       	call   2602730 <_ZN4llvm23SmallVectorTemplateBaseIiLb1EE15growAndPushBackEi>
 27f466d:	48 89 df             	mov    %rbx,%rdi
 27f4670:	8b 87 d0 00 00 00    	mov    0xd0(%rdi),%eax
 27f4676:	8b b7 10 01 00 00    	mov    0x110(%rdi),%esi
 27f467c:	3b 87 d4 00 00 00    	cmp    0xd4(%rdi),%eax
 27f4682:	0f 82 e9 fe ff ff    	jb     27f4571 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x61>
 27f4688:	48 8d 87 c8 00 00 00 	lea    0xc8(%rdi),%rax
 27f468f:	48 89 fb             	mov    %rdi,%rbx
 27f4692:	48 89 c7             	mov    %rax,%rdi
 27f4695:	e8 96 e0 e0 ff       	call   2602730 <_ZN4llvm23SmallVectorTemplateBaseIiLb1EE15growAndPushBackEi>
 27f469a:	48 89 df             	mov    %rbx,%rdi
 27f469d:	e9 df fe ff ff       	jmp    27f4581 <_ZN6Carbon5Check18GenericRegionStack4PushENS1_14PendingGenericE+0x71>

Disassembly of section .init:

Disassembly of section .fini:

Disassembly of section __lcxx_override:

Disassembly of section google_malloc:

Disassembly of section malloc_hook:

Disassembly of section .plt:
