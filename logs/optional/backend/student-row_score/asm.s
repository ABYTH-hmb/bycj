.section .data
.p2align 2
v_13:
    .word 3
.text
.p2align 2
.globl fn_14
.type fn_14, @function
fn_14:
# slot v_15 -48 addr
# slot v_16 -52 i32
# slot ir_t1 -56 i32
# slot ir_t2 -64 i64
# slot ir_t3 -72 i64
# slot ir_t4 -80 i64
# slot ir_t5 -88 i64
# slot ir_t6 -96 addr
# slot ir_t7 -100 f32
# slot ir_t8 -104 i32
# slot ir_t9 -112 i64
# slot ir_t10 -120 i64
# slot ir_t11 -128 i64
# slot ir_t12 -136 i64
# slot ir_t13 -144 addr
# slot ir_t14 -148 f32
# slot ir_t15 -152 f32
# slot ir_t16 -156 f32
# slot ir_t17 -160 f32
# slot ir_t18 -164 i32
# slot ir_t19 -176 i64
# slot ir_t20 -184 i64
# slot ir_t21 -192 i64
# slot ir_t22 -200 i64
# slot ir_t23 -208 addr
# slot ir_t24 -212 f32
# slot ir_t25 -216 f32
    mv t4, sp
    addi sp, sp, -224
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    sd a0, -48(s0)
    sw a1, -52(s0)
    lw t0, -52(s0)
    sw t0, -56(s0) # vstore ir_t1
    lw t0, -56(s0) # vload ir_t1
    sd t0, -64(s0)
    ld t0, -64(s0)
    li t1, 3
    mul t0, t0, t1
    sd t0, -72(s0)
    li t0, 0
    sd t0, -80(s0)
    ld t0, -72(s0)
    ld t1, -80(s0)
    add t0, t0, t1
    sd t0, -88(s0)
    ld t0, -48(s0)
    ld t1, -88(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -96(s0)
    ld t1, -96(s0)
    flw ft0, 0(t1)
    fsw ft0, -100(s0)
    lw t0, -52(s0)
    sw t0, -104(s0) # vstore ir_t8
    lw t0, -104(s0) # vload ir_t8
    sd t0, -112(s0)
    ld t0, -112(s0)
    li t1, 3
    mul t0, t0, t1
    sd t0, -120(s0)
    li t0, 1
    sd t0, -128(s0)
    ld t0, -120(s0)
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
    li t0, 2
    fcvt.s.w ft0, t0
    fsw ft0, -152(s0)
    flw ft0, -148(s0)
    flw ft1, -152(s0)
    fmul.s ft0, ft0, ft1
    fsw ft0, -156(s0)
    flw ft0, -100(s0)
    flw ft1, -156(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -160(s0)
    lw t0, -52(s0)
    sw t0, -164(s0) # vstore ir_t18
    lw t0, -164(s0) # vload ir_t18
    sd t0, -176(s0)
    ld t0, -176(s0)
    li t1, 3
    mul t0, t0, t1
    sd t0, -184(s0)
    li t0, 2
    sd t0, -192(s0)
    ld t0, -184(s0)
    ld t1, -192(s0)
    add t0, t0, t1
    sd t0, -200(s0)
    ld t0, -48(s0)
    ld t1, -200(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -208(s0)
    ld t1, -208(s0)
    flw ft0, 0(t1)
    fsw ft0, -212(s0)
    flw ft0, -160(s0)
    flw ft1, -212(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -216(s0)
    flw fa0, -216(s0)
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
# slot ir_t26 -68 f32
# slot ir_t27 -72 f32
# slot ir_t28 -76 f32
# slot v_19 -80 i32
# slot ir_t29 -84 f32
# slot ir_t30 -88 i32
# slot v_20 -92 i32
# slot ir_t31 -96 f32
# slot ir_t32 -100 i32
# slot ir_t33 -104 i32
# slot ir_t34 -108 i32
# slot ir_t35 -112 i32
# slot ir_t36 -116 i32
# slot ir_t37 -120 i32
    mv t4, sp
    addi sp, sp, -128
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
    li t0, 2
    fcvt.s.w ft0, t0
    fsw ft0, -68(s0)
    addi t1, s0, -64
    flw ft0, -68(s0)
    fsw ft0, 4(t1)
    addi t1, s0, -64
    la t6, .Lrv_data_3
    flw ft0, 0(t6)
    fsw ft0, 12(t1)
    li t0, 1
    fcvt.s.w ft0, t0
    fsw ft0, -72(s0)
    addi t1, s0, -64
    flw ft0, -72(s0)
    fsw ft0, 16(t1)
    li t0, 4
    fcvt.s.w ft0, t0
    fsw ft0, -76(s0)
    addi t1, s0, -64
    flw ft0, -76(s0)
    fsw ft0, 20(t1)
    addi a0, s0, -64
    li a1, 0
    call fn_14
    fmv.s ft0, fa0
    fsw ft0, -84(s0)
    flw ft0, -84(s0)
    fcvt.w.s t0, ft0, rtz
    sw t0, -88(s0) # vstore ir_t30
    lw t0, -88(s0) # vload ir_t30
    sw t0, -80(s0)
    addi a0, s0, -64
    li a1, 1
    call fn_14
    fmv.s ft0, fa0
    fsw ft0, -96(s0)
    flw ft0, -96(s0)
    fcvt.w.s t0, ft0, rtz
    sw t0, -100(s0) # vstore ir_t32
    lw t0, -100(s0) # vload ir_t32
    sw t0, -92(s0)
    lw t0, -80(s0)
    sw t0, -104(s0) # vstore ir_t33
    lw t0, -104(s0) # vload ir_t33
    li t1, 10
    mulw t0, t0, t1
    sw t0, -108(s0) # vstore ir_t34
    lw t0, -92(s0)
    sw t0, -112(s0) # vstore ir_t35
    lw t0, -108(s0) # vload ir_t34
    lw t1, -112(s0) # vload ir_t35
    addw t0, t0, t1
    sw t0, -116(s0) # vstore ir_t36
    lw a0, -116(s0) # vload ir_t36
    call putint
    li a0, 10
    call putch
    lw t0, -92(s0)
    sw t0, -120(s0) # vstore ir_t37
    lw a0, -120(s0) # vload ir_t37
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
    .word 1080033280
.section .note.GNU-stack,"",@progbits
