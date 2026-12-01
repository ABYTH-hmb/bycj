.section .data
.p2align 2
v_13:
    .word 0
.text
.p2align 2
.globl fn_14
.type fn_14, @function
fn_14:
# slot v_15 -44 i32
# slot ir_t1 -48 i32
# slot ir_t2 -52 i32
# slot ir_t3 -56 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    sw a0, -44(s0)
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
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv a0, s1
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
# slot ir_t15 -44 i32
# slot ir_t19 -48 i32
# slot ir_t20 -52 i32
# slot ir_t21 -56 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    j .Lir_join5
.Lir_join5:
    j .Lir_if8
.Lir_if8:
.Lir_join9:
    j .Lir_rhs14
.Lir_rhs14:
    li a0, 4
    call fn_14
    mv t0, a0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if12
    j .Lir_join13
.Lir_if12:
.Lir_join13:
    j .Lir_rhs18
.Lir_rhs18:
    li a0, 0
    call fn_14
    mv t0, a0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if16
    j .Lir_join17
.Lir_if16:
    li t0, 99
    la t6, v_13
    sw t0, 0(t6)
.Lir_join17:
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 10
    call putch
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

