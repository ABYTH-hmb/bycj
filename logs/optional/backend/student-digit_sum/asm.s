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
# color-save
    sw a0, -44(s0)
    lw t0, -44(s0)
    sw t0, -48(s0) # vstore ir_t3
    lw t0, -48(s0) # vload ir_t3
    li t1, 10
    slt t0, t0, t1
    sw t0, -52(s0) # vstore ir_t4
    lw t0, -52(s0) # vload ir_t4
    bnez t0, .Lir_if1
    j .Lir_join2
.Lir_if1:
    lw t0, -44(s0)
    sw t0, -56(s0) # vstore ir_t5
    lw a0, -56(s0) # vload ir_t5
    j .Lrv_return_fn_13
.Lir_join2:
    lw t0, -44(s0)
    sw t0, -60(s0) # vstore ir_t6
    lw t0, -60(s0) # vload ir_t6
    li t1, 10
    divw t0, t0, t1
    sw t0, -64(s0) # vstore ir_t7
    lw a0, -64(s0) # vload ir_t7
    call fn_13
    mv t0, a0
    sw t0, -68(s0) # vstore ir_t8
    lw t0, -44(s0)
    sw t0, -72(s0) # vstore ir_t9
    lw t0, -72(s0) # vload ir_t9
    li t1, 10
    remw t0, t0, t1
    sw t0, -76(s0) # vstore ir_t10
    lw t0, -68(s0) # vload ir_t8
    lw t1, -76(s0) # vload ir_t10
    addw t0, t0, t1
    sw t0, -80(s0) # vstore ir_t11
    lw a0, -80(s0) # vload ir_t11
    j .Lrv_return_fn_13
.Lrv_return_fn_13:
# color-restore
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
# color-save
    call getint
    mv t0, a0
    sw t0, -48(s0) # vstore ir_t12
    lw a0, -48(s0) # vload ir_t12
    call fn_13
    mv t0, a0
    sw t0, -52(s0) # vstore ir_t13
    lw t0, -52(s0) # vload ir_t13
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -56(s0) # vstore ir_t14
    lw a0, -56(s0) # vload ir_t14
    call putint
    li a0, 10
    call putch
    lw t0, -44(s0)
    sw t0, -60(s0) # vstore ir_t15
    lw a0, -60(s0) # vload ir_t15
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
