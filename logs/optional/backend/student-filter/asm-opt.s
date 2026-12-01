.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot v_15 -48 i32
# slot ir_t4 -52 i32
# slot ir_t5 -56 i32
# slot ir_t6 -60 i32
# slot ir_t7 -64 i32
# slot ir_t10 -68 i32
# slot ir_t11 -72 i32
# slot ir_t12 -76 i32
# slot ir_t15 -80 i32
# slot ir_t16 -84 i32
# slot ir_t17 -88 i32
# slot ir_t18 -92 i32
# slot ir_t19 -96 i32
# slot v_16 -100 i32
# slot ir_t21 -104 i32
# slot ir_t22 -108 i32
    mv t4, sp
    addi sp, sp, -112
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    sd s2, -32(s0)
    li t0, 0
    sw t0, -44(s0)
    li t0, 0
    sw t0, -48(s0)
.Lir_while1:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 12
    slt t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_body3
    j .Lir_exit2
.Lir_body3:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -44(s0)
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 2
    remw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    li t1, 0
    xor t0, t0, t1
    seqz t0, t0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if8
    j .Lir_join9
.Lir_if8:
    j .Lir_while1
.Lir_join9:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 7
    slt t0, t1, t0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if13
    j .Lir_join14
.Lir_if13:
    j .Lir_exit2
.Lir_join14:
    lw t0, -48(s0)
    addiw s2, t0, 0
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -48(s0)
    j .Lir_while1
.Lir_exit2:
    li t0, 4
    sw t0, -100(s0)
    li a0, 4
    call putint
    li a0, 32
    call putch
    lw t0, -48(s0)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 10
    call putch
    lw t0, -48(s0)
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_main
    li a0, 0
.Lrv_return_main:
    ld s1, -24(s0)
    ld s2, -32(s0)
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size main, .-main
.section .rodata
.section .note.GNU-stack,"",@progbits

