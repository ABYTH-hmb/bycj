.text
.p2align 2
.globl fn_13
.type fn_13, @function
fn_13:
# slot v_14 -44 i32
# slot ir_t1 -2936 i64
# slot ir_t2 -2944 addr
# slot ir_t3 -2948 i32
# slot ir_t4 -2960 i64
# slot ir_t5 -2968 addr
# slot ir_t6 -2972 i32
    mv t4, sp
    li t6, -2976
    add sp, sp, t6
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    sw a0, -44(s0)
    li t0, 719
    li t6, -2936
    add t6, s0, t6
    sd t0, 0(t6)
    li t6, -2924
    add t0, s0, t6
    li t6, -2936
    add t6, s0, t6
    ld t1, 0(t6)
    slli t1, t1, 2
    add t0, t0, t1
    li t6, -2944
    add t6, s0, t6
    sd t0, 0(t6)
    lw t0, -44(s0)
    li t6, -2948
    add t6, s0, t6
    sw t0, 0(t6) # vstore ir_t3
    li t6, -2944
    add t6, s0, t6
    ld t1, 0(t6)
    li t6, -2948
    add t6, s0, t6
    lw t0, 0(t6) # vload ir_t3
    sw t0, 0(t1)
    li t0, 719
    li t6, -2960
    add t6, s0, t6
    sd t0, 0(t6)
    li t6, -2924
    add t0, s0, t6
    li t6, -2960
    add t6, s0, t6
    ld t1, 0(t6)
    slli t1, t1, 2
    add t0, t0, t1
    li t6, -2968
    add t6, s0, t6
    sd t0, 0(t6)
    li t6, -2968
    add t6, s0, t6
    ld t1, 0(t6)
    lw t0, 0(t1)
    li t6, -2972
    add t6, s0, t6
    sw t0, 0(t6) # vstore ir_t6
    li t6, -2972
    add t6, s0, t6
    lw a0, 0(t6) # vload ir_t6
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
# slot ir_t7 -44 i32
    mv t4, sp
    addi sp, sp, -48
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li a0, 51
    call fn_13
    mv t0, a0
    sw t0, -44(s0) # vstore ir_t7
    lw a0, -44(s0) # vload ir_t7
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
