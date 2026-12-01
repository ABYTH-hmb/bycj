.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot v_15 -48 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    li t0, 1
    sw t0, -44(s0)
    li t0, 3
    sw t0, -44(s0)
    li t0, 3
    sw t0, -48(s0)
    li t0, 7
    sw t0, -48(s0)
    li t0, 8
    sw t0, -44(s0)
    li a0, 8
    j .Lrv_return_main
    li a0, 0
.Lrv_return_main:
    ld ra, -8(s0)
    mv sp, s0
    ld s0, -16(sp)
    ret
.size main, .-main
.section .rodata
.section .note.GNU-stack,"",@progbits

