.section .data
.p2align 2
v_13:
    .word 0
.section .data
.p2align 2
v_14:
    .word 10
.section .data
.p2align 2
v_15:
    .word 11
.section .data
.p2align 2
v_16:
    .word 1
.text
.p2align 2
.globl main
.type main, @function
main:
# slot ir_t1 -44 i32
# slot ir_t2 -48 i32
# slot ir_t3 -52 i32
# slot ir_t4 -56 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
    sd s1, -24(s0)
    la t6, v_13
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 32
    call putch
    la t6, v_14
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 32
    call putch
    la t6, v_15
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 32
    call putch
    la t6, v_16
    lw t0, 0(t6)
    addiw s1, t0, 0
    mv a0, s1
    call putint
    li a0, 10
    call putch
    li a0, 0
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

