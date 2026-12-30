.section .text.main, "ax", %progbits

.global main

.include "defines.inc"

.macro puts string
  ldi r25, hi8(\string\())
  ldi r24, lo8(\string\())
  rcall usart_putstr_P
.endm

main:

  ; Init USART and print message
.usart:
  rcall usart_init

  ldi r25, hi8(hello_world_P)
  ldi r24, lo8(hello_world_P)
  rcall usart_putstr_P

.display:
  rcall display_init

  ; set_page(0)
  ldi r24, 0
  rcall display_set_page
.page_loop:

  ; set_color(WHITE)
  ldi r24, WHITE
  rcall display_set_color

  ; fill_page()
  rcall display_fill_page

  ; nextPage()
  rcall display_flush_page
  rcall display_next_page
  brne .page_loop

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
