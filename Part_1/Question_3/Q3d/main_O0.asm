
// We included only the required small part of main's disassembly. The complete disassembly file
// is huge and contains the assembly implementation from all the statically linked libraries
// used by the program, which are unecessary to have for our purpose.

results/bin/sum_O0:     file format elf64-littleaarch64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .text:

00000000004007b0 <main>:
  4007b0:	d10143ff 	sub	sp, sp, #0x50
  4007b4:	a9047bfd 	stp	x29, x30, [sp, #64]
  4007b8:	910103fd 	add	x29, sp, #0x40
  4007bc:	b9000fe0 	str	w0, [sp, #12]
  4007c0:	f90003e1 	str	x1, [sp]
  4007c4:	f0000460 	adrp	x0, 48f000 <_nl_current_used>
  4007c8:	f9462c00 	ldr	x0, [x0, #3160]
  4007cc:	f9400001 	ldr	x1, [x0]
  4007d0:	f9001fe1 	str	x1, [sp, #56]
  4007d4:	d2800001 	mov	x1, #0x0                   	// #0
  4007d8:	b9400fe0 	ldr	w0, [sp, #12]
  4007dc:	7100081f 	cmp	w0, #0x2
  4007e0:	54000060 	b.eq	4007ec <main+0x3c>  // b.none
  4007e4:	52800020 	mov	w0, #0x1                   	// #1
  4007e8:	14000029 	b	40088c <main+0xdc>
  4007ec:	f94003e0 	ldr	x0, [sp]
  4007f0:	91002000 	add	x0, x0, #0x8
  4007f4:	f9400000 	ldr	x0, [x0]
  4007f8:	910063e1 	add	x1, sp, #0x18
  4007fc:	52800142 	mov	w2, #0xa                   	// #10
  400800:	940003b5 	bl	4016d4 <__strtol>
  400804:	f9001be0 	str	x0, [sp, #48]
  400808:	f9400fe0 	ldr	x0, [sp, #24]
  40080c:	39400000 	ldrb	w0, [x0]
  400810:	7100001f 	cmp	w0, #0x0
  400814:	54000101 	b.ne	400834 <main+0x84>  // b.any
  400818:	f9401be0 	ldr	x0, [sp, #48]
  40081c:	f100001f 	cmp	x0, #0x0
  400820:	540000ad 	b.le	400834 <main+0x84>
  400824:	f9401be1 	ldr	x1, [sp, #48]
  400828:	b2407be0 	mov	x0, #0x7fffffff            	// #2147483647
  40082c:	eb00003f 	cmp	x1, x0
  400830:	5400006d 	b.le	40083c <main+0x8c>
  400834:	52800020 	mov	w0, #0x1                   	// #1
  400838:	14000015 	b	40088c <main+0xdc>
  40083c:	f90013ff 	str	xzr, [sp, #32]
  400840:	d2800020 	mov	x0, #0x1                   	// #1
  400844:	f90017e0 	str	x0, [sp, #40]
  400848:	14000008 	b	400868 <main+0xb8>
  40084c:	f94013e1 	ldr	x1, [sp, #32]
  400850:	f94017e0 	ldr	x0, [sp, #40]
  400854:	8b000020 	add	x0, x1, x0
  400858:	f90013e0 	str	x0, [sp, #32]
  40085c:	f94017e0 	ldr	x0, [sp, #40]
  400860:	91000400 	add	x0, x0, #0x1
  400864:	f90017e0 	str	x0, [sp, #40]
  400868:	f94017e1 	ldr	x1, [sp, #40]
  40086c:	f9401be0 	ldr	x0, [sp, #48]
  400870:	eb00003f 	cmp	x1, x0
  400874:	54fffecd 	b.le	40084c <main+0x9c>
  400878:	f94013e1 	ldr	x1, [sp, #32]
  40087c:	900002a0 	adrp	x0, 454000 <_Unwind_Find_FDE+0x140>
  400880:	913c6000 	add	x0, x0, #0xf18
  400884:	9400058b 	bl	401eb0 <_IO_printf>
  400888:	52800000 	mov	w0, #0x0                   	// #0
  40088c:	2a0003e1 	mov	w1, w0
  400890:	f0000460 	adrp	x0, 48f000 <_nl_current_used>
  400894:	f9462c00 	ldr	x0, [x0, #3160]
  400898:	f9401fe3 	ldr	x3, [sp, #56]
  40089c:	f9400002 	ldr	x2, [x0]
  4008a0:	eb020063 	subs	x3, x3, x2
  4008a4:	d2800002 	mov	x2, #0x0                   	// #0
  4008a8:	54000040 	b.eq	4008b0 <main+0x100>  // b.none
  4008ac:	94004395 	bl	411700 <__stack_chk_fail>
  4008b0:	2a0103e0 	mov	w0, w1
  4008b4:	a9447bfd 	ldp	x29, x30, [sp, #64]
  4008b8:	910143ff 	add	sp, sp, #0x50
  4008bc:	d65f03c0 	ret

Disassembly of section .fini:
