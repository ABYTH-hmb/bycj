.text
.p2align 2
.globl fn_13
.type fn_13, @function
fn_13:
# slot v_14 -48 addr
# slot v_15 -52 i32
# slot v_16 -56 i32
# slot v_17 -60 i32
# slot v_18 -64 f32
# slot ir_t1 -68 f32
# slot ir_t5 -72 i32
# slot ir_t6 -76 i32
# slot ir_t7 -80 i32
# slot ir_t11 -84 i32
# slot ir_t12 -88 i32
# slot ir_t13 -92 f32
# slot ir_t14 -96 i32
# slot ir_t15 -104 i64
# slot ir_t16 -112 i64
# slot ir_t17 -116 i32
# slot ir_t18 -128 i64
# slot ir_t19 -136 i64
# slot ir_t20 -144 addr
# slot ir_t21 -148 f32
# slot ir_t22 -152 f32
# slot ir_t23 -156 i32
# slot ir_t24 -160 i32
# slot ir_t25 -164 i32
# slot ir_t26 -168 i32
# slot ir_t27 -172 f32
    mv t4, sp
    addi sp, sp, -176
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    sd a0, -48(s0)
    sw a1, -52(s0)
    li t0, 0
    sw t0, -56(s0)
    li t0, 0
    fcvt.s.w ft0, t0
    fsw ft0, -68(s0)
    flw ft0, -68(s0)
    fsw ft0, -64(s0)
.Lir_while2:
    lw t0, -56(s0)
    sw t0, -72(s0) # vstore ir_t5
    lw t0, -52(s0)
    sw t0, -76(s0) # vstore ir_t6
    lw t0, -72(s0) # vload ir_t5
    lw t1, -76(s0) # vload ir_t6
    slt t0, t0, t1
    sw t0, -80(s0) # vstore ir_t7
    lw t0, -80(s0) # vload ir_t7
    bnez t0, .Lir_body4
    j .Lir_exit3
.Lir_body4:
    li t0, 0
    sw t0, -60(s0)
.Lir_while8:
    lw t0, -60(s0)
    sw t0, -84(s0) # vstore ir_t11
    lw t0, -84(s0) # vload ir_t11
    li t1, 3
    slt t0, t0, t1
    sw t0, -88(s0) # vstore ir_t12
    lw t0, -88(s0) # vload ir_t12
    bnez t0, .Lir_body10
    j .Lir_exit9
.Lir_body10:
    flw ft0, -64(s0)
    fsw ft0, -92(s0)
    lw t0, -56(s0)
    sw t0, -96(s0) # vstore ir_t14
    lw t0, -96(s0) # vload ir_t14
    sd t0, -104(s0)
    ld t0, -104(s0)
    li t1, 3
    mul t0, t0, t1
    sd t0, -112(s0)
    lw t0, -60(s0)
    sw t0, -116(s0) # vstore ir_t17
    lw t0, -116(s0) # vload ir_t17
    sd t0, -128(s0)
    ld t0, -112(s0)
    ld t1, -128(s0)
    add t0, t0, t1
    sd t0, -136(s0)
    ld t0, -48(s0)
    ld t1, -136(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -144(s0)
    ld t1, -144(s0)
    flw ft0, 0(t1)
    fsw ft0, -148(s0)
    flw ft0, -92(s0)
    flw ft1, -148(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -152(s0)
    flw ft0, -152(s0)
    fsw ft0, -64(s0)
    lw t0, -60(s0)
    sw t0, -156(s0) # vstore ir_t23
    lw t0, -156(s0) # vload ir_t23
    li t1, 1
    addw t0, t0, t1
    sw t0, -160(s0) # vstore ir_t24
    lw t0, -160(s0) # vload ir_t24
    sw t0, -60(s0)
    j .Lir_while8
.Lir_exit9:
    lw t0, -56(s0)
    sw t0, -164(s0) # vstore ir_t25
    lw t0, -164(s0) # vload ir_t25
    li t1, 1
    addw t0, t0, t1
    sw t0, -168(s0) # vstore ir_t26
    lw t0, -168(s0) # vload ir_t26
    sw t0, -56(s0)
    j .Lir_while2
.Lir_exit3:
    flw ft0, -64(s0)
    fsw ft0, -172(s0)
    flw fa0, -172(s0)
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
# slot ir_t28 -68 f32
# slot v_21 -72 f32
# slot ir_t29 -76 f32
# slot ir_t30 -80 f32
    mv t4, sp
    addi sp, sp, -80
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    addi t0, s0, -64
    li t1, 6
.Lrv_data_1:
    sw zero, 0(t0)
    addi t0, t0, 4
    addi t1, t1, -1
    bnez t1, .Lrv_data_1
    addi t1, s0, -64
    la t6, .Lrv_data_2
    flw ft0, 0(t6)
    fsw ft0, 0(t1)
    addi t1, s0, -64
    la t6, .Lrv_data_3
    flw ft0, 0(t6)
    fsw ft0, 12(t1)
    li t0, 3
    fcvt.s.w ft0, t0
    fsw ft0, -68(s0)
    addi t1, s0, -64
    flw ft0, -68(s0)
    fsw ft0, 16(t1)
    addi a0, s0, -64
    li a1, 2
    call fn_13
    fmv.s ft0, fa0
    fsw ft0, -76(s0)
    flw ft0, -76(s0)
    fsw ft0, -72(s0)
    flw ft0, -72(s0)
    fsw ft0, -80(s0)
    flw fa0, -80(s0)
    call putfloat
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
.p2align 2
.Lrv_data_2:
    .word 1069547520
.p2align 2
.Lrv_data_3:
    .word 1075838976
.section .note.GNU-stack,"",@progbits
