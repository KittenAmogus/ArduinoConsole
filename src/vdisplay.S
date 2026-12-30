#define DISPLAY_DRIVER sh1106

#define _CONCAT_DRIVER(drv, fn) drv##_##fn
#define CONCAT_DRIVER(drv, fn) _CONCAT_DRIVER(drv, fn)
#define driver(fn) CONCAT_DRIVER(DISPLAY_DRIVER, fn)

.include "defines.inc"

; Control
.global VRAM

.global display_init
.global display_set_matrix_on
.global wt

.global display_set_page
.global display_next_page
.global display_fill_page
.global display_flush_page

.global display_set_color

.global display_bmp
.global display_bmp_P
.global display_setpixel

; Text
.global display_set_font
.global display_set_cursor

.global display_write
.global display_writeln
.global display_write_P
.global display_writeln_P

; Graphics
.global gfx_vline
.global gfx_hline

.global gfx_line
.global gfx_rect
.global gfx_circle
.global gfx_triangle

.global gfx_rect_fill
.global gfx_circle_fill
.global gfx_triangle_fill

.section .text.vdisplay.control, "ax", %progbits

.macro command_same name
  display_\name:
    rjmp driver(\name)
.endm

command_same init
command_same set_matrix_on
command_same set_contrast

display_set_page:
  sts display_page, r24
  ret

display_next_page:
  lds r24, display_page
  inc r24
  andi r24, 7
  sts display_page, r24
  ret

display_set_color:
  sts display_color, r24
  ret

display_flush_page:
  lds r24, display_page
  ldi r23, hi8(VRAM)
  ldi r22, lo8(VRAM)
  rjmp driver(write_page)
  ret

display_fill_page:
  ldi r25, hi8(VRAM)  ; Dest
  ldi r24, lo8(VRAM)
  ldi r22, 0xff       ; Byte (full)
  clr r21             ; Count
  ldi r20, 128

  ; Create operation byte
  lds r0, display_color

  ldi r18, (1 << BIT_INVERT)

  sbrc r0, 0  ; If WHITE
  ldi r18, (1 << BIT_OP_OR)   ; Clear INVERT, set OR

  sbrc r0, 1  ; If INVERT
  ldi r18, (1 << BIT_OP_XOR)  ; Clear INVERT, set XOR

  ; Call memop
  rjmp memop

.section .text.vdisplay.GFX, "ax", %progbits

.section .text.vdisplay.text, "ax", %progbits

.section .data.vdisplay, "aw", %progbits

; Draw color
display_page:   .byte 0
display_color:  .byte WHITE

; 1-page VRAM (128 bytes)
.section .bss.vdisplay.VRAM, "aw", %nobits
VRAM:
  .skip 128

