.text
.p2align 2
.globl fn_13
.type fn_13, @function
fn_13:
# slot v_14 -44 i32
# slot v_15 -48 i32
# slot v_16 -52 i32
# slot v_17 -56 i32
# slot v_18 -60 i32
# slot v_19 -64 i32
# slot v_20 -68 i32
# slot v_21 -72 i32
# slot v_22 -76 i32
# slot v_23 -80 i32
# slot v_24 -84 i32
# slot ir_t1 -88 i32
# slot ir_t2 -92 i32
# slot ir_t3 -96 i32
# slot ir_t4 -100 i32
# slot ir_t5 -104 i32
# slot ir_t6 -108 i32
# slot ir_t7 -112 i32
# slot ir_t8 -116 i32
# slot ir_t9 -120 i32
# slot ir_t10 -124 i32
# slot ir_t11 -128 i32
# slot ir_t12 -132 i32
# slot ir_t13 -136 i32
# slot ir_t14 -140 i32
# slot ir_t15 -144 i32
# slot ir_t16 -148 i32
# slot ir_t17 -152 i32
# slot ir_t18 -156 i32
# slot ir_t19 -160 i32
# slot ir_t20 -164 i32
# slot ir_t21 -168 i32
    mv t4, sp
    addi sp, sp, -176
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    sw a0, -44(s0)
    sw a1, -48(s0)
    sw a2, -52(s0)
    sw a3, -56(s0)
    sw a4, -60(s0)
    sw a5, -64(s0)
    sw a6, -68(s0)
    sw a7, -72(s0)
    lw t0, 0(s0)
    sw t0, -76(s0)
    lw t0, 8(s0)
    sw t0, -80(s0)
    lw t0, 16(s0)
    sw t0, -84(s0)
    lw t0, -44(s0)
    sw t0, -88(s0) # vstore ir_t1
    lw t0, -48(s0)
    sw t0, -92(s0) # vstore ir_t2
    lw t0, -88(s0) # vload ir_t1
    lw t1, -92(s0) # vload ir_t2
    addw t0, t0, t1
    sw t0, -96(s0) # vstore ir_t3
    lw t0, -52(s0)
    sw t0, -100(s0) # vstore ir_t4
    lw t0, -96(s0) # vload ir_t3
    lw t1, -100(s0) # vload ir_t4
    addw t0, t0, t1
    sw t0, -104(s0) # vstore ir_t5
    lw t0, -56(s0)
    sw t0, -108(s0) # vstore ir_t6
    lw t0, -104(s0) # vload ir_t5
    lw t1, -108(s0) # vload ir_t6
    addw t0, t0, t1
    sw t0, -112(s0) # vstore ir_t7
    lw t0, -60(s0)
    sw t0, -116(s0) # vstore ir_t8
    lw t0, -112(s0) # vload ir_t7
    lw t1, -116(s0) # vload ir_t8
    addw t0, t0, t1
    sw t0, -120(s0) # vstore ir_t9
    lw t0, -64(s0)
    sw t0, -124(s0) # vstore ir_t10
    lw t0, -120(s0) # vload ir_t9
    lw t1, -124(s0) # vload ir_t10
    addw t0, t0, t1
    sw t0, -128(s0) # vstore ir_t11
    lw t0, -68(s0)
    sw t0, -132(s0) # vstore ir_t12
    lw t0, -128(s0) # vload ir_t11
    lw t1, -132(s0) # vload ir_t12
    addw t0, t0, t1
    sw t0, -136(s0) # vstore ir_t13
    lw t0, -72(s0)
    sw t0, -140(s0) # vstore ir_t14
    lw t0, -136(s0) # vload ir_t13
    lw t1, -140(s0) # vload ir_t14
    addw t0, t0, t1
    sw t0, -144(s0) # vstore ir_t15
    lw t0, -76(s0)
    sw t0, -148(s0) # vstore ir_t16
    lw t0, -144(s0) # vload ir_t15
    lw t1, -148(s0) # vload ir_t16
    addw t0, t0, t1
    sw t0, -152(s0) # vstore ir_t17
    lw t0, -80(s0)
    sw t0, -156(s0) # vstore ir_t18
    lw t0, -152(s0) # vload ir_t17
    lw t1, -156(s0) # vload ir_t18
    addw t0, t0, t1
    sw t0, -160(s0) # vstore ir_t19
    lw t0, -84(s0)
    sw t0, -164(s0) # vstore ir_t20
    lw t0, -160(s0) # vload ir_t19
    lw t1, -164(s0) # vload ir_t20
    addw t0, t0, t1
    sw t0, -168(s0) # vstore ir_t21
    lw a0, -168(s0) # vload ir_t21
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
# slot ir_t22 -44 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    addi sp, sp, -32
    li a0, 1
    li a1, 2
    li a2, 3
    li a3, 4
    li a4, 5
    li a5, 6
    li a6, 7
    li a7, 8
    li t0, 9
    sd t0, 0(sp)
    li t0, 10
    sd t0, 8(sp)
    li t0, 11
    sd t0, 16(sp)
    call fn_13
    addi sp, sp, 32
    mv t0, a0
    sw t0, -44(s0) # vstore ir_t22
    lw a0, -44(s0) # vload ir_t22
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
