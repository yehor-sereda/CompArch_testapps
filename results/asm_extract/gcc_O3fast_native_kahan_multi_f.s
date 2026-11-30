sum_kahan_multi_f:
	endbr64
	pushq	%rbp
	vpxor	%xmm0, %xmm0, %xmm0
	movq	%rsi, %r8
	movq	%rsp, %rbp
	andq	$-32, %rsp
	subq	$160, %rsp
	movq	%fs:40, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	cmpq	$15, %rsi
	vmovdqa	%ymm0, (%rsp)
	vmovdqa	%ymm0, 32(%rsp)
	vmovdqa	%ymm0, 64(%rsp)
	vmovdqa	%ymm0, 96(%rsp)
	jbe	.L
	leaq	-16(%rsi), %rcx
	vxorps	%xmm0, %xmm0, %xmm0
	movq	%rdi, %rax
	movq	%rcx, %rdx
	vmovaps	%ymm0, %ymm1
	shrq	$4, %rdx
	salq	$6, %rdx
	leaq	64(%rdi,%rdx), %rdx
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L:
	vaddps	(%rax), %ymm1, %ymm1
	vaddps	32(%rax), %ymm0, %ymm0
	addq	$64, %rax
	cmpq	%rax, %rdx
	jne	.L
	andq	$-16, %rcx
	vmovaps	%ymm1, (%rsp)
	leaq	16(%rcx), %rax
	vmovaps	%ymm0, 32(%rsp)
.L:
	cmpq	%r8, %rax
	jnb	.L
	movq	%r8, %rdx
	subq	%rax, %rdx
	leaq	-1(%rdx), %rcx
	cmpq	$6, %rcx
	jbe	.L
	vmovups	(%rdi,%rax,4), %ymm0
	vaddps	(%rsp), %ymm0, %ymm0
	testb	$7, %dl
	vmovaps	%ymm0, (%rsp)
	je	.L
	movq	%rdx, %rsi
	andq	$-8, %rsi
	movl	%esi, %ecx
	leaq	(%rax,%rsi), %r9
.L:
	subq	%rsi, %rdx
	leaq	-1(%rdx), %r10
	cmpq	$2, %r10
	jbe	.L
	leaq	0(,%rsi,4), %r10
	addq	%rax, %rsi
	vxorps	%xmm1, %xmm1, %xmm1
	testb	$3, %dl
	leaq	64(%rsp,%r10), %r11
	vmovups	(%rdi,%rsi,4), %xmm0
	vsubps	(%r11), %xmm0, %xmm0
	vaddps	(%rsp,%r10), %xmm0, %xmm0
	vmovaps	%xmm1, (%r11)
	vmovaps	%xmm0, (%rsp,%r10)
	je	.L
	andq	$-4, %rdx
	addl	%edx, %ecx
	addq	%rdx, %r9
.L:
	movslq	%ecx, %rdx
	vmovss	(%rsp,%rdx,4), %xmm0
	vsubss	64(%rsp,%rdx,4), %xmm0, %xmm0
	movl	$0x00000000, 64(%rsp,%rdx,4)
	vaddss	(%rdi,%r9,4), %xmm0, %xmm0
	vmovss	%xmm0, (%rsp,%rdx,4)
	leal	1(%rcx), %edx
	movslq	%edx, %rdx
	leaq	(%rdx,%rax), %rsi
	cmpq	%r8, %rsi
	jnb	.L
	vmovss	(%rsp,%rdx,4), %xmm0
	vsubss	64(%rsp,%rdx,4), %xmm0, %xmm0
	movl	$0x00000000, 64(%rsp,%rdx,4)
	vaddss	(%rdi,%rsi,4), %xmm0, %xmm0
	vmovss	%xmm0, (%rsp,%rdx,4)
	leal	2(%rcx), %edx
	movslq	%edx, %rdx
	addq	%rdx, %rax
	cmpq	%r8, %rax
	jnb	.L
	vmovss	(%rsp,%rdx,4), %xmm0
	vsubss	64(%rsp,%rdx,4), %xmm0, %xmm0
	movl	$0x00000000, 64(%rsp,%rdx,4)
	vaddss	(%rdi,%rax,4), %xmm0, %xmm0
	vmovss	%xmm0, (%rsp,%rdx,4)
.L:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	vmovaps	32(%rsp), %ymm0
	vmovaps	64(%rsp), %ymm1
	vaddps	(%rsp), %ymm0, %ymm0
	vaddps	96(%rsp), %ymm1, %ymm1
	vsubps	%ymm1, %ymm0, %ymm0
	vextractf128	$0x1, %ymm0, %xmm1
	vaddps	%xmm0, %xmm1, %xmm0
	vmovhlps	%xmm0, %xmm0, %xmm1
	vaddps	%xmm0, %xmm1, %xmm1
	vshufps	$85, %xmm1, %xmm1, %xmm0
	vaddps	%xmm1, %xmm0, %xmm0
	jne	.L
	vzeroupper
	leave
	ret
.L:
	movq	%rax, %r9
	xorl	%esi, %esi
	xorl	%ecx, %ecx
	jmp	.L
.L:
	vzeroupper
	call	__stack_chk_fail@PLT
