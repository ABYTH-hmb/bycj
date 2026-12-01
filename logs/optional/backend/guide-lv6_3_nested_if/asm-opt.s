.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot ir_t5 -48 i32
# slot ir_t6 -52 i32
# slot v_15 -56 i32
# slot v_16 -60 i32
# slot ir_t15 -64 i32
# slot ir_t16 -68 i32
# slot v_17 -72 i32
# slot ir_t17 -76 i32
# slot ir_t18 -80 i32
# slot v_18 -84 i32
# slot ir_t19 -88 i32
# slot ir_t20 -92 i32
# slot ir_t24 -96 i32
# slot ir_t25 -100 i32
# slot ir_t26 -104 i32
# slot ir_t29 -108 i32
# slot ir_t30 -112 i32
# slot ir_t31 -116 i32
    mv t4, sp
    addi sp, sp, -128
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    sd s2, -32(s0)
    li t0, 10
    sw t0, -44(s0)
    j .Lir_if1
.Lir_if1:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 1
    subw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -44(s0)
    li t0, 5
    sw t0, -56(s0)
    j .Lir_else9
.Lir_else9:
    li t0, 98
    sw t0, -60(s0)
.Lir_join8:
.Lir_join2:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 9
    xor t0, t0, t1
    seqz t0, t0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if13
    j .Lir_join14
.Lir_if13:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 1
    subw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -72(s0)
    lw t0, -72(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 1
    subw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -84(s0)
    lw t0, -84(s0)
    addiw s2, t0, 0
    lw t0, -72(s0)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    xor t0, t0, t1
    snez t0, t0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if21
    j .Lir_else23
.Lir_if21:
    lw t0, -84(s0)
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_join28
    j .Lir_if27
.Lir_if27:
    li a0, 0
    j .Lrv_return_main
.Lir_join28:
    lw t0, -84(s0)
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_main
.Lir_else23:
    lw t0, -72(s0)
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_main
.Lir_join14:
    li a0, -1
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

