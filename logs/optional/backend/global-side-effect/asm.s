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
# color-save
    li t0, 7
    la t6, v_13
    sw t0, 0(t6)
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -44(s0) # vstore ir_t1
    lw a0, -44(s0) # vload ir_t1
    call putint
    li a0, 1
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
# slot ir_t5 -44 i32
# slot ir_t9 -48 i32
# slot ir_t10 -52 i32
# slot ir_t11 -56 i32
# slot ir_t12 -60 i32
# slot ir_t13 -64 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 1
    la t6, v_13
    sw t0, 0(t6)
    li t0, 0
    bnez t0, .Lir_rhs4
    j .Lir_join3
.Lir_rhs4:
    call fn_14
    mv t0, a0
    sw t0, -44(s0) # vstore ir_t5
    lw t0, -44(s0) # vload ir_t5
    bnez t0, .Lir_if2
    j .Lir_join3
.Lir_if2:
    li t0, 90
    la t6, v_13
    sw t0, 0(t6)
.Lir_join3:
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -48(s0) # vstore ir_t9
    lw t0, -48(s0) # vload ir_t9
    bnez t0, .Lir_rhs8
    j .Lir_join7
.Lir_rhs8:
    call fn_14
    mv t0, a0
    sw t0, -52(s0) # vstore ir_t10
    lw t0, -52(s0) # vload ir_t10
    bnez t0, .Lir_if6
    j .Lir_join7
.Lir_if6:
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -56(s0) # vstore ir_t11
    lw t0, -56(s0) # vload ir_t11
    li t1, 1
    addw t0, t0, t1
    sw t0, -60(s0) # vstore ir_t12
    lw t0, -60(s0) # vload ir_t12
    la t6, v_13
    sw t0, 0(t6)
.Lir_join7:
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -64(s0) # vstore ir_t13
    lw a0, -64(s0) # vload ir_t13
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
