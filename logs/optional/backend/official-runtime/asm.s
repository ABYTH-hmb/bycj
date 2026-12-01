.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 i32
# slot ir_t1 -48 i32
# slot ir_t2 -52 i32
# slot ir_t3 -56 i32
    mv t4, sp
    addi sp, sp, -64
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    li a0, 2
    call _sysy_starttime
    call getint
    mv t0, a0
    sw t0, -48(s0) # vstore ir_t1
    lw t0, -48(s0) # vload ir_t1
    sw t0, -44(s0)
    lw t0, -44(s0)
    sw t0, -52(s0) # vstore ir_t2
    la a0, .Lrv_data_1
    lw a1, -52(s0) # vload ir_t2
    li a2, 65
    la t6, .Lrv_data_2
    flw ft0, 0(t6)
    fcvt.d.s ft0, ft0
    fmv.x.d a3, ft0
    call putf
    li a0, 5
    call _sysy_stoptime
    lw t0, -44(s0)
    sw t0, -56(s0) # vstore ir_t3
    lw a0, -56(s0) # vload ir_t3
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
.Lrv_data_1:
    .asciz "\156\075\045\144\040\164\141\147\075\045\143\040\146\075\045\146\012"
.p2align 2
.Lrv_data_2:
    .word 1069547520
.section .note.GNU-stack,"",@progbits
