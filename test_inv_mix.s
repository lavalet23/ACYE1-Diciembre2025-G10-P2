// test_mix_inv_mix.s — Prueba conjunta de MixColumns e InvMixColumns
// IN = BA 84 E8 1B

.section .data
.align 16
msg_start: .asciz "TRACE: MixColumns / InvMixColumns joint test\n"
msg_in:    .asciz "IN:\n"
msg_mc:    .asciz "MixColumns(IN):\n"
msg_imc:   .asciz "InvMixColumns(IN):\n"
msg_round: .asciz "InvMixColumns(MixColumns(IN)):\n"
msg_ok:    .asciz "ROUNDTRIP OK\n"
msg_fail:  .asciz "ROUNDTRIP FAIL\n"

col_in: .byte 0xBA,0x84,0xE8,0x1B
buf_mc: .space 4
buf_imc: .space 4
buf_rt: .space 4

dump4_buf: .space 13

.section .text

// write_str(x1=ptr, x2=len)
.global write_str
.type write_str, %function
write_str:
    mov  x0, #1
    mov  x8, #64
    svc  #0
    ret

// dump_4_dbg(x0=ptr4)
.global dump_4_dbg
.type dump_4_dbg, %function
dump_4_dbg:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    ldr  x1, =dump4_buf
    mov  x3, #0
1:
    ldrb w5, [x0, x3]
    mov  x4, x3
    add  x4, x4, x4
    add  x4, x4, x3
    ubfx w6, w5, #4, #4
    cmp  w6, #9
    ble 2f
    add  w6, w6, #('A' - 10)
    b    3f
2:
    add  w6, w6, #'0'
3:
    strb w6, [x1, x4]
    and  w6, w5, #0x0F
    cmp  w6, #9
    ble 4f
    add  w6, w6, #('A' - 10)
    b    5f
4:
    add  w6, w6, #'0'
