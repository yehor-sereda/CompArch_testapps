sum_kahan_multi_f:                      # @sum_kahan_multi_f
# %bb.0:
	pushq	%rax
	vxorps	%xmm0, %xmm0, %xmm0
	vmovups	%ymm0, -128(%rsp)
	vmovups	%ymm0, -96(%rsp)
	vmovups	%ymm0, -64(%rsp)
	vmovups	%ymm0, -32(%rsp)
	vxorps	%xmm1, %xmm1, %xmm1
	cmpq	$16, %rsi
	jae	.L
# %bb.1:
	vxorps	%xmm2, %xmm2, %xmm2
	xorl	%edx, %edx
	vxorps	%xmm4, %xmm4, %xmm4
	vxorps	%xmm3, %xmm3, %xmm3
	vxorps	%xmm5, %xmm5, %xmm5
	movq	%rsi, %rax
	vxorps	%xmm6, %xmm6, %xmm6
	subq	%rdx, %rax
	ja	.L
	jmp	.L
.L:
	vxorps	%xmm6, %xmm6, %xmm6
	vinsertf128	$1, -84(%rsp), %ymm6, %ymm4
	vmovsd	-48(%rsp), %xmm2                # xmm2 = mem[0],zero
	vmovups	(%rdi), %xmm3
	vsubps	-64(%rsp), %xmm3, %xmm3
	vaddps	-128(%rsp), %xmm3, %xmm7
	vmovsd	-112(%rsp), %xmm3               # xmm3 = mem[0],zero
	vmovsd	16(%rdi), %xmm5                 # xmm5 = mem[0],zero
	vsubps	%xmm2, %xmm5, %xmm2
	vaddps	%xmm3, %xmm2, %xmm2
	vmovss	24(%rdi), %xmm3                 # xmm3 = mem[0],zero,zero,zero
	vmovups	28(%rdi), %xmm5
	vmovups	44(%rdi), %xmm8
	vsubps	-20(%rsp), %xmm8, %xmm8
	vinsertf128	$1, %xmm8, %ymm5, %ymm5
	vaddps	%ymm4, %ymm5, %ymm5
	vmovss	60(%rdi), %xmm4                 # xmm4 = mem[0],zero,zero,zero
	vsubss	-4(%rsp), %xmm4, %xmm4
	vaddss	-68(%rsp), %xmm4, %xmm4
	movl	$16, %edx
	cmpq	$32, %rsi
	jb	.L
# %bb.3:
	movl	$16, %eax
	.p2align	4
.L:                                # =>This Inner Loop Header: Depth=1
	vaddps	(%rdi,%rax,4), %xmm7, %xmm7
	vmovsd	16(%rdi,%rax,4), %xmm8          # xmm8 = mem[0],zero
	vaddss	24(%rdi,%rax,4), %xmm3, %xmm3
	vaddps	28(%rdi,%rax,4), %ymm5, %ymm5
	vaddps	%xmm2, %xmm8, %xmm2
	vaddss	60(%rdi,%rax,4), %xmm4, %xmm4
	leaq	16(%rax), %rdx
	addq	$32, %rax
	cmpq	%rsi, %rax
	movq	%rdx, %rax
	jbe	.L
.L:
	vmovaps	%xmm7, -128(%rsp)
	vmovlps	%xmm2, -112(%rsp)
	vmovss	%xmm3, -104(%rsp)
	vmovups	%ymm6, -64(%rsp)
	vmovups	%ymm5, -100(%rsp)
	vmovups	%ymm6, -32(%rsp)
	vmovss	%xmm4, -68(%rsp)
	movq	%rsi, %rax
	vxorps	%xmm6, %xmm6, %xmm6
	subq	%rdx, %rax
	jbe	.L
.L:
	leaq	(%rdi,%rdx,4), %rcx
	cmpq	$3, %rax
	ja	.L
# %bb.8:
	xorl	%r8d, %r8d
	jmp	.L
.L:
	cmpq	$16, %rax
	jae	.L
# %bb.11:
	xorl	%r8d, %r8d
	jmp	.L
.L:
	movl	%esi, %r9d
	andl	$15, %r9d
	movq	%rax, %r8
	subq	%r9, %r8
	movq	%rsi, %r10
	andq	$-16, %r10
	subq	%rdx, %r10
	leaq	(%rdi,%rdx,4), %rdx
	addq	$32, %rdx
	xorl	%edi, %edi
	vxorps	%xmm0, %xmm0, %xmm0
	.p2align	4
