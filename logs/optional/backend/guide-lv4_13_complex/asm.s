.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot v_15 -48 i32
# slot ir_t1 -52 i32
# slot v_16 -56 i32
# slot ir_t2 -60 i32
# slot ir_t3 -64 i32
# slot ir_t4 -68 i32
# slot v_17 -72 i32
# slot ir_t5 -76 i32
# slot ir_t6 -80 i32
# slot v_18 -84 i32
# slot ir_t7 -88 i32
# slot ir_t8 -92 i32
# slot ir_t9 -96 i32
# slot v_19 -100 i32
# slot ir_t10 -104 i32
# slot ir_t11 -108 i32
# slot ir_t12 -112 i32
# slot ir_t13 -116 i32
# slot ir_t14 -120 i32
# slot ir_t15 -124 i32
# slot ir_t16 -128 i32
# slot ir_t17 -132 i32
# slot ir_t18 -136 i32
# slot ir_t19 -140 i32
    mv t4, sp
    addi sp, sp, -144
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 10
    li t1, 11
    addw t0, t0, t1
    sw t0, -52(s0) # vstore ir_t1
    lw t0, -52(s0) # vload ir_t1
    sw t0, -48(s0)
    lw t0, -48(s0)
    sw t0, -60(s0) # vstore ir_t2
    lw t0, -60(s0) # vload ir_t2
    sw t0, -56(s0)
    lw t0, -56(s0)
    sw t0, -64(s0) # vstore ir_t3
    lw t0, -64(s0) # vload ir_t3
    li t1, 1
    addw t0, t0, t1
    sw t0, -68(s0) # vstore ir_t4
    lw t0, -68(s0) # vload ir_t4
    sw t0, -44(s0)
    lw t0, -48(s0)
    sw t0, -76(s0) # vstore ir_t5
    lw t0, -76(s0) # vload ir_t5
    li t1, 7
    mulw t0, t0, t1
    sw t0, -80(s0) # vstore ir_t6
    lw t0, -80(s0) # vload ir_t6
    sw t0, -72(s0)
    lw t0, -72(s0)
    sw t0, -88(s0) # vstore ir_t7
    lw t0, -44(s0)
    sw t0, -92(s0) # vstore ir_t8
    lw t0, -88(s0) # vload ir_t7
    lw t1, -92(s0) # vload ir_t8
    subw t0, t0, t1
    sw t0, -96(s0) # vstore ir_t9
    lw t0, -96(s0) # vload ir_t9
    sw t0, -84(s0)
    lw t0, -72(s0)
    sw t0, -104(s0) # vstore ir_t10
    lw t0, -56(s0)
    sw t0, -108(s0) # vstore ir_t11
    lw t0, -104(s0) # vload ir_t10
    lw t1, -108(s0) # vload ir_t11
    subw t0, t0, t1
    sw t0, -112(s0) # vstore ir_t12
    lw t0, -112(s0) # vload ir_t12
    sw t0, -100(s0)
    lw t0, -100(s0)
    sw t0, -116(s0) # vstore ir_t13
    lw t0, -116(s0) # vload ir_t13
    li t1, 1
    mulw t0, t0, t1
    sw t0, -120(s0) # vstore ir_t14
    lw t0, -120(s0) # vload ir_t14
    li t1, 1
    mulw t0, t0, t1
    sw t0, -124(s0) # vstore ir_t15
    lw t0, -124(s0) # vload ir_t15
    li t1, 1
    mulw t0, t0, t1
    sw t0, -128(s0) # vstore ir_t16
    lw t0, -128(s0) # vload ir_t16
    sw t0, -100(s0)
    lw t0, -84(s0)
    sw t0, -132(s0) # vstore ir_t17
    lw t0, -100(s0)
    sw t0, -136(s0) # vstore ir_t18
    lw t0, -132(s0) # vload ir_t17
    lw t1, -136(s0) # vload ir_t18
    addw t0, t0, t1
    sw t0, -140(s0) # vstore ir_t19
    lw a0, -140(s0) # vload ir_t19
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
