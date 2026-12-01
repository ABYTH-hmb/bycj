.text
.p2align 2
.globl main
.type main, @function
main:
# slot ir_t1 -44 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 2
    li t1, 4
    mulw t0, t0, t1
    sw t0, -44(s0) # vstore ir_t1
    lw a0, -44(s0) # vload ir_t1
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
