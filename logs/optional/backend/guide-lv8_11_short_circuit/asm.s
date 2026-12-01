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
# slot ir_t2 -48 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -44(s0) # vstore ir_t1
    lw t0, -44(s0) # vload ir_t1
    li t1, 1
    addw t0, t0, t1
    sw t0, -48(s0) # vstore ir_t2
    lw t0, -48(s0) # vload ir_t2
    la t6, v_13
    sw t0, 0(t6)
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
# slot ir_t6 -44 i32
# slot ir_t10 -48 i32
# slot ir_t11 -52 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 0
    la t6, v_13
    sw t0, 0(t6)
    li t0, 0
    bnez t0, .Lir_rhs5
    j .Lir_join4
.Lir_rhs5:
    call fn_14
    mv t0, a0
    sw t0, -44(s0) # vstore ir_t6
    lw t0, -44(s0) # vload ir_t6
    bnez t0, .Lir_if3
    j .Lir_join4
.Lir_if3:
    li t0, 99
    la t6, v_13
    sw t0, 0(t6)
.Lir_join4:
    li t0, 1
    bnez t0, .Lir_if7
    j .Lir_rhs9
.Lir_rhs9:
    call fn_14
    mv t0, a0
    sw t0, -48(s0) # vstore ir_t10
    lw t0, -48(s0) # vload ir_t10
    bnez t0, .Lir_if7
    j .Lir_join8
.Lir_if7:
.Lir_join8:
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -52(s0) # vstore ir_t11
    lw a0, -52(s0) # vload ir_t11
    call putint
    li a0, 10
    call putch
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
