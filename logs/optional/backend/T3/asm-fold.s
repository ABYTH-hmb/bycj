.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot ir_t4 -48 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 0
    bnez t0, .Lir_if1
    j .Lir_else3
.Lir_if1:
    li t0, 1
    sw t0, -44(s0)
    j .Lir_join2
.Lir_else3:
    li t0, 2
    sw t0, -44(s0)
.Lir_join2:
    lw t0, -44(s0)
    sw t0, -48(s0) # vstore ir_t4
    lw a0, -48(s0) # vload ir_t4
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
