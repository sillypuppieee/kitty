/* SPDX-License-Identifier: GPL-2.0-only */
/* Use the 32-bit kernel ABI without depending on a multilib C library. */
	.text
	.global _start
_start:
	movl $1, %eax
	xorl %ebx, %ebx
	int $0x80

	.section .note.GNU-stack,"",@progbits
