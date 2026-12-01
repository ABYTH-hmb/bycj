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
# color-save
    sw a0, -44(s0)
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -48(s0) # vstore ir_t1
    lw t0, -48(s0) # vload ir_t1
    li t1, 1
    addw t0, t0, t1
    sw t0, -52(s0) # vstore ir_t2
    lw t0, -52(s0) # vload ir_t2
    la t6, v_13
    sw t0, 0(t6)
    lw t0, -44(s0)
    sw t0, -56(s0) # vstore ir_t3
    lw a0, -56(s0) # vload ir_t3
    j .Lrv_return_fn_14
.Lrv_return_fn_14:
# color-restore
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
# slot ir_t7 -44 i32
# slot ir_t11 -48 i32
# slot ir_t15 -52 i32
# slot ir_t19 -56 i32
# slot ir_t20 -60 i32
# slot ir_t21 -64 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 0
    bnez t0, .Lir_rhs6
    j .Lir_join5
.Lir_rhs6:
    li a0, 2
    call fn_14
    mv t0, a0
    sw t0, -44(s0) # vstore ir_t7
    lw t0, -44(s0) # vload ir_t7
    bnez t0, .Lir_if4
    j .Lir_join5
.Lir_if4:
    li t0, 88
    la t6, v_13
    sw t0, 0(t6)
.Lir_join5:
    li t0, 1
    bnez t0, .Lir_if8
    j .Lir_rhs10
.Lir_rhs10:
    li a0, 3
    call fn_14
    mv t0, a0
    sw t0, -48(s0) # vstore ir_t11
    lw t0, -48(s0) # vload ir_t11
    bnez t0, .Lir_if8
    j .Lir_join9
.Lir_if8:
.Lir_join9:
    li t0, 1
    bnez t0, .Lir_rhs14
    j .Lir_join13
.Lir_rhs14:
    li a0, 4
    call fn_14
    mv t0, a0
    sw t0, -52(s0) # vstore ir_t15
    lw t0, -52(s0) # vload ir_t15
    bnez t0, .Lir_if12
    j .Lir_join13
.Lir_if12:
.Lir_join13:
    li t0, 0
    bnez t0, .Lir_if16
    j .Lir_rhs18
.Lir_rhs18:
    li a0, 0
    call fn_14
    mv t0, a0
    sw t0, -56(s0) # vstore ir_t19
    lw t0, -56(s0) # vload ir_t19
    bnez t0, .Lir_if16
    j .Lir_join17
.Lir_if16:
    li t0, 99
    la t6, v_13
    sw t0, 0(t6)
.Lir_join17:
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -60(s0) # vstore ir_t20
    lw a0, -60(s0) # vload ir_t20
    call putint
    li a0, 10
    call putch
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -64(s0) # vstore ir_t21
    lw a0, -64(s0) # vload ir_t21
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
