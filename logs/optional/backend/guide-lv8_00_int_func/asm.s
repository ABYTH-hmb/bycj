.text
.p2align 2
.globl fn_13
.type fn_13, @function
fn_13:
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li a0, 0
    j .Lrv_return_fn_13
.Lrv_return_fn_13:
# color-restore
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size fn_13, .-fn_13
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
    call fn_13
    mv t0, a0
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
