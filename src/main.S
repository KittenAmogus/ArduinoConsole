.section .text.main, "ax", %progbits

.global main

#include "defines.inc"

main:

  ; Init USART and print message
.usart:
  rcall usart_init

  ldi r25, hi8(hello_world_P)
  ldi r24, lo8(hello_world_P)
  rcall usart_putstr_P

  ; Init display
.display:
  rcall display_init

  ; set_page(0)
  ldi r24, 0
  rcall display_set_page

  ; set_invert(1)
  ldi r24, 1
  rcall display_set_invert

  ldi r18, 0
  push r18

  ; Redraw all pages
1:

  ; set_color(WHITE)
  ldi r24, WHITE
  rcall display_set_color

  ; fill_page()
  rcall display_fill_page

  ; set_color(INVERT)
  ldi r24, INVERT
  rcall display_set_color

  ldi r24, 127
  pop r18
  mov r22, r18
  subi r18, -8
  push r18

  ; setpixel(r24, 0 + page*8)
  rcall display_setpixel

  ldi r24, 44
  ldi r22, 60
  ldi r20, 15
  rcall gfx_hline

  ; if (!nextPage()) break
  rcall display_flush_page
  rcall display_next_page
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


.section .rodata.main.hello_world, "a", %progbits

hello_world_P:
  .asciz "Hello, World!\r\n"


.section .rodata.main.checkboard_page, "a", %progbits

checkboard_page:
  .rept 64
    .byte 0xaa, 0x55
  .endr
