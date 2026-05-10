// test_inv_mix_trace.s — InvMixColumns con trazas por columna y dump del estado tras cada columna
// Entrada: estado tras AddRoundKey
// Instrumentación para confirmar persistencia y layout

.section .data
msg_start:    .asciz "TRACE: InvMixColumns TRACE\n"
msg_in:       .asciz "IN (ARK state):\n"
msg_col_in:   .asciz "iMC IN col:\n"
msg_col_out:  .asciz "iMC OUT col:\n"
msg_after_col:.asciz "State after column:\n"
msg_out:      .asciz "OUT (after iMC):\n"

.balign 16
state_in:     .byte 0x22,0x93,0x59,0x83, 0xAE,0x5D,0x46,0x9B, 0x0B,0x44,0x2C,0x6B, 0x6B,0xCD,0x16,0xD7

.balign 16
state_out:    .space 16

.balign 16
dump_buf:     .space 52
col_buf:      .space 13

.section .text
.global write_str
write_str:
    mov  x0,#1
    mov  x8,#64
    svc  #0
    ret

.global dump_state
dump_state:
    stp  x29,x30,[sp,#-16]!
    mov  x29,sp
    adrp x1, dump_buf
    add  x1, x1, :lo12:dump_buf
    mov  x3,#0
1:
    ldrb w9,[x0,x3]
    mov  x4,x3
    add  x4,x4,x4
    add  x4,x4,x3
    ubfx w10,w9,#4,#4
    cmp  w10,#9
    ble 2f
    add  w10,w10,#('A'-10)
    b    3f
2:  add  w10,w10,#'0'
3:  strb w10,[x1,x4]
    and  w10,w9,#0x0F
    cmp  w10,#9
    ble 4f
    add  w10,w10,#('A'-10)
    b    5f
4:  add  w10,w10,#'0'
5:  add  x2,x4,#1
    strb w10,[x1,x2]
    add  x2,x4,#2
    mov  w10,#' '
    strb w10,[x1,x2]
    add  x3,x3,#1
    cmp  x3,#16
    b.lt 1b
    mov  w10,#'\n'
    strb w10,[x1,#48]
    adrp x1, dump_buf
    add  x1, x1, :lo12:dump_buf
    mov  x2,#49
    bl   write_str
    ldp  x29,x30,[sp],#16
    ret

// dump_col(ptr_state, base_idx): imprime [base, base+4, base+8, base+12]
.global dump_col
dump_col:
    stp  x29,x30,[sp,#-16]!
    mov  x29,sp
    adrp x2, col_buf
    add  x2, x2, :lo12:col_buf

    ldrb w3,[x0,x1]              // b0
    add  x4,x1,#4;  ldrb w5,[x0,x4]  // b1
    add  x4,x1,#8;  ldrb w6,[x0,x4]  // b2
    add  x4,x1,#12; ldrb w7,[x0,x4]  // b3

    mov x8,#0
    // b0
    ubfx w9,w3,#4,#4; cmp w9,#9; ble 10f; add w9,w9,#('A'-10); b 11f
10: add w9,w9,#'0'
11: strb w9,[x2,x8]
    and  w9,w3,#0x0F; cmp w9,#9; ble 12f; add w9,w9,#('A'-10); b 13f
12: add w9,w9,#'0'
13: add x8, x8, #1
    strb w9,[x2,x8]
    add x8, x8, #1
    mov w9,#' '
    strb w9,[x2,x8]

    // b1
    add x8, x8, #1
    ubfx w9,w5,#4,#4; cmp w9,#9; ble 20f; add w9,w9,#('A'-10); b 21f
20: add w9,w9,#'0'
21: strb w9,[x2,x8]
    and  w9,w5,#0x0F; cmp w9,#9; ble 22f; add w9,w9,#('A'-10); b 23f
22: add w9,w9,#'0'
23: add x8, x8, #1
    strb w9,[x2,x8]
    add x8, x8, #1
    mov w9,#' '
    strb w9,[x2,x8]

    // b2
    add x8, x8, #1
    ubfx w9,w6,#4,#4; cmp w9,#9; ble 30f; add w9,w9,#('A'-10); b 31f
30: add w9,w9,#'0'
31: strb w9,[x2,x8]
    and  w9,w6,#0x0F; cmp w9,#9; ble 32f; add w9,w9,#('A'-10); b 33f
32: add w9,w9,#'0'
33: add x8, x8, #1
    strb w9,[x2,x8]
    add x8, x8, #1
    mov w9,#' '
    strb w9,[x2,x8]

    // b3
    add x8, x8, #1
    ubfx w9,w7,#4,#4; cmp w9,#9; ble 40f; add w9,w9,#('A'-10); b 41f
40: add w9,w9,#'0'
41: strb w9,[x2,x8]
    and  w9,w7,#0x0F; cmp w9,#9; ble 42f; add w9,w9,#('A'-10); b 43f
42: add w9,w9,#'0'
43: add x8, x8, #1
    strb w9,[x2,x8]
    mov w9,#'\n'
    strb w9,[x2,#12]

    adrp x1, col_buf
    add  x1, x1, :lo12:col_buf
    mov  x2,#13
    bl   write_str

    ldp  x29,x30,[sp],#16
    ret

// ---- GF(2^8) helpers (máscaras explícitas) ----
.global xtime_b
xtime_b:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    and  w9,w0,#0xFF
    and  w10,w9,#0x80
    lsl  w9,w9,#1
    and  w9,w9,#0xFF
    cbz  w10,1f
    eor  w9,w9,#0x1B
    and  w9,w9,#0xFF
1:  mov  w0,w9
    ldp x29,x30,[sp],#16
    ret

.global mul_0x02
mul_0x02:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    bl  xtime_b
    and w0,w0,#0xFF
    ldp x29,x30,[sp],#16
    ret

.global mul_0x04
mul_0x04:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    bl  xtime_b
    bl  xtime_b
    and w0,w0,#0xFF
    ldp x29,x30,[sp],#16
    ret

.global mul_0x08
mul_0x08:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    bl  xtime_b
    bl  xtime_b
    bl  xtime_b
    and w0,w0,#0xFF
    ldp x29,x30,[sp],#16
    ret

.global mul_0x09
mul_0x09:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w12,w0
    bl  mul_0x08
    eor w0,w0,w12
    and w0,w0,#0xFF
    ldp x29,x30,[sp],#16
    ret

.global mul_0x0B
mul_0x0B:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w12,w0
    mov w0,w12; bl mul_0x08; mov w9,w0
    mov w0,w12; bl mul_0x02; eor w9,w9,w0
    eor w0,w9,w12
    and w0,w0,#0xFF
    ldp x29,x30,[sp],#16
    ret

.global mul_0x0D
mul_0x0D:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w12,w0
    mov w0,w12; bl mul_0x08; mov w9,w0
    mov w0,w12; bl mul_0x04; eor w9,w9,w0
    eor w0,w9,w12
    and w0,w0,#0xFF
    ldp x29,x30,[sp],#16
    ret

.global mul_0x0E
mul_0x0E:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w12,w0
    mov w0,w12; bl mul_0x08; mov w9,w0
    mov w0,w12; bl mul_0x04; eor w9,w9,w0
    mov w0,w12; bl mul_0x02; eor w0,w9,w0
    and w0,w0,#0xFF
    ldp x29,x30,[sp],#16
    ret

// --------- InvMixColumns con trazas y dump del estado tras cada columna ----------
.global inv_mixcolumns
inv_mixcolumns:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov x20,x0   // out
    mov x21,x1   // in

    mov x3,#0
1:
    // iMC IN col
    adrp x1, msg_col_in
    add  x1, x1, :lo12:msg_col_in
    mov  x2,#13
    bl   write_str
    mov  x0,x21
    mov  x1,x3
    bl   dump_col

    // cargar columna
    add  x4,x21,x3
    ldrb w11,[x4,#0]   // s0
    ldrb w12,[x4,#4]   // s1
    ldrb w13,[x4,#8]   // s2
    ldrb w14,[x4,#12]  // s3

    // base out
    add  x5,x20,x3

    // o0
    mov w0,w11; bl mul_0x0E; mov w9,w0
    mov w0,w12; bl mul_0x0B; eor w9,w9,w0
    mov w0,w13; bl mul_0x0D; eor w9,w9,w0
    mov w0,w14; bl mul_0x09; eor w9,w9,w0
    and w9,w9,#0xFF
    strb w9,[x5,#0]

    // o1
    mov w0,w11; bl mul_0x09; mov w9,w0
    mov w0,w12; bl mul_0x0E; eor w9,w9,w0
    mov w0,w13; bl mul_0x0B; eor w9,w9,w0
    mov w0,w14; bl mul_0x0D; eor w9,w9,w0
    and w9,w9,#0xFF
    strb w9,[x5,#4]

    // o2
    mov w0,w11; bl mul_0x0D; mov w9,w0
    mov w0,w12; bl mul_0x09; eor w9,w9,w0
    mov w0,w13; bl mul_0x0E; eor w9,w9,w0
    mov w0,w14; bl mul_0x0B; eor w9,w9,w0
    and w9,w9,#0xFF
    strb w9,[x5,#8]

    // o3
    mov w0,w11; bl mul_0x0B; mov w9,w0
    mov w0,w12; bl mul_0x0D; eor w9,w9,w0
    mov w0,w13; bl mul_0x09; eor w9,w9,w0
    mov w0,w14; bl mul_0x0E; eor w9,w9,w0
    and w9,w9,#0xFF
    strb w9,[x5,#12]

    // iMC OUT col
    adrp x1, msg_col_out
    add  x1, x1, :lo12:msg_col_out
    mov  x2,#14
    bl   write_str
    mov  x0,x20
    mov  x1,x3
    bl   dump_col

    // dump estado tras esta columna
    adrp x1, msg_after_col
    add  x1, x1, :lo12:msg_after_col
    mov  x2,#20
    bl   write_str
    mov  x0,x20
    bl   dump_state

    add x3,x3,#1
    cmp x3,#4
    b.lt 1b

    ldp x29,x30,[sp],#16
    ret

.global _start
_start:
    // Header
    adrp x1, msg_start; add x1,x1,:lo12:msg_start; mov x2,#26; bl write_str

    // IN
    adrp x1, msg_in; add x1,x1,:lo12:msg_in; mov x2,#16; bl write_str
    adrp x0, state_in; add x0,x0,:lo12:state_in; bl dump_state

    // InvMixColumns
    adrp x0, state_out; add x0,x0,:lo12:state_out
    adrp x1, state_in;  add x1,x1,:lo12:state_in
    bl   inv_mixcolumns

    // OUT final
    adrp x1, msg_out; add x1,x1,:lo12:msg_out; mov x2,#20; bl write_str
    adrp x0, state_out; add x0,x0,:lo12:state_out; bl dump_state

    // exit
    mov x8,#93
    mov x0,#0
    svc #0
