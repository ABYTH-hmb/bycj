.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_15 -64 i32
# slot v_16 -68 i32
# slot v_17 -72 i32
# slot ir_t4 -76 i32
# slot ir_t5 -80 i32
# slot ir_t8 -84 i32
# slot ir_t9 -96 i64
# slot ir_t10 -104 addr
# slot ir_t11 -108 i32
# slot ir_t12 -112 i32
# slot ir_t13 -116 i32
# slot ir_t14 -120 i32
# slot ir_t15 -128 i64
# slot ir_t16 -136 addr
# slot ir_t17 -140 i32
# slot ir_t20 -144 i32
# slot ir_t21 -152 i64
# slot ir_t22 -160 addr
# slot ir_t23 -164 i32
# slot ir_t24 -168 i32
# slot ir_t25 -172 i32
# slot ir_t26 -176 i32
# slot ir_t27 -184 i64
# slot ir_t28 -192 addr
# slot ir_t29 -196 i32
# slot ir_t30 -200 i32
# slot ir_t31 -204 i32
# slot ir_t32 -208 i32
# slot ir_t33 -212 i32
    mv t4, sp
    addi sp, sp, -224
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    addi t0, s0, -60
    li t1, 5
.Lrv_data_1:
    sw zero, 0(t0)
    addi t0, t0, 4
    addi t1, t1, -1
    bnez t1, .Lrv_data_1
    addi t1, s0, -60
    li t0, 1
    sw t0, 0(t1)
    addi t1, s0, -60
    li t0, 2
    sw t0, 4(t1)
    addi t1, s0, -60
    li t0, 3
    sw t0, 8(t1)
    addi t1, s0, -60
    li t0, 4
    sw t0, 12(t1)
    addi t1, s0, -60
    li t0, 5
    sw t0, 16(t1)
    li t0, 1
    sw t0, -64(s0)
    li t0, 1
    sw t0, -68(s0)
    li t0, 1
    sw t0, -72(s0)
.Lir_while1:
    lw t0, -64(s0)
    sw t0, -76(s0) # vstore ir_t4
    lw t0, -76(s0) # vload ir_t4
    li t1, 5
    slt t0, t0, t1
    sw t0, -80(s0) # vstore ir_t5
    lw t0, -80(s0) # vload ir_t5
    bnez t0, .Lir_body3
    j .Lir_exit2
.Lir_body3:
    lw t0, -64(s0)
    sw t0, -84(s0) # vstore ir_t8
    lw t0, -84(s0) # vload ir_t8
    sd t0, -96(s0)
    addi t0, s0, -60
    ld t1, -96(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -104(s0)
    ld t1, -104(s0)
    lw t0, 0(t1)
    sw t0, -108(s0) # vstore ir_t11
    lw t0, -68(s0)
    sw t0, -112(s0) # vstore ir_t12
    lw t0, -108(s0) # vload ir_t11
    lw t1, -112(s0) # vload ir_t12
    slt t0, t1, t0
    sw t0, -116(s0) # vstore ir_t13
    lw t0, -116(s0) # vload ir_t13
    bnez t0, .Lir_if6
    j .Lir_join7
.Lir_if6:
    lw t0, -64(s0)
    sw t0, -120(s0) # vstore ir_t14
    lw t0, -120(s0) # vload ir_t14
    sd t0, -128(s0)
    addi t0, s0, -60
    ld t1, -128(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -136(s0)
    ld t1, -136(s0)
    lw t0, 0(t1)
    sw t0, -140(s0) # vstore ir_t17
    lw t0, -140(s0) # vload ir_t17
    sw t0, -68(s0)
.Lir_join7:
    lw t0, -64(s0)
    sw t0, -144(s0) # vstore ir_t20
    lw t0, -144(s0) # vload ir_t20
    sd t0, -152(s0)
    addi t0, s0, -60
    ld t1, -152(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -160(s0)
    ld t1, -160(s0)
    lw t0, 0(t1)
    sw t0, -164(s0) # vstore ir_t23
    lw t0, -72(s0)
    sw t0, -168(s0) # vstore ir_t24
    lw t0, -164(s0) # vload ir_t23
    lw t1, -168(s0) # vload ir_t24
    slt t0, t0, t1
    sw t0, -172(s0) # vstore ir_t25
    lw t0, -172(s0) # vload ir_t25
    bnez t0, .Lir_if18
    j .Lir_join19
.Lir_if18:
    lw t0, -64(s0)
    sw t0, -176(s0) # vstore ir_t26
    lw t0, -176(s0) # vload ir_t26
    sd t0, -184(s0)
    addi t0, s0, -60
    ld t1, -184(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -192(s0)
    ld t1, -192(s0)
    lw t0, 0(t1)
    sw t0, -196(s0) # vstore ir_t29
    lw t0, -196(s0) # vload ir_t29
    sw t0, -72(s0)
.Lir_join19:
    lw t0, -64(s0)
    sw t0, -200(s0) # vstore ir_t30
    lw t0, -200(s0) # vload ir_t30
    li t1, 1
    addw t0, t0, t1
    sw t0, -204(s0) # vstore ir_t31
    lw t0, -204(s0) # vload ir_t31
    sw t0, -64(s0)
    j .Lir_while1
.Lir_exit2:
    lw t0, -68(s0)
    sw t0, -208(s0) # vstore ir_t32
    lw a0, -208(s0) # vload ir_t32
    call putint
    li a0, 32
    call putch
    lw t0, -72(s0)
    sw t0, -212(s0) # vstore ir_t33
    lw a0, -212(s0) # vload ir_t33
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
