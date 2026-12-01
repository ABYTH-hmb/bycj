.section .data
.p2align 2
v_13:
    .word 0
.text
.p2align 2
.globl fn_14
.type fn_14, @function
fn_14:
# slot ir_t1 -44 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    li t0, 7
    la t6, v_13
    sw t0, 0(t6)
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 1
    j .Lrv_return_fn_14
.Lrv_return_fn_14:
    ld s1, -24(s0)
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size fn_14, .-fn_14
.text
.p2align 2
.globl main
.type main, @function
main:
# slot ir_t9 -44 i32
# slot ir_t10 -48 i32
# slot ir_t11 -52 i32
# slot ir_t12 -56 i32
# slot ir_t13 -60 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    li t0, 1
    la t6, v_13
    sw t0, 0(t6)
    j .Lir_join3
.Lir_join3:
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_rhs8
    j .Lir_join7
.Lir_rhs8:
    call fn_14
    mv t0, a0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if6
    j .Lir_join7
.Lir_if6:
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    la t6, v_13
    sw t0, 0(t6)
.Lir_join7:
    la t6, v_13
    lw t0, 0(t6)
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

