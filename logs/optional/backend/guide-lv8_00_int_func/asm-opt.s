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
    li a0, 0
    j .Lrv_return_fn_13
.Lrv_return_fn_13:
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
    sd s1, -24(s0)
    call fn_13
    mv t0, a0
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_main
    li a0, 0
.Lrv_return_main:
    ld s1, -24(s0)
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size main, .-main
.section .rodata
.section .note.GNU-stack,"",@progbits

