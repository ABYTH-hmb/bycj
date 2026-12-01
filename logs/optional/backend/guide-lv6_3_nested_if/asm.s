.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot ir_t3 -48 i32
# slot ir_t4 -52 i32
# slot ir_t5 -56 i32
# slot ir_t6 -60 i32
# slot v_15 -64 i32
# slot ir_t10 -68 i32
# slot ir_t11 -72 i32
# slot ir_t12 -76 i32
# slot v_16 -80 i32
# slot ir_t15 -84 i32
# slot ir_t16 -88 i32
# slot v_17 -92 i32
# slot ir_t17 -96 i32
# slot ir_t18 -100 i32
# slot v_18 -104 i32
# slot ir_t19 -108 i32
# slot ir_t20 -112 i32
# slot ir_t24 -116 i32
# slot ir_t25 -120 i32
# slot ir_t26 -124 i32
# slot ir_t29 -128 i32
# slot ir_t30 -132 i32
# slot ir_t31 -136 i32
# slot ir_t32 -140 i32
    mv t4, sp
    addi sp, sp, -144
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 10
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -48(s0) # vstore ir_t3
    lw t0, -48(s0) # vload ir_t3
    li t1, 1
    slt t0, t1, t0
    sw t0, -52(s0) # vstore ir_t4
    lw t0, -52(s0) # vload ir_t4
    bnez t0, .Lir_if1
    j .Lir_join2
.Lir_if1:
    lw t0, -44(s0)
    sw t0, -56(s0) # vstore ir_t5
    lw t0, -56(s0) # vload ir_t5
    li t1, 1
    subw t0, t0, t1
    sw t0, -60(s0) # vstore ir_t6
    lw t0, -60(s0) # vload ir_t6
    sw t0, -44(s0)
    li t0, 5
    sw t0, -64(s0)
    lw t0, -64(s0)
    sw t0, -68(s0) # vstore ir_t10
    li t0, 1
    negw t0, t0
    sw t0, -72(s0) # vstore ir_t11
    lw t0, -68(s0) # vload ir_t10
    lw t1, -72(s0) # vload ir_t11
    slt t0, t0, t1
    sw t0, -76(s0) # vstore ir_t12
    lw t0, -76(s0) # vload ir_t12
    bnez t0, .Lir_if7
    j .Lir_else9
.Lir_if7:
    li a0, 10
    j .Lrv_return_main
    j .Lir_join8
.Lir_else9:
    li t0, 98
    sw t0, -80(s0)
.Lir_join8:
.Lir_join2:
    lw t0, -44(s0)
    sw t0, -84(s0) # vstore ir_t15
    lw t0, -84(s0) # vload ir_t15
    li t1, 9
    xor t0, t0, t1
    seqz t0, t0
    sw t0, -88(s0) # vstore ir_t16
    lw t0, -88(s0) # vload ir_t16
    bnez t0, .Lir_if13
    j .Lir_join14
.Lir_if13:
    lw t0, -44(s0)
    sw t0, -96(s0) # vstore ir_t17
    lw t0, -96(s0) # vload ir_t17
    li t1, 1
    subw t0, t0, t1
    sw t0, -100(s0) # vstore ir_t18
    lw t0, -100(s0) # vload ir_t18
    sw t0, -92(s0)
    lw t0, -92(s0)
    sw t0, -108(s0) # vstore ir_t19
    lw t0, -108(s0) # vload ir_t19
    li t1, 1
    subw t0, t0, t1
    sw t0, -112(s0) # vstore ir_t20
    lw t0, -112(s0) # vload ir_t20
    sw t0, -104(s0)
    lw t0, -104(s0)
    sw t0, -116(s0) # vstore ir_t24
    lw t0, -92(s0)
    sw t0, -120(s0) # vstore ir_t25
    lw t0, -116(s0) # vload ir_t24
    lw t1, -120(s0) # vload ir_t25
    xor t0, t0, t1
    snez t0, t0
    sw t0, -124(s0) # vstore ir_t26
    lw t0, -124(s0) # vload ir_t26
    bnez t0, .Lir_if21
    j .Lir_else23
.Lir_if21:
    lw t0, -104(s0)
    sw t0, -128(s0) # vstore ir_t29
    lw t0, -128(s0) # vload ir_t29
    bnez t0, .Lir_join28
    j .Lir_if27
.Lir_if27:
    li a0, 0
    j .Lrv_return_main
.Lir_join28:
    lw t0, -104(s0)
    sw t0, -132(s0) # vstore ir_t30
    lw a0, -132(s0) # vload ir_t30
    j .Lrv_return_main
    j .Lir_join22
.Lir_else23:
    lw t0, -92(s0)
    sw t0, -136(s0) # vstore ir_t31
    lw a0, -136(s0) # vload ir_t31
    j .Lrv_return_main
.Lir_join22:
.Lir_join14:
    li t0, 1
    negw t0, t0
    sw t0, -140(s0) # vstore ir_t32
    lw a0, -140(s0) # vload ir_t32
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