5:
    add  x2, x4, #1
    strb w6, [x1, x2]
    add  x2, x4, #2
    mov  w6, #' '
    strb w6, [x1, x2]
    add  x3, x3, #1
    cmp  x3, #4
    b.lt 1b
    mov  w6, #'\n'
    strb w6, [x1, #12]
    ldr  x1, =dump4_buf
    mov  x2, #13
    bl   write_str
    ldp  x29, x30, [sp], #16
    ret

// xtime_b: w0 = xtime(w0)
.global xtime_b
.type xtime_b, %function
xtime_b:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    and  w0, w0, #0xFF
    and  w9, w0, #0x80
    lsl  w0, w0, #1
    and  w0, w0, #0xFF
    cbz  w9, 1f
    mov  w10, #0x1B
    eor  w0, w0, w10
    and  w0, w0, #0xFF
1:
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x02
.type mul_0x02, %function
mul_0x02:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    bl   xtime_b
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x03
.type mul_0x03, %function
mul_0x03:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    mov  w2, w0       // a
    bl   mul_0x02     // a*2
    eor  w0, w0, w2   // a*2 ^ a
    and  w0, w0, #0xFF
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x04
.type mul_0x04, %function
mul_0x04:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    bl   xtime_b
    bl   xtime_b
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x08
.type mul_0x08, %function
mul_0x08:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    bl   xtime_b
    bl   xtime_b
    bl   xtime_b
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x09
.type mul_0x09, %function
mul_0x09:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    mov  w2, w0
    bl   mul_0x08
    eor  w0, w0, w2
    and  w0, w0, #0xFF
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x0B
.type mul_0x0B, %function
mul_0x0B:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    mov  w3, w0
    mov  w0, w3
    bl   mul_0x08
    mov  w4, w0
    mov  w0, w3
    bl   mul_0x02
    eor  w0, w0, w4
    eor  w0, w0, w3
    and  w0, w0, #0xFF
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x0D
.type mul_0x0D, %function
mul_0x0D:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    mov  w3, w0
    mov  w0, w3
    bl   mul_0x08
    mov  w4, w0
    mov  w0, w3
    bl   mul_0x04
    eor  w0, w0, w4
    eor  w0, w0, w3
    and  w0, w0, #0xFF
    ldp  x29, x30, [sp], #16
    ret

.global mul_0x0E
.type mul_0x0E, %function
mul_0x0E:
    stp  x29, x30, [sp, #-16]!
    mov  x29, sp
    mov  w3, w0
    mov  w0, w3
    bl   mul_0x08
    mov  w4, w0
    mov  w0, w3
    bl   mul_0x04
    eor  w4, w4, w0
    mov  w0, w3
    bl   mul_0x02
    eor  w0, w4, w0
    and  w0, w0, #0xFF
    ldp  x29, x30, [sp], #16
    ret

// MixColumns (clásico): out = [02 03 01 01; 01 02 03 01; 01 01 02 03; 03 01 01 02] * in
.global mix_column
.type mix_column, %function
mix_column:
    stp  x29, x30, [sp, #-32]!
    stp  x19, x20, [sp, #16]
    mov  x29, sp
    mov  x19, x0
    mov  x20, x1

    ldrb w11, [x20, #0]
    ldrb w12, [x20, #1]
    ldrb w13, [x20, #2]
    ldrb w14, [x20, #3]

    // out0 = 02*in0 ^ 03*in1 ^ in2 ^ in3
    mov w0, w11; bl mul_0x02; mov w8, w0
    mov w0, w12; bl mul_0x03; eor w8, w8, w0
    eor w8, w8, w13
    eor w8, w8, w14
    strb w8, [x19, #0]

    // out1 = in0 ^ 02*in1 ^ 03*in2 ^ in3
    mov w8, w11
    mov w0, w12; bl mul_0x02; eor w8, w8, w0
    mov w0, w13; bl mul_0x03; eor w8, w8, w0
    eor w8, w8, w14
    strb w8, [x19, #1]

    // out2 = in0 ^ in1 ^ 02*in2 ^ 03*in3
    mov w8, w11
    eor w8, w8, w12
    mov w0, w13; bl mul_0x02; eor w8, w8, w0
    mov w0, w14; bl mul_0x03; eor w8, w8, w0
    strb w8, [x19, #2]

    // out3 = 03*in0 ^ in1 ^ in2 ^ 02*in3
    mov w0, w11; bl mul_0x03; mov w8, w0
    eor w8, w8, w12
    eor w8, w8, w13
    mov w0, w14; bl mul_0x02; eor w8, w8, w0
    strb w8, [x19, #3]

    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #32
    ret

// InvMixColumns (clásico): usa 0E,0B,0D,09
.global inv_mix_column
.type inv_mix_column, %function
inv_mix_column:
    stp  x29, x30, [sp, #-32]!
    stp  x19, x20, [sp, #16]
    mov  x29, sp
    mov  x19, x0
    mov  x20, x1

    ldrb w11, [x20, #0]
    ldrb w12, [x20, #1]
    ldrb w13, [x20, #2]
    ldrb w14, [x20, #3]

    // out0
    mov w0, w11; bl mul_0x0E; mov w8, w0
    mov w0, w12; bl mul_0x0B; eor w8, w8, w0
    mov w0, w13; bl mul_0x0D; eor w8, w8, w0
    mov w0, w14; bl mul_0x09; eor w8, w8, w0
    strb w8, [x19, #0]

    // out1
    mov w0, w11; bl mul_0x09; mov w8, w0
    mov w0, w12; bl mul_0x0E; eor w8, w8, w0
    mov w0, w13; bl mul_0x0B; eor w8, w8, w0
    mov w0, w14; bl mul_0x0D; eor w8, w8, w0
    strb w8, [x19, #1]

    // out2
    mov w0, w11; bl mul_0x0D; mov w8, w0
    mov w0, w12; bl mul_0x09; eor w8, w8, w0
    mov w0, w13; bl mul_0x0E; eor w8, w8, w0
    mov w0, w14; bl mul_0x0B; eor w8, w8, w0
    strb w8, [x19, #2]

    // out3
    mov w0, w11; bl mul_0x0B; mov w8, w0
    mov w0, w12; bl mul_0x0D; eor w8, w8, w0
    mov w0, w13; bl mul_0x09; eor w8, w8, w0
    mov w0, w14; bl mul_0x0E; eor w8, w8, w0
    strb w8, [x19, #3]

    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #32
    ret

.global _start
_start:
    // Header
    ldr x1, =msg_start
    mov x2, #36
    bl  write_str

    // IN
    ldr x1, =msg_in
    mov x2, #4
    bl  write_str
    ldr x0, =col_in
    bl  dump_4_dbg

    // MixColumns(IN)
    ldr x0, =buf_mc
    ldr x1, =col_in
    bl  mix_column
    ldr x1, =msg_mc
    mov x2, #15
    bl  write_str
    ldr x0, =buf_mc
    bl  dump_4_dbg

    // InvMixColumns(IN)
    ldr x0, =buf_imc
    ldr x1, =col_in
    bl  inv_mix_column
    ldr x1, =msg_imc
    mov x2, #20
    bl  write_str
    ldr x0, =buf_imc
    bl  dump_4_dbg

    // Roundtrip: InvMixColumns(MixColumns(IN))
    ldr x0, =buf_rt
    ldr x1, =buf_mc
    bl  inv_mix_column
    ldr x1, =msg_round
    mov x2, #28
    bl  write_str
    ldr x0, =buf_rt
    bl  dump_4_dbg

    // Check roundtrip == IN
    ldr x3, =buf_rt
    ldr x2, =col_in
    ldrb w0, [x3, #0]; ldrb w1, [x2, #0]; cmp w0, w1; b.ne fail
    ldrb w0, [x3, #1]; ldrb w1, [x2, #1]; cmp w0, w1; b.ne fail
    ldrb w0, [x3, #2]; ldrb w1, [x2, #2]; cmp w0, w1; b.ne fail
    ldrb w0, [x3, #3]; ldrb w1, [x2, #3]; cmp w0, w1; b.ne fail

    ldr x1, =msg_ok
    mov x2, #14
    bl  write_str
    b exit

fail:
    ldr x1, =msg_fail
    mov x2, #14
    bl  write_str

exit:
    mov x8, #93
    mov x0, #0
    svc #0
