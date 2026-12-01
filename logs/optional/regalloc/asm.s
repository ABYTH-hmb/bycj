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
# slot ir_t4 -60 i32
# slot ir_t5 -64 i32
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
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -60(s0) # vstore ir_t4
    lw t0, -56(s0) # vload ir_t3
    lw t1, -60(s0) # vload ir_t4
    addw t0, t0, t1
    sw t0, -64(s0) # vstore ir_t5
    lw a0, -64(s0) # vload ir_t5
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
.globl fn_16
.type fn_16, @function
fn_16:
# slot v_17 -44 i32
# slot v_18 -48 i32
# slot v_19 -52 i32
# slot v_20 -56 i32
# slot v_21 -60 i32
# slot v_22 -64 i32
# slot ir_t6 -68 i32
# slot ir_t7 -72 i32
# slot ir_t8 -76 i32
# slot ir_t9 -80 i32
# slot ir_t10 -84 i32
# slot ir_t11 -88 i32
# slot ir_t12 -92 i32
# slot ir_t13 -96 i32
# slot ir_t14 -100 i32
# slot ir_t15 -104 i32
# slot ir_t16 -108 i32
    mv t4, sp
    addi sp, sp, -112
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
    lw t0, -44(s0)
    sw t0, -68(s0) # vstore ir_t6
    lw t0, -48(s0)
    sw t0, -72(s0) # vstore ir_t7
    lw t0, -68(s0) # vload ir_t6
    lw t1, -72(s0) # vload ir_t7
    addw t0, t0, t1
    sw t0, -76(s0) # vstore ir_t8
    lw t0, -52(s0)
    sw t0, -80(s0) # vstore ir_t9
    lw t0, -76(s0) # vload ir_t8
    lw t1, -80(s0) # vload ir_t9
    addw t0, t0, t1
    sw t0, -84(s0) # vstore ir_t10
    lw t0, -56(s0)
    sw t0, -88(s0) # vstore ir_t11
    lw t0, -84(s0) # vload ir_t10
    lw t1, -88(s0) # vload ir_t11
    addw t0, t0, t1
    sw t0, -92(s0) # vstore ir_t12
    lw t0, -60(s0)
    sw t0, -96(s0) # vstore ir_t13
    lw t0, -92(s0) # vload ir_t12
    lw t1, -96(s0) # vload ir_t13
    addw t0, t0, t1
    sw t0, -100(s0) # vstore ir_t14
    lw t0, -64(s0)
    sw t0, -104(s0) # vstore ir_t15
    lw t0, -100(s0) # vload ir_t14
    lw t1, -104(s0) # vload ir_t15
    addw t0, t0, t1
    sw t0, -108(s0) # vstore ir_t16
    lw a0, -108(s0) # vload ir_t16
    j .Lrv_return_fn_16
.Lrv_return_fn_16:
# color-restore
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size fn_16, .-fn_16
.text
.p2align 2
.globl fn_23
.type fn_23, @function
fn_23:
# slot v_24 -44 i32
# slot v_25 -48 i32
# slot v_26 -52 i32
# slot ir_t20 -56 i32
# slot ir_t21 -60 i32
# slot ir_t22 -64 i32
# slot ir_t23 -68 i32
# slot ir_t24 -72 i32
# slot ir_t25 -76 i32
# slot ir_t26 -80 i32
# slot ir_t27 -84 i32
# slot ir_t28 -88 i32
# slot ir_t29 -92 i32
# slot ir_t30 -96 i32
# slot ir_t31 -100 i32
# slot ir_t32 -104 i32
# slot ir_t33 -108 i32
# slot ir_t34 -112 i32
# slot ir_t35 -116 i32
    mv t4, sp
    addi sp, sp, -128
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    sw a0, -44(s0)
    li t0, 0
    sw t0, -48(s0)
    li t0, 0
    sw t0, -52(s0)
.Lir_while17:
    lw t0, -48(s0)
    sw t0, -56(s0) # vstore ir_t20
    lw t0, -44(s0)
    sw t0, -60(s0) # vstore ir_t21
    lw t0, -56(s0) # vload ir_t20
    lw t1, -60(s0) # vload ir_t21
    slt t0, t0, t1
    sw t0, -64(s0) # vstore ir_t22
    lw t0, -64(s0) # vload ir_t22
    bnez t0, .Lir_body19
    j .Lir_exit18
.Lir_body19:
    lw t0, -52(s0)
    sw t0, -68(s0) # vstore ir_t23
    lw t0, -48(s0)
    sw t0, -72(s0) # vstore ir_t24
    lw a0, -72(s0) # vload ir_t24
    call fn_14
    mv t0, a0
    sw t0, -76(s0) # vstore ir_t25
    li a0, 1
    call fn_14
    mv t0, a0
    sw t0, -80(s0) # vstore ir_t26
    li a0, 2
    call fn_14
    mv t0, a0
    sw t0, -84(s0) # vstore ir_t27
    li a0, 3
    call fn_14
    mv t0, a0
    sw t0, -88(s0) # vstore ir_t28
    li a0, 4
    call fn_14
    mv t0, a0
    sw t0, -92(s0) # vstore ir_t29
    li a0, 5
    call fn_14
    mv t0, a0
    sw t0, -96(s0) # vstore ir_t30
    lw a0, -76(s0) # vload ir_t25
    lw a1, -80(s0) # vload ir_t26
    lw a2, -84(s0) # vload ir_t27
    lw a3, -88(s0) # vload ir_t28
    lw a4, -92(s0) # vload ir_t29
    lw a5, -96(s0) # vload ir_t30
    call fn_16
    mv t0, a0
    sw t0, -100(s0) # vstore ir_t31
    lw t0, -68(s0) # vload ir_t23
    lw t1, -100(s0) # vload ir_t31
    addw t0, t0, t1
    sw t0, -104(s0) # vstore ir_t32
    lw t0, -104(s0) # vload ir_t32
    sw t0, -52(s0)
    lw t0, -48(s0)
    sw t0, -108(s0) # vstore ir_t33
    lw t0, -108(s0) # vload ir_t33
    li t1, 1
    addw t0, t0, t1
    sw t0, -112(s0) # vstore ir_t34
    lw t0, -112(s0) # vload ir_t34
    sw t0, -48(s0)
    j .Lir_while17
.Lir_exit18:
    lw t0, -52(s0)
    sw t0, -116(s0) # vstore ir_t35
    lw a0, -116(s0) # vload ir_t35
    j .Lrv_return_fn_23
.Lrv_return_fn_23:
# color-restore
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size fn_23, .-fn_23
.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_28 -44 i32
# slot ir_t36 -48 i32
# slot ir_t37 -52 i32
# slot ir_t38 -56 i32
# slot ir_t39 -60 i32
# slot ir_t40 -64 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    call getint
    mv t0, a0
    sw t0, -48(s0) # vstore ir_t36
    lw a0, -48(s0) # vload ir_t36
    call fn_23
    mv t0, a0
    sw t0, -52(s0) # vstore ir_t37
    lw t0, -52(s0) # vload ir_t37
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -56(s0) # vstore ir_t38
    lw a0, -56(s0) # vload ir_t38
    call putint
    li a0, 32
    call putch
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -60(s0) # vstore ir_t39
    lw a0, -60(s0) # vload ir_t39
    call putint
    li a0, 10
    call putch
    lw t0, -44(s0)
    sw t0, -64(s0) # vstore ir_t40
    lw a0, -64(s0) # vload ir_t40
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
