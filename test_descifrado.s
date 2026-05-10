// test_descifrado.s — microtest de descifrado AES-128 con trazas fuertes
// Clave: "Thats my Kung Fu"
// Ciphertext: 29 C3 50 5F 57 14 20 F6 40 22 99 B3 1A 02 D7 3A

.section .data
.align 16

msg_start:     .asciz "TRACE: AES-128 decrypt microtest\n"
msg_key_in:    .asciz "Key in:\n"
msg_all_rk:    .asciz "All roundkeys:\n"
msg_rk_tag:    .asciz "rk[  ]:\n"
msg_ct_in:     .asciz "Ciphertext in:\n"
msg_round0_pre:.asciz "Round 10: before AddRoundKey:\n"
msg_round0_post:.asciz "Round 10: after AddRoundKey:\n"

key_in:        .byte 0x54,0x68,0x61,0x74,0x73,0x20,0x6D,0x79,0x20,0x4B,0x75,0x6E,0x67,0x20,0x46,0x75
rk_out:        .space 176           // 11 * 16 bytes
cipher_in:     .byte 0x29,0xC3,0x50,0x5F,0x57,0x14,0x20,0xF6,0x40,0x22,0x99,0xB3,0x1A,0x02,0xD7,0x3A
state:         .space 16

.section .text
.global _start
_start:
    // Mensaje inicial
    ldr x1, =msg_start
    mov x2, #29
    bl  write_buf

    // Mostrar clave de entrada
    ldr x1, =msg_key_in
    mov x2, #8
    bl  write_buf
    ldr x0, =key_in
    bl  dump_linear_16

    // Expandir clave -> rk_out
    ldr x0, =key_in
    ldr x1, =rk_out
    bl  key_expansion_full

    // Mostrar etiqueta
    ldr x1, =msg_all_rk
    mov x2, #15
    bl  write_buf

    // Dump de todas las subclaves rk[0..10]
    mov x3, #0              // i (ronda)
    ldr x4, =rk_out         // base
1:
    // Imprimir encabezado "rk[i]:"
    ldr x1, =msg_rk_tag
    mov x2, #7
    bl  write_buf
    // Ajustar el dígito en msg_rk_tag[3] y [4] para mostrar i (dos posiciones simples)
    // Nota: solo para i<10, simple; i=10 lo imprimimos a mano aparte
    cmp x3, #10
    b.eq 3f
    // msg_rk_tag: "rk[  ]:\n"
    ldr x5, =msg_rk_tag
    mov w6, #'0'
    add w6, w6, w3         // w3 = i
    strb w6, [x5, #3]      // colocar dígito en primera casilla
    mov w6, #' '           // limpiar segunda casilla
    strb w6, [x5, #4]

    // Dump de rk[i]
    mov x0, x4
    bl  dump_linear_16

    // avanzar a siguiente subclave
    add x4, x4, #16
    add x3, x3, #1
    cmp x3, #10
    b.lt 1b

    // Imprimir rk[10] encabezado manual
3:
    ldr x1, =msg_rk_tag
    mov x2, #7
    bl  write_buf
    // Escribir '1' y '0' en los dos espacios
    ldr x5, =msg_rk_tag
    mov w6, #'1'
    strb w6, [x5, #3]
    mov w6, #'0'
    strb w6, [x5, #4]
    // Dump rk[10]
    ldr x0, =rk_out
    add x0, x0, #160
    bl  dump_linear_16

    // Preparar estado con ciphertext y traza
    ldr x1, =msg_ct_in
    mov x2, #15
    bl  write_buf
    ldr x0, =cipher_in
    bl  dump_linear_16

    // Copiar ciphertext -> state
    ldr x0, =state
    ldr x1, =cipher_in
    bl  copy16

    // Ronda inicial (10): AddRoundKey con rk[10]
    ldr x1, =msg_round0_pre
    mov x2, #27
    bl  write_buf
    ldr x0, =state
    bl  dump_linear_16

    // XOR in-place: state ^= rk[10]
    ldr x0, =state
    ldr x1, =rk_out
    add x1, x1, #160        // rk[10]
    bl  xor_inplace_16

    ldr x1, =msg_round0_post
    mov x2, #28
    bl  write_buf
    ldr x0, =state
    bl  dump_linear_16

    // Salida del programa
    mov x8, #93
    mov x0, #0
    svc #0
