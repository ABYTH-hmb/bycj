.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot v_15 -48 i32
# slot ir_t1 -52 i32
# slot ir_t2 -56 i32
# slot ir_t3 -60 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    li t0, 3
    sw t0, -44(s0)
    lw t0, -44(s0)
    addiw s1, t0, 0
    mv t0, s1
    li t1, 5
    addw t0, t0, t1
    addiw s1, t0, 0
    mv t0, s1
    sw t0, -48(s0)
    lw t0, -48(s0)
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

