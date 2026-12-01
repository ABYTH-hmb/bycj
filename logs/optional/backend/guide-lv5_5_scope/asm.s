.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot ir_t1 -48 i32
# slot ir_t2 -52 i32
# slot v_15 -56 i32
# slot ir_t3 -60 i32
# slot ir_t4 -64 i32
# slot ir_t5 -68 i32
# slot ir_t6 -72 i32
# slot ir_t7 -76 i32
    mv t4, sp
    addi sp, sp, -80
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li t0, 1
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -48(s0) # vstore ir_t1
    lw t0, -48(s0) # vload ir_t1
    li t1, 2
    addw t0, t0, t1
    sw t0, -52(s0) # vstore ir_t2
    lw t0, -52(s0) # vload ir_t2
    sw t0, -44(s0)
    li t0, 3
    sw t0, -56(s0)
    lw t0, -56(s0)
    sw t0, -60(s0) # vstore ir_t3
    lw t0, -60(s0) # vload ir_t3
    li t1, 4
    addw t0, t0, t1
    sw t0, -64(s0) # vstore ir_t4
    lw t0, -64(s0) # vload ir_t4
    sw t0, -56(s0)
    lw t0, -44(s0)
    sw t0, -68(s0) # vstore ir_t5
    lw t0, -68(s0) # vload ir_t5
    li t1, 5
    addw t0, t0, t1
    sw t0, -72(s0) # vstore ir_t6
    lw t0, -72(s0) # vload ir_t6
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -76(s0) # vstore ir_t7
    lw a0, -76(s0) # vload ir_t7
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
