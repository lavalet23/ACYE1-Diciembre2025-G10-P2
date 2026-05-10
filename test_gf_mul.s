// test_gf_mul.s — valida gf_mul_byte con casos canónicos de AES

.section .data
.align 16
msg_start:  .asciz "TRACE: gf(2^8) mul microtest\n"
msg_ok:     .asciz "OK\n"
msg_fail:   .asciz "FAIL\n"

.section .text
.global _start
_start:
    // Mensaje inicial
    ldr x1, =msg_start
    mov x2, #27
    bl  write_str

    // Caso 1: 0x57 * 0x83 = 0xC1
    mov w0, #0x57
    mov w1, #0x83
    bl  gf_mul_byte
    mov w2, #0xC1
    cmp w0, w2
    b.ne fail

    // Caso 2: 0x02 * 0x63 = 0xC6
    mov w0, #0x63
    mov w1, #0x02
    bl  gf_mul_byte
    mov w2, #0xC6
    cmp w0, w2
    b.ne fail

    // Caso 3: 0x03 * 0x2F = 0x71
    mov w0, #0x2F
    mov w1, #0x03
    bl  gf_mul_byte
    mov w2, #0x71
    cmp w0, w2
    b.ne fail

    // Caso 4: 0x01 * 0xAF = 0xAF
    mov w0, #0xAF
    mov w1, #0x01
    bl  gf_mul_byte
    mov w2, #0xAF
    cmp w0, w2
    b.ne fail

    // OK
    ldr x1, =msg_ok
    mov x2, #3
    bl  write_str
    b   exit

fail:
    ldr x1, =msg_fail
    mov x2, #5
    bl  write_str

exit:
    mov x8, #93
    mov x0, #0
    svc #0
