.text
.p2align 2
.globl main
.type main, @function
main:
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
.Lir_while1:
    j .Lir_body3
.Lir_body3:
    j .Lir_exit2
.Lir_exit2:
    li a0, 2
    j .Lrv_return_main
    li a0, 0
.Lrv_return_main:
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size main, .-main
.section .rodata
.section .note.GNU-stack,"",@progbits

