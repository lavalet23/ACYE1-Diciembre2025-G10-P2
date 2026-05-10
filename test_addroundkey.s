// test_addroundkey.s — Microtest aislado de AddRoundKey

.section .data
msg_start: .asciz "TRACE: AddRoundKey microtest\n"
msg_in:    .asciz "IN:\n"
msg_key:   .asciz "RoundKey:\n"
msg_out:   .asciz "OUT:\n"

// Estado de prueba (ejemplo tomado del AES.pdf después de MixColumns de la ronda 1)
state_in:  .byte 0xBA,0x84,0xE8,0x1B, 0x75,0xA4,0x8D,0x40, 0xF4,0x8D,0x06,0x7D, 0x7A,0x32,0x0E,0x5D

// Subclave de la ronda 1 (del AES.pdf)
roundkey:  .byte 0xE2,0x32,0xFC,0xF1, 0x91,0x12,0x91,0x88, 0xB1,0x59,0xE4,0xE6, 0xD6,0x79,0xA2,0x93

state_out: .space 16
dump_buf:  .space 52   // 16*3+4

.section .text
.global write_str
write_str:
    mov x0,#1
    mov x8,#64
    svc #0
    ret

.global dump_state
dump_state:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    ldr x1,=dump_buf
    mov x3,#0
1:  ldrb w5,[x0,x3]
    mov x4,x3
    add x4,x4,x4
    add x4,x4,x3
    ubfx w6,w5,#4,#4
    cmp w6,#9
    ble 2f
    add w6,w6,#('A'-10)
    b 3f
2:  add w6,w6,#'0'
3:  strb w6,[x1,x4]
    and w6,w5,#0x0F
    cmp w6,#9
    ble 4f
    add w6,w6,#('A'-10)
    b 5f
4:  add w6,w6,#'0'
5:  add x2,x4,#1
    strb w6,[x1,x2]
    add x2,x4,#2
    mov w6,#' '
    strb w6,[x1,x2]
    add x3,x3,#1
    cmp x3,#16
    b.lt 1b
    mov w6,#'\n'
    strb w6,[x1,#48]
    ldr x1,=dump_buf
    mov x2,#49
    bl write_str
    ldp x29,x30,[sp],#16
    ret

// AddRoundKey: XOR estado con subclave
.global addroundkey
.type addroundkey,%function
addroundkey:
    stp x29,x30,[sp,#-32]!
    stp x19,x20,[sp,#16]
    mov x29,sp
    mov x19,x0   // out
    mov x20,x1   // state
    mov x21,x2   // roundkey

    mov x3,#0
loop:
    ldrb w0,[x20,x3]
    ldrb w1,[x21,x3]
    eor  w0,w0,w1
    strb w0,[x19,x3]
    add  x3,x3,#1
    cmp  x3,#16
    b.lt loop

    ldp x19,x20,[sp,#16]
    ldp x29,x30,[sp],#32
    ret

.global _start
_start:
    ldr x1,=msg_start
    mov x2,#30
    bl  write_str

    ldr x1,=msg_in
    mov x2,#3
    bl  write_str
    ldr x0,=state_in
    bl  dump_state

    ldr x1,=msg_key
    mov x2,#9
    bl  write_str
    ldr x0,=roundkey
    bl  dump_state

    ldr x0,=state_out
    ldr x1,=state_in
    ldr x2,=roundkey
    bl  addroundkey

    ldr x1,=msg_out
    mov x2,#4
    bl  write_str
    ldr x0,=state_out
    bl  dump_state

    mov x8,#93
    mov x0,#0
    svc #0
