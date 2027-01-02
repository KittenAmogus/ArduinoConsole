.section .text.reset_handler, "ax", %progbits

.global reset_handler

.equ SPL, 0x3d
.equ SPH, 0x3e

.equ MCUSR, 0x34
.equ WDRF, 3

.equ WDTCSR, 0x60
.equ WDE, 3
.equ WDCE, 4

reset_handler:

  ; Disable interrupts and reset WDT
.wdt_off:
  cli
  wdr

  ; Clear WDRF in MCUSR
  in r18, MCUSR
  andi r18, (0xff & (0 << WDRF))
  out MCUSR, r18

  ; Write logical one to WDCE and WDE
  lds r18, WDTCSR
  ori r18, ((1 << WDCE) | (1 << WDE))
  sts WDTCSR, r18

  ; Turn off WDT
  clr r18
  sts WDTCSR, r18

  ; Setup SP
.sp_setup:
  ldi r18, hi8(_estack)
  out SPH, r18
  ldi r18, lo8(_estack)
  out SPL, r18

  ; Load data into SYSRAM
.load_data:
  ldi r25, hi8(_sdata)  ; dest
  ldi r24, lo8(_sdata)
  ldi r23, hi8(_sidata) ; src
  ldi r22, lo8(_sidata)
  ldi r21, hi8(_edata)  ; limit
  ldi r20, lo8(_edata)
  subi r20, lo8(_sdata) ; limit - dest = count
  sbci r21, hi8(_sdata)
  rcall memcpy_P        ; Load memory from PROGMEM

  ; Write 0 to all .bss section
.reset_bss:
  ldi r25, hi8(_sbss)   ; dest
  ldi r24, lo8(_sbss)
  clr r22               ; byte
  ldi r21, hi8(_ebss)   ; limit
  ldi r20, lo8(_ebss)
  subi r20, lo8(_sbss)  ; limit - dest = count
  sbci r21, hi8(_sbss)
  rcall memset          ; Set memory

  ; Main function call
.call_main:
  rcall main

  ; Infinite sleep loop
.sleep_loop:
  cli
  sleep
  rjmp .sleep_loop

