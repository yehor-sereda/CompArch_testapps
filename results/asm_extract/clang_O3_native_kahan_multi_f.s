sum_kahan_multi_f:                      # @sum_kahan_multi_f
# %bb.0:
	pushq	%rax
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, -64(%rsp)
	vmovups	%ymm0, -32(%rsp)
	vmovups	%ymm0, -128(%rsp)
	vmovups	%ymm0, -96(%rsp)
	cmpq	$16, %rsi
	jae	.L
# %bb.1:
	vxorps	%xmm1, %xmm1, %xmm1
	xorl	%r8d, %r8d
	movq	%rsi, %rax
	subq	%r8, %rax
	ja	.L
	jmp	.L
.L:
	vmovups	-128(%rsp), %ymm1
	vmovups	-64(%rsp), %ymm0
	vmovups	-32(%rsp), %ymm2
	vmovss	-92(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm4, %xmm4, %xmm4
	vpunpckldq	%xmm3, %xmm4, %xmm3     # xmm3 = xmm4[0],xmm3[0],xmm4[1],xmm3[1]
	vinsertf128	$1, -80(%rsp), %ymm3, %ymm3
	vmovddup	-88(%rsp), %xmm4                # xmm4 = mem[0,0]
	vblendps	$12, %ymm4, %ymm3, %ymm3        # ymm3 = ymm3[0,1],ymm4[2,3],ymm3[4,5,6,7]
	xorl	%r8d, %r8d
	.p2align	4
.L:                                # =>This Inner Loop Header: Depth=1
	vmovaps	%ymm2, %ymm4
	vmovaps	%ymm0, %ymm2
	movq	%r8, %rax
	vmovups	(%rdi,%r8,4), %ymm0
	vsubps	%ymm1, %ymm0, %ymm1
	vmovups	32(%rdi,%r8,4), %ymm0
	vsubps	%ymm3, %ymm0, %ymm3
	vaddps	%ymm1, %ymm2, %ymm0
	vsubps	%ymm2, %ymm0, %ymm2
	vsubps	%ymm1, %ymm2, %ymm1
	vaddps	%ymm3, %ymm4, %ymm2
	vsubps	%ymm4, %ymm2, %ymm4
	vsubps	%ymm3, %ymm4, %ymm3
	addq	$16, %r8
	addq	$32, %rax
	cmpq	%rsi, %rax
	jbe	.L
# %bb.4:
	vmovups	%ymm1, -128(%rsp)
	vextractf128	$1, %ymm0, %xmm1
	vshufps	$255, %xmm1, %xmm1, %xmm1       # xmm1 = xmm1[3,3,3,3]
	vmovups	%ymm0, -64(%rsp)
	vmovups	%ymm3, -96(%rsp)
	vmovups	%ymm2, -32(%rsp)
	movq	%rsi, %rax
	subq	%r8, %rax
	jbe	.L
.L:
	leaq	(%rdi,%r8,4), %rcx
	cmpq	$3, %rax
	ja	.L
# %bb.7:
	xorl	%edx, %edx
	jmp	.L
.L:
	cmpq	$16, %rax
	jae	.L
# %bb.10:
	xorl	%edx, %edx
	jmp	.L
.L:
	movl	%esi, %r9d
	andl	$15, %r9d
	movq	%rax, %rdx
	subq	%r9, %rdx
	movq	%rsi, %r10
	andq	$-16, %r10
	subq	%r8, %r10
	leaq	(%rdi,%r8,4), %rdi
	addq	$32, %rdi
	xorl	%r8d, %r8d
	.p2align	4
.L:                               # =>This Inner Loop Header: Depth=1
	vmovups	-32(%rdi,%r8,4), %ymm0
	vmovups	(%rdi,%r8,4), %ymm1
	vsubps	-128(%rsp,%r8,4), %ymm0, %ymm0
	vsubps	-96(%rsp,%r8,4), %ymm1, %ymm1
	vmovups	-64(%rsp,%r8,4), %ymm2
	vmovups	-32(%rsp,%r8,4), %ymm3
	vaddps	%ymm0, %ymm2, %ymm4
	vaddps	%ymm1, %ymm3, %ymm5
	vsubps	%ymm2, %ymm4, %ymm2
	vsubps	%ymm3, %ymm5, %ymm3
	vsubps	%ymm0, %ymm2, %ymm0
	vsubps	%ymm1, %ymm3, %ymm1
	vmovups	%ymm0, -128(%rsp,%r8,4)
	vmovups	%ymm1, -96(%rsp,%r8,4)
	vmovups	%ymm4, -64(%rsp,%r8,4)
	vmovups	%ymm5, -32(%rsp,%r8,4)
	addq	$16, %r8
	cmpq	%r8, %r10
	jne	.L
# %bb.13:
	testq	%r9, %r9
	je	.L
# %bb.14:
	cmpl	$4, %r9d
	jb	.L
.L:
	movq	%rdx, %rdi
	andl	$3, %esi
	movq	%rax, %rdx
	subq	%rsi, %rdx
	.p2align	4
.L:                               # =>This Inner Loop Header: Depth=1
	vmovups	(%rcx,%rdi,4), %xmm0
	vsubps	-128(%rsp,%rdi,4), %xmm0, %xmm0
	vmovups	-64(%rsp,%rdi,4), %xmm1
	vaddps	%xmm0, %xmm1, %xmm2
	vsubps	%xmm1, %xmm2, %xmm1
	vsubps	%xmm0, %xmm1, %xmm0
	vmovups	%xmm0, -128(%rsp,%rdi,4)
	vmovups	%xmm2, -64(%rsp,%rdi,4)
	addq	$4, %rdi
	cmpq	%rdi, %rdx
	jne	.L
# %bb.17:
	testq	%rsi, %rsi
	je	.L
	.p2align	4
.L:                                # =>This Inner Loop Header: Depth=1
	vmovss	(%rcx,%rdx,4), %xmm0            # xmm0 = mem[0],zero,zero,zero
	vsubss	-128(%rsp,%rdx,4), %xmm0, %xmm0
	vmovss	-64(%rsp,%rdx,4), %xmm1         # xmm1 = mem[0],zero,zero,zero
	vaddss	%xmm0, %xmm1, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vsubss	%xmm0, %xmm1, %xmm0
	vmovss	%xmm0, -128(%rsp,%rdx,4)
	vmovss	%xmm2, -64(%rsp,%rdx,4)
	incq	%rdx
	cmpq	%rdx, %rax
	jne	.L
.L:
	vmovss	-36(%rsp), %xmm1                # xmm1 = mem[0],zero,zero,zero
.L:
	vmovss	-64(%rsp), %xmm0                # xmm0 = mem[0],zero,zero,zero
	vmovss	-60(%rsp), %xmm2                # xmm2 = mem[0],zero,zero,zero
	vxorps	%xmm3, %xmm3, %xmm3
	vaddss	%xmm3, %xmm0, %xmm3
	vsubss	%xmm0, %xmm3, %xmm4
	vmovss	-128(%rsp), %xmm5               # xmm5 = mem[0],zero,zero,zero
	vmovss	-124(%rsp), %xmm6               # xmm6 = mem[0],zero,zero,zero
	vmovss	-120(%rsp), %xmm7               # xmm7 = mem[0],zero,zero,zero
	vmovss	-116(%rsp), %xmm8               # xmm8 = mem[0],zero,zero,zero
	vbroadcastss	.L(%rip), %xmm0   # xmm0 = [-0.0E+0,-0.0E+0,-0.0E+0,-0.0E+0]
	vxorps	%xmm0, %xmm5, %xmm5
	vsubss	%xmm4, %xmm5, %xmm4
	vaddss	%xmm4, %xmm3, %xmm5
	vsubss	%xmm3, %xmm5, %xmm3
	vsubss	%xmm4, %xmm3, %xmm3
	vsubss	%xmm3, %xmm2, %xmm2
	vaddss	%xmm2, %xmm5, %xmm3
	vsubss	%xmm5, %xmm3, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vxorps	%xmm0, %xmm6, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vaddss	%xmm2, %xmm3, %xmm4
	vsubss	%xmm3, %xmm4, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vmovss	-56(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vsubss	%xmm2, %xmm3, %xmm2
	vaddss	%xmm2, %xmm4, %xmm3
	vsubss	%xmm4, %xmm3, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vxorps	%xmm0, %xmm7, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vaddss	%xmm2, %xmm3, %xmm4
	vsubss	%xmm3, %xmm4, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vmovss	-52(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vsubss	%xmm2, %xmm3, %xmm2
	vaddss	%xmm2, %xmm4, %xmm3
	vsubss	%xmm4, %xmm3, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vxorps	%xmm0, %xmm8, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vaddss	%xmm2, %xmm3, %xmm4
	vsubss	%xmm3, %xmm4, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vmovss	-48(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vsubss	%xmm2, %xmm3, %xmm2
	vaddss	%xmm2, %xmm4, %xmm3
	vsubss	%xmm4, %xmm3, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vmovss	-112(%rsp), %xmm4               # xmm4 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm4, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vaddss	%xmm2, %xmm3, %xmm4
	vsubss	%xmm3, %xmm4, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vmovss	-44(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vsubss	%xmm2, %xmm3, %xmm2
	vaddss	%xmm2, %xmm4, %xmm3
	vsubss	%xmm4, %xmm3, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vmovss	-108(%rsp), %xmm4               # xmm4 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm4, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vaddss	%xmm2, %xmm3, %xmm4
	vsubss	%xmm3, %xmm4, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vmovss	-40(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vsubss	%xmm2, %xmm3, %xmm2
	vaddss	%xmm2, %xmm4, %xmm3
	vsubss	%xmm4, %xmm3, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vmovss	-104(%rsp), %xmm4               # xmm4 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm4, %xmm4
	vsubss	%xmm2, %xmm4, %xmm2
	vaddss	%xmm2, %xmm3, %xmm4
	vsubss	%xmm3, %xmm4, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm2, %xmm1, %xmm1
	vaddss	%xmm1, %xmm4, %xmm2
	vsubss	%xmm4, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-100(%rsp), %xmm3               # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-32(%rsp), %xmm2                # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-96(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-28(%rsp), %xmm2                # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-92(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-24(%rsp), %xmm2                # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-88(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-20(%rsp), %xmm2                # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-84(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-16(%rsp), %xmm2                # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-80(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-12(%rsp), %xmm2                # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-76(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-8(%rsp), %xmm2                 # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-72(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vaddss	%xmm1, %xmm2, %xmm3
	vsubss	%xmm2, %xmm3, %xmm2
	vsubss	%xmm1, %xmm2, %xmm1
	vmovss	-4(%rsp), %xmm2                 # xmm2 = mem[0],zero,zero,zero
	vsubss	%xmm1, %xmm2, %xmm1
	vaddss	%xmm1, %xmm3, %xmm2
	vsubss	%xmm3, %xmm2, %xmm3
	vsubss	%xmm1, %xmm3, %xmm1
	vmovss	-68(%rsp), %xmm3                # xmm3 = mem[0],zero,zero,zero
	vxorps	%xmm0, %xmm3, %xmm0
	vsubss	%xmm1, %xmm0, %xmm0
	vaddss	%xmm0, %xmm2, %xmm0
	popq	%rax
	vzeroupper
	retq
.L:
