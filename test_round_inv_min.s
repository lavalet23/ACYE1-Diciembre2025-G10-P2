// test_round_inv_min.s — Microtest mínimo con canarios
// Secuencia: InvShiftRows → InvSubBytes → AddRoundKey → InvMixColumns
// Mensajes de trazas entre etapas para acorralar el punto exacto del fallo.

.section .data
msg_start:   .asciz "TRACE: Inverse round microtest (MIN)\n"
msg_in:      .asciz "IN:\n"
msg_iSR:     .asciz "OK: InvShiftRows\n"
msg_iSB:     .asciz "OK: InvSubBytes\n"
msg_ARK:     .asciz "OK: AddRoundKey\n"
msg_iMC:     .asciz "OK: InvMixColumns\n"

msg_dump_iSR: .asciz "After InvShiftRows:\n"
msg_dump_iSB: .asciz "After InvSubBytes:\n"
msg_dump_ARK: .asciz "After AddRoundKey:\n"
msg_dump_iMC: .asciz "After InvMixColumns:\n"

state_in:    .byte 0xBA,0x84,0xE8,0x1B, 0x75,0xA4,0x8D,0x40, 0xF4,0x8D,0x06,0x7D, 0x7A,0x32,0x0E,0x5D
roundkey:    .byte 0xE2,0x32,0xFC,0xF1, 0x91,0x12,0x91,0x88, 0xB1,0x59,0xE4,0xE6, 0xD6,0x79,0xA2,0x93

buf_iSR:     .space 16
buf_iSB:     .space 16
buf_ARK:     .space 16
buf_iMC:     .space 16

dump_buf:    .space 52    // 16*3 + '\n'
col_buf:     .space 13

// Inverse S-Box (256 bytes)
.global inv_sbox
inv_sbox:
    .byte 0x52,0x09,0x6A,0xD5,0x30,0x36,0xA5,0x38,0xBF,0x40,0xA3,0x9E,0x81,0xF3,0xD7,0xFB
    .byte 0x7C,0xE3,0x39,0x82,0x9B,0x2F,0xFF,0x87,0x34,0x8E,0x43,0x44,0xC4,0xDE,0xE9,0xCB
    .byte 0x54,0x7B,0x94,0x32,0xA6,0xC2,0x23,0x3D,0xEE,0x4C,0x95,0x0B,0x42,0xFA,0xC3,0x4E
    .byte 0x08,0x2E,0xA1,0x66,0x28,0xD9,0x24,0xB2,0x76,0x5B,0xA2,0x49,0x6D,0x8B,0xD1,0x25
    .byte 0x72,0xF8,0xF6,0x64,0x86,0x68,0x98,0x16,0xD4,0xA4,0x5C,0xCC,0x5D,0x65,0xB6,0x92
    .byte 0x6C,0x70,0x48,0x50,0xFD,0xED,0xB9,0xDA,0x5E,0x15,0x46,0x57,0xA7,0x8D,0x9D,0x84
    .byte 0x90,0xD8,0xAB,0x00,0x8C,0xBC,0xD3,0x0A,0xF7,0xE4,0x58,0x05,0xB8,0xB3,0x45,0x06
    .byte 0xD0,0x2C,0x1E,0x8F,0xCA,0x3F,0x0F,0x02,0xC1,0xAF,0xBD,0x03,0x01,0x13,0x8A,0x6B
    .byte 0x3A,0x91,0x11,0x41,0x4F,0x67,0xDC,0xEA,0x97,0xF2,0xCF,0xCE,0xF0,0xB4,0xE6,0x73
    .byte 0x96,0xAC,0x74,0x22,0xE7,0xAD,0x35,0x85,0xE2,0xF9,0x37,0xE8,0x1C,0x75,0xDF,0x6E
    .byte 0x47,0xF1,0x1A,0x71,0x1D,0x29,0xC5,0x89,0x6F,0xB7,0x62,0x0E,0xAA,0x18,0xBE,0x1B
    .byte 0xFC,0x56,0x3E,0x4B,0xC6,0xD2,0x79,0x20,0x9A,0xDB,0xC0,0xFE,0x78,0xCD,0x5A,0xF4
    .byte 0x1F,0xDD,0xA8,0x33,0x88,0x07,0xC7,0x31,0xB1,0x12,0x10,0x59,0x27,0x80,0xEC,0x5F
    .byte 0x60,0x51,0x7F,0xA9,0x19,0xB5,0x4A,0x0D,0x2D,0xE5,0x7A,0x9F,0x93,0xC9,0x9C,0xEF
    .byte 0xA0,0xE0,0x3B,0x4D,0xAE,0x2A,0xF5,0xB0,0xC8,0xEB,0xBB,0x3C,0x83,0x53,0x99,0x61
    .byte 0x17,0x2B,0x04,0x7E,0xBA,0x77,0xD6,0x26,0xE1,0x69,0x14,0x63,0x55,0x21,0x0C,0x7D

