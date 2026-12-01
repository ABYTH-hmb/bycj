.text
.p2align 2
.globl main
.type main, @function
main:
# slot v_14 -44 f32
# slot v_15 -48 f32
# slot ir_t1 -52 f32
# slot ir_t2 -56 f32
# slot ir_t3 -60 f32
# slot ir_t4 -64 f32
# slot ir_t5 -68 i32
    mv t4, sp
    addi sp, sp, -80
    sd ra, -8(t4)
    sd s0, -16(t4)
    mv s0, t4
# color-save
    la t6, .Lrv_data_1
    flw ft0, 0(t6)
    fsw ft0, -44(s0)
    li t0, 2
    fcvt.s.w ft0, t0
    fsw ft0, -52(s0)
    flw ft0, -44(s0)
    fsw ft0, -56(s0)
    flw ft0, -52(s0)
    flw ft1, -56(s0)
    fmul.s ft0, ft0, ft1
    fsw ft0, -60(s0)
    flw ft0, -60(s0)
    fsw ft0, -48(s0)
    flw ft0, -48(s0)
    fsw ft0, -64(s0)
    flw ft0, -64(s0)
    fcvt.w.s t0, ft0, rtz
    sw t0, -68(s0) # vstore ir_t5
    lw a0, -68(s0) # vload ir_t5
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
.p2align 2
.Lrv_data_1:
    .word 1077936128
.section .note.GNU-stack,"",@progbits
