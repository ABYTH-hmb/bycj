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
# color-save
    li t0, 1
    bnez t0, .Lir_if1
    j .Lir_join2
.Lir_if1:
    li a0, 1
    j .Lrv_return_main
.Lir_join2:
    li a0, 0
    j .Lrv_return_main
    li a0, 0
.Lrv_return_main:
# color-restore
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size main, .-main
.section .rodata
.section .note.GNU-stack,"",@progbits