.section .text

.global write_str
type_write_str:
    .type write_str,%function
write_str:
    mov  x0,#1      // fd = 1
    mov  x8,#64     // sys_write
    svc  #0
    ret

.global dump_state
type_dump_state:
    .type dump_state,%function
dump_state:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    ldr x1,=dump_buf
    mov x3,#0
1:
    ldrb w5,[x0,x3]
    mov  x4,x3
    add  x4,x4,x4
    add  x4,x4,x3
    ubfx w6,w5,#4,#4
    cmp  w6,#9
    ble 2f
    add  w6,w6,#('A'-10)
    b    3f
2:  add  w6,w6,#'0'
3:  strb w6,[x1,x4]
    and  w6,w5,#0x0F
    cmp  w6,#9
    ble 4f
    add  w6,w6,#('A'-10)
    b    5f
4:  add  w6,w6,#'0'
5:
    add  x2,x4,#1
    strb w6,[x1,x2]
    add  x2,x4,#2
    mov  w6,#' '
    strb w6,[x1,x2]
    add  x3,x3,#1
    cmp  x3,#16
    b.lt 1b
    mov  w6,#'\n'
    strb w6,[x1,#48]
    ldr  x1,=dump_buf
    mov  x2,#49
    bl   write_str
    ldp x29,x30,[sp],#16
    ret

// memset(ptr, value, len) — simple
.global memset_b
type_memset_b:
    .type memset_b,%function
memset_b:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov x3,#0
1:
    strb w1,[x0,x3]
    add  x3,x3,#1
    cmp  x3,x2
    b.lt 1b
    ldp x29,x30,[sp],#16
    ret

// InvShiftRows: usa x0(out), x1(in)
.global inv_shiftrows
type_inv_shiftrows:
    .type inv_shiftrows,%function
inv_shiftrows:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    // fila0
    ldrb w0,[x1,#0];  strb w0,[x0,#0]
    ldrb w0,[x1,#4];  strb w0,[x0,#4]
    ldrb w0,[x1,#8];  strb w0,[x0,#8]
    ldrb w0,[x1,#12]; strb w0,[x0,#12]
    // fila1
    ldrb w0,[x1,#13]; strb w0,[x0,#1]
    ldrb w0,[x1,#1];  strb w0,[x0,#5]
    ldrb w0,[x1,#5];  strb w0,[x0,#9]
    ldrb w0,[x1,#9];  strb w0,[x0,#13]
    // fila2
    ldrb w0,[x1,#10]; strb w0,[x0,#2]
    ldrb w0,[x1,#14]; strb w0,[x0,#6]
    ldrb w0,[x1,#2];  strb w0,[x0,#10]
    ldrb w0,[x1,#6];  strb w0,[x0,#14]
    // fila3
    ldrb w0,[x1,#7];  strb w0,[x0,#3]
    ldrb w0,[x1,#11]; strb w0,[x0,#7]
    ldrb w0,[x1,#15]; strb w0,[x0,#11]
    ldrb w0,[x1,#3];  strb w0,[x0,#15]
    ldp x29,x30,[sp],#16
    ret

// InvSubBytes: out[i] = inv_sbox[in[i]]
.global inv_subbytes
type_inv_subbytes:
    .type inv_subbytes,%function
inv_subbytes:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    ldr x2,=inv_sbox
    mov x3,#0
1:
    ldrb w5,[x1,x3]
    ldrb w4,[x2,x5]
    strb w4,[x0,x3]
    add  x3,x3,#1
    cmp  x3,#16
    b.lt 1b
    ldp x29,x30,[sp],#16
    ret

// AddRoundKey: XOR estado con subclave
.global addroundkey
type_addroundkey:
    .type addroundkey,%function
addroundkey:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov x3,#0
1:
    ldrb w0,[x1,x3]
    ldrb w1,[x2,x3]
    eor  w0,w0,w1
    strb w0,[x0,x3]
    add  x3,x3,#1
    cmp  x3,#16
    b.lt 1b
    ldp x29,x30,[sp],#16
    ret

// ---- GF helpers ----
.global xtime_b
type_xtime_b:
    .type xtime_b,%function
xtime_b:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    and  w0,w0,#0xFF
    and  w9,w0,#0x80
    lsl  w0,w0,#1
    and  w0,w0,#0xFF
    cbz  w9,1f
    mov  w10,#0x1B
    eor  w0,w0,w10
1:  ldp x29,x30,[sp],#16
    ret

.global mul_0x02
type_mul_0x02:
    .type mul_0x02,%function
mul_0x02:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    bl  xtime_b
    ldp x29,x30,[sp],#16
    ret

.global mul_0x04
type_mul_0x04:
    .type mul_0x04,%function
mul_0x04:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    bl  xtime_b
    bl  xtime_b
    ldp x29,x30,[sp],#16
    ret

.global mul_0x08
type_mul_0x08:
    .type mul_0x08,%function
mul_0x08:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    bl  xtime_b
    bl  xtime_b
    bl  xtime_b
    ldp x29,x30,[sp],#16
    ret

.global mul_0x09
type_mul_0x09:
    .type mul_0x09,%function
mul_0x09:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w2,w0
    bl  mul_0x08
    eor w0,w0,w2
    ldp x29,x30,[sp],#16
    ret

.global mul_0x0B
type_mul_0x0B:
    .type mul_0x0B,%function
mul_0x0B:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w3,w0
    mov w0,w3
    bl  mul_0x08
    mov w4,w0
    mov w0,w3
    bl  mul_0x02
    eor w0,w0,w4
    eor w0,w0,w3
    ldp x29,x30,[sp],#16
    ret

.global mul_0x0D
type_mul_0x0D:
    .type mul_0x0D,%function
mul_0x0D:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w3,w0
    mov w0,w3
    bl  mul_0x08
    mov w4,w0
    mov w0,w3
    bl  mul_0x04
    eor w0,w0,w4
    eor w0,w0,w3
    ldp x29,x30,[sp],#16
    ret

.global mul_0x0E
type_mul_0x0E:
    .type mul_0x0E,%function
mul_0x0E:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov w3,w0
    mov w0,w3
    bl  mul_0x08
    mov w4,w0
    mov w0,w3
    bl  mul_0x04
    eor w4,w4,w0
    mov w0,w3
    bl  mul_0x02
    eor w0,w4,w0
    ldp x29,x30,[sp],#16
    ret

// dump_col(ptr_state, base_idx)
.global dump_col
type_dump_col:
    .type dump_col,%function
dump_col:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    ldr x2,=col_buf
    ldrb w3,[x0,x1]
    add  x4,x1,#4;  ldrb w5,[x0,x4]
    add  x4,x1,#8;  ldrb w6,[x0,x4]
    add  x4,x1,#12; ldrb w7,[x0,x4]
    // 4 bytes hex separados por espacio y \n
    mov x8,#0
    // B0 high
    ubfx w9,w3,#4,#4; cmp w9,#9; ble 10f; add w9,w9,#('A'-10); b 11f
10: add w9,w9,#'0'
11: strb w9,[x2,x8]
    // B0 low
    and  w9,w3,#0x0F; cmp w9,#9; ble 12f; add w9,w9,#('A'-10); b 13f
12: add w9,w9,#'0'
13: add x8,x8,#1; strb w9,[x2,x8]
    add x8,x8,#1; mov w9,#' '; strb w9,[x2,x8]
    // B1
    add x8,x8,#1
    ubfx w9,w5,#4,#4; cmp w9,#9; ble 20f; add w9,w9,#('A'-10); b 21f
20: add w9,w9,#'0'
21: strb w9,[x2,x8]
    and  w9,w5,#0x0F; cmp w9,#9; ble 22f; add w9,w9,#('A'-10); b 23f
22: add w9,w9,#'0'
23: add x8,x8,#1; strb w9,[x2,x8]
    add x8,x8,#1; mov w9,#' '; strb w9,[x2,x8]
    // B2
    add x8,x8,#1
    ubfx w9,w6,#4,#4; cmp w9,#9; ble 30f; add w9,w9,#('A'-10); b 31f
30: add w9,w9,#'0'
31: strb w9,[x2,x8]
    and  w9,w6,#0x0F; cmp w9,#9; ble 32f; add w9,w9,#('A'-10); b 33f
32: add w9,w9,#'0'
33: add x8,x8,#1; strb w9,[x2,x8]
    add x8,x8,#1; mov w9,#' '; strb w9,[x2,x8]
    // B3
    add x8,x8,#1
    ubfx w9,w7,#4,#4; cmp w9,#9; ble 40f; add w9,w9,#('A'-10); b 41f
40: add w9,w9,#'0'
41: strb w9,[x2,x8]
    and  w9,w7,#0x0F; cmp w9,#9; ble 42f; add w9,w9,#('A'-10); b 43f
42: add w9,w9,#'0'
43: add x8,x8,#1; strb w9,[x2,x8]
    mov w9,#'\n'; strb w9,[x2,#12]
    ldr x1,=col_buf
    mov x2,#13
    bl  write_str
    ldp x29,x30,[sp],#16
    ret

// InvMixColumns con trazas por columna
.global inv_mixcolumns
type_inv_mixcolumns:
    .type inv_mixcolumns,%function
inv_mixcolumns:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    mov x20,x0  // out
    mov x21,x1  // in
    mov x3,#0
1:
    // Dump IN col
    mov x0,x21
    mov x1,x3
    bl  dump_col

    // Cargar columna
    add x4,x21,x3
    ldrb w11,[x4,#0]
    ldrb w12,[x4,#4]
    ldrb w13,[x4,#8]
    ldrb w14,[x4,#12]

    // OUT base
    add x5,x20,x3

    // out0
    mov w0,w11; bl mul_0x0E; mov w8,w0
    mov w0,w12; bl mul_0x0B; eor w8,w8,w0
    mov w0,w13; bl mul_0x0D; eor w8,w8,w0
    mov w0,w14; bl mul_0x09; eor w8,w8,w0
    strb w8,[x5,#0]

    // out1
    mov w0,w11; bl mul_0x09; mov w8,w0
    mov w0,w12; bl mul_0x0E; eor w8,w8,w0
    mov w0,w13; bl mul_0x0B; eor w8,w8,w0
    mov w0,w14; bl mul_0x0D; eor w8,w8,w0
    strb w8,[x5,#4]

    // out2
    mov w0,w11; bl mul_0x0D; mov w8,w0
    mov w0,w12; bl mul_0x09; eor w8,w8,w0
    mov w0,w13; bl mul_0x0E; eor w8,w8,w0
    mov w0,w14; bl mul_0x0B; eor w8,w8,w0
    strb w8,[x5,#8]

    // out3
    mov w0,w11; bl mul_0x0B; mov w8,w0
    mov w0,w12; bl mul_0x0D; eor w8,w8,w0
    mov w0,w13; bl mul_0x09; eor w8,w8,w0
    mov w0,w14; bl mul_0x0E; eor w8,w8,w0
    strb w8,[x5,#12]

    // Dump OUT col
    mov x0,x20
    mov x1,x3
    bl  dump_col

    add x3,x3,#1
    cmp x3,#4
    b.lt 1b
    ldp x29,x30,[sp],#16
    ret

.global _start
_start:
    // Header
    ldr x1,=msg_start
    mov x2,#34
    bl  write_str

    // Dump IN
    ldr x1,=msg_in
    mov x2,#4
    bl  write_str
    ldr x0,=state_in
    bl  dump_state

    // Clear buffers
    ldr x0,=buf_iSR; mov w1,#0; mov x2,#16; bl memset_b
    ldr x0,=buf_iSB; mov w1,#0; mov x2,#16; bl memset_b
    ldr x0,=buf_ARK; mov w1,#0; mov x2,#16; bl memset_b
    ldr x0,=buf_iMC; mov w1,#0; mov x2,#16; bl memset_b

    // InvShiftRows
    ldr x0,=buf_iSR
    ldr x1,=state_in
    bl  inv_shiftrows
    ldr x1,=msg_iSR
    mov x2,#16
    bl  write_str
    ldr x1,=msg_dump_iSR
    mov x2,#19
    bl  write_str
    ldr x0,=buf_iSR
    bl  dump_state

    // InvSubBytes
    ldr x0,=buf_iSB
    ldr x1,=buf_iSR
    bl  inv_subbytes
    ldr x1,=msg_iSB
    mov x2,#15
    bl  write_str
    ldr x1,=msg_dump_iSB
    mov x2,#19
    bl  write_str
    ldr x0,=buf_iSB
    bl  dump_state

    // AddRoundKey
    ldr x0,=buf_ARK
    ldr x1,=buf_iSB
    ldr x2,=roundkey
    bl  addroundkey
    ldr x1,=msg_ARK
    mov x2,#16
    bl  write_str
    ldr x1,=msg_dump_ARK
    mov x2,#18
    bl  write_str
    ldr x0,=buf_ARK
    bl  dump_state

    // InvMixColumns
    ldr x0,=buf_iMC
    ldr x1,=buf_ARK
    bl  inv_mixcolumns
    ldr x1,=msg_iMC
    mov x2,#18
    bl  write_str
    ldr x1,=msg_dump_iMC
    mov x2,#21
    bl  write_str
    ldr x0,=buf_iMC
    bl  dump_state

    // Exit
    mov x8,#93
    mov x0,#0
    svc #0
