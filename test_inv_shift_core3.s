// test_inv_shift_core3.s — InvShiftRows mínimo con adrp/add para punteros
// Flujo: dump IN → BEGIN → InvShiftRows → END → dump OUT

        .section .data
msg_start:     .asciz "TRACE: InvShiftRows CORE3\n"
msg_in:        .asciz "IN:\n"
msg_pre_sr:    .asciz "BEGIN InvShiftRows\n"
msg_post_sr:   .asciz "END InvShiftRows\n"
msg_out:       .asciz "OUT:\n"

        .balign 16
state_in:
        .byte 0xBA,0x84,0xE8,0x1B, 0x75,0xA4,0x8D,0x40, 0xF4,0x8D,0x06,0x7D, 0x7A,0x32,0x0E,0x5D

        .balign 16
state_out:
        .space 16

        .balign 16
dump_buf:
        .space 52   // 16*3 + '\n' = 49; margen extra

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
        // x0 = ptr a 16 bytes
        adrp x1, dump_buf
        add  x1, x1, :lo12:dump_buf
        mov  x3,#0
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
2:      add  w6,w6,#'0'
3:      strb w6,[x1,x4]
        and  w6,w5,#0x0F
        cmp  w6,#9
        ble 4f
        add  w6,w6,#('A'-10)
        b    5f
4:      add  w6,w6,#'0'
5:      add  x2,x4,#1
        strb w6,[x1,x2]
        add  x2,x4,#2
        mov  w6,#' '
        strb w6,[x1,x2]
        add  x3,x3,#1
        cmp  x3,#16
        b.lt 1b
        mov  w6,#'\n'
        strb w6,[x1,#48]
        adrp x1, dump_buf
        add  x1, x1, :lo12:dump_buf
        mov  x2,#49
        bl   write_str
        ldp  x29,x30,[sp],#16
        ret

        .global memset_b
memset_b:
        stp  x29,x30,[sp,#-16]!
        mov  x29,sp
        // x0=ptr, w1=val, x2=len
        mov  x3,#0
1:
        strb w1,[x0,x3]
        add  x3,x3,#1
        cmp  x3,x2
        b.lt 1b
        ldp  x29,x30,[sp],#16
        ret

        .global inv_shiftrows
inv_shiftrows:
        stp  x29,x30,[sp,#-16]!
        mov  x29,sp
        // fila 0
        ldrb w0,[x1,#0];   strb w0,[x0,#0]
        ldrb w0,[x1,#4];   strb w0,[x0,#4]
        ldrb w0,[x1,#8];   strb w0,[x0,#8]
        ldrb w0,[x1,#12];  strb w0,[x0,#12]
        // fila 1 (rot der 1)
        ldrb w0,[x1,#13];  strb w0,[x0,#1]
        ldrb w0,[x1,#1];   strb w0,[x0,#5]
        ldrb w0,[x1,#5];   strb w0,[x0,#9]
        ldrb w0,[x1,#9];   strb w0,[x0,#13]
        // fila 2 (rot der 2)
        ldrb w0,[x1,#10];  strb w0,[x0,#2]
        ldrb w0,[x1,#14];  strb w0,[x0,#6]
        ldrb w0,[x1,#2];   strb w0,[x0,#10]
        ldrb w0,[x1,#6];   strb w0,[x0,#14]
        // fila 3 (rot der 3)
        ldrb w0,[x1,#7];   strb w0,[x0,#3]
        ldrb w0,[x1,#11];  strb w0,[x0,#7]
        ldrb w0,[x1,#15];  strb w0,[x0,#11]
        ldrb w0,[x1,#3];   strb w0,[x0,#15]
        ldp  x29,x30,[sp],#16
        ret

        .global _start
_start:
        // Header
        adrp x1, msg_start
        add  x1, x1, :lo12:msg_start
        mov  x2,#26
        bl   write_str

        // IN
        adrp x1, msg_in
        add  x1, x1, :lo12:msg_in
        mov  x2,#4
        bl   write_str
        adrp x0, state_in
        add  x0, x0, :lo12:state_in
        bl   dump_state

        // canario antes de SR
        adrp x1, msg_pre_sr
        add  x1, x1, :lo12:msg_pre_sr
        mov  x2,#19
        bl   write_str

        // preparar OUT (zero)
        adrp x0, state_out
        add  x0, x0, :lo12:state_out
        mov  w1,#0
        mov  x2,#16
        bl   memset_b

        // InvShiftRows
        adrp x0, state_out
        add  x0, x0, :lo12:state_out
        adrp x1, state_in
        add  x1, x1, :lo12:state_in
        bl   inv_shiftrows

        // canario después de SR
        adrp x1, msg_post_sr
        add  x1, x1, :lo12:msg_post_sr
        mov  x2,#18
        bl   write_str

        // OUT
        adrp x1, msg_out
        add  x1, x1, :lo12:msg_out
        mov  x2,#4
        bl   write_str
        adrp x0, state_out
        add  x0, x0, :lo12:state_out
        bl   dump_state

        // exit
        mov  x8,#93
        mov  x0,#0
        svc  #0