.L:                               # =>This Inner Loop Header: Depth=1
	vmovups	-32(%rdx,%rdi,4), %ymm1
	vmovups	(%rdx,%rdi,4), %ymm2
	vsubps	-64(%rsp,%rdi,4), %ymm1, %ymm1
	vsubps	-32(%rsp,%rdi,4), %ymm2, %ymm2
	vaddps	-128(%rsp,%rdi,4), %ymm1, %ymm1
	vaddps	-96(%rsp,%rdi,4), %ymm2, %ymm2
	vmovups	%ymm0, -64(%rsp,%rdi,4)
	vmovups	%ymm0, -32(%rsp,%rdi,4)
	vmovups	%ymm1, -128(%rsp,%rdi,4)
	vmovups	%ymm2, -96(%rsp,%rdi,4)
	addq	$16, %rdi
	cmpq	%rdi, %r10
	jne	.L
# %bb.14:
	testq	%r9, %r9
	je	.L
# %bb.15:
	cmpl	$4, %r9d
	jb	.L
.L:
	movq	%r8, %rdx
	andl	$3, %esi
	movq	%rax, %r8
	subq	%rsi, %r8
	vxorps	%xmm0, %xmm0, %xmm0
	.p2align	4
.L:                               # =>This Inner Loop Header: Depth=1
	vmovups	(%rcx,%rdx,4), %xmm1
	vsubps	-64(%rsp,%rdx,4), %xmm1, %xmm1
	vaddps	-128(%rsp,%rdx,4), %xmm1, %xmm1
	vmovups	%xmm0, -64(%rsp,%rdx,4)
	vmovups	%xmm1, -128(%rsp,%rdx,4)
	addq	$4, %rdx
	cmpq	%rdx, %r8
	jne	.L
# %bb.18:
	testq	%rsi, %rsi
	je	.L
	.p2align	4
.L:                                # =>This Inner Loop Header: Depth=1
	vmovss	(%rcx,%r8,4), %xmm0             # xmm0 = mem[0],zero,zero,zero
	vsubss	-64(%rsp,%r8,4), %xmm0, %xmm0
	vaddss	-128(%rsp,%r8,4), %xmm0, %xmm0
	movl	$0, -64(%rsp,%r8,4)
	vmovss	%xmm0, -128(%rsp,%r8,4)
	incq	%r8
	cmpq	%r8, %rax
	jne	.L
.L:
	vmovsd	-112(%rsp), %xmm2               # xmm2 = mem[0],zero
	vmovss	-104(%rsp), %xmm3               # xmm3 = mem[0],zero,zero,zero
	vmovups	-44(%rsp), %ymm0
	vmovss	-12(%rsp), %xmm1                # xmm1 = mem[0],zero,zero,zero
	vmovups	-100(%rsp), %ymm5
	vmovss	-8(%rsp), %xmm6                 # xmm6 = mem[0],zero,zero,zero
	vmovss	-68(%rsp), %xmm4                # xmm4 = mem[0],zero,zero,zero
	vaddss	-4(%rsp), %xmm6, %xmm6
.L:
	vaddps	-128(%rsp), %xmm5, %xmm7
	vaddss	%xmm6, %xmm1, %xmm1
	vextractf128	$1, %ymm5, %xmm5
	vaddps	%xmm5, %xmm7, %xmm5
	vshufpd	$1, %xmm5, %xmm5, %xmm6         # xmm6 = xmm5[1,0]
	vaddps	%xmm6, %xmm5, %xmm5
	vmovshdup	%xmm5, %xmm6            # xmm6 = xmm5[1,1,3,3]
	vaddss	%xmm6, %xmm5, %xmm5
	vinsertps	$16, %xmm3, %xmm5, %xmm3 # xmm3 = xmm5[0],xmm3[0],xmm5[2,3]
	vaddps	%xmm2, %xmm3, %xmm2
	vmovshdup	%xmm2, %xmm3            # xmm3 = xmm2[1,1,3,3]
	vaddss	%xmm3, %xmm2, %xmm2
	vaddss	%xmm4, %xmm2, %xmm2
	vaddps	-64(%rsp), %xmm0, %xmm3
	vextractf128	$1, %ymm0, %xmm0
	vaddps	%xmm0, %xmm3, %xmm0
	vshufpd	$1, %xmm0, %xmm0, %xmm3         # xmm3 = xmm0[1,0]
	vaddps	%xmm3, %xmm0, %xmm0
	vmovshdup	%xmm0, %xmm3            # xmm3 = xmm0[1,1,3,3]
	vaddss	%xmm3, %xmm0, %xmm0
	vaddss	%xmm0, %xmm1, %xmm0
	vaddss	-48(%rsp), %xmm0, %xmm0
	vsubss	%xmm0, %xmm2, %xmm0
	popq	%rax
	vzeroupper
	retq
.L:
