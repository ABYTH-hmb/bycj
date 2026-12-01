.text
.p2align 2
.globl fn_13
.type fn_13, @function
fn_13:
# slot v_14 -44 f32
# slot v_15 -48 f32
# slot v_16 -52 f32
# slot v_17 -56 f32
# slot v_18 -60 f32
# slot v_19 -64 f32
# slot v_20 -68 f32
# slot v_21 -72 f32
# slot v_22 -76 f32
# slot v_23 -80 f32
# slot v_24 -84 i32
# slot ir_t1 -88 f32
# slot ir_t2 -92 f32
# slot ir_t3 -96 f32
# slot ir_t4 -100 f32
# slot ir_t5 -104 f32
# slot ir_t6 -108 f32
# slot ir_t7 -112 f32
# slot ir_t8 -116 f32
# slot ir_t9 -120 f32
# slot ir_t10 -124 f32
# slot ir_t11 -128 f32
# slot ir_t12 -132 f32
# slot ir_t13 -136 f32
# slot ir_t14 -140 f32
# slot ir_t15 -144 f32
# slot ir_t16 -148 f32
# slot ir_t17 -152 f32
# slot ir_t18 -156 f32
# slot ir_t19 -160 f32
# slot ir_t20 -164 i32
# slot ir_t21 -168 f32
# slot ir_t22 -172 f32
    mv t4, sp
    addi sp, sp, -176
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    fsw fa0, -44(s0)
    fsw fa1, -48(s0)
    fsw fa2, -52(s0)
    fsw fa3, -56(s0)
    fsw fa4, -60(s0)
    fsw fa5, -64(s0)
    fsw fa6, -68(s0)
    fsw fa7, -72(s0)
    sw a0, -76(s0)
    sw a1, -80(s0)
    sw a2, -84(s0)
    flw ft0, -44(s0)
    fsw ft0, -88(s0)
    flw ft0, -48(s0)
    fsw ft0, -92(s0)
    flw ft0, -88(s0)
    flw ft1, -92(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -96(s0)
    flw ft0, -52(s0)
    fsw ft0, -100(s0)
    flw ft0, -96(s0)
    flw ft1, -100(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -104(s0)
    flw ft0, -56(s0)
    fsw ft0, -108(s0)
    flw ft0, -104(s0)
    flw ft1, -108(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -112(s0)
    flw ft0, -60(s0)
    fsw ft0, -116(s0)
    flw ft0, -112(s0)
    flw ft1, -116(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -120(s0)
    flw ft0, -64(s0)
    fsw ft0, -124(s0)
    flw ft0, -120(s0)
    flw ft1, -124(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -128(s0)
    flw ft0, -68(s0)
    fsw ft0, -132(s0)
    flw ft0, -128(s0)
    flw ft1, -132(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -136(s0)
    flw ft0, -72(s0)
    fsw ft0, -140(s0)
    flw ft0, -136(s0)
    flw ft1, -140(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -144(s0)
    flw ft0, -76(s0)
    fsw ft0, -148(s0)
    flw ft0, -144(s0)
    flw ft1, -148(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -152(s0)
    flw ft0, -80(s0)
    fsw ft0, -156(s0)
    flw ft0, -152(s0)
    flw ft1, -156(s0)
    fadd.s ft0, ft0, ft1
    fsw ft0, -160(s0)
    lw t0, -84(s0)
    sw t0, -164(s0) # vstore ir_t20
    lw t0, -164(s0) # vload ir_t20
    fcvt.s.w ft0, t0
    fsw ft0, -168(s0)
    flw ft0, -160(s0)
    flw ft1, -168(s0)
    fadd.s ft0, ft0, ft1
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
# slot ir_t23 -44 f32
# slot ir_t24 -48 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    la t6, .Lrv_data_1
    flw fa0, 0(t6)
    la t6, .Lrv_data_2
    flw fa1, 0(t6)
    la t6, .Lrv_data_3
    flw fa2, 0(t6)
    la t6, .Lrv_data_4
    flw fa3, 0(t6)
    la t6, .Lrv_data_5
    flw fa4, 0(t6)
    la t6, .Lrv_data_6
    flw fa5, 0(t6)
    la t6, .Lrv_data_7
    flw fa6, 0(t6)
    la t6, .Lrv_data_8
    flw fa7, 0(t6)
    la t6, .Lrv_data_9
    flw ft0, 0(t6)
    fmv.x.w a0, ft0
    la t6, .Lrv_data_10
    flw ft0, 0(t6)
    fmv.x.w a1, ft0
    li a2, 3
    call fn_13
    fmv.s ft0, fa0
    fsw ft0, -44(s0)
    flw ft0, -44(s0)
    fcvt.w.s t0, ft0, rtz
    sw t0, -48(s0) # vstore ir_t24
    lw a0, -48(s0) # vload ir_t24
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
.Lrv_data_1:
    .word 1065353216
.p2align 2
.Lrv_data_2:
    .word 1073741824
.p2align 2
.Lrv_data_3:
    .word 1077936128
.p2align 2
.Lrv_data_4:
    .word 1082130432
.p2align 2
.Lrv_data_5:
    .word 1084227584
.p2align 2
.Lrv_data_6:
    .word 1086324736
.p2align 2
.Lrv_data_7:
    .word 1088421888
.p2align 2
.Lrv_data_8:
    .word 1090519040
.p2align 2
.Lrv_data_9:
    .word 1092091904
.p2align 2
.Lrv_data_10:
    .word 1093140480
.section .note.GNU-stack,"",@progbits
