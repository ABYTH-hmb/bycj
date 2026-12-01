.section .data
.p2align 2
v_13:
    .word 5
.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_15 -44 i32
# slot v_16 -48 i32
# slot ir_t4 -52 i32
# slot ir_t5 -56 i32
# slot ir_t6 -60 i32
# slot ir_t7 -64 i32
# slot ir_t8 -68 i32
# slot ir_t11 -72 i32
# slot ir_t12 -76 i32
# slot ir_t15 -80 i32
# slot ir_t16 -84 i32
# slot ir_t17 -88 i32
# slot ir_t18 -92 i32
# slot ir_t19 -96 i32
# slot ir_t20 -100 i32
    mv t4, sp
    addi sp, sp, -112
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 0
    sw t0, -44(s0)
    li t0, 0
    sw t0, -48(s0)
.Lir_while1:
    lw t0, -44(s0)
    sw t0, -52(s0) # vstore ir_t4
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -56(s0) # vstore ir_t5
    lw t0, -52(s0) # vload ir_t4
    lw t1, -56(s0) # vload ir_t5
    slt t0, t0, t1
    sw t0, -60(s0) # vstore ir_t6
    lw t0, -60(s0) # vload ir_t6
    bnez t0, .Lir_body3
    j .Lir_exit2
.Lir_body3:
    lw t0, -44(s0)
    sw t0, -64(s0) # vstore ir_t7
    lw t0, -64(s0) # vload ir_t7
    li t1, 1
    addw t0, t0, t1
    sw t0, -68(s0) # vstore ir_t8
    lw t0, -68(s0) # vload ir_t8
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -72(s0) # vstore ir_t11
    lw t0, -72(s0) # vload ir_t11
    li t1, 2
    xor t0, t0, t1
    seqz t0, t0
    sw t0, -76(s0) # vstore ir_t12
    lw t0, -76(s0) # vload ir_t12
    bnez t0, .Lir_if9
    j .Lir_join10
.Lir_if9:
    j .Lir_while1
.Lir_join10:
    lw t0, -44(s0)
    sw t0, -80(s0) # vstore ir_t15
    lw t0, -80(s0) # vload ir_t15
    li t1, 5
    xor t0, t0, t1
    seqz t0, t0
    sw t0, -84(s0) # vstore ir_t16
    lw t0, -84(s0) # vload ir_t16
    bnez t0, .Lir_if13
    j .Lir_join14
.Lir_if13:
    j .Lir_exit2
.Lir_join14:
    lw t0, -48(s0)
    sw t0, -88(s0) # vstore ir_t17
    lw t0, -44(s0)
    sw t0, -92(s0) # vstore ir_t18
    lw t0, -88(s0) # vload ir_t17
    lw t1, -92(s0) # vload ir_t18
    addw t0, t0, t1
    sw t0, -96(s0) # vstore ir_t19
    lw t0, -96(s0) # vload ir_t19
    sw t0, -48(s0)
    j .Lir_while1
.Lir_exit2:
    lw t0, -48(s0)
    sw t0, -100(s0) # vstore ir_t20
    lw a0, -100(s0) # vload ir_t20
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
