// keys.s — AES-128 key expansion (row-stripe) para ARM64
// key_expansion_full(x0=ptr_key_16, x1=ptr_out_176)

.section .data
.align 16

.section .text

.global key_expansion_full
.type key_expansion_full, %function
key_expansion_full:
    // Copiar la clave original como ronda 0
    mov  x2, #0
1:
    ldrb w3, [x0, x2]
    strb w3, [x1, x2]
    add  x2, x2, #1
    cmp  x2, #16
    b.lt 1b

    // Generar rondas 1..10
    mov  x9, #1                 // round = 1
    mov  x10, #16               // offset actual en out
2:
    cmp  x9, #11
    b.ge 9f

    // temp = última palabra de la ronda anterior (bytes 12..15)
    sub  x11, x10, #16
    add  x12, x11, #12
    ldrb w0, [x12, #0]
    ldrb w1, [x12, #1]
    ldrb w2, [x12, #2]
    ldrb w3, [x12, #3]
    // RotWord
    mov  w4, w1
    mov  w5, w2
    mov  w6, w3
    mov  w7, w0
    // SubWord con sbox
    adrp x13, sbox
    add  x13, x13, :lo12:sbox
    ldrb w4, [x13, w4, uxtw]
    ldrb w5, [x13, w5, uxtw]
    ldrb w6, [x13, w6, uxtw]
    ldrb w7, [x13, w7, uxtw]
    // XOR Rcon
    adrp x14, rcon
    add  x14, x14, :lo12:rcon
    sub  x15, x9, #1
    ldrb w8, [x14, x15]
    eor  w4, w4, w8

    // word0
    ldrb w0, [x11, #0]
    ldrb w1, [x11, #1]
    ldrb w2, [x11, #2]
    ldrb w3, [x11, #3]
    eor  w0, w0, w4
    eor  w1, w1, w5
    eor  w2, w2, w6
    eor  w3, w3, w7
    strb w0, [x1, x10]
    add  x12, x10, #1
    strb w1, [x1, x12]
    add  x12, x10, #2
    strb w2, [x1, x12]
        add  x12, x10, #3
    strb w3, [x1, x12]

    // word1 = prev[4..7] ^ word0
    ldrb w0, [x11, #4]
    ldrb w1, [x11, #5]
    ldrb w2, [x11, #6]
    ldrb w3, [x11, #7]
    ldrb w4, [x1, x10]
    add  x12, x10, #1
    ldrb w5, [x1, x12]
    add  x12, x10, #2
    ldrb w6, [x1, x12]
    add  x12, x10, #3
    ldrb w7, [x1, x12]
    eor  w0, w0, w4
    eor  w1, w1, w5
    eor  w2, w2, w6
    eor  w3, w3, w7
    add  x12, x10, #4
    strb w0, [x1, x12]
    add  x12, x10, #5
    strb w1, [x1, x12]
    add  x12, x10, #6
    strb w2, [x1, x12]
    add  x12, x10, #7
    strb w3, [x1, x12]

    // word2 = prev[8..11] ^ word1
    ldrb w0, [x11, #8]
    ldrb w1, [x11, #9]
    ldrb w2, [x11, #10]
    ldrb w3, [x11, #11]
    add  x12, x10, #4
    ldrb w4, [x1, x12]
    add  x12, x10, #5
    ldrb w5, [x1, x12]
    add  x12, x10, #6
    ldrb w6, [x1, x12]
    add  x12, x10, #7
    ldrb w7, [x1, x12]
    eor  w0, w0, w4
    eor  w1, w1, w5
    eor  w2, w2, w6
    eor  w3, w3, w7
    add  x12, x10, #8
    strb w0, [x1, x12]
    add  x12, x10, #9
    strb w1, [x1, x12]
    add  x12, x10, #10
    strb w2, [x1, x12]
    add  x12, x10, #11
    strb w3, [x1, x12]

    // word3 = prev[12..15] ^ word2
    ldrb w0, [x11, #12]
    ldrb w1, [x11, #13]
    ldrb w2, [x11, #14]
    ldrb w3, [x11, #15]
    add  x12, x10, #8
    ldrb w4, [x1, x12]
    add  x12, x10, #9
    ldrb w5, [x1, x12]
    add  x12, x10, #10
    ldrb w6, [x1, x12]
    add  x12, x10, #11
    ldrb w7, [x1, x12]
    eor  w0, w0, w4
    eor  w1, w1, w5
    eor  w2, w2, w6
    eor  w3, w3, w7
    add  x12, x10, #12
    strb w0, [x1, x12]
    add  x12, x10, #13
    strb w1, [x1, x12]
    add  x12, x10, #14
    strb w2, [x1, x12]
    add  x12, x10, #15
    strb w3, [x1, x12]

    // avanzar a la siguiente ronda
    add  x10, x10, #16
    add  x9, x9, #1
    b    2b

9:
    ret
