.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_15 -56 i32
# slot ir_t1 -60 i32
# slot ir_t2 -64 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    addi a0, s0, -52
    call getfarray
    mv t0, a0
    sw t0, -60(s0) # vstore ir_t1
    lw t0, -60(s0) # vload ir_t1
    sw t0, -56(s0)
    lw t0, -56(s0)
    sw t0, -64(s0) # vstore ir_t2
    lw a0, -64(s0) # vload ir_t2
    addi a1, s0, -52
    call putfarray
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
