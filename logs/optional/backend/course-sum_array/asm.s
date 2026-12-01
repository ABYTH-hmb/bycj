.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_15 -64 i32
# slot v_16 -68 i32
# slot ir_t4 -72 i32
# slot ir_t5 -76 i32
# slot ir_t6 -80 i32
# slot ir_t7 -84 i32
# slot ir_t8 -96 i64
# slot ir_t9 -104 addr
# slot ir_t10 -108 i32
# slot ir_t11 -112 i32
# slot ir_t12 -116 i32
# slot ir_t13 -120 i32
# slot ir_t14 -124 i32
    mv t4, sp
    addi sp, sp, -128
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
    li t0, 0
    sw t0, -64(s0)
    li t0, 0
    sw t0, -68(s0)
.Lir_while1:
    lw t0, -64(s0)
    sw t0, -72(s0) # vstore ir_t4
    lw t0, -72(s0) # vload ir_t4
    li t1, 5
    slt t0, t0, t1
    sw t0, -76(s0) # vstore ir_t5
    lw t0, -76(s0) # vload ir_t5
    bnez t0, .Lir_body3
    j .Lir_exit2
.Lir_body3:
    lw t0, -68(s0)
    sw t0, -80(s0) # vstore ir_t6
    lw t0, -64(s0)
    sw t0, -84(s0) # vstore ir_t7
    lw t0, -84(s0) # vload ir_t7
    sd t0, -96(s0)
    addi t0, s0, -60
    ld t1, -96(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -104(s0)
    ld t1, -104(s0)
    lw t0, 0(t1)
    sw t0, -108(s0) # vstore ir_t10
    lw t0, -80(s0) # vload ir_t6
    lw t1, -108(s0) # vload ir_t10
    addw t0, t0, t1
    sw t0, -112(s0) # vstore ir_t11
    lw t0, -112(s0) # vload ir_t11
    sw t0, -68(s0)
    lw t0, -64(s0)
    sw t0, -116(s0) # vstore ir_t12
    lw t0, -116(s0) # vload ir_t12
    li t1, 1
    addw t0, t0, t1
    sw t0, -120(s0) # vstore ir_t13
    lw t0, -120(s0) # vload ir_t13
    sw t0, -64(s0)
    j .Lir_while1
.Lir_exit2:
    lw t0, -68(s0)
    sw t0, -124(s0) # vstore ir_t14
    lw a0, -124(s0) # vload ir_t14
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
