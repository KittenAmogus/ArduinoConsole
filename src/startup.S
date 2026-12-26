.section .text.Reset_Handler, "ax", %progbits
.global RESET_Handler

// I/O Registers
.equ SREG,  0x3f
.equ SPL,   0x3d
.equ SPH,   0x3e

RESET_Handler:
  // Stack init
  ldi r17, hi8(_estack)
  ldi r16, lo8(_estack)
  out SPH, r17
  out SPL, r16

  // Disable interrupts, clear SREG
  cli
  out SREG, r1

  // Main function
  call main

  // Sleep mode
sleep_loop:
  ldi r16, 0x05
  out 0x33, r16
  rjmp sleep_loop

  ret

// Default handler
.section .text.Default_Handler, "ax", %progbits
.global Default_Handler

Default_Handler:
  reti

.macro weak_isr name
  .weak \name
  .set \name,Default_Handler
.endm

.irp irq_num, 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25
  weak_isr IRQ\irq_num\()_handler
.endr

