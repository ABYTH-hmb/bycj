.section .data
.p2align 2
v_13:
    .word 3
.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_15 -44 i32
# slot ir_t1 -48 i32
# slot v_16 -52 i32
# slot ir_t5 -56 i32
# slot ir_t6 -60 i32
# slot ir_t7 -64 i32
# slot ir_t8 -68 i32
# slot ir_t9 -72 i32
# slot ir_t10 -76 i32
# slot ir_t11 -80 i32
# slot ir_t12 -84 i32
# slot ir_t13 -88 i32
# slot ir_t14 -92 i32
# slot ir_t15 -96 i32
    mv t4, sp
    addi sp, sp, -96
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    sd s2, -32(s0)
    call getint
    mv t0, a0
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -44(s0)
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 5
    slt t0, t1, t0
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if2
    j .Lir_else4
.Lir_if2:
    lw t0, -44(s0)
    addiw s2, t0, 0
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    mulw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    li t1, 2
    subw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -52(s0)
    j .Lir_join3
.Lir_else4:
    lw t0, -44(s0)
    addiw s2, t0, 0
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    mulw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -52(s0)
.Lir_join3:
    lw t0, -52(s0)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 10
    call putch
    lw t0, -52(s0)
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

