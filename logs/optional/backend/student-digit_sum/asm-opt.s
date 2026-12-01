.text
.p2align 2
.globl fn_13
.type fn_13, @function
fn_13:
# slot v_14 -44 i32
# slot ir_t3 -48 i32
# slot ir_t4 -52 i32
# slot ir_t5 -56 i32
# slot ir_t6 -60 i32
# slot ir_t7 -64 i32
# slot ir_t8 -68 i32
# slot ir_t9 -72 i32
# slot ir_t10 -76 i32
# slot ir_t11 -80 i32
    mv t4, sp
    addi sp, sp, -80
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    sd s2, -32(s0)
    sw a0, -44(s0)
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 10
    slt t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    bnez t0, .Lir_if1
    j .Lir_join2
.Lir_if1:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_fn_13
.Lir_join2:
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 10
    divw t0, t0, t1
    addiw s1, t0, 0
    mv a0, s1
    call fn_13
    mv t0, a0
    addiw s2, t0, 0
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 10
    remw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s2
    mv t1, s1
    addw t0, t0, t1
    addiw s1, t0, 0
    mv a0, s1
    j .Lrv_return_fn_13
.Lrv_return_fn_13:
    ld s1, -24(s0)
    ld s2, -32(s0)
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size fn_13, .-fn_13
.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_16 -44 i32
# slot ir_t12 -48 i32
# slot ir_t13 -52 i32
# slot ir_t14 -56 i32
# slot ir_t15 -60 i32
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
    call fn_13
    mv t0, a0
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -44(s0)
    lw t0, -44(s0)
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

