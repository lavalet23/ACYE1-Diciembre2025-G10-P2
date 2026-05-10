// helpers.s — utilidades ARM64 para AES-128
// Incluye:
// - write_str: sys_write directo a stdout
// - write_buf: compatibilidad (redirige a write_str)
// - write_nl: imprime '\n'
// - copy16: copia 16 bytes
// - xor_inplace_16: XOR in-place de 16 bytes
// - dump_linear_16_dbg: dump seguro (hex + espacios + '\n')
// - dump_linear_16: alias a la versión debug
// - gf_mul_byte: multiplicación en GF(2^8)
// - sg_mult_byte: wrapper simple para probar un byte*const en GF (ayuda en microtests)

.section .data
.align 16
dump_dbg_buf: .space 49    // 16*3 + 1

.section .text
//-----------------------------------
// write_str(x1=ptr, x2=len) -> sys_write(stdout, ptr, len)
.global write_str
.type   write_str, %function
write_str:
    mov  x0, #1        // fd = stdout
    mov  x8, #64       // sys_write
    svc  #0
    ret
//-----------------------------------
// write_buf(x1=ptr, x2=len) -> compatibilidad con tests existentes
.global write_buf
.type   write_buf, %function
write_buf:
    b    write_str

// write_nl() -> imprime '\n'
.global write_nl
.type   write_nl, %function
write_nl:
    // buffer local con '\n'
    sub  sp, sp, #16
    mov  w0, #'\n'
    strb w0, [sp]
    mov  x1, sp
    mov  x2, #1
    bl   write_str
    add  sp, sp, #16
    ret
//-----------------------------------
// copy16(x0=dst, x1=src) -> copia 16 bytes
.global copy16
.type   copy16, %function
copy16:
    ldr  x2, [x1]          // 8 bytes
    str  x2, [x0]
    ldr  x2, [x1, #8]      // siguientes 8 bytes
    str  x2, [x0, #8]
    ret
//-----------------------------------
// xor_inplace_16(x0=dst, x1=src) -> dst ^= src (16 bytes)
.global xor_inplace_16
.type   xor_inplace_16, %function
xor_inplace_16:
    ldr  x2, [x0]
    ldr  x3, [x1]
    eor  x2, x2, x3
    str  x2, [x0]

    ldr  x2, [x0, #8]
    ldr  x3, [x1, #8]
    eor  x2, x2, x3
    str  x2, [x0, #8]
    ret
//-----------------------------------
// dump_linear_16_dbg(x0=ptr16) -> imprime 16 bytes "HH HH ...\n" (49 bytes)
.global dump_linear_16_dbg
.type   dump_linear_16_dbg, %function
dump_linear_16_dbg:
    ldr  x1, =dump_dbg_buf

    mov  x3, #0
1:
    ldrb w5, [x0, x3]

    // pos = i*3
    mov  x4, x3
    add  x4, x4, x4        // i*2
    add  x4, x4, x3        // i*3

    // nibble alto
    ubfx w6, w5, #4, #4
    cmp  w6, #9
    ble 2f
    add  w6, w6, #('A' - 10)
    b    3f
2:
    add  w6, w6, #'0'
3:
    strb w6, [x1, x4]

    // nibble bajo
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

    // espacio
    add  x2, x4, #2
    mov  w6, #' '
    strb w6, [x1, x2]

    add  x3, x3, #1
    cmp  x3, #16
    b.lt 1b

    // '\n' al final
    mov  w6, #'\n'
    strb w6, [x1, #48]

    // escribir
    ldr  x1, =dump_dbg_buf
    mov  x2, #49
    bl   write_str
    ret
//-----------------------------------
// dump_linear_16(x0=ptr16) -> alias
.global dump_linear_16
.type   dump_linear_16, %function
dump_linear_16:
    b    dump_linear_16_dbg
//-----------------------------------
// gf_mul_byte(w0=a, w1=b) -> w0 = a*b en GF(2^8), irreducible 0x11B (reducción 0x1B)
// Implementa el algoritmo "Russian peasant" con xtime y ENMASCARANDO a 8 bits en cada paso.
.global gf_mul_byte
.type   gf_mul_byte, %function
gf_mul_byte:
    and  w0, w0, #0xFF     // a &= 0xFF
    and  w1, w1, #0xFF     // b &= 0xFF
    mov  w2, #0            // acumulador

1:
    cmp  w1, #0
    beq 2f

    // si (b & 1) acumula a
    tbz  w1, #0, 3f
    eor  w2, w2, w0
    and  w2, w2, #0xFF
3:
    // xtime(a)
    and  w4, w0, #0x80
    lsl  w0, w0, #1
    and  w0, w0, #0xFF
    cbz  w4, 4f
    mov  w9, #0x1B
    eor  w0, w0, w9
    and  w0, w0, #0xFF
4:
    lsr  w1, w1, #1
    b    1b

2:
    and  w0, w2, #0xFF
    ret


//-----------------------------------
// sg_mult_byte(w0=byte, w1=const) -> wrapper simple para microtests (devuelve w0 = byte * const)
.global sg_mult_byte
.type   sg_mult_byte, %function
sg_mult_byte:
    // simple envoltorio de gf_mul_byte
    bl   gf_mul_byte
    ret
