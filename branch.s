# Reference test harness. Only the 69 bytes from Lstart up to Lprocess are used.
# For repeated moves, set bit 0 if the stored target exists and differs from the root.
# Changed coordinates and button events continue through the usual handler.
.text
.globl _probe
_probe:
 pushq %r13
 pushq %r14
 pushq %r15
 pushq %rbx
 movq %rdi,%r13
 movq %rsi,%r14
 movq %rdx,%r15
 xorl %ebx,%ebx
Lstart:
 incl %ebx
 cmpl $7,(%r14)
 jne Lother
 movq 8(%r14),%rax
 cmpq 0x29d0(%r13),%rax
 jne Lprocess
 testq %r15,%r15
 je Ldone
 movq 0x2a00(%r13),%rcx
 jrcxz Ldone
 leaq 0x26b0(%r13),%rdx
 cmpq %rdx,%rcx
 setne %dl
 orb %dl,(%r15)
Ldone:
 jmp Lskip
Lother:
 movq 0x29d0(%r13),%rax
 movq %rax,8(%r14)
 .space 0x45-(.-Lstart),0x90
Lprocess:
 movl $2,%eax
 jmp Lexit
 .space 0x527-(.-Lstart),0x90
Lskip:
 movl %ebx,%eax
Lexit:
 popq %rbx
 popq %r15
 popq %r14
 popq %r13
 retq
