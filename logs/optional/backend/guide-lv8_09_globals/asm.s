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
# color-save
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -44(s0) # vstore ir_t1
    lw a0, -44(s0) # vload ir_t1
    call putint
    li a0, 32
    call putch
    la t6, v_14
    lw t0, 0(t6)
    sw t0, -48(s0) # vstore ir_t2
    lw a0, -48(s0) # vload ir_t2
    call putint
    li a0, 32
    call putch
    la t6, v_15
    lw t0, 0(t6)
    sw t0, -52(s0) # vstore ir_t3
    lw a0, -52(s0) # vload ir_t3
    call putint
    li a0, 32
    call putch
    la t6, v_16
    lw t0, 0(t6)
    sw t0, -56(s0) # vstore ir_t4
    lw a0, -56(s0) # vload ir_t4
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
