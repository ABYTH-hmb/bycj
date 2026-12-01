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
# color-save
    call getint
    mv t0, a0
    sw t0, -48(s0) # vstore ir_t1
    lw t0, -48(s0) # vload ir_t1
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -56(s0) # vstore ir_t5
    lw t0, -56(s0) # vload ir_t5
    li t1, 5
    slt t0, t1, t0
    sw t0, -60(s0) # vstore ir_t6
    lw t0, -60(s0) # vload ir_t6
    bnez t0, .Lir_if2
    j .Lir_else4
.Lir_if2:
    lw t0, -44(s0)
    sw t0, -64(s0) # vstore ir_t7
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -68(s0) # vstore ir_t8
    lw t0, -64(s0) # vload ir_t7
    lw t1, -68(s0) # vload ir_t8
    mulw t0, t0, t1
    sw t0, -72(s0) # vstore ir_t9
    lw t0, -72(s0) # vload ir_t9
    li t1, 2
    subw t0, t0, t1
    sw t0, -76(s0) # vstore ir_t10
    lw t0, -76(s0) # vload ir_t10
    sw t0, -52(s0)
    j .Lir_join3
.Lir_else4:
    lw t0, -44(s0)
    sw t0, -80(s0) # vstore ir_t11
    la t6, v_13
    lw t0, 0(t6)
    sw t0, -84(s0) # vstore ir_t12
    lw t0, -80(s0) # vload ir_t11
    lw t1, -84(s0) # vload ir_t12
    mulw t0, t0, t1
    sw t0, -88(s0) # vstore ir_t13
    lw t0, -88(s0) # vload ir_t13
    sw t0, -52(s0)
.Lir_join3:
    lw t0, -52(s0)
    sw t0, -92(s0) # vstore ir_t14
    lw a0, -92(s0) # vload ir_t14
    call putint
    li a0, 10
    call putch
    lw t0, -52(s0)
    sw t0, -96(s0) # vstore ir_t15
    lw a0, -96(s0) # vload ir_t15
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
