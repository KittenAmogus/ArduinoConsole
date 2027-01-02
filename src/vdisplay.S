#define DISPLAY_DRIVER sh1106

#define _CONCAT_DRIVER(drv, fn) drv##_##fn
#define CONCAT_DRIVER(drv, fn) _CONCAT_DRIVER(drv, fn)
#define driver(fn) CONCAT_DRIVER(DISPLAY_DRIVER, fn)

#include "defines.inc"

; Control
.global VRAM

.global display_init
.global display_set_matrix_on
.global display_set_contrast
.global display_set_invert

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

.macro command_same name
  display_\name:
    rjmp driver(\name)
.endm


.section .text.vdisplay.control, "ax", %progbits

command_same init
command_same set_matrix_on
command_same set_contrast
command_same set_invert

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
  ldi XH, hi8(VRAM) ; Dest
  ldi XL, lo8(VRAM)
  ldi r22, 0xff     ; Byte (full)
  clr r21           ; Count
  ldi r20, 128

  lds r0, display_color

  sbrc r0, 1  ; if INVERT goto invert loop
  rjmp 2f

  sbrs r0, 0  ; if BLACK write 0 instead of 1
  clr r22

  ; Fill loop
1:
  subi r20, 1 ; if (count-- < 0)
  brcs 1f     ; break

  st X+, r22  ; Fill byte WHITE
  rjmp 1b

2:
  subi r20, 1 ; if (count-- < 0)
  brcs 1f     ; break

  ld r0, X+   ; Load byte
  eor r0, r22 ; Invert byte
  st X+, r0   ; Store byte

  rjmp 1b
1:
  ret

; display_setpixel(r24=x, r22=y)
display_setpixel:

  mov r0, r22 ; Save Y

  ; divide by 8 (get page)
  lsr r22
  lsr r22
  lsr r22

  ; Compare to current page
  lds r20, display_page ; Load current page
  cp r20, r22           ; Compare pages
  brne 0f               ; If not current page, return

  mov r22, r0 ; Restore Y

  ; Get (1 << n) (8t)
  andi r22, 7                         ; 1t
  ldi ZH, hi8(display_single_pixels)  ; 1t
  ldi ZL, lo8(display_single_pixels)  ; 1t
  add ZL, r22                         ; 1t
  adc ZH, r1                          ; 1t
  lpm r22, Z                          ; 3t

  ; Set pixel
  ldi XH, hi8(VRAM)
  ldi XL, lo8(VRAM)
  add XL, r24
  adc XH, r1
  ld r24, X ; Load byte

  lds r0, display_color
  sbrc r0, 1  ; if INVERT goto .invert
  rjmp 2f

  sbrs r0, 0  ; if BLACK goto .black
  rjmp 1f

  ; Set pixel
  or  r24, r22
  st X, r24
  ret
1:  ; Clr pixel
  ldi r18, 0xff
  eor r22, r18
  and r24, r22
  st X, r24
  ret
2:  ; Invert pixel
  eor r24, r22
  st X, r24
0:
  ret


.section .text.vdisplay.GFX, "ax", %progbits

; gfx_hline(r24=x1, r22=x2, r20=y)
gfx_hline:

  ; x1 must be < x2
  cp r24, r22
  brlo 1f ; if x1 >= r2, swap them
  mov r0, r24
  mov r24, r22
  mov r22, r0
1:

  mov r0, r20 ; Save y

  ; Divide by 8 (get page)
  lsr r20
  lsr r20
  lsr r20

  ; Compare to current page
  lds r19, display_page
  cp r20, r19
  brne 0f

  mov r20, r0 ; Restore y
  andi r20, 7 ; Get offsetY

  ; Get single pixel mask
  ldi ZH, hi8(display_single_pixels)
  ldi ZL, lo8(display_single_pixels)
  add ZL, r20
  adc ZH, r1
  lpm r20, Z

  ; Fill from x1 to x2
  ldi XH, hi8(VRAM)
  ldi XL, lo8(VRAM)
  add XL, r24
  adc XH, r1
  sub r22, r24  ; Count
  subi r22, -1  ; +1

  lds r0, display_color
  sbrc r0, 1  ; if INVERT goto .invert
  rjmp 3f

  sbrs r0, 0  ; if  WHITE goto .white
  rjmp 2f

  ; Invert mask
  ldi r18, 0xff
  eor r22, r18

1:  ; .black
  subi r22, 1
  brcs 0f ; if (count-- < 0) break

  ; Load byte
  ld r24, X

  ; Modify byte
  and r24, r20

  ; Store byte
  st X+, r24
  rjmp 1b
0:
  ret

2:  ; .white
  subi r22, 1
  brcs 0f ; if (count-- < 0) break

  ; Load byte
  ld r24, X

  ; Modify byte
  or r24, r20

  ; Store byte
  st X+, r24
  rjmp 2b
0:
  ret

3:  ; .invert
  subi r22, 1
  brcs 0f ; if (count-- < 0) break

  ; Load byte
  ld r24, X

  ; Modify byte
  eor r24, r20

  ; Store byte
  st X+, r24
  rjmp 3b
0:
  ret

; gfx_vline(r24=x, r22=y1, r20=y2)
gfx_vline:

  ; y1 must be > y2
  cp r22, r20
  brcc 1f ; If y1 <= y2, swap them
  mov r0, r22
  mov r22, r20
  mov r20, r0
1:
  mov r0, r22 ; Save y1

  ; divide by 8 (get page)
  subi r22, 8
  lsr r22
  lsr r22
  lsr r22

  ; Compare y1 to current page
  lds r19, display_page ; Load current page
  cp r19, r22           ; Compare pages
  brcs 1f               ; If below current page, return

  ; Compare y2 to current page
  mov r22, r20
  ; divide by 8 (get page)
  lsr r22
  lsr r22
  lsr r22

  ; Compare y2 to current page
  cp r19, r22           ; Compare pages
  brcs 1f               ; If above current page, return

  mov r22, r0 ; Restore y1

  ldi ZH, hi8(VRAM)
  ldi ZL, lo8(VRAM)
  add ZL, r24
  adc ZH, r1  ; Z = VRAM + offsetX

1:
  ret


.section .text.vdisplay.text, "ax", %progbits


.section .data.vdisplay, "aw", %progbits

; Draw color
display_page:   .byte 0
display_color:  .byte WHITE


.section .rodata.vdisplay, "a", %progbits
; Page starts
display_page_starts:
  .irp page, 0,1,2,3,4,5,6,7
    .byte (\page * 8)
  .endr

; Single pixels (1 << n)
display_single_pixels:
  .irp px, 0,1,2,3,4,5,6,7
    .byte (1 << \px\())
  .endr


; 1-page VRAM (128 bytes)
.section .bss.vdisplay.VRAM, "aw", %nobits
VRAM:
  .skip 128

