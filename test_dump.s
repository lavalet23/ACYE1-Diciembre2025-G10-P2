// test_dump.s — prueba mínima estable con sys_write directo

.section .data
.align 16
msg_start: .asciz "TRACE: minimal dump test\n"
key_in:    .byte 0x54,0x68,0x61,0x74,0x73,0x20,0x6D,0x79,0x20,0x4B,0x75,0x6E,0x67,0x20,0x46,0x75

.section .text
.global _start
_start:
    // Imprimir mensaje exacto (25 bytes)
    ldr x1, =msg_start
    mov x2, #25
    bl  write_str

    // Dump de la clave
    ldr x0, =key_in
    bl  dump_linear_16_dbg

    // Salir
    mov x8, #93
    mov x0, #0
    svc #0
