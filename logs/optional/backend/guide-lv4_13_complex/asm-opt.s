.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot v_15 -48 i32
# slot v_16 -52 i32
# slot v_17 -56 i32
# slot v_18 -60 i32
# slot v_19 -64 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    li t0, 21
    sw t0, -48(s0)
    li t0, 21
    sw t0, -52(s0)
    li t0, 22
    sw t0, -44(s0)
    li t0, 147
    sw t0, -56(s0)
    li t0, 125
    sw t0, -60(s0)
    li t0, 126
    sw t0, -64(s0)
    li t0, 126
    sw t0, -64(s0)
    li a0, 251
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

