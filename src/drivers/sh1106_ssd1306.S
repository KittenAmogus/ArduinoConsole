.section .text.drivers.sh1106_ssd1306, "ax", %progbits

.global sh1106_init

.global sh1106_set_page
.global sh1106_write_page
.global sh1106_write_page_P
.global sh1106_set_contrast
.global sh1106_set_invert
.global sh1106_set_matrix_on
.global sh1106_set_start_line

#ifndef DISPLAY_TWI_ADDR
#warning "DISPLAY_TWI_ADDR is undefined, using 0x3C"
#define DISPLAY_TWI_ADDR 0x3c
#endif

#ifndef USE_SSD1306_CMDS
#warning "USE_SSD1306_CMDS is undefined, using 1"
#define USE_SSD1306_CMDS 1
#endif

.macro sh1106_write_page_func name, is_flash
  \name:
    movw ZL, r22  ; Save source

    ; Set page and column
    cmd_start_s
    ; Set page
    rcall sh1106_set_page

    ; Set columnH
    mov r24, r0
    rcall sh1106_set_colH

    ; Set columnL
    mov r24, r0
    rcall sh1106_set_colL
    cmd_stop

    ; mov r0, 128   ; Counter
    clr r22
    subi r22, -128
    dat_start
  1:
    ; Load byte
    .if \is_flash == 1
      lpm r24, Z+
    .else
      ld r24, Z+
    .endif

    ; Write byte
    rcall twi_write

    ; Repeat until r0 == 0
    subi r22, 1
    brne 1b
    dat_stop
    ret
.endm

; Start of CMD transmit
.macro cmd_start
  ; Start TWI
  ldi r24, DISPLAY_TWI_ADDR
  rcall twi_start
  ; Send CMD magic (0x00)
  clr r24
  rcall twi_write
.endm

.macro cmd_start_s
  mov r0, r24
  cmd_start
  mov r24, r0
.endm

.macro dat_start
  ; Start TWI
  ldi r24, DISPLAY_TWI_ADDR
  rcall twi_start
  ; Send DATA magic (0x40)
  ldi r24, 0x40
  rcall twi_write
.endm

; End of CMD/DAT transmit
.macro cmd_stop
  rcall twi_stop
.endm

.macro dat_stop
  rcall twi_stop
.endm

; Send byte with TWI
.macro sendb byte
  ldi r24, \byte
  rcall twi_write
.endm

; Send single CMD
.macro sendc cmd
  cmd_start
  sendb \cmd
  cmd_stop
.endm

sh1106_init:
  ; Init TWI
  rcall twi_init

  ldi ZH, hi8(sh1106_init_sequence)     ; Source
  ldi ZL, lo8(sh1106_init_sequence)
  ldi XH, hi8(sh1106_init_sequence_end) ; Limit
  ldi XL, lo8(sh1106_init_sequence_end)

  ; Start transmiting CMD
  cmd_start

1:
  ; Compare source and limit
  cp ZL, XL
  cpc ZH, XH
  breq 1f ; Break if Z >= X

  ; Write byte
  lpm r24, Z+
  rcall twi_write
  rjmp 1b
1:

  ; Stop transmiting CMD
  cmd_stop
  ret

; =====================================
; Control
; =====================================

sh1106_set_contrast:
  mov r0, r24
  cmd_start
  sendb 0x81
  mov r24, r0
  rcall twi_write
  cmd_stop
  ret

sh1106_set_colL:
  clr r19       ; Set colL
  subi r19, -DISPLAY_OFFSET
  andi r24, 15  ; lower
  rjmp sh1106_set
sh1106_set_colH:
  ldi r19, 0x10 ; Set colH
  subi r19, -DISPLAY_OFFSET
  swap r24
  andi r24, 15  ; higher
  rjmp sh1106_set
sh1106_set_start_line:
  ldi r19, 0x40 ; Set display start line
  andi r24, 63
  rjmp sh1106_set
sh1106_set_invert:
  ldi r19, 0xa6 ; Set Inversion
  andi r24, 1
  rjmp sh1106_set
sh1106_set_matrix_on:
  ldi r19, 0xae ; Set OLED matrix ON
  andi r24, 1
  rjmp sh1106_set
sh1106_set_page:
  ldi r19, 0xb0 ; Set PAGE addr
  andi r24, 7
sh1106_set:
  cmd_start_s

  ; Write mask | r24
  or r24, r19
  rcall twi_write

  cmd_stop
  ret

sh1106_write_page_func sh1106_write_page, 0
sh1106_write_page_func sh1106_write_page_P, 1

; =====================================
; INIT Sequence
; =====================================

.section .rodata.drivers.sh1106_ssd1306, "a", %progbits
sh1106_init_sequence:
  .byte (0xae | 0x00) ; Turn [OFF]/ON OLED matrix

  .if USE_SSD1306_CMDS == 1
    .byte 0x8d, (0x10 | 0x04) ; Set ChargePump OFF/[ON] (SSD1306)
    .byte 0xdb, 0x30    ; VCOM deselect mode, USE ONLY 0x20 0x30 or 0x00
  .else
    .byte (0x32 | 0x00) ; Set pump voltage value (0-3)
    .byte 0xad, (0x8a | 0x01) ; Set DC-DC OFF/[ON]      (SH1106)
    .byte 0xdb, 0x35    ; VCOM deselect mode, USE ONLY 0x20 - 0x40
  .endif

  .byte (0x40 | 0x00) ; Set RAM display line   (0-63)
  .byte 0x81, DISPLAY_CONTRAST ; Set contrast    (0-255)
  .byte (0xa0 | 0x01) ; Set rotation (right/left)
  .byte (0xc0 | 0x08) ; Set scan direction (0x08 - top->bottom, 0x00 - bottom->top)
  .byte (0xa4 | 0x00) ; Set entire display ON (normal/ON)
  .byte (0xa6 | 0x00) ; Set indication when (normal-low/invert-high)
  .byte 0xa8, 63      ; Set multiplex mode (display height - 1)
  .byte 0xd5, 0x50    ; Set clock frequency, 0x50 - default, 0x80 - no camera flickering
  .byte 0xd9, 0x22    ; Set display P/D period, 0x22 - default, 0xf1 - supercontrast mode
  .byte 0xda, 0x12    ; Configure matrix output
  .byte (0xae | 0x01) ; Turn OFF/[ON] OLED matrix
sh1106_init_sequence_end:
