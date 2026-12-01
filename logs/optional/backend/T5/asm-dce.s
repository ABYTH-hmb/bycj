.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_15 -84 i32
# slot ir_t4 -88 i32
# slot ir_t5 -92 i32
# slot ir_t6 -96 i32
# slot ir_t7 -104 i64
# slot ir_t8 -112 addr
# slot ir_t9 -116 i32
# slot ir_t10 -120 i32
# slot ir_t11 -124 i32
# slot ir_t12 -136 i64
# slot ir_t13 -144 addr
# slot ir_t14 -148 i32
    mv t4, sp
    addi sp, sp, -160
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 0
    sw t0, -84(s0)
.Lir_while1:
    lw t0, -84(s0)
    sw t0, -88(s0) # vstore ir_t4
    lw t0, -88(s0) # vload ir_t4
    li t1, 10
    slt t0, t0, t1
    sw t0, -92(s0) # vstore ir_t5
    lw t0, -92(s0) # vload ir_t5
    bnez t0, .Lir_body3
    j .Lir_exit2
.Lir_body3:
    lw t0, -84(s0)
    sw t0, -96(s0) # vstore ir_t6
    lw t0, -96(s0) # vload ir_t6
    sd t0, -104(s0)
    addi t0, s0, -80
    ld t1, -104(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -112(s0)
    lw t0, -84(s0)
    sw t0, -116(s0) # vstore ir_t9
    ld t1, -112(s0)
    lw t0, -116(s0) # vload ir_t9
    sw t0, 0(t1)
    lw t0, -84(s0)
    sw t0, -120(s0) # vstore ir_t10
    lw t0, -120(s0) # vload ir_t10
    li t1, 1
    addw t0, t0, t1
    sw t0, -124(s0) # vstore ir_t11
    lw t0, -124(s0) # vload ir_t11
    sw t0, -84(s0)
    j .Lir_while1
.Lir_exit2:
    li t0, 9
    sd t0, -136(s0)
    addi t0, s0, -80
    ld t1, -136(s0)
    slli t1, t1, 2
    add t0, t0, t1
    sd t0, -144(s0)
    ld t1, -144(s0)
    lw t0, 0(t1)
    sw t0, -148(s0) # vstore ir_t14
    lw a0, -148(s0) # vload ir_t14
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
