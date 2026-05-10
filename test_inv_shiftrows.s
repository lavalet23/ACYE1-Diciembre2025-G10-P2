// test_inv_shiftrows.s — Microtest aislado de InvShiftRows

.section .data
msg_start: .asciz "TRACE: InvShiftRows microtest\n"
msg_in:    .asciz "IN:\n"
msg_out:   .asciz "OUT:\n"

state_in:  .byte 0x63,0xEB,0x9F,0xA0, 0xC0,0x2F,0x93,0x92, 0xAB,0x30,0xAF,0xC7, 0x20,0xCB,0x2B,0xA2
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

// InvShiftRows: rotar filas a la derecha 0,1,2,3 posiciones
.global inv_shiftrows
inv_shiftrows:
    stp x29,x30,[sp,#-32]!
    stp x19,x20,[sp,#16]
    mov x29,sp
    mov x19,x0   // out
    mov x20,x1   // in

    // fila0: sin cambio
    ldrb w0,[x20,#0]; strb w0,[x19,#0]
    ldrb w0,[x20,#4]; strb w0,[x19,#4]
    ldrb w0,[x20,#8]; strb w0,[x19,#8]
    ldrb w0,[x20,#12]; strb w0,[x19,#12]

    // fila1: rotar 1 derecha
    ldrb w0,[x20,#13]; strb w0,[x19,#1]
    ldrb w0,[x20,#1];  strb w0,[x19,#5]
    ldrb w0,[x20,#5];  strb w0,[x19,#9]
    ldrb w0,[x20,#9];  strb w0,[x19,#13]

    // fila2: rotar 2 derecha
    ldrb w0,[x20,#10]; strb w0,[x19,#2]
    ldrb w0,[x20,#14]; strb w0,[x19,#6]
    ldrb w0,[x20,#2];  strb w0,[x19,#10]
    ldrb w0,[x20,#6];  strb w0,[x19,#14]

    // fila3: rotar 3 derecha
    ldrb w0,[x20,#7];  strb w0,[x19,#3]
    ldrb w0,[x20,#11]; strb w0,[x19,#7]
    ldrb w0,[x20,#15]; strb w0,[x19,#11]
    ldrb w0,[x20,#3];  strb w0,[x19,#15]

    ldp x19,x20,[sp,#16]
    ldp x29,x30,[sp],#32
    ret

.global _start
_start:
    ldr x1,=msg_start
    mov x2,#30
    bl write_str

    ldr x1,=msg_in
    mov x2,#3
    bl write_str
    ldr x0,=state_in
    bl dump_state

    ldr x0,=state_out
    ldr x1,=state_in
    bl inv_shiftrows

    ldr x1,=msg_out
    mov x2,#4
    bl write_str
    ldr x0,=state_out
    bl dump_state

    mov x8,#93
    mov x0,#0
    svc #0
