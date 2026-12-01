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
    sd s1, -24(s0)
    sd s2, -32(s0)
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
    addiw s2, t0, 0
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_fn_14
.Lrv_return_fn_14:
    ld s1, -24(s0)
    ld s2, -32(s0)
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
    sd s1, -24(s0)
    sd s2, -32(s0)
    sw a0, -44(s0)
    sw a1, -48(s0)
    sw a2, -52(s0)
    sw a3, -56(s0)
    sw a4, -60(s0)
    sw a5, -64(s0)
    lw t0, -44(s0)
    addiw s2, t0, 0
    lw t0, -48(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s2, t0, 0
    lw t0, -52(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s2, t0, 0
    lw t0, -56(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s2, t0, 0
    lw t0, -60(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s2, t0, 0
    lw t0, -64(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_fn_16
.Lrv_return_fn_16:
    ld s1, -24(s0)
    ld s2, -32(s0)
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
    sd s1, -24(s0)
    sd s2, -32(s0)
    sd s3, -40(s0)
    sw a0, -44(s0)
    li t0, 0
    sw t0, -48(s0)
    li t0, 0
    sw t0, -52(s0)
.Lir_while17:
    lw t0, -48(s0)
    addiw s2, t0, 0
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    slt t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_body19
    j .Lir_exit18
.Lir_body19:
    lw t0, -52(s0)
    sw t0, -68(s0) # vstore ir_t23
    lw t0, -48(s0)
    addiw s1, t0, 0
    mv a0, s1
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
    addiw s3, t0, 0
    li a0, 4
    call fn_14
    mv t0, a0
    addiw s2, t0, 0
    li a0, 5
    call fn_14
    mv t0, a0
    addiw s1, t0, 0
    lw a0, -76(s0) # vload ir_t25
    lw a1, -80(s0) # vload ir_t26
    lw a2, -84(s0) # vload ir_t27
    mv a3, s3
    mv a4, s2
    mv a5, s1
    call fn_16
    mv t0, a0
    addiw s1, t0, 0
    lw t0, -68(s0) # vload ir_t23
    mv t1, s1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -52(s0)
    lw t0, -48(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -48(s0)
    j .Lir_while17
.Lir_exit18:
    lw t0, -52(s0)
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_fn_23
.Lrv_return_fn_23:
    ld s1, -24(s0)
    ld s2, -32(s0)
    ld s3, -40(s0)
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
    sd s1, -24(s0)
    call getint
    mv t0, a0
    addiw s1, t0, 0
    mv a0, s1
    call fn_23
    mv t0, a0
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -44(s0)
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 32
    call putch
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 10
    call putch
    lw t0, -44(s0)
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

