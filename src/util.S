.section .text.util, "ax", %progbits

#include "defines.inc"

.global delay
.global memset
.global memcpy
.global memcpy_P

; Write with logical operation
.global memop
.global memop_cpy
.global memop_cpy

.global usart_putstr
.global usart_putstr_P
.global usart_putstrn
.global usart_putstrn_P

.macro memop_loop op
  .loop_\op:
    ; if (count-- < 0) return
    subi r20, 1
    sbci r21, 0
    brlo 2f

    ; Read byte and apply operation
    ld r24, X
    \op r24, r22

    ; Write byte
    st X+, r24
    rjmp .loop_\op
.endm

.macro memop_cpy_loop op
  .loop_\op\()c:
    ; if (count-- < 0) return
    subi r20, 1
    sbci r21, 0
    brlo 2f

    ; Read byte
    sbrc r18, BIT_FLASH
    lpm r22, Z+
    sbrs r18, BIT_FLASH
    ld  r22, Z+
    eor r22, r19

    ; Apply operation
    ld r24, X
    \op r24, r22

    ; Write byte
    st X+, r24
    rjmp .loop_\op\()c
.endm

; memop_cpy(r24=dest, r22=src, r20=count, r18=op_mask)
memop_cpy:
  movw XL, r24
  movw ZL, r22

  ; Set inversion
  clr r19       ; byte ^ r0 = byte
  sbrc r18, BIT_INVERT
  ldi r19, 0xff ; byte ^ r0 = ~byte

  ; Select operation
  sbrc r18, BIT_OP_OR
  rjmp .loop_orc
  sbrc r18, BIT_OP_XOR
  rjmp .loop_eorc

  memop_cpy_loop and
  memop_cpy_loop or
  memop_cpy_loop eor
2:
  ret

; memop(r24=dest, r22=byte, r20=count, r18=op_mask)
memop:
  movw XL, r24

  ; Invert
  ldi r19, 0xff
  sbrc r18, BIT_INVERT
  eor r22, r19

  ; Select operation
  sbrc r18, BIT_OP_OR
  rjmp .loop_or
  sbrc r18, BIT_OP_XOR
  rjmp .loop_eor

  ; Write byte
  ;st X+, r24
  ;rjmp .loop_and

  ; Loops
  memop_loop and
  memop_loop or
  memop_loop eor
2:
  ret

; usart_putstr(r24=charptr)
.macro usart_putstr_func name, is_flash
  \name:
    movw XL, r24  ; Save without stack
    movw ZL, r24

  1:
    ; Load char
    .if \is_flash == 1
      lpm r24, Z+
    .else
      ld r24, Z+
    .endif

    ; Return if 0
    cpi r24, 0
    breq 2f

    ; Put char
    rcall usart_tx
    rjmp 1b
  2:
    ; Return charptr
    movw r24, XL
    ret
.endm

; usart_putstrn(r24=charptr, r22=count)
.macro usart_putstrn_func name, is_flash
  \name:
    movw XL, r24  ; Save without stack
    movw ZL, r24

  1:
    ; Return if (count-- < 0)
    subi r22, 1
    sbci r23, 0
    brcs 2f ; count is unsigned

    ; Load char
    .if \is_flash == 1
      lpm r24, Z+
    .else
      ld r24, Z+
    .endif

    ; Return if 0
    cpi r24, 0
    breq 2f

    ; Put char
    rcall usart_tx
    rjmp 1b
  2:
    ; Return charptr
    movw r24, XL
    ret
.endm

; memcpy(r24=dest, r22=src, r20=count)
.macro memcpy_func name, is_flash
  \name:
    movw XL, r24
    movw ZL, r22

    ; Return if count == 0
    subi r20, 0
    sbci r20, 0
    breq 2f

  1:  ; (8t + (1t * is_flash)) * count
    ; Load byte
    .if \is_flash == 1
      lpm r18, Z+ ; 3t
    .else
      ld r18, Z+  ; 2t
    .endif

    ; Store byte
    st X+, r18  ; 2t

    ; Repeat until r21:20 == 0
    subi r20, 1 ; 1t
    sbci r21, 0 ; 1t
    brne 1b     ; 2t (1t when 0)
  2:
    ret
.endm

; delay(r24=millis_count)
delay:
  ; Delay 1ms
  ldi r27, hi8((F_CPU / 4000) - 1)
  ldi r26, lo8((F_CPU / 4000) - 1)
1:
  sbiw r26, 1 ; 2t
  brne 1b     ; 2t (1t when 0)

  sbiw r24, 1 ; 2t
  brne delay  ; 2t (1t when 0)
  ret

; memset(r24=dest, r22=byte, r20=count)
memset:
  movw XL, r24

  ; Return if count == 0
  subi r20, 0
  sbci r21, 0
  breq 2f

1:  ; 6t * count
  ; Store byte
  st X+, r22  ; 2t

  ; Repeat until r21:20 == 0
  subi r20, 1 ; 1t
  sbci r21, 0 ; 1t
  brne 1b     ; 2t (1t when 0)
2:
  ret

memcpy_func memcpy, 0
memcpy_func memcpy_P, 1

usart_putstr_func usart_putstr, 0
usart_putstr_func usart_putstr_P, 1
usart_putstrn_func usart_putstrn, 0
usart_putstrn_func usart_putstrn_P, 1

