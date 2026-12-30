.section .text.main, "ax", %progbits

.global main

.include "defines.inc"

main:

  ; Init USART and print message
.usart:
  rcall usart_init

  ldi r25, hi8(hello_world_P)
  ldi r24, lo8(hello_world_P)
  rcall usart_putstr_P

.display:
  rcall sh1106_init

  ; Fill display with checkerboard pattern
  ldi r24, 8
1:
  push r24
  ldi r23, hi8(checkboard_page)
  ldi r22, lo8(checkboard_page)
  rcall sh1106_write_page_P
  pop r24
  subi r24, 1
  brne 1b

  ; Blink D13
.blink:
  ; Set D13 to output, high
  sbi DDRB, D13
  sbi PORTB, D13

1:
  ; Delay 500ms (0.5s)
  ldi r25, hi8(500)
  ldi r24, lo8(500)
  rcall delay

  ; Toggle D13
  sbi PINB, D13
  rjmp 1b

.section .rodata.main, "a", %progbits

hello_world_P:
  .asciz "Hello, World!\r\n"

checkboard_page:
  .rept 64
    .byte 0xaa, 0x55
  .endr
