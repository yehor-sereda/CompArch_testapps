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
	vxorps	%xmm2, %xmm2, %xmm2
	movq	%rdi, %rax
	vmovaps	%ymm2, %ymm3
	vmovaps	%ymm2, %ymm0
	vmovaps	%ymm2, %ymm1
	movq	%rcx, %rdx
	shrq	$4, %rdx
	salq	$6, %rdx
	leaq	64(%rdi,%rdx), %rdx
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L:
	vmovups	(%rax), %ymm4
	vmovaps	%ymm3, %ymm5
	addq	$64, %rax
	vsubps	%ymm1, %ymm4, %ymm1
	vmovups	-32(%rax), %ymm4
	cmpq	%rax, %rdx
	vsubps	%ymm0, %ymm4, %ymm0
	vmovaps	%ymm2, %ymm4
	vaddps	%ymm1, %ymm3, %ymm3
	vaddps	%ymm0, %ymm2, %ymm2
	vsubps	%ymm5, %ymm3, %ymm5
	vsubps	%ymm4, %ymm2, %ymm4
	vsubps	%ymm1, %ymm5, %ymm1
	vsubps	%ymm0, %ymm4, %ymm0
	jne	.L
	andq	$-16, %rcx
	vmovaps	%ymm1, 64(%rsp)
	leaq	16(%rcx), %rax
	vmovaps	%ymm0, 96(%rsp)
	vmovaps	%ymm3, (%rsp)
	vmovaps	%ymm2, 32(%rsp)
.L:
	cmpq	%r8, %rax
	jnb	.L
	movq	%r8, %rdx
	subq	%rax, %rdx
	leaq	-1(%rdx), %rcx
	cmpq	$6, %rcx
	jbe	.L
	vmovups	(%rdi,%rax,4), %ymm1
	vsubps	64(%rsp), %ymm1, %ymm1
	testb	$7, %dl
	vmovaps	(%rsp), %ymm0
	vaddps	%ymm0, %ymm1, %ymm2
	vsubps	%ymm0, %ymm2, %ymm0
	vmovaps	%ymm2, (%rsp)
	vsubps	%ymm1, %ymm0, %ymm0
	vmovaps	%ymm0, 64(%rsp)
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
	leaq	0(,%rsi,4), %r11
	addq	%rax, %rsi
	testb	$3, %dl
	vmovups	(%rdi,%rsi,4), %xmm1
	leaq	(%rsp,%r11), %r10
	vsubps	64(%rsp,%r11), %xmm1, %xmm1
	vmovaps	(%r10), %xmm0
	vaddps	%xmm0, %xmm1, %xmm2
	vsubps	%xmm0, %xmm2, %xmm0
	vsubps	%xmm1, %xmm0, %xmm0
	vmovaps	%xmm0, 64(%rsp,%r11)
	vmovaps	%xmm2, (%r10)
	je	.L
	andq	$-4, %rdx
	addl	%edx, %ecx
	addq	%rdx, %r9
.L:
	movslq	%ecx, %rdx
	vmovss	(%rdi,%r9,4), %xmm1
	vsubss	64(%rsp,%rdx,4), %xmm1, %xmm1
	vmovss	(%rsp,%rdx,4), %xmm0
	vaddss	%xmm1, %xmm0, %xmm2
	vsubss	%xmm0, %xmm2, %xmm0
	vmovss	%xmm2, (%rsp,%rdx,4)
	vsubss	%xmm1, %xmm0, %xmm0
	vmovss	%xmm0, 64(%rsp,%rdx,4)
	leal	1(%rcx), %edx
	movslq	%edx, %rdx
	leaq	(%rdx,%rax), %rsi
	cmpq	%r8, %rsi
	jnb	.L
	vmovss	(%rdi,%rsi,4), %xmm1
	vsubss	64(%rsp,%rdx,4), %xmm1, %xmm1
	vmovss	(%rsp,%rdx,4), %xmm0
	vaddss	%xmm1, %xmm0, %xmm2
	vsubss	%xmm0, %xmm2, %xmm0
	vmovss	%xmm2, (%rsp,%rdx,4)
	vsubss	%xmm1, %xmm0, %xmm0
	vmovss	%xmm0, 64(%rsp,%rdx,4)
	leal	2(%rcx), %edx
	movslq	%edx, %rdx
	addq	%rdx, %rax
	cmpq	%r8, %rax
	jnb	.L
	vmovss	(%rdi,%rax,4), %xmm1
	vsubss	64(%rsp,%rdx,4), %xmm1, %xmm1
	vmovss	(%rsp,%rdx,4), %xmm0
	vaddss	%xmm1, %xmm0, %xmm2
	vsubss	%xmm0, %xmm2, %xmm0
	vmovss	%xmm2, (%rsp,%rdx,4)
	vsubss	%xmm1, %xmm0, %xmm0
	vmovss	%xmm0, 64(%rsp,%rdx,4)
.L:
	vmovss	(%rsp), %xmm2
	vxorps	%xmm0, %xmm0, %xmm0
	vmovss	64(%rsp), %xmm1
	vxorps	.L(%rip), %xmm1, %xmm1
	vmovss	4(%rsp), %xmm4
	vaddss	%xmm0, %xmm2, %xmm0
	vsubss	%xmm2, %xmm0, %xmm2
	vsubss	%xmm2, %xmm1, %xmm1
	vaddss	%xmm1, %xmm0, %xmm2
	vsubss	%xmm0, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm0
	vsubss	%xmm0, %xmm4, %xmm4
	vmovss	68(%rsp), %xmm0
	vxorps	.L(%rip), %xmm0, %xmm3
	vaddss	%xmm4, %xmm2, %xmm1
	vsubss	%xmm2, %xmm1, %xmm0
	vsubss	%xmm4, %xmm0, %xmm0
	vsubss	%xmm0, %xmm3, %xmm2
	vmovss	8(%rsp), %xmm3
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	72(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	12(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm2, %xmm1, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	76(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	16(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	80(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	20(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	84(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	24(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	88(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	28(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	92(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	32(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	96(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	36(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	100(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	40(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	104(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	44(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	108(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	48(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	112(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	52(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	116(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	56(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vmovss	120(%rsp), %xmm2
	vxorps	.L(%rip), %xmm2, %xmm2
	vsubss	%xmm1, %xmm3, %xmm3
	vaddss	%xmm0, %xmm3, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vmovss	60(%rsp), %xmm3
	vsubss	%xmm0, %xmm2, %xmm2
	vaddss	%xmm1, %xmm2, %xmm0
	vsubss	%xmm1, %xmm0, %xmm1
	vsubss	%xmm2, %xmm1, %xmm1
	vsubss	%xmm1, %xmm3, %xmm3
	vmovss	124(%rsp), %xmm1
	vxorps	.L(%rip), %xmm1, %xmm1
	vaddss	%xmm0, %xmm3, %xmm2
	vsubss	%xmm0, %xmm2, %xmm0
	vsubss	%xmm3, %xmm0, %xmm0
	vsubss	%xmm0, %xmm1, %xmm0
	vaddss	%xmm0, %xmm2, %xmm0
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
