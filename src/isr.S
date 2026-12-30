.section .text.default_handler, "ax", %progbits

.global default_handler

default_handler:
  reti

.macro weak_isr num
  .weak isr_\num
  .set isr_\num, default_handler
.endm

.irp num, 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25
  weak_isr \num
.endr

