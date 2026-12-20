# int64_t probe(int64_t x, const int64_t *env, leaf code, int *preserved)
# SysV AMD64. The call site independently observes every nonvolatile GPR.
.text
.globl probe
.type probe,@function
probe:
    push %rbx
    push %rbp
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24,%rsp
    mov %rcx,8(%rsp)
    mov %rsp,(%rsp)
    movabs $0x87654321abcdef01,%rbx
    mov $222,%rbp
    mov $333,%r12
    mov $444,%r13
    mov $555,%r14
    mov $666,%r15
    call *%rdx
    xor %edx,%edx
    cmp %rsp,(%rsp)
    jne .Ldone
    movabs $0x87654321abcdef01,%rcx
    cmp %rcx,%rbx
    jne .Ldone
    cmp $222,%rbp
    jne .Ldone
    cmp $333,%r12
    jne .Ldone
    cmp $444,%r13
    jne .Ldone
    cmp $555,%r14
    jne .Ldone
    cmp $666,%r15
    jne .Ldone
    mov $1,%edx
.Ldone:
    mov 8(%rsp),%rcx
    mov %edx,(%rcx)
    add $24,%rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbp
    pop %rbx
    ret
.size probe,.-probe
.section .note.GNU-stack,"",@progbits
