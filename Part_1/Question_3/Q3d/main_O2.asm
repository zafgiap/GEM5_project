
// We included only the required small part of main's disassembly. The complete disassembly file
// is huge and contains the assembly implementation from all the statically linked libraries
// used by the program, which are unecessary to have for our purpose.

results/bin/sum_O2:     file format elf64-littleaarch64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .text:

0000000000400600 <main>:
  400600:	d10083ff 	sub	sp, sp, #0x20
  400604:	f0000462 	adrp	x2, 48f000 <_IO_file_jumps+0x18>
  400608:	f9462c42 	ldr	x2, [x2, #3160]
  40060c:	a9017bfd 	stp	x29, x30, [sp, #16]
  400610:	910043fd 	add	x29, sp, #0x10
  400614:	f9400043 	ldr	x3, [x2]
  400618:	f90007e3 	str	x3, [sp, #8]
  40061c:	d2800003 	mov	x3, #0x0                   	// #0
  400620:	7100081f 	cmp	w0, #0x2
  400624:	54000180 	b.eq	400654 <main+0x54>  // b.none
  400628:	52800020 	mov	w0, #0x1                   	// #1
  40062c:	f0000461 	adrp	x1, 48f000 <_IO_file_jumps+0x18>
  400630:	f9462c21 	ldr	x1, [x1, #3160]
  400634:	f94007e3 	ldr	x3, [sp, #8]
  400638:	f9400022 	ldr	x2, [x1]
  40063c:	eb020063 	subs	x3, x3, x2
  400640:	d2800002 	mov	x2, #0x0                   	// #0
  400644:	540003a1 	b.ne	4006b8 <main+0xb8>  // b.any
  400648:	a9417bfd 	ldp	x29, x30, [sp, #16]
  40064c:	910083ff 	add	sp, sp, #0x20
  400650:	d65f03c0 	ret
  400654:	f9400420 	ldr	x0, [x1, #8]
  400658:	52800142 	mov	w2, #0xa                   	// #10
  40065c:	910003e1 	mov	x1, sp
  400660:	9400040d 	bl	401694 <__strtol>
  400664:	f94003e1 	ldr	x1, [sp]
  400668:	39400021 	ldrb	w1, [x1]
  40066c:	35fffde1 	cbnz	w1, 400628 <main+0x28>
  400670:	d1000402 	sub	x2, x0, #0x1
  400674:	b27f77e1 	mov	x1, #0x7ffffffe            	// #2147483646
  400678:	eb01005f 	cmp	x2, x1
  40067c:	54fffd68 	b.hi	400628 <main+0x28>  // b.pmore
  400680:	91000401 	add	x1, x0, #0x1
  400684:	d2800002 	mov	x2, #0x0                   	// #0
  400688:	d2800020 	mov	x0, #0x1                   	// #1
  40068c:	d503201f 	nop
  400690:	8b000042 	add	x2, x2, x0
  400694:	91000400 	add	x0, x0, #0x1
  400698:	eb00003f 	cmp	x1, x0
  40069c:	54ffffa1 	b.ne	400690 <main+0x90>  // b.any
  4006a0:	d0000281 	adrp	x1, 452000 <_Unwind_Find_FDE+0x200>
  4006a4:	52800040 	mov	w0, #0x2                   	// #2
  4006a8:	91396021 	add	x1, x1, #0xe58
  4006ac:	94002ec5 	bl	40c1c0 <___printf_chk>
  4006b0:	52800000 	mov	w0, #0x0                   	// #0
  4006b4:	17ffffde 	b	40062c <main+0x2c>
  4006b8:	94002ef6 	bl	40c290 <__stack_chk_fail>

Disassembly of section .fini:
